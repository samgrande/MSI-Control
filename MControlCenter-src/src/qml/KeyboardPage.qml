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
        Layout.alignment: Qt.AlignTop
        spacing: Theme.gridGap

        Card {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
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
                    // K1: single-line items with 16px horizontal padding and
                    // content-sized width. K3: selected pill stays white; the
                    // control is disabled while the backlight is OFF.
                    SegmentedControl {
                        Layout.alignment: Qt.AlignVCenter
                        allowWrap: false
                        horizontalPadding: 16
                        contentSized: true
                        preserveSelection: true
                        items: ["Always on", "Auto off"]
                        currentIndex: mcc.keyboardBacklightMode
                        enabled: mcc.keyboardBacklightModeSupported
                                 && mcc.keyboardBrightness > 0
                        onActivated: (index) => mcc.setKeyboardBacklightMode(index)
                    }
                }

                // K3: explain why Mode is disabled when the backlight is off.
                Text {
                    Layout.fillWidth: true
                    Layout.topMargin: -Theme.keyboardCardGap + Theme.kbModeMessageGap
                    visible: mcc.keyboardBacklightModeSupported
                             && mcc.keyboardBrightness === 0
                    text: "Turn on the backlight to change mode"
                    color: Theme.label
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.labelFontSize
                    font.letterSpacing: Theme.sublabelLetterSpacing
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.labelLineHeight
                    Layout.preferredHeight: Theme.labelLineHeight
                    wrapMode: Text.WordWrap
                }

                Divider {
                    Layout.fillWidth: true
                    visible: !mcc.keyboardBacklightSupported
                }

                // K4: the old brightness note was redundant; only the
                // unsupported-device guidance remains.
                SubLabel {
                    Layout.fillWidth: true
                    Layout.topMargin: Theme.rsMarginTop
                    visible: !mcc.keyboardBacklightSupported
                    text: "Keyboard backlight control is not available on this device."
                    color: Theme.label
                    font.pixelSize: Theme.kbNoteFontSize
                    wrapMode: Text.WordWrap
                }
            }
        }

        Card {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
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
            }
        }
    }
}
