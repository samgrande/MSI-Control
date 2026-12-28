pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

PageScroll {
    id: root
    property bool fanIsGpu: false

    readonly property var speeds: fanIsGpu ? mcc.fan2Speeds : mcc.fan1Speeds
    readonly property var temps: fanIsGpu ? mcc.fan2Temps : mcc.fan1Temps
    readonly property bool editable: mcc.advancedFanUiEnabled

    readonly property real fanTrackTop: Theme.labelLineHeight + Theme.fanSliderLabelGap
                                         + Theme.fanSliderEndPad
    readonly property real fanTrackHeight: Math.max(Theme.fanSliderTrackMinHeight,
                                                    Math.min(Theme.fanSliderTrackMaxHeight,
                                                             sliderArea.height
                                                             - Theme.labelLineHeight
                                                             - Theme.fanSliderLabelGap
                                                             - Theme.rowTitleLineHeight
                                                             - Theme.fanSliderEndPad * 2))
    readonly property real fanSliderMinHeight: Theme.labelLineHeight + Theme.fanSliderLabelGap
                                               + Theme.fanSliderTrackMinHeight
                                               + Theme.fanSliderEndPad * 2
                                               + Theme.rowTitleLineHeight
    readonly property real fanSliderMaxHeight: Theme.labelLineHeight + Theme.fanSliderLabelGap
                                               + Theme.fanSliderTrackMaxHeight
                                               + Theme.fanSliderEndPad * 2
                                               + Theme.rowTitleLineHeight
    // F1: the fan curve card fills the available page height, but stops growing
    // once the track reaches its 420px cap (and has a floor at 220px).
    readonly property real fanCardChrome: Theme.cardPad * 2 + Theme.cardBorderWidth * 2
                                          + headerRow.implicitHeight + Theme.fanCardGap
    readonly property real fanCardMinHeight: fanCardChrome + root.fanSliderMinHeight
    readonly property real fanCardMaxHeight: fanCardChrome + root.fanSliderMaxHeight
    readonly property real fanCardHeight: Math.max(root.fanCardMinHeight,
                                                   Math.min(root.fanCardMaxHeight,
                                                            root.height - topCard.implicitHeight
                                                            - root.spacing))

    function tempAt(index) {
        return index >= 0 && index < temps.length ? temps[index] : 0
    }

    function tempLower(index) {
        if (index <= 0)
            return Theme.fanTempMin
        return Math.max(Theme.fanTempMin, tempAt(index - 1) + 1)
    }

    function tempUpper(index) {
        if (index >= temps.length - 1)
            return Theme.fanTempMax
        return Math.min(Theme.fanTempMax, tempAt(index + 1) - 1)
    }

    Card {
        id: topCard
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop

        RowLayout {
            anchors.fill: parent
            spacing: Theme.rowGap

            ColumnLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.alignment: Qt.AlignVCenter
                spacing: Theme.rsMarginTop

                Text {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: Strings.fanCurveLabel
                    color: Theme.text
                    font.family: Theme.fontBody
                    font.pixelSize: Theme.rowTitleFontSize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.rowTitleLineHeight
                    Layout.preferredHeight: Math.max(1, lineCount) * Theme.rowTitleLineHeight
                    wrapMode: Text.WordWrap
                }
                SubLabel {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: Strings.fanCurveDetail
                    wrapMode: Text.WordWrap
                }
            }

            RowLayout {
                spacing: Theme.rowGap

                StepperButton {
                    text: Strings.fanCurveReset
                    enabled: mcc.advancedFanUiEnabled && mcc.fanCurveDirty
                    onClicked: mcc.resetFanCurve()
                }
                StepperButton {
                    text: Strings.fanCurveApply
                    primary: true
                    enabled: mcc.advancedFanUiEnabled && mcc.fanCurveDirty
                    onClicked: mcc.applyFanCurve()
                }
                ToggleSwitch {
                    checked: mcc.advancedFanEnabled
                    onToggled: (value) => mcc.setAdvancedFanEnabled(value)
                }
            }
        }
    }

    Card {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        Layout.preferredHeight: root.fanCardHeight

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.fanCardGap

            RowLayout {
                id: headerRow
                Layout.fillWidth: true
                Layout.maximumWidth: Number.POSITIVE_INFINITY
                spacing: Theme.rowGap

                RowLayout {
                    id: segRow
                    spacing: Theme.rowGap

                    SegmentedControl {
                        Layout.preferredWidth: Theme.fanSegWidth
                        items: [Strings.fanCpuTab, Strings.fanGpuTab]
                        currentIndex: root.fanIsGpu ? 1 : 0
                        onActivated: (index) => {
                            if (index === 0 || mcc.gpuFanAvailable)
                                root.fanIsGpu = index === 1
                        }
                    }

                    SectionLabel {
                        Layout.alignment: Qt.AlignVCenter
                        text: Strings.fanModeSummary(mcc.advancedFanEnabled)
                    }
                }

                Item { Layout.fillWidth: true }

                Text {
                    Layout.alignment: Qt.AlignVCenter
                    text: root.fanIsGpu
                          ? (mcc.gpuFanAvailable
                             ? (mcc.fan2Rpm < 0 ? Strings.dash
                                                : (mcc.fan2Rpm === 0 ? Strings.offState
                                                                     : Strings.rpm(mcc.fan2Rpm)))
                             : Strings.fanUnavailable)
                          : (mcc.fan1Rpm < 0 ? Strings.dash
                                             : (mcc.fan1Rpm === 0 ? Strings.offState
                                                                  : Strings.rpm(mcc.fan1Rpm)))
                    color: Theme.text
                    font.family: Theme.fontBody
                    font.pixelSize: Theme.rowTitleFontSize
                }
            }

            Item {
                id: sliderArea
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: root.fanSliderMinHeight
                implicitHeight: root.fanSliderMinHeight

                // F1/F8: faint gridlines and percentage labels at 0/50/100/150%.
                Repeater {
                    model: [150, 100, 50, 0]

                    delegate: Item {
                        required property int index
                        required property int modelData
                        readonly property real lineY: root.fanTrackTop
                                                     + root.fanTrackHeight
                                                     * (1 - modelData / 150)

                        Rectangle {
                            x: Theme.fanGridLabelWidth
                            y: parent.lineY
                            width: Math.max(0, sliderArea.width - Theme.fanGridLabelWidth
                                            - Theme.fanSliderRowPad)
                            height: Theme.dividerHeight
                            color: Theme.border
                        }

                        Text {
                            x: 0
                            y: parent.lineY - Theme.labelLineHeight / 2
                            text: Strings.percent(parent.modelData)
                            color: Theme.label
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.labelFontSize
                            lineHeightMode: Text.FixedHeight
                            lineHeight: Theme.labelLineHeight
                        }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.fanGridLabelWidth
                    anchors.rightMargin: Theme.fanSliderRowPad
                    spacing: 0

                    Repeater {
                        model: 7

                        delegate: FanSlider {
                            id: fanBar
                            required property int index

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.preferredWidth: 1
                            Layout.maximumWidth: Number.POSITIVE_INFINITY

                            editable: root.editable
                            tempEditable: fanBar.index > 0
                            tempLabel: fanBar.index === 0
                                       ? (root.temps.length > 0
                                          ? Strings.temperatureBelow(root.temps[0])
                                          : Strings.dash)
                                       : ((fanBar.index - 1) < root.temps.length
                                          ? Strings.temperature(root.temps[fanBar.index - 1])
                                          : Strings.dash)
                            value: fanBar.index < root.speeds.length ? root.speeds[fanBar.index] : 0
                            temp: fanBar.index > 0 && (fanBar.index - 1) < root.temps.length
                                  ? root.temps[fanBar.index - 1]
                                  : 0
                            tempMin: root.tempLower(fanBar.index - 1)
                            tempMax: root.tempUpper(fanBar.index - 1)

                            onMoved: (v) => {
                                if (root.fanIsGpu)
                                    mcc.setFan2SpeedAt(fanBar.index, v)
                                else
                                    mcc.setFan1SpeedAt(fanBar.index, v)
                            }
                            onTempEdited: (v) => {
                                if (root.fanIsGpu)
                                    mcc.setFan2TempAt(fanBar.index - 1, v)
                                else
                                    mcc.setFan1TempAt(fanBar.index - 1, v)
                            }
                        }
                    }
                }

                // F7: read-only overlay; hover explains how to enable editing.
                MouseArea {
                    id: readOnlyHover
                    anchors.fill: parent
                    enabled: !root.editable
                    acceptedButtons: Qt.NoButton
                    hoverEnabled: true
                }

                Rectangle {
                    id: readOnlyTip
                    visible: !root.editable && readOnlyHover.containsMouse
                    x: Math.max(8, Math.min(sliderArea.width - width - 8,
                                            readOnlyHover.mouseX + 12))
                    y: Math.max(8, readOnlyHover.mouseY - height - 8)
                    width: tipLabel.implicitWidth + Theme.fanTempChipPadH * 2
                    height: Theme.labelLineHeight + 6
                    radius: Theme.pillRadius
                    color: Theme.card
                    border.width: Theme.cardBorderWidth
                    border.color: Theme.controlBorder
                    z: 20

                    Text {
                        id: tipLabel
                        anchors.centerIn: parent
                        text: Strings.fanEditTip
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.labelFontSize
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.labelLineHeight
                    }
                }
            }
        }
    }
}
