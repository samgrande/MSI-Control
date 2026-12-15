import QtQuick

Rectangle {
    id: root
    property string text: ""
    property bool primary: false
    property bool enabled: true
    readonly property bool hovered: mouse.containsMouse
    readonly property bool pressed: mouse.pressed
    signal clicked()

    activeFocusOnTab: enabled
    implicitWidth: label.implicitWidth + Theme.buttonPadH * 2 + Theme.cardBorderWidth * 2
    implicitHeight: label.implicitHeight + Theme.buttonPadV * 2 + Theme.cardBorderWidth * 2
    radius: Theme.pillRadius
    color: !enabled
           ? (primary ? Theme.text : "transparent")
           : primary
             ? (pressed ? Theme.primaryPressed : (hovered ? Theme.primaryHover : Theme.text))
             : (pressed ? Theme.pressedSurface : (hovered ? Theme.hoverSurface : "transparent"))
    border.width: Theme.cardBorderWidth
    border.color: primary
                  ? color
                  : (hovered && enabled ? Theme.toggleHoverBorder : Theme.controlBorder)
    opacity: enabled ? 1 : Theme.dimOpacity

    Behavior on color { ColorAnimation { duration: Theme.animDuration } }
    Behavior on border.color { ColorAnimation { duration: Theme.animDuration } }

    FocusRing { active: root.activeFocus }

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.primary ? Theme.selectedText : Theme.text
        font.family: Theme.fontBody
        font.pixelSize: Theme.bodyFontSize
        lineHeightMode: Text.FixedHeight
        lineHeight: Theme.bodyLineHeight
    }

    Keys.onSpacePressed: (event) => {
        if (root.enabled) {
            root.clicked()
            event.accepted = true
        }
    }
    Keys.onReturnPressed: (event) => {
        if (root.enabled) {
            root.clicked()
            event.accepted = true
        }
    }
    Keys.onEnterPressed: (event) => {
        if (root.enabled) {
            root.clicked()
            event.accepted = true
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
