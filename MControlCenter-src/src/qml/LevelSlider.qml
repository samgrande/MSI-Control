import QtQuick

Item {
    id: root
    property int value: 0
    property int from: 0
    property int to: 3
    property int step: 1
    property bool enabled: true
    readonly property bool hovered: mouse.containsMouse
    signal moved(int value)

    readonly property real ratio: Math.max(0, Math.min(1, (value - from) / Math.max(1, to - from)))
    // Backend brightness has 3 levels (low/mid/high) plus OFF: N+1 tick marks.
    readonly property int tickCount: to + 1
    readonly property real knobCenterX: Theme.kbSliderKnobSize / 2
                                        + ratio * Math.max(0, width - Theme.kbSliderKnobSize)

    activeFocusOnTab: enabled
    implicitHeight: Theme.kbSliderTrackHeight + Theme.kbSliderTickGap + Theme.kbSliderTickHeight
    opacity: enabled ? 1 : Theme.dimOpacity

    FocusRing { active: root.activeFocus }

    Rectangle {
        id: track
        anchors.left: parent.left
        anchors.right: parent.right
        y: 0
        height: Theme.kbSliderTrackHeight
        radius: Theme.sliderRadius
        color: Theme.track
    }

    // K2: white filled portion to the left of the thumb.
    Rectangle {
        y: 0
        x: 0
        width: root.knobCenterX
        height: Theme.kbSliderTrackHeight
        radius: Theme.sliderRadius
        color: Theme.text
    }

    Repeater {
        model: root.tickCount
        delegate: Rectangle {
            required property int index
            width: Theme.kbSliderTickWidth
            height: Theme.kbSliderTickHeight
            radius: 1
            color: Theme.tickColor
            readonly property real levelRatio: root.to > root.from
                                              ? index / (root.to - root.from)
                                              : 0
            readonly property real centerX: Theme.kbSliderKnobSize / 2
                                            + levelRatio * Math.max(0, root.width - Theme.kbSliderKnobSize)
            x: centerX - width / 2
            y: Theme.kbSliderTrackHeight + Theme.kbSliderTickGap
        }
    }

    Rectangle {
        id: knob
        width: Theme.kbSliderKnobSize
        height: Theme.kbSliderKnobSize
        radius: width / 2
        y: (Theme.kbSliderTrackHeight - height) / 2
        x: root.ratio * Math.max(0, root.width - width)
        color: Theme.text
        scale: root.hovered && root.enabled ? 1.08 : 1.0

        Behavior on x { enabled: !mouse.pressed; NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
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
            const travel = Math.max(1, root.width - Theme.kbSliderKnobSize)
            const r = Math.max(0, Math.min(1, (xPos - Theme.kbSliderKnobSize / 2) / travel))
            const raw = root.from + r * (root.to - root.from)
            const snapped = root.from
                            + Math.round((raw - root.from) / Math.max(1, root.step)) * root.step
            root.moved(Math.max(root.from, Math.min(root.to, snapped)))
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
