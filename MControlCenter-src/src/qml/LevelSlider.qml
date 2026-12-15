import QtQuick

Item {
    id: root
    property int value: 0
    property int from: 0
    property int to: 3
    property int step: 1
    property bool enabled: true
    signal moved(int value)

    readonly property real ratio: Math.max(0, Math.min(1, (value - from) / Math.max(1, to - from)))

    implicitHeight: Theme.kbSliderTrackHeight
    opacity: enabled ? 1 : Theme.dimOpacity

    Rectangle {
        id: track
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: Theme.kbSliderTrackHeight
        radius: Theme.sliderRadius
        color: Theme.track
    }

    Rectangle {
        id: knob
        width: Theme.kbSliderKnobSize
        height: Theme.kbSliderKnobSize
        radius: width / 2
        y: (root.height - height) / 2
        x: -Theme.kbSliderKnobOverflow
           + root.ratio * (root.width - Theme.kbSliderKnobSize + Theme.kbSliderKnobOverflow)
        color: Theme.text
        Behavior on x { enabled: !mouse.pressed; NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        anchors.topMargin: -(Theme.kbSliderKnobSize - Theme.kbSliderTrackHeight) / 2
        anchors.bottomMargin: -(Theme.kbSliderKnobSize - Theme.kbSliderTrackHeight) / 2
        hoverEnabled: true
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor

        function updateFromX(xPos) {
            const travel = Math.max(1, width - Theme.kbSliderKnobSize + Theme.kbSliderKnobOverflow)
            const r = Math.max(0, Math.min(1, (xPos + Theme.kbSliderKnobOverflow) / travel))
            const raw = root.from + r * (root.to - root.from)
            const stepped = Math.round(raw / root.step) * root.step
            root.moved(Math.max(root.from, Math.min(root.to, stepped)))
        }

        onPressed: (m) => updateFromX(m.x)
        onPositionChanged: (m) => { if (pressed) updateFromX(m.x) }
    }

    Keys.onRightPressed: (event) => {
        if (root.enabled) {
            root.moved(Math.min(root.to, root.value + root.step))
            event.accepted = true
        }
    }
    Keys.onUpPressed: (event) => {
        if (root.enabled) {
            root.moved(Math.min(root.to, root.value + root.step))
            event.accepted = true
        }
    }
    Keys.onLeftPressed: (event) => {
        if (root.enabled) {
            root.moved(Math.max(root.from, root.value - root.step))
            event.accepted = true
        }
    }
    Keys.onDownPressed: (event) => {
        if (root.enabled) {
            root.moved(Math.max(root.from, root.value - root.step))
            event.accepted = true
        }
    }
}
