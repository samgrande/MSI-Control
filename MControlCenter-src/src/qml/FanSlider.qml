import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    property string tempLabel: ""
    property int value: 0
    property int from: Theme.fanSpeedMin
    property int to: Theme.fanSpeedMax
    property int step: Theme.fanSpeedStep
    property int temp: 0
    property bool tempEditable: false
    property bool enabled: true
    readonly property bool hovered: mouse.containsMouse
    readonly property bool pressed: mouse.pressed
    signal moved(int value)
    signal tempEdited(int value)

    readonly property real ratio: Math.max(0, Math.min(1, (value - from) / Math.max(1, to - from)))
    readonly property bool isHot: value >= Theme.fanAccentThreshold
    readonly property int knobSize: Theme.fanSliderKnobSize + Theme.fanSliderKnobBorder * 2

    activeFocusOnTab: enabled
    spacing: Theme.fanSliderColGap
    implicitHeight: tempLabelText.implicitHeight + Theme.fanSliderColGap
                    + Theme.fanSliderTrackHeight + Theme.fanSliderColGap + valueText.implicitHeight
    opacity: enabled ? 1 : Theme.dimOpacity

    Text {
        id: tempLabelText
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredHeight: Theme.labelLineHeight
        verticalAlignment: Text.AlignVCenter
        text: root.tempLabel
        color: Theme.label
        font.family: Theme.fontMono
        font.pixelSize: Theme.labelFontSize
        font.letterSpacing: Theme.labelLetterSpacing
        font.capitalization: Font.AllUppercase
        lineHeightMode: Text.FixedHeight
        lineHeight: Theme.labelLineHeight

        // The reference has no temperature editor, but the EC temperature
        // breakpoints remain editable by dragging or scrolling the label.
        MouseArea {
            anchors.fill: parent
            enabled: root.tempEditable && root.enabled
            acceptedButtons: Qt.LeftButton
            cursorShape: enabled ? Qt.SizeVerCursor : Qt.ArrowCursor
            property int startValue: 0
            property int startY: 0

            function clampTemp(v) {
                return Math.max(Theme.fanTempMin, Math.min(Theme.fanTempMax, v))
            }

            onPressed: (m) => {
                startValue = root.temp
                startY = m.y
            }
            onPositionChanged: (m) => {
                if (!pressed)
                    return
                const delta = Math.round((startY - m.y) / Theme.fanTempDragPixels)
                root.tempEdited(clampTemp(startValue + delta))
            }
            onWheel: (w) => {
                const dir = w.angleDelta.y > 0 ? 1 : -1
                root.tempEdited(clampTemp(root.temp + dir))
                // Keep the page from scrolling while a breakpoint changes.
                w.accepted = true
            }
        }
    }

    Item {
        id: trackWrap
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredHeight: Theme.fanSliderTrackHeight
        implicitWidth: root.knobSize + Theme.fanSliderColGap

        FocusRing {
            active: root.activeFocus
            ringRadius: Theme.pillRadius
        }

        Rectangle {
            id: track
            width: Theme.fanSliderTrackWidth
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            radius: Theme.sliderRadius
            color: Theme.track

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: parent.height * root.ratio
                radius: Theme.sliderRadius
                color: root.isHot ? Theme.accent : Theme.text
            }

            // Design geometry is content-box: the 20px knob plus a 3px ring,
            // positioned 7px left of and 10px below the fill edge.
            Rectangle {
                width: root.knobSize
                height: root.knobSize
                radius: width / 2
                x: (track.width - width) / 2 + Theme.fanSliderKnobShift
                y: track.height * (1 - root.ratio) - height / 2 - Theme.fanSliderKnobShift
                color: Theme.bg

                Rectangle {
                    anchors.centerIn: parent
                    width: Theme.fanSliderKnobSize
                    height: Theme.fanSliderKnobSize
                    radius: width / 2
                    color: Theme.text
                }
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                anchors.leftMargin: -root.knobSize
                anchors.rightMargin: -root.knobSize
                hoverEnabled: true
                enabled: root.enabled
                cursorShape: Qt.SizeVerCursor

                function updateFromY(yPos) {
                    const r = 1 - Math.max(0, Math.min(1, yPos / Math.max(1, height)))
                    const raw = root.from + r * (root.to - root.from)
                    const stepped = Math.round(raw / root.step) * root.step
                    root.moved(Math.max(root.from, Math.min(root.to, stepped)))
                }

                onPressed: (m) => updateFromY(m.y)
                onPositionChanged: (m) => { if (pressed) updateFromY(m.y) }
            }
        }
    }

    Text {
        id: valueText
        Layout.alignment: Qt.AlignHCenter
        text: root.value + "%"
        color: Theme.text
        font.family: Theme.fontBody
        font.pixelSize: Theme.rowTitleFontSize
    }

    Keys.onUpPressed: (event) => {
        if (root.enabled) {
            root.moved(Math.min(root.to, root.value + root.step))
            event.accepted = true
        }
    }
    Keys.onRightPressed: (event) => {
        if (root.enabled) {
            root.moved(Math.min(root.to, root.value + root.step))
            event.accepted = true
        }
    }
    Keys.onDownPressed: (event) => {
        if (root.enabled) {
            root.moved(Math.max(root.from, root.value - root.step))
            event.accepted = true
        }
    }
    Keys.onLeftPressed: (event) => {
        if (root.enabled) {
            root.moved(Math.max(root.from, root.value - root.step))
            event.accepted = true
        }
    }
}
