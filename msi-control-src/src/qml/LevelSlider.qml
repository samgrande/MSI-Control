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
    // K1: backend brightness has 3 levels (low/mid/high) plus OFF: N+1 steps.
    readonly property int tickCount: Math.max(0, to - from) + 1
    readonly property real knobCenterX: Theme.kbSliderKnobSize / 2
                                        + ratio * Math.max(0, width - Theme.kbSliderKnobSize)

    function levelCenterX(index) {
        const levelRatio = to > from ? index / (to - from) : 0
        return Theme.kbSliderKnobSize / 2
               + levelRatio * Math.max(0, root.width - Theme.kbSliderKnobSize)
    }

    function levelLabel(index) {
        const level = from + index
        return level <= 0 ? "OFF" : String(level)
    }

    activeFocusOnTab: enabled
    implicitHeight: Theme.kbSliderTrackHeight + Theme.kbSliderTickGap
                    + Theme.kbSliderTickHeight + Theme.kbSliderLabelGap
                    + Theme.labelLineHeight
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

    // K1: 2 x 8px step ticks; the active step is white, others #555.
    Repeater {
        model: root.tickCount
        delegate: Rectangle {
            required property int index
            readonly property bool activeStep: (root.from + index) === root.value
            width: Theme.kbSliderTickWidth
            height: Theme.kbSliderTickHeight
            radius: width / 2
            x: root.levelCenterX(index) - width / 2
            y: Theme.kbSliderTrackHeight + Theme.kbSliderTickGap
            color: activeStep ? Theme.text : Theme.kbSliderTickColor
        }
    }

    // K1: OFF / 1 / 2 / 3 labels under the ticks, using the real level count.
    Repeater {
        model: root.tickCount
        delegate: Text {
            required property int index
            readonly property bool activeStep: (root.from + index) === root.value
            readonly property real centerX: root.levelCenterX(index)
            x: Math.max(0, Math.min(Math.max(0, root.width - width),
                                    centerX - width / 2))
            y: Theme.kbSliderTrackHeight + Theme.kbSliderTickGap
               + Theme.kbSliderTickHeight + Theme.kbSliderLabelGap
            width: implicitWidth
            height: Theme.labelLineHeight
            text: root.levelLabel(index)
            color: activeStep ? Theme.text : Theme.label
            font.family: Theme.fontMono
            font.pixelSize: Theme.labelFontSize
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.labelLineHeight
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
            const next = Math.max(root.from, Math.min(root.to, snapped))
            if (next !== root.value)
                root.moved(next)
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
