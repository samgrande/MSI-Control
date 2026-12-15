import QtQuick
import QtQuick.Layouts

PageScroll {
    id: root
    spacing: Theme.mainGap

    readonly property bool gpuHotter: mcc.gpuTempAvailable && mcc.gpuTemp > mcc.cpuTemp
    readonly property bool cpuHottest: mcc.cpuTemp > 0 && !gpuHotter
    readonly property int statCount: 3 + (mcc.gpuTempAvailable ? 1 : 0)
                                     + (mcc.gpuFanAvailable ? 1 : 0)
    readonly property int statColumns: Math.max(1, Math.min(
                                                 root.windowWidth < Theme.statsBreakpoint ? 3 : 5,
                                                 root.statCount))

    GridLayout {
        Layout.fillWidth: true
        columns: root.statColumns
        rowSpacing: Theme.gridGap
        columnSpacing: Theme.gridGap

        StatCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.minimumWidth: Theme.statCardMinWidth
            label: "CPU TEMP"
            value: mcc.cpuTemp < 0 ? "-" : String(mcc.cpuTemp)
            unit: mcc.cpuTemp < 0 ? "" : " °C"
            progress: mcc.cpuTemp < 0 ? 0 : mcc.cpuTemp / Theme.tempMaxC
            accent: root.cpuHottest
        }

        StatCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.minimumWidth: Theme.statCardMinWidth
            visible: mcc.gpuTempAvailable
            label: "GPU TEMP"
            value: !mcc.gpuTempAvailable ? "-" : (mcc.gpuTemp === 0 ? "OFF" : String(mcc.gpuTemp))
            unit: (!mcc.gpuTempAvailable || mcc.gpuTemp <= 0) ? "" : " °C"
            progress: (!mcc.gpuTempAvailable || mcc.gpuTemp <= 0) ? 0 : mcc.gpuTemp / Theme.tempMaxC
            accent: root.gpuHotter
        }

        StatCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.minimumWidth: Theme.statCardMinWidth
            label: "CPU FAN"
            value: mcc.fan1Rpm <= 0 ? "OFF" : String(mcc.fan1Rpm)
            unit: mcc.fan1Rpm <= 0 ? "" : " rpm"
            progress: mcc.fan1Rpm <= 0 ? 0 : mcc.fan1Rpm / Theme.fanMaxRpm
        }

        StatCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.minimumWidth: Theme.statCardMinWidth
            visible: mcc.gpuFanAvailable
            label: "GPU FAN"
            value: !mcc.gpuFanAvailable ? "-" : (mcc.fan2Rpm <= 0 ? "OFF" : String(mcc.fan2Rpm))
            unit: (!mcc.gpuFanAvailable || mcc.fan2Rpm <= 0) ? "" : " rpm"
            progress: (!mcc.gpuFanAvailable || mcc.fan2Rpm <= 0) ? 0 : mcc.fan2Rpm / Theme.fanMaxRpm
        }

        StatCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.minimumWidth: Theme.statCardMinWidth
            label: "BATTERY"
            value: mcc.batteryCharge < 0 ? "-" : String(mcc.batteryCharge)
            unit: mcc.batteryCharge < 0 ? "" : " %"
            progress: mcc.batteryCharge < 0 ? 0 : mcc.batteryCharge / Theme.percentMax
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: Theme.gridGap

        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: Theme.overviewLeftWeight

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.perfCardGap

                SectionLabel {
                    Layout.fillWidth: true
                    text: "Performance profile"
                    elide: Text.ElideRight
                }

                SegmentedControl {
                    Layout.fillWidth: true
                    items: ["Performance", "Balanced", "Silent", "Super battery"]
                    currentIndex: mcc.userMode
                    enabled: mcc.userModeSelectable
                    onActivated: (index) => mcc.setUserModeIndex(index)
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.rowGap

                    SectionLabel {
                        text: "Fan mode"
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignRight
                        text: mcc.fanModeText
                        color: Theme.text
                        font.family: Theme.fontBody
                        font.pixelSize: Theme.rowTitleFontSize
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.rowTitleLineHeight
                        Layout.preferredHeight: Theme.rowTitleLineHeight
                        elide: Text.ElideRight
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Theme.dividerHeight
                    color: Theme.border
                }

                ToggleRow {
                    Layout.fillWidth: true
                    label: "Cooler Boost"
                    detail: "Maximum fan speed override"
                    checked: mcc.coolerBoost
                    onToggled: (value) => mcc.setCoolerBoost(value)
                }

                Item { Layout.fillHeight: true }

                Text {
                    Layout.fillWidth: true
                    Layout.bottomMargin: 0
                    text: "PROFILE CHANGES APPLY TO THE EC IMMEDIATELY"
                    color: Theme.label
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.noteFontSize
                    font.letterSpacing: Theme.labelLetterSpacing
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.noteLineHeight
                    Layout.preferredHeight: Math.max(1, lineCount) * Theme.noteLineHeight
                    wrapMode: Text.WordWrap
                }
            }
        }

        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: Theme.overviewRightWeight

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.togglesCardGap

                SectionLabel {
                    Layout.fillWidth: true
                    text: "Quick toggles"
                    elide: Text.ElideRight
                }

                ToggleRow {
                    Layout.fillWidth: true
                    label: "Webcam"
                    detail: mcc.webCamSupported ? "Camera power" : "Not supported on this device"
                    checked: mcc.webCamOn
                    enabled: mcc.webCamSupported
                    onToggled: (value) => mcc.setWebCamOn(value)
                }

                ToggleRow {
                    Layout.fillWidth: true
                    label: "USB power share"
                    detail: mcc.usbPowerShareSupported ? "Charge from the USB port" : "Not supported on this device"
                    checked: mcc.usbPowerShare
                    enabled: mcc.usbPowerShareSupported
                    onToggled: (value) => mcc.setUsbPowerShare(value)
                }

                ToggleRow {
                    Layout.fillWidth: true
                    label: "Fn / Super swap"
                    detail: "Swap the Fn and Super keys"
                    checked: mcc.fnSuperSwap
                    onToggled: (value) => mcc.setFnSuperSwap(value)
                }

                Item { Layout.fillHeight: true }
            }
        }
    }
}
