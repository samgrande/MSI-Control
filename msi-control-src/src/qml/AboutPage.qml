import QtQuick
import QtQuick.Layouts

PageScroll {
    id: root
    spacing: Theme.mainGap

    property bool refreshing: false
    property bool copied: false

    function copyVersions() {
        clipboard.text = "App version: " + mcc.appVersion + "\n"
                         + "EC version: " + (mcc.ecVersion.length > 0 ? mcc.ecVersion : "-") + "\n"
                         + "EC build: " + (mcc.ecBuild.length > 0 ? mcc.ecBuild : "-") + "\n"
                         + "Backend: " + mcc.statusText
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
                    text: "A focused hardware controller for MSI laptops."
                    color: Theme.text
                    font.family: Theme.fontBodyMedium
                    font.weight: Font.Medium
                    font.pixelSize: Theme.aboutTitleFontSize
                    wrapMode: Text.WordWrap
                }

                Text {
                    Layout.fillWidth: true
                    text: "The interface is built with Qt Quick / QML on top of the existing MSI-EC backend."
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
                            text: "App version"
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
                            text: "EC version"
                        }
                        SelectableValue {
                            value: mcc.ecVersion.length > 0 ? mcc.ecVersion : "-"
                        }
                        Item { Layout.fillWidth: true }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.aboutRowGap
                        SectionLabel {
                            Layout.preferredWidth: Theme.aboutLabelWidth
                            text: "EC build"
                        }
                        SelectableValue {
                            value: mcc.ecBuild.length > 0 ? mcc.ecBuild : "-"
                        }
                        Item { Layout.fillWidth: true }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.aboutRowGap
                        SectionLabel {
                            Layout.preferredWidth: Theme.aboutLabelWidth
                            text: "Backend"
                        }
                        SelectableValue {
                            value: mcc.statusText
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
                        text: root.copied ? "COPIED" : "COPY"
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
                        text: "Refresh"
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
                        text: "Quit"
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
                        text: "No BIOS changes / No EC_SYS write support"
                        color: Theme.label
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.noteFontSize
                        font.letterSpacing: Theme.labelLetterSpacing
                        font.capitalization: Font.AllUppercase
                        wrapMode: root.windowWidth < 1000 ? Text.WordWrap : Text.NoWrap
                    }
                }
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
