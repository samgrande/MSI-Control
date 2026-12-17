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
            label: "BATTERY CHARGE"
            value: mcc.batteryCharge < 0 ? "-" : String(mcc.batteryCharge)
            unit: mcc.batteryCharge < 0 ? "" : "%"
            progress: mcc.batteryCharge < 0 ? 0 : mcc.batteryCharge / Theme.percentMax
            marker: mcc.batteryThresholdSupported
                    ? mcc.batteryThreshold / Theme.percentMax
                    : -1
            markerLabel: mcc.batteryThresholdSupported
                    ? "LIMIT " + mcc.batteryThreshold + "%"
                    : ""
        }

        StatCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.minimumWidth: Theme.statCardMinWidth
            label: "CHARGE LIMIT"
            value: mcc.batteryThresholdSupported ? String(mcc.batteryThreshold) : "-"
            unit: mcc.batteryThresholdSupported ? "%" : ""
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

                    SectionLabel { text: "Charge limit" }
                    SubLabel {
                        Layout.fillWidth: true
                        text: "Stop charging before the battery reaches 100%."
                        wrapMode: Text.WordWrap
                    }
                }

                Stepper {
                    Layout.alignment: Qt.AlignVCenter
                    value: mcc.batteryThreshold
                    from: 50
                    to: 100
                    step: 5
                    suffix: "%"
                    // B4: the stepper only edits a Custom limit.
                    enabled: mcc.batteryThresholdSupported && mcc.batteryPreset === 3
                    onEdited: (v) => mcc.applyBatteryThreshold(v)
                }
            }

            SegmentedControl {
                Layout.fillWidth: true
                items: ["100%", "80%", "60%", "Custom"]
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
        title: "Automatic profiles"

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
                        label: "Auto profiles on AC / battery"
                        detail: "Uses UPower charger state"
                        checked: mcc.autoAcDcEnabled
                        onToggled: (value) => mcc.setAutoAcDcEnabled(value)
                    }

                    SectionLabel { text: "On battery" }

                    ProfileChoice {
                        Layout.fillWidth: true
                        items: ["Performance", "Balanced", "Silent", "Super battery"]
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
                        label: "Follow Power Profiles Daemon"
                        detail: "Uses the system active profile"
                        checked: mcc.autoPpdEnabled
                        onToggled: (value) => mcc.setAutoPpdEnabled(value)
                    }

                    SectionLabel { text: "On charger" }

                    ProfileChoice {
                        Layout.fillWidth: true
                        items: ["Performance", "Balanced", "Silent", "Super battery"]
                        currentIndex: mcc.userModeOnCharger
                        enabled: mcc.autoAcDcEnabled
                        onActivated: (index) => mcc.setUserModeOnCharger(index)
                    }
                }
            }

            // B1: caption shown while the profile rows are disabled.
            Text {
                Layout.fillWidth: true
                visible: !mcc.autoAcDcEnabled
                text: "ENABLE AUTO PROFILES TO CHOOSE"
                color: Theme.label
                font.family: Theme.fontMono
                font.pixelSize: Theme.labelFontSize
                font.letterSpacing: Theme.sublabelLetterSpacing
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.labelLineHeight
                Layout.preferredHeight: Theme.labelLineHeight
                wrapMode: Text.NoWrap
                elide: Text.ElideRight
            }

            // B5: only shown while at least one automatic profile source is on.
            Text {
                Layout.fillWidth: true
                visible: mcc.autoAcDcEnabled || mcc.autoPpdEnabled
                text: "PROFILES SWITCH AUTOMATICALLY WHEN THE CHARGER IS CONNECTED OR REMOVED"
                color: Theme.label
                font.family: Theme.fontMono
                font.pixelSize: Theme.labelFontSize
                font.letterSpacing: Theme.sublabelLetterSpacing
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.labelLineHeight
                Layout.preferredHeight: Theme.labelLineHeight
                wrapMode: Text.NoWrap
                elide: Text.ElideRight
            }
        }
    }
}
