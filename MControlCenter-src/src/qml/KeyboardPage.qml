import QtQuick
import QtQuick.Layouts

PageScroll {
    id: root
    spacing: Theme.mainGap

    readonly property int ecDisplaySize: root.windowWidth < 1100
                                         ? Theme.ecStatusBigFontSizeCompact
                                         : Theme.ecStatusBigFontSize

    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: Theme.gridGap

        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumWidth: 0
            Layout.preferredWidth: Theme.keyboardLeftWeight

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.keyboardCardGap

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.rowGap

                    SectionLabel {
                        Layout.alignment: Qt.AlignVCenter
                        text: "Brightness"
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredHeight: Math.max(1, lineCount) * lineHeight
                        topPadding: -Math.round(Theme.kbBrightnessBigFontSize * Theme.displayHalfLeading)
                        bottomPadding: Math.round(Theme.kbBrightnessBigFontSize * Theme.displayHalfLeading)
                        text: mcc.keyboardBrightness === 0
                              ? "OFF"
                              : "LEVEL " + mcc.keyboardBrightness
                        color: Theme.text
                        font.family: Theme.fontDisplay
                        font.weight: Font.Black
                        font.pixelSize: Theme.kbBrightnessBigFontSize
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.kbBrightnessBigFontSize * Theme.statLineHeight
                    }
                }

                LevelSlider {
                    Layout.fillWidth: true
                    value: mcc.keyboardBrightness
                    enabled: mcc.keyboardBacklightSupported
                    onMoved: (value) => mcc.setKeyboardBrightness(value)
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.rowGap

                    SectionLabel {
                        Layout.alignment: Qt.AlignVCenter
                        text: "Mode"
                    }
                    Item { Layout.fillWidth: true }
                    SegmentedControl {
                        Layout.alignment: Qt.AlignVCenter
                        // The reference renders this pill with "Always on" on two
                        // lines; keep that instead of eliding it.
                        allowWrap: true
                        items: ["Always on", "Auto off"]
                        currentIndex: mcc.keyboardBacklightMode
                        enabled: mcc.keyboardBacklightModeSupported
                        onActivated: (index) => mcc.setKeyboardBacklightMode(index)
                    }
                }

                Divider { Layout.fillWidth: true }

                SubLabel {
                    Layout.fillWidth: true
                    Layout.topMargin: Theme.rsMarginTop
                    text: mcc.keyboardBacklightSupported
                          ? "Keyboard brightness is controlled by the embedded controller."
                          : "Keyboard backlight control is not available on this device."
                    color: Theme.label
                    font.pixelSize: Theme.kbNoteFontSize
                    wrapMode: Text.WordWrap
                }

                Item { Layout.fillHeight: true }
            }
        }

        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumWidth: 0
            Layout.preferredWidth: Theme.keyboardRightWeight

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.keyboardEcGap

                SectionLabel {
                    Layout.fillWidth: true
                    text: "EC status"
                    elide: Text.ElideRight
                }

                Text {
                    Layout.topMargin: Theme.ecBigMarginTop
                    Layout.bottomMargin: Theme.ecBigMarginBottom
                    Layout.preferredHeight: Math.max(1, lineCount) * lineHeight
                    topPadding: -Math.round(root.ecDisplaySize * Theme.displayHalfLeading)
                    bottomPadding: Math.round(root.ecDisplaySize * Theme.displayHalfLeading)
                    text: mcc.msiEcLoaded ? "MSI-EC\nLOADED" : "EC_SYS\nFALLBACK"
                    color: Theme.text
                    font.family: Theme.fontDisplay
                    font.weight: Font.Black
                    font.pixelSize: root.ecDisplaySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: root.ecDisplaySize * Theme.statLineHeight
                }

                SubLabel {
                    Layout.fillWidth: true
                    Layout.topMargin: Theme.rsMarginTop
                    text: "The controller reads and writes fan, battery and thermal settings through the embedded controller."
                    color: Theme.label
                    font.family: Theme.fontBody
                    font.pixelSize: Theme.kbNoteFontSize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.kbNoteFontSize * Theme.ecNoteLineHeight
                    wrapMode: Text.WordWrap
                }

                SubLabel {
                    Layout.fillWidth: true
                    Layout.topMargin: Theme.rsMarginTop
                    text: "EC " + (mcc.ecVersion.length > 0 ? mcc.ecVersion : "-")
                }

                SubLabel {
                    Layout.fillWidth: true
                    Layout.topMargin: Theme.rsMarginTop
                    text: mcc.ecBuild.length > 0 ? mcc.ecBuild : "-"
                }

                Item { Layout.fillHeight: true }
            }
        }
    }
}
