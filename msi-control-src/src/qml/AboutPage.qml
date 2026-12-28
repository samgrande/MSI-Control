import QtQuick
import QtQuick.Layouts

PageScroll {
    id: root
    spacing: Theme.mainGap

    property bool refreshing: false
    property bool copied: false

    function copyVersions() {
        clipboard.text = Strings.versionClipboard(mcc.appVersion, mcc.ecVersion,
                                                  mcc.ecBuild, !mcc.ecOffline)
        clipboard.selectAll()
        clipboard.copy()
        root.copied = true
        copyTimer.restart()
    }

    Card {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.aboutGap

            // A1: headline to subtitle is exactly 8px.
            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.aboutHeadlineGap

                Text {
                    Layout.fillWidth: true
                    text: Strings.aboutHeadline
                    color: Theme.text
                    font.family: Theme.fontBodyMedium
                    font.weight: Font.Medium
                    font.pixelSize: Theme.aboutTitleFontSize
                    wrapMode: Text.WordWrap
                }

                Text {
                    Layout.fillWidth: true
                    text: Strings.aboutSubtitle
                    color: Theme.label
                    font.family: Theme.fontBody
                    font.pixelSize: Theme.aboutSubFontSize
                    font.letterSpacing: Theme.sublabelLetterSpacing
                    wrapMode: Text.WordWrap
                }
            }

            Divider { Layout.fillWidth: true }

            Item {
                id: versionBlock
                Layout.fillWidth: true
                Layout.preferredHeight: versionColumn.implicitHeight

                ColumnLayout {
                    id: versionColumn
                    width: parent.width
                    spacing: Theme.aboutGap

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.aboutRowGap
                        SectionLabel {
                            Layout.preferredWidth: Theme.aboutLabelWidth
                            text: Strings.versionApp
                        }
                        SelectableValue {
                            value: mcc.appVersion
                        }
                        Item { Layout.fillWidth: true }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.aboutRowGap
                        SectionLabel {
                            Layout.preferredWidth: Theme.aboutLabelWidth
                            text: Strings.versionFirmware
                        }
                        SelectableValue {
                            value: mcc.ecVersion.length > 0 ? mcc.ecVersion : Strings.dash
                        }
                        Item { Layout.fillWidth: true }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.aboutRowGap
                        SectionLabel {
                            Layout.preferredWidth: Theme.aboutLabelWidth
                            text: Strings.versionBuild
                        }
                        SelectableValue {
                            value: Strings.formatDate(mcc.ecBuild)
                        }
                        Item { Layout.fillWidth: true }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.aboutRowGap
                        SectionLabel {
                            Layout.preferredWidth: Theme.aboutLabelWidth
                            text: Strings.versionConnection
                        }
                        SelectableValue {
                            value: mcc.ecOffline ? Strings.notConnected : Strings.connected
                        }
                        Item { Layout.fillWidth: true }
                    }
                }

                // A3: hover reveals a Copy chip that copies all four rows.
                MouseArea {
                    id: versionHover
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.NoButton
                }

                Rectangle {
                    id: copyChip
                    visible: versionHover.containsMouse || copyMouse.containsMouse || root.copied
                    anchors.top: parent.top
                    anchors.right: parent.right
                    width: copyLabel.implicitWidth + Theme.chipPadH * 2
                    height: Theme.labelLineHeight + Theme.rsMarginTop * 2
                    radius: Theme.pillRadius
                    color: copyMouse.containsMouse ? Theme.hoverSurface : Theme.card
                    border.width: Theme.cardBorderWidth
                    border.color: copyMouse.containsMouse ? Theme.toggleHoverBorder : Theme.controlBorder
                    z: 5

                    Text {
                        id: copyLabel
                        anchors.centerIn: parent
                        text: root.copied ? Strings.copiedLabel : Strings.copyLabel
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.labelFontSize
                        font.letterSpacing: Theme.labelLetterSpacing
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.labelLineHeight
                    }

                    MouseArea {
                        id: copyMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.copyVersions()
                    }
                }
            }

            // A1: 16px + 1px divider + 15px = a 32px gap between the
            // BACKEND row and the action buttons. The parent column already
            // contributes Theme.aboutGap, so cancel it on this wrapper.
            ColumnLayout {
                Layout.fillWidth: true
                Layout.topMargin: Theme.aboutFooterDividerTop - Theme.aboutGap
                spacing: 0

                Divider { Layout.fillWidth: true }

                Item { Layout.preferredHeight: Theme.aboutFooterDividerBottom }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.rowGap

                    StepperButton {
                        text: Strings.refreshLabel
                        primary: true
                        busy: root.refreshing
                        onClicked: {
                            if (root.refreshing)
                                return
                            mcc.refreshNow()
                            root.refreshing = true
                            refreshTimer.restart()
                        }
                    }
                    StepperButton {
                        text: Strings.quitLabel
                        danger: true
                        onClicked: mcc.quitApp()
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.maximumWidth: Math.max(0, root.width - Theme.cardPad * 2 - Theme.aboutLabelWidth)
                        Layout.alignment: Qt.AlignVCenter
                        horizontalAlignment: Text.AlignRight
                        text: Strings.aboutFootnote
                        color: Theme.label
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.noteFontSize
                        font.letterSpacing: Theme.labelLetterSpacing
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }

    Card {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.setupSectionGap

            SectionLabel {
                Layout.fillWidth: true
                text: Strings.maintenanceTitle
            }

            Text {
                Layout.fillWidth: true
                text: Strings.maintenanceBody
                color: Theme.muted
                font.family: Theme.fontBody
                font.pixelSize: Theme.bodyFontSize
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.setupBodyLineHeight
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.setupActionGap

                StepperButton {
                    text: Strings.openSetup
                    enabled: !mcc.maintenanceRunning
                    onClicked: mcc.openSetup()
                }
                StepperButton {
                    text: mcc.maintenanceRunning ? Strings.uninstallRunning : Strings.uninstallButton
                    danger: true
                    enabled: !mcc.maintenanceRunning
                    onClicked: mcc.uninstallAll()
                }
                Item { Layout.fillWidth: true }
            }

            Text {
                Layout.fillWidth: true
                visible: mcc.maintenanceRunning || mcc.maintenanceFinished || mcc.maintenanceFailed
                text: mcc.maintenanceRunning
                      ? (mcc.maintenanceStatus.length > 0 ? mcc.maintenanceStatus : Strings.uninstallRunning)
                      : (mcc.maintenanceFailed
                         ? (mcc.maintenanceStatus.length > 0 ? mcc.maintenanceStatus : Strings.uninstallFailed)
                         : Strings.uninstallDone)
                color: mcc.maintenanceFailed ? Theme.accent : Theme.muted
                font.family: Theme.fontMono
                font.pixelSize: Theme.labelFontSize
                font.letterSpacing: Theme.sublabelLetterSpacing
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.labelLineHeight
                wrapMode: Text.WordWrap
            }

            LogPanel {
                Layout.fillWidth: true
                visible: mcc.maintenanceLog.length > 0
                title: Strings.maintenanceLogTitle
                text: mcc.maintenanceLog
            }
        }
    }

    // Hidden helper that owns the clipboard copy.
    TextEdit {
        id: clipboard
        visible: false
        width: 0
        height: 0
    }

    Timer {
        id: refreshTimer
        interval: Theme.refreshSpinMs
        onTriggered: root.refreshing = false
    }

    Timer {
        id: copyTimer
        interval: Theme.copyFeedbackMs
        onTriggered: root.copied = false
    }
}
