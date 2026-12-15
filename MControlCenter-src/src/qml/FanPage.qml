pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

PageScroll {
    id: root
    property bool fanIsGpu: false

    readonly property var speeds: fanIsGpu ? mcc.fan2Speeds : mcc.fan1Speeds
    readonly property var temps: fanIsGpu ? mcc.fan2Temps : mcc.fan1Temps

    Card {
        Layout.fillWidth: true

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
                    text: "Enable custom curve"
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
                    text: "Advanced mode writes all fan breakpoints to the EC"
                    wrapMode: Text.WordWrap
                }
            }

            RowLayout {
                spacing: Theme.rowGap

                StepperButton {
                    text: "Reset"
                    enabled: mcc.advancedFanUiEnabled && mcc.fanCurveDirty
                    onClicked: mcc.resetFanCurve()
                }
                StepperButton {
                    text: "Apply curve"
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
        Layout.fillHeight: true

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
                        items: ["CPU fan", "GPU fan"]
                        currentIndex: root.fanIsGpu ? 1 : 0
                        onActivated: (index) => {
                            if (index === 0 || mcc.gpuFanAvailable)
                                root.fanIsGpu = index === 1
                        }
                    }

                    SectionLabel {
                        Layout.alignment: Qt.AlignVCenter
                        text: "Mode · " + mcc.fanModeText
                        elide: Text.ElideRight
                    }
                }

                Item { Layout.fillWidth: true }

                Text {
                    Layout.alignment: Qt.AlignVCenter
                    text: root.fanIsGpu
                          ? (mcc.gpuFanAvailable ? mcc.fan2RpmText : "GPU fan unavailable")
                          : mcc.fan1RpmText
                    color: Theme.text
                    font.family: Theme.fontBody
                    font.pixelSize: Theme.rowTitleFontSize
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: Number.POSITIVE_INFINITY
                Layout.leftMargin: Theme.fanSliderRowPad
                Layout.rightMargin: Theme.fanSliderRowPad
                Layout.topMargin: Theme.fanSliderRowPad
                spacing: 0

                Repeater {
                    model: 7

                    delegate: FanSlider {
                        id: fanBar
                        required property int index

                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.maximumWidth: Number.POSITIVE_INFINITY

                        enabled: mcc.advancedFanUiEnabled
                        tempLabel: fanBar.index === 0
                                   ? (root.temps.length > 0 ? "<" + root.temps[0] + "°" : "<—")
                                   : ((fanBar.index - 1) < root.temps.length
                                      ? root.temps[fanBar.index - 1] + "°"
                                      : "—")
                        value: fanBar.index < root.speeds.length ? root.speeds[fanBar.index] : 0
                        temp: fanBar.index > 0 && (fanBar.index - 1) < root.temps.length
                              ? root.temps[fanBar.index - 1]
                              : 0
                        tempEditable: fanBar.index > 0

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

            Item { Layout.fillHeight: true }
        }
    }
}
