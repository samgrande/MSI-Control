import QtQuick
import QtQuick.Layouts

PageScroll {
    id: root
    spacing: Theme.mainGap

    // O1: temperature bars turn red only at >= 80 C.
    readonly property bool cpuHot: mcc.cpuTemp >= Theme.warnTemp
    readonly property bool gpuHot: mcc.gpuTempAvailable && mcc.gpuTemp > 0
                                   && mcc.gpuTemp >= Theme.warnTemp
    readonly property int statCount: 3 + (mcc.gpuTempAvailable ? 1 : 0)
                                     + (mcc.gpuFanAvailable ? 1 : 0)
    readonly property int statColumns: Math.max(1, Math.min(
                                                 root.windowWidth < Theme.statsBreakpoint ? 3 : 5,
                                                 root.statCount))

    GridLayout {
        id: statsGrid
        Layout.fillWidth: true
        Layout.fillHeight: false
        columns: root.statColumns
        rowSpacing: Theme.gridGap
        columnSpacing: Theme.gridGap

        StatCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.minimumWidth: Theme.statCardMinWidth
            label: Strings.statCpuTemp
            value: mcc.cpuTemp < 0 ? Strings.dash : String(mcc.cpuTemp)
            unit: mcc.cpuTemp < 0 ? "" : Strings.celsiusUnit
            progress: mcc.cpuTemp < 0 ? 0 : mcc.cpuTemp / Theme.tempMaxC
            accent: root.cpuHot
        }

        StatCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.minimumWidth: Theme.statCardMinWidth
            visible: mcc.gpuTempAvailable
            label: Strings.statGpuTemp
            value: !mcc.gpuTempAvailable ? Strings.dash
                                           : (mcc.gpuTemp === 0 ? Strings.offState : String(mcc.gpuTemp))
            unit: (!mcc.gpuTempAvailable || mcc.gpuTemp <= 0) ? "" : Strings.celsiusUnit
            progress: (!mcc.gpuTempAvailable || mcc.gpuTemp <= 0) ? 0 : mcc.gpuTemp / Theme.tempMaxC
            accent: root.gpuHot
        }

        StatCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.minimumWidth: Theme.statCardMinWidth
            label: Strings.statCpuFan
            value: mcc.fan1Rpm < 0 ? Strings.dash
                                    : (mcc.fan1Rpm === 0 ? Strings.offState : String(mcc.fan1Rpm))
            unit: mcc.fan1Rpm <= 0 ? "" : Strings.rpmUnit
            progress: mcc.fan1Rpm <= 0 ? 0 : mcc.fan1Rpm / Theme.fanMaxRpm
        }

        StatCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.minimumWidth: Theme.statCardMinWidth
            visible: mcc.gpuFanAvailable
            label: Strings.statGpuFan
            value: !mcc.gpuFanAvailable ? Strings.dash
                                         : (mcc.fan2Rpm < 0 ? Strings.dash
                                                            : (mcc.fan2Rpm === 0 ? Strings.offState
                                                                                 : String(mcc.fan2Rpm)))
            unit: (!mcc.gpuFanAvailable || mcc.fan2Rpm <= 0) ? "" : Strings.rpmUnit
            progress: (!mcc.gpuFanAvailable || mcc.fan2Rpm <= 0) ? 0 : mcc.fan2Rpm / Theme.fanMaxRpm
        }

        StatCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.minimumWidth: Theme.statCardMinWidth
            label: Strings.statBattery
            value: mcc.batteryCharge < 0 ? Strings.dash : String(mcc.batteryCharge)
            unit: mcc.batteryCharge < 0 ? "" : Strings.percentSymbol
            progress: mcc.batteryCharge < 0 ? 0 : mcc.batteryCharge / Theme.percentMax
            marker: mcc.batteryThresholdSupported
                    ? mcc.batteryThreshold / Theme.percentMax
                    : -1
            markerLabel: mcc.batteryThresholdSupported
                    ? Strings.batteryLimitMarker(mcc.batteryThreshold)
                    : ""
        }
    }

    RowLayout {
        id: overviewCardsRow
        Layout.fillWidth: true
        // L2: both cards share the taller card's height. Explicit
        // fillHeight:false keeps the viewport column from stretching this row;
        // all spare height goes to the history card up to its 360px cap.
        Layout.fillHeight: false
        Layout.preferredHeight: Math.max(perfCard.implicitHeight, quickCard.implicitHeight)
        spacing: Theme.gridGap

        Card {
            id: perfCard
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: Theme.overviewLeftWeight

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.perfCardGap

                SectionLabel {
                    Layout.fillWidth: true
                    text: Strings.powerModeSection
                }

                SegmentedControl {
                    Layout.fillWidth: true
                    items: Strings.powerModes
                    currentIndex: mcc.userMode
                    enabled: mcc.userModeSelectable
                    onActivated: (index) => mcc.setUserModeIndex(index)
                }

                SubLabel {
                    Layout.fillWidth: true
                    text: Strings.powerModeHint(mcc.userMode)
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.rowGap

                    SectionLabel {
                        Layout.alignment: Qt.AlignBaseline
                        text: Strings.fanModeLabel
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignBaseline
                        horizontalAlignment: Text.AlignRight
                        text: mcc.advancedFanEnabled ? Strings.fanModeCustom
                                                     : Strings.fanModeAutomatic
                        color: Theme.text
                        font.family: Theme.fontBody
                        font.pixelSize: Theme.rowTitleFontSize
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.rowTitleLineHeight
                        wrapMode: Text.WordWrap
                        Layout.preferredHeight: Math.max(1, lineCount) * Theme.rowTitleLineHeight
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Theme.dividerHeight
                    color: Theme.border
                }

                ToggleRow {
                    Layout.fillWidth: true
                    label: Strings.coolerBoostLabel
                    detail: Strings.coolerBoostDetail
                    checked: mcc.coolerBoost
                    onToggled: (value) => mcc.setCoolerBoost(value)
                }

                // O2: footnote sits directly below Cooler Boost (20px gap from
                // the card column spacing), not pushed to the card bottom.
                Text {
                    Layout.fillWidth: true
                    Layout.topMargin: 0
                    text: Strings.overviewFootnote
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
            id: quickCard
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: Theme.overviewRightWeight

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.togglesCardGap

                SectionLabel {
                    Layout.fillWidth: true
                    text: Strings.quickTogglesSection
                }

                ToggleRow {
                    Layout.fillWidth: true
                    label: Strings.cameraLabel
                    detail: mcc.webCamSupported ? Strings.cameraDetail : Strings.unsupported
                    checked: mcc.webCamOn
                    enabled: mcc.webCamSupported
                    onToggled: (value) => mcc.setWebCamOn(value)
                }

                ToggleRow {
                    Layout.fillWidth: true
                    label: Strings.usbShareLabel
                    detail: mcc.usbPowerShareSupported ? Strings.usbShareDetail : Strings.unsupported
                    checked: mcc.usbPowerShare
                    enabled: mcc.usbPowerShareSupported
                    onToggled: (value) => mcc.setUsbPowerShare(value)
                }

                ToggleRow {
                    Layout.fillWidth: true
                    label: Strings.fnSwapLabel
                    detail: Strings.fnSwapDetail
                    checked: mcc.fnSuperSwap
                    onToggled: (value) => mcc.setFnSuperSwap(value)
                }
            }
        }
    }

    ThermalHistory {
        Layout.fillWidth: true
        // O2: fill the viewport height left after the two card rows, clamped
        // to 180..360px. Keeping it out of the fillHeight distribution also
        // keeps the 18px gaps intact on tall windows.
        Layout.fillHeight: false
        Layout.preferredHeight: Math.max(Theme.historyMinHeight,
                                         Math.min(Theme.historyMaxHeight,
                                                  root.height - statsGrid.height
                                                  - overviewCardsRow.height
                                                  - root.spacing * 2))
    }
}
