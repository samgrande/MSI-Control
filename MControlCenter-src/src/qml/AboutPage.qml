import QtQuick
import QtQuick.Layouts

PageScroll {
    id: root
    spacing: Theme.mainGap

    Card {
        Layout.fillWidth: true
        Layout.fillHeight: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.aboutGap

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
                Layout.topMargin: Theme.rsMarginTop
                text: "The interface is built with Qt Quick / QML on top of the existing MSI-EC backend."
                color: Theme.label
                font.family: Theme.fontBody
                font.pixelSize: Theme.aboutSubFontSize
                font.letterSpacing: Theme.sublabelLetterSpacing
                wrapMode: Text.WordWrap
            }

            Divider { Layout.fillWidth: true }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.aboutGap

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.aboutRowGap
                    SectionLabel {
                        Layout.preferredWidth: Theme.aboutLabelWidth
                        text: "App version"
                    }
                    Text {
                        Layout.preferredHeight: Theme.aboutValueLineHeight
                        verticalAlignment: Text.AlignVCenter
                        text: mcc.appVersion
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.aboutValueFontSize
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
                    Text {
                        Layout.preferredHeight: Theme.aboutValueLineHeight
                        verticalAlignment: Text.AlignVCenter
                        text: mcc.ecVersion.length > 0 ? mcc.ecVersion : "-"
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.aboutValueFontSize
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
                    Text {
                        Layout.preferredHeight: Theme.aboutValueLineHeight
                        verticalAlignment: Text.AlignVCenter
                        text: mcc.ecBuild.length > 0 ? mcc.ecBuild : "-"
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.aboutValueFontSize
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
                    Text {
                        Layout.preferredHeight: Theme.aboutValueLineHeight
                        verticalAlignment: Text.AlignVCenter
                        text: mcc.statusText
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.aboutValueFontSize
                    }
                    Item { Layout.fillWidth: true }
                }
            }

            Item { Layout.fillHeight: true }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.rowGap

                StepperButton {
                    text: "Refresh"
                    primary: true
                    onClicked: mcc.refreshNow()
                }
                StepperButton {
                    text: "Quit"
                    onClicked: mcc.quitApp()
                }
                Item { Layout.fillWidth: true }
                Text {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    Layout.maximumWidth: Math.max(0, root.width - Theme.cardPad * 2 - 150)
                    Layout.alignment: Qt.AlignVCenter
                    horizontalAlignment: Text.AlignRight
                    text: "No BIOS changes / No EC_SYS write support"
                    color: Theme.label
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.noteFontSize
                    font.letterSpacing: Theme.labelLetterSpacing
                    font.capitalization: Font.AllUppercase
                    // Only wrap once the page is too narrow for one line; the
                    // 1200px reference keeps a single text run.
                    wrapMode: root.windowWidth < 1000 ? Text.WordWrap : Text.NoWrap
                }
            }
        }
    }
}
