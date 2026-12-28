import QtQuick
import QtQuick.Controls

Rectangle {
    id: root
    property string text: ""
    property bool offline: false

    HoverHandler {
        id: hover
    }

    ToolTip.visible: hover.hovered
    ToolTip.delay: 400
    ToolTip.text: root.offline ? Strings.notConnectedTooltip : Strings.connectedTooltip

    radius: Theme.pillRadius
    color: "transparent"
    border.width: Theme.cardBorderWidth
    border.color: Theme.windowBorder

    // .ch { padding: 9px 14px; font: 11px mono; gap: 8px }
    implicitWidth: dot.x + dot.width + Theme.chipGap + statusLabel.implicitWidth + Theme.chipPadH
    implicitHeight: Theme.chipPadV * 2 + Theme.labelLineHeight + border.width * 2

    Rectangle {
        id: dot
        x: root.border.width + Theme.chipPadH
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.dotSize
        height: Theme.dotSize
        radius: Theme.dotSize / 2
        // G4: connected = solid white dot; disconnected = hollow red dot.
        color: root.offline ? "transparent" : Theme.text
        border.width: root.offline ? 1 : 0
        border.color: Theme.accent
    }

    Text {
        id: statusLabel
        x: dot.x + dot.width + Theme.chipGap
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        color: root.offline ? Theme.accent : Theme.chipText
        font.family: Theme.fontMono
        font.pixelSize: Theme.labelFontSize
        font.letterSpacing: Theme.labelLetterSpacing
        font.capitalization: Font.AllUppercase
        lineHeightMode: Text.FixedHeight
        lineHeight: Theme.labelLineHeight
    }
}
