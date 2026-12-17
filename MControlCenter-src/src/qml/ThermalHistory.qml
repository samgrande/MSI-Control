import QtQuick

Card {
    id: root
    title: "THERMAL HISTORY"

    property var cpuSamples: []
    property var gpuSamples: []
    property int sampleCount: Theme.historySamples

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
        canvas.requestPaint()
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

    Item {
        id: chartArea
        anchors.fill: parent
        implicitHeight: 104

        readonly property int plotLeft: 44
        readonly property int plotRight: 4
        readonly property int plotTop: 18
        readonly property int plotBottom: Theme.labelLineHeight
        readonly property real plotWidth: Math.max(0, width - plotLeft - plotRight)
        readonly property real plotHeight: Math.max(0, height - plotTop - plotBottom)

        Canvas {
            id: canvas
            anchors.fill: parent
            onWidthChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d")
                ctx.reset()
                ctx.clearRect(0, 0, width, height)

                const px = chartArea.plotLeft
                const py = chartArea.plotTop
                const pw = chartArea.plotWidth
                const ph = chartArea.plotHeight
                if (pw <= 0 || ph <= 0)
                    return

                const step = Theme.historyGridStep
                const dot = Theme.historyDot

                // Dot-matrix grid (2px dots every 6px).
                ctx.fillStyle = Theme.historyGrid
                for (let gx = 0; gx <= pw; gx += step) {
                    for (let gy = 0; gy <= ph; gy += step) {
                        ctx.fillRect(Math.round(px + gx), Math.round(py + gy), dot, dot)
                    }
                }

                function drawSeries(samples, color) {
                    const n = samples.length
                    if (n === 0)
                        return
                    ctx.fillStyle = color
                    for (let gx = 0; gx <= pw; gx += step) {
                        const t = pw > 0 ? (gx / pw) * (root.sampleCount - 1) : 0
                        const s0 = Math.floor(t)
                        const s1 = Math.min(root.sampleCount - 1, s0 + 1)
                        const v0 = root.sampleAt(samples, s0)
                        const v1 = root.sampleAt(samples, s1)
                        // Missing samples leave a gap instead of drawing a fake value.
                        if (v0 === null || v1 === null)
                            continue
                        const temp = v0 + (v1 - v0) * (t - s0)
                        const clamped = Math.max(Theme.historyMinTemp,
                                                 Math.min(Theme.historyMaxTemp, temp))
                        const frac = (clamped - Theme.historyMinTemp)
                                     / (Theme.historyMaxTemp - Theme.historyMinTemp)
                        const rawY = py + ph - frac * ph
                        const qy = Math.max(py, Math.min(py + ph,
                                                        py + Math.round((rawY - py) / step) * step))
                        ctx.fillRect(Math.round(px + gx), Math.round(qy), dot, dot)
                    }
                }

                drawSeries(root.gpuSamples, Theme.historyGpu)
                drawSeries(root.cpuSamples, Theme.historyCpu)
            }
        }

        Text {
            anchors.right: legendGpu.left
            anchors.rightMargin: Theme.rowGap
            anchors.top: parent.top
            text: "CPU"
            color: Theme.historyCpu
            font.family: Theme.fontMono
            font.pixelSize: Theme.labelFontSize
            font.letterSpacing: Theme.sublabelLetterSpacing
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.labelLineHeight
        }

        Text {
            id: legendGpu
            anchors.right: parent.right
            anchors.top: parent.top
            text: "GPU"
            color: Theme.historyGpu
            font.family: Theme.fontMono
            font.pixelSize: Theme.labelFontSize
            font.letterSpacing: Theme.sublabelLetterSpacing
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.labelLineHeight
        }

        Text {
            x: 0
            y: chartArea.plotTop - Theme.labelLineHeight / 2
            text: Theme.historyMaxTemp + "°C"
            color: Theme.label
            font.family: Theme.fontMono
            font.pixelSize: Theme.labelFontSize
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.labelLineHeight
        }

        Text {
            x: 0
            y: chartArea.plotTop + chartArea.plotHeight - Theme.labelLineHeight / 2
            text: Theme.historyMinTemp + "°C"
            color: Theme.label
            font.family: Theme.fontMono
            font.pixelSize: Theme.labelFontSize
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.labelLineHeight
        }

        Text {
            x: chartArea.plotLeft
            anchors.bottom: parent.bottom
            text: "60S AGO"
            color: Theme.label
            font.family: Theme.fontMono
            font.pixelSize: Theme.labelFontSize
            font.letterSpacing: Theme.sublabelLetterSpacing
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.labelLineHeight
        }

        Text {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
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
