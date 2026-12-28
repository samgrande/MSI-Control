import QtQuick
import QtQuick.Layouts

PageScroll {
    id: root
    spacing: Theme.mainGap

    // The design pairs the two profile columns side by side; below 1000px the
    // window is too narrow for four-segment controls in each column.
    readonly property bool stackProfiles: root.windowWidth < Theme.batteryStackBreakpoint

    RowLayout {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        spacing: Theme.gridGap

        StatCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.minimumWidth: Theme.statCardMinWidth
            label: Strings.statBatteryCharge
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

        StatCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.minimumWidth: Theme.statCardMinWidth
            label: Strings.statChargeLimit
            value: mcc.batteryThresholdSupported ? String(mcc.batteryThreshold) : Strings.dash
            unit: mcc.batteryThresholdSupported ? Strings.percentSymbol : ""
            progress: mcc.batteryThresholdSupported ? mcc.batteryThreshold / Theme.percentMax : 0
            available: mcc.batteryThresholdSupported
        }
    }

    Card {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.batteryCardGap

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.rowGap

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    Layout.alignment: Qt.AlignVCenter
                    spacing: Theme.rsMarginTop

                    SectionLabel { text: Strings.chargeLimitSection }
                    SubLabel {
                        Layout.fillWidth: true
                        text: Strings.chargeLimitDetail
                        wrapMode: Text.WordWrap
                    }
                }

                Stepper {
                    Layout.alignment: Qt.AlignVCenter
                    value: mcc.batteryThreshold
                    from: 50
                    to: 100
                    step: 5
                    suffix: Strings.percentSymbol
                    // B4: the stepper only edits a Custom limit.
                    enabled: mcc.batteryThresholdSupported && mcc.batteryPreset === 3
                    onEdited: (v) => mcc.applyBatteryThreshold(v)
                }
            }

            SegmentedControl {
                Layout.fillWidth: true
                items: Strings.batteryPresets
                currentIndex: mcc.batteryPreset
                enabled: mcc.batteryThresholdSupported
                onActivated: (index) => {
                    if (index < 3)
                        mcc.setBatteryPreset(index)
                }
            }
        }
    }

    Card {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        headerGap: Theme.autoProfilesGap
        title: Strings.automaticModesTitle

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.autoProfilesGap

            GridLayout {
                Layout.fillWidth: true
                columns: root.stackProfiles ? 1 : 2
                columnSpacing: Theme.autoColumnsGap
                rowSpacing: Theme.autoProfilesGap

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.minimumWidth: 0
                    spacing: Theme.batteryCardGap

                    ToggleRow {
                        Layout.fillWidth: true
                        label: Strings.autoModeLabel
                        detail: Strings.autoModeDetail
                        checked: mcc.autoAcDcEnabled
                        onToggled: (value) => mcc.setAutoAcDcEnabled(value)
                    }

                    SubLabel {
                        Layout.fillWidth: true
                        visible: mcc.autoPpdEnabled
                        text: Strings.autoBlockedBySystem
                        wrapMode: Text.WordWrap
                    }

                    SectionLabel { text: Strings.onBatterySection }

                    ProfileChoice {
                        Layout.fillWidth: true
                        items: Strings.powerModes
                        currentIndex: mcc.userModeOnBattery
                        enabled: mcc.autoAcDcEnabled
                        onActivated: (index) => mcc.setUserModeOnBattery(index)
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.minimumWidth: 0
                    spacing: Theme.batteryCardGap

                    ToggleRow {
                        Layout.fillWidth: true
                        label: Strings.systemModeLabel
                        detail: Strings.systemModeDetail
                        checked: mcc.autoPpdEnabled
                        onToggled: (value) => mcc.setAutoPpdEnabled(value)
                    }

                    SubLabel {
                        Layout.fillWidth: true
                        visible: mcc.autoAcDcEnabled
                        text: Strings.systemBlockedByAuto
                        wrapMode: Text.WordWrap
                    }

                    SectionLabel { text: Strings.pluggedInSection }

                    ProfileChoice {
                        Layout.fillWidth: true
                        items: Strings.powerModes
                        currentIndex: mcc.userModeOnCharger
                        enabled: mcc.autoAcDcEnabled
                        onActivated: (index) => mcc.setUserModeOnCharger(index)
                    }
                }
            }

            // B1: caption shown while the profile rows are disabled.
            Text {
                Layout.fillWidth: true
                visible: !mcc.autoAcDcEnabled && !mcc.autoPpdEnabled
                text: Strings.enableAutoCaption
                color: Theme.label
                font.family: Theme.fontMono
                font.pixelSize: Theme.labelFontSize
                font.letterSpacing: Theme.sublabelLetterSpacing
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.labelLineHeight
                Layout.preferredHeight: Math.max(1, lineCount) * Theme.labelLineHeight
                wrapMode: Text.WordWrap
            }

            // B5: only shown while at least one automatic profile source is on.
            Text {
                Layout.fillWidth: true
                visible: mcc.autoAcDcEnabled || mcc.autoPpdEnabled
                text: mcc.autoPpdEnabled ? Strings.autoSystemCaption : Strings.autoPlugCaption
                color: Theme.label
                font.family: Theme.fontMono
                font.pixelSize: Theme.labelFontSize
                font.letterSpacing: Theme.sublabelLetterSpacing
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.labelLineHeight
                Layout.preferredHeight: Math.max(1, lineCount) * Theme.labelLineHeight
                wrapMode: Text.WordWrap
            }
        }
    }
}
