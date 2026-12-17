import QtQuick

Rectangle {
    id: root
    property bool checked: false
    property bool enabled: true
    readonly property bool hovered: mouse.containsMouse
    readonly property bool pressed: mouse.pressed
    signal toggled(bool checked)

    activeFocusOnTab: enabled
    implicitWidth: Theme.toggleWidth
    implicitHeight: Theme.toggleHeight
    width: implicitWidth
    height: implicitHeight
    radius: Theme.pillRadius
    color: !enabled
           ? (checked ? Theme.accent : Theme.toggleOffBg)
           : checked
             ? (pressed ? Theme.toggleAccentPressed
                        : (hovered ? Theme.toggleAccentHover : Theme.accent))
             : (pressed ? Theme.pressedSurface : (hovered ? Theme.hoverSurface : Theme.toggleOffBg))
    border.width: Theme.cardBorderWidth
    border.color: checked
                  ? color
                  : (hovered && enabled ? Theme.toggleHoverBorder : Theme.controlBorder)
    opacity: enabled ? 1 : Theme.dimOpacity

    Behavior on color { ColorAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
    Behavior on border.color { ColorAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }

    FocusRing { active: root.activeFocus }

    Rectangle {
        id: knob
        width: Theme.toggleKnobSize
        height: Theme.toggleKnobSize
        radius: width / 2
        y: (parent.height - height) / 2
        x: root.checked
           ? parent.width - width - Theme.toggleKnobMargin
           : Theme.toggleKnobMargin
        color: root.checked ? Theme.text : (root.hovered && root.enabled ? Theme.muted : Theme.toggleOffKnob)
        scale: root.pressed && root.enabled ? 0.92 : 1.0

        Behavior on x { NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
    }

    Keys.onSpacePressed: (event) => {
        if (root.enabled) {
            root.toggled(!root.checked)
            event.accepted = true
        }
    }
    Keys.onReturnPressed: (event) => {
        if (root.enabled) {
            root.toggled(!root.checked)
            event.accepted = true
        }
    }
    Keys.onEnterPressed: (event) => {
        if (root.enabled) {
            root.toggled(!root.checked)
            event.accepted = true
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
