import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    property string title: ""
    property string text: ""

    readonly property bool hasText: text.length > 0
    property bool copied: false

    implicitHeight: panelColumn.implicitHeight + Theme.logPad * 2
    radius: Theme.logRadius
    color: Theme.logBackground
    border.width: Theme.cardBorderWidth
    border.color: Theme.border

    function copyText() {
        clipboard.text = root.text
        clipboard.selectAll()
        clipboard.copy()
        root.copied = true
        copyTimer.restart()
    }

    ColumnLayout {
        id: panelColumn
        anchors.fill: parent
        anchors.margins: Theme.logPad
        spacing: Theme.progressLabelGap

        RowLayout {
            Layout.fillWidth: true
            visible: root.title.length > 0
            spacing: Theme.setupActionGap

            SectionLabel {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                text: root.title
            }

            Rectangle {
                visible: root.hasText
                Layout.preferredWidth: copyLabel.implicitWidth + Theme.chipPadH * 2
                Layout.preferredHeight: Theme.labelLineHeight + Theme.rsMarginTop * 2
                radius: Theme.pillRadius
                color: copyMouse.containsMouse ? Theme.hoverSurface : Theme.card
                border.width: Theme.cardBorderWidth
                border.color: copyMouse.containsMouse ? Theme.toggleHoverBorder : Theme.controlBorder

                Text {
                    id: copyLabel
                    anchors.centerIn: parent
                    text: root.copied ? Strings.copyLogCopied : Strings.copyLog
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
                    onClicked: root.copyText()
                }
            }
        }

        ScrollView {
            id: logScroll
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(Theme.logMaxHeight,
                Math.max(Theme.logLineHeight * 3, logText.contentHeight + Theme.rsMarginTop * 2))
            clip: true
            visible: root.hasText

            TextArea {
                id: logText
                width: logScroll.availableWidth
                readOnly: true
                selectByMouse: true
                text: root.text
                color: Theme.logText
                selectionColor: Theme.accent
                selectedTextColor: Theme.text
                font.family: Theme.fontMono
                font.pixelSize: Theme.logFontSize
                wrapMode: TextEdit.WrapAnywhere
                padding: 0
                background: null
            }
        }
    }

    TextEdit {
        id: clipboard
        visible: false
        width: 0
        height: 0
    }

    Timer {
        id: copyTimer
        interval: Theme.copyFeedbackMs
        onTriggered: root.copied = false
    }
}
