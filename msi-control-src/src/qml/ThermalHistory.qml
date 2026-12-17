import QtQuick
import QtQuick.Layouts

Card {
    id: root
    property var cpuSamples: []
    property var gpuSamples: []
    property int sampleCount: Theme.historySamples
    property real axisMin: Theme.historyMinTemp
    property real axisMax: Theme.historyMaxTemp

    readonly property int collectedCount: Math.max(cpuSamples.length, gpuSamples.length)
    readonly property bool collecting: collectedCount < Theme.historyMinSamples
    readonly property string cpuLegendText: mcc.cpuTemp >= 0
                                                   ? "CPU " + mcc.cpuTemp + "°C"
                                                   : "CPU —"
    readonly property string gpuLegendText: !mcc.gpuTempAvailable
                                                   ? "GPU —"
                                                   : (mcc.gpuTemp <= 0
                                                      ? "GPU OFF"
                                                      : "GPU " + mcc.gpuTemp + "°C")

    implicitHeight: Theme.historyHeight

    Component.onCompleted: takeSample()

    function takeSample() {
        const nextCpu = cpuSamples.slice()
        const nextGpu = gpuSamples.slice()
        nextCpu.push(mcc.cpuTemp >= 0 ? mcc.cpuTemp : null)
        nextGpu.push((mcc.gpuTempAvailable && mcc.gpuTemp > 0) ? mcc.gpuTemp : null)
        while (nextCpu.length > sampleCount)
            nextCpu.shift()
        while (nextGpu.length > sampleCount)
            nextGpu.shift()
        cpuSamples = nextCpu
        gpuSamples = nextGpu
        recalcAxis()
        canvas.requestPaint()
    }

    function recalcAxis() {
        let lo = Infinity
        let hi = -Infinity
        function scan(samples) {
            for (let i = 0; i < samples.length; ++i) {
                const v = samples[i]
                if (v !== null && v !== undefined && isFinite(v)) {
                    if (v < lo)
                        lo = v
                    if (v > hi)
                        hi = v
                }
            }
        }
        scan(cpuSamples)
        scan(gpuSamples)
        if (!isFinite(lo) || !isFinite(hi)) {
            axisMin = Theme.historyMinTemp
            axisMax = Theme.historyMaxTemp
            return
        }
        let low = Math.floor(lo - Theme.historyAxisMargin)
        let high = Math.ceil(hi + Theme.historyAxisMargin)
        if (high - low < Theme.historyMinSpan) {
            const mid = (low + high) / 2
            low = Math.floor(mid - Theme.historyMinSpan / 2)
            high = low + Theme.historyMinSpan
        }
        axisMin = low
        axisMax = high
    }

    function sampleAt(samples, slot) {
        const idx = slot - (sampleCount - samples.length)
        if (idx < 0 || idx >= samples.length)
            return null
        return samples[idx]
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.takeSample()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.historyHeaderGap

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.labelLineHeight
            spacing: Theme.historyLegendItemGap

            SectionLabel {
                Layout.alignment: Qt.AlignVCenter
                text: "Thermal history"
            }

            Item { Layout.fillWidth: true }

            RowLayout {
                Layout.alignment: Qt.AlignVCenter
                spacing: Theme.historyLegendGap

                Rectangle {
                    Layout.preferredWidth: Theme.historyLegendDot
                    Layout.preferredHeight: Theme.historyLegendDot
                    Layout.alignment: Qt.AlignVCenter
                    radius: width / 2
                    color: Theme.historyCpu
                }
                Text {
                    Layout.alignment: Qt.AlignVCenter
                    text: root.cpuLegendText
                    color: Theme.label
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.labelFontSize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.labelLineHeight
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignVCenter
                spacing: Theme.historyLegendGap

                Rectangle {
                    Layout.preferredWidth: Theme.historyLegendDot
                    Layout.preferredHeight: Theme.historyLegendDot
                    Layout.alignment: Qt.AlignVCenter
                    radius: width / 2
                    color: Theme.historyGpu
                }
                Text {
                    Layout.alignment: Qt.AlignVCenter
                    text: root.gpuLegendText
                    color: Theme.label
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.labelFontSize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.labelLineHeight
                }
            }
        }

        Item {
            id: plotArea
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: Theme.historyMinPlotHeight

            readonly property real inset: Theme.labelLineHeight / 2
            readonly property real plotLeft: Theme.historyAxisWidth
            readonly property real plotRight: Theme.historyAxisRightPad
            readonly property real plotTop: inset
            readonly property real plotBottom: height - inset
            readonly property real plotWidth: Math.max(0, width - plotLeft - plotRight)
            readonly property real plotHeight: Math.max(0, plotBottom - plotTop)
            readonly property real lineMid: plotTop + plotHeight / 2

            Canvas {
                id: canvas
                anchors.fill: parent
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                onPaint: {
                    const ctx = getContext("2d")
                    ctx.reset()
                    ctx.clearRect(0, 0, width, height)

                    const px = plotArea.plotLeft
                    const py = plotArea.plotTop
                    const pw = plotArea.plotWidth
                    const ph = plotArea.plotHeight
                    if (pw <= 0 || ph <= 0)
                        return

                    const step = Theme.historyGridStep
                    const dot = Theme.historyDot
                    const fillDot = Theme.historyFillDotSize
                    const span = Math.max(1, root.axisMax - root.axisMin)

                    // Y gridlines at min / mid / max.
                    ctx.fillStyle = Theme.historyGrid
                    const gridYs = [py, py + ph / 2, py + ph]
                    for (let g = 0; g < gridYs.length; ++g) {
                        ctx.fillRect(Math.round(px), Math.round(gridYs[g]),
                                     Math.round(pw), Theme.dividerHeight)
                    }

                    function valueAt(samples, t) {
                        const s0 = Math.floor(t)
                        const s1 = Math.min(root.sampleCount - 1, s0 + 1)
                        const v0 = root.sampleAt(samples, s0)
                        const v1 = root.sampleAt(samples, s1)
                        if (v0 === null || v1 === null)
                            return null
                        return v0 + (v1 - v0) * (t - s0)
                    }

                    function quantizedY(value) {
                        const frac = Math.max(0, Math.min(1, (value - root.axisMin) / span))
                        const rawY = py + ph - frac * ph
                        return py + Math.max(0, Math.min(Math.round(ph / step),
                                                         Math.round((rawY - py) / step))) * step
                    }

                    const series = [
                        { samples: root.gpuSamples, color: Theme.historyGpu },
                        { samples: root.cpuSamples, color: Theme.historyCpu }
                    ]

                    // Faint 1px dotted columns below each line (area fill).
                    ctx.fillStyle = Theme.historyFillDot
                    for (let s = 0; s < series.length; ++s) {
                        const samples = series[s].samples
                        if (samples.length === 0)
                            continue
                        for (let gx = 0; gx <= pw; gx += step) {
                            const t = pw > 0
                                    ? (gx / pw) * (root.sampleCount - 1)
                                    : 0
                            const value = valueAt(samples, t)
                            if (value === null)
                                continue
                            const qy = quantizedY(value)
                            for (let fy = qy + step; fy <= py + ph; fy += step) {
                                ctx.fillRect(Math.round(px + gx), Math.round(fy),
                                             fillDot, fillDot)
                            }
                        }
                    }

                    // 2px dots on the 6px grid; CPU white, GPU grey.
                    for (let s = 0; s < series.length; ++s) {
                        ctx.fillStyle = series[s].color
                        const samples = series[s].samples
                        if (samples.length === 0)
                            continue
                        for (let gx = 0; gx <= pw; gx += step) {
                            const t = pw > 0
                                    ? (gx / pw) * (root.sampleCount - 1)
                                    : 0
                            const value = valueAt(samples, t)
                            if (value === null)
                                continue
                            ctx.fillRect(Math.round(px + gx), Math.round(quantizedY(value)),
                                         dot, dot)
                        }
                    }
                }
            }

            Text {
                x: 0
                y: plotArea.plotTop - Theme.labelLineHeight / 2
                width: Math.max(0, Theme.historyAxisWidth - 6)
                horizontalAlignment: Text.AlignRight
                text: Math.round(root.axisMax) + "°C"
                color: Theme.label
                font.family: Theme.fontMono
                font.pixelSize: Theme.historyAxisFontSize
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.labelLineHeight
            }

            Text {
                x: 0
                y: plotArea.lineMid - Theme.labelLineHeight / 2
                width: Math.max(0, Theme.historyAxisWidth - 6)
                horizontalAlignment: Text.AlignRight
                text: Math.round((root.axisMin + root.axisMax) / 2) + "°C"
                color: Theme.label
                font.family: Theme.fontMono
                font.pixelSize: Theme.historyAxisFontSize
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.labelLineHeight
            }

            Text {
                x: 0
                y: plotArea.plotBottom - Theme.labelLineHeight / 2
                width: Math.max(0, Theme.historyAxisWidth - 6)
                horizontalAlignment: Text.AlignRight
                text: Math.round(root.axisMin) + "°C"
                color: Theme.label
                font.family: Theme.fontMono
                font.pixelSize: Theme.historyAxisFontSize
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.labelLineHeight
            }

            Text {
                anchors.centerIn: parent
                visible: root.collecting
                text: "COLLECTING DATA..."
                color: Theme.label
                font.family: Theme.fontMono
                font.pixelSize: Theme.labelFontSize
                font.letterSpacing: Theme.labelLetterSpacing
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.labelLineHeight
                z: 4
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.labelLineHeight
            spacing: 0

            Item { Layout.preferredWidth: Theme.historyAxisWidth }

            Text {
                Layout.alignment: Qt.AlignVCenter
                text: "60S AGO"
                color: Theme.label
                font.family: Theme.fontMono
                font.pixelSize: Theme.labelFontSize
                font.letterSpacing: Theme.sublabelLetterSpacing
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.labelLineHeight
            }

            Item { Layout.fillWidth: true }

            Text {
                Layout.alignment: Qt.AlignVCenter
                Layout.rightMargin: Theme.historyAxisRightPad
                text: "NOW"
                color: Theme.label
                font.family: Theme.fontMono
                font.pixelSize: Theme.labelFontSize
                font.letterSpacing: Theme.sublabelLetterSpacing
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.labelLineHeight
            }
        }
    }
}
