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
    property int tempMin: Theme.fanTempMin
    property int tempMax: Theme.fanTempMax
    property bool tempEditable: false
    property bool editable: true
    property bool editing: false
    readonly property bool hovered: mouse.containsMouse
    readonly property bool dragging: mouse.pressed
    signal moved(int value)
    signal tempEdited(int value)

    readonly property real ratio: Math.max(0, Math.min(1, (value - from) / Math.max(1, to - from)))
    readonly property bool isHot: value >= Theme.fanAccentThreshold
    readonly property int knobSize: Theme.fanSliderKnobSize + Theme.fanSliderKnobBorder * 2
    readonly property real chromeHeight: Theme.labelLineHeight + Theme.fanSliderLabelGap
                                          + Theme.rowTitleLineHeight
                                          + Theme.fanSliderEndPad * 2
    // F1: track = available height - label rows, clamped to 220..420.
    readonly property real trackHeight: Math.max(Theme.fanSliderTrackMinHeight,
                                                 Math.min(Theme.fanSliderTrackMaxHeight,
                                                          height - chromeHeight))
    readonly property bool showTempButtons: tempEditable && editable
                                            && (editing || chipHover.containsMouse
                                                || root.activeFocus)

    activeFocusOnTab: editable
    spacing: 0
    opacity: editable ? 1 : Theme.fanReadOnlyOpacity

    function clampTemp(v) {
        return Math.max(tempMin, Math.min(tempMax, v))
    }

    Item {
        id: tempRow
        Layout.fillWidth: true
        Layout.preferredHeight: Theme.labelLineHeight

        Rectangle {
            id: tempChip
            anchors.centerIn: parent
            height: Theme.labelLineHeight + 4
            width: tempChipRow.implicitWidth + Theme.fanTempChipPadH * 2
            radius: Theme.pillRadius
            color: root.editable && root.showTempButtons ? Theme.hoverSurface : "transparent"
            border.width: root.editable && root.showTempButtons ? Theme.cardBorderWidth : 0
            border.color: Theme.controlBorder

            RowLayout {
                id: tempChipRow
                anchors.centerIn: parent
                spacing: Theme.fanTempChipGap

                Text {
                    visible: root.showTempButtons
                    Layout.preferredWidth: Theme.fanTempButtonSize
                    horizontalAlignment: Text.AlignHCenter
                    text: Strings.minusSign
                    color: root.temp > root.tempMin ? Theme.text : Theme.disabledText
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.labelFontSize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.labelLineHeight

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -2
                        enabled: root.editable && root.temp > root.tempMin
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.tempEdited(root.clampTemp(root.temp - 1))
                    }
                }

                Text {
                    id: tempValue
                    text: root.tempLabel
                    color: root.editable && (root.editing || root.showTempButtons) ? Theme.text
                                                                                   : Theme.label
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.labelFontSize
                    font.letterSpacing: Theme.labelLetterSpacing
                    font.capitalization: Font.AllUppercase
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.labelLineHeight

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -2
                        enabled: root.tempEditable && root.editable
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: {
                            root.editing = !root.editing
                            root.forceActiveFocus()
                        }
                    }
                }

                Text {
                    visible: root.showTempButtons
                    Layout.preferredWidth: Theme.fanTempButtonSize
                    horizontalAlignment: Text.AlignHCenter
                    text: Strings.plusSign
                    color: root.temp < root.tempMax ? Theme.text : Theme.disabledText
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.labelFontSize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.labelLineHeight

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -2
                        enabled: root.editable && root.temp < root.tempMax
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.tempEdited(root.clampTemp(root.temp + 1))
                    }
                }
            }

            MouseArea {
                id: chipHover
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.NoButton
                enabled: root.tempEditable && root.editable
            }
        }
    }

    Item { Layout.preferredHeight: Theme.fanSliderLabelGap }

    Item {
        id: trackWrap
        Layout.fillWidth: true
        Layout.preferredHeight: root.trackHeight + Theme.fanSliderEndPad * 2

        FocusRing {
            active: root.activeFocus
            ringRadius: Theme.pillRadius
        }

        Rectangle {
            id: track
            width: Theme.fanSliderTrackWidth
            height: root.trackHeight
            anchors.horizontalCenter: parent.horizontalCenter
            y: Theme.fanSliderEndPad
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

            // F2: the thumb is centred on the track.
            Rectangle {
                id: thumb
                width: root.knobSize
                height: root.knobSize
                radius: width / 2
                x: (track.width - width) / 2
                y: track.height * (1 - root.ratio) - height / 2
                color: Theme.bg
                scale: root.editable && root.hovered ? 1.08 : 1.0

                Behavior on scale { NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }

                Rectangle {
                    anchors.centerIn: parent
                    width: Theme.fanSliderKnobSize
                    height: Theme.fanSliderKnobSize
                    radius: width / 2
                    color: Theme.text
                }
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            enabled: root.editable
            cursorShape: Qt.SizeVerCursor

            function updateFromY(yPos) {
                const local = Math.max(0, Math.min(root.trackHeight, yPos - Theme.fanSliderEndPad))
                const r = 1 - local / Math.max(1, root.trackHeight)
                const raw = root.from + r * (root.to - root.from)
                const stepped = Math.round(raw / root.step) * root.step
                root.moved(Math.max(root.from, Math.min(root.to, stepped)))
            }

            onPressed: (m) => updateFromY(m.y)
            onPositionChanged: (m) => { if (pressed) updateFromY(m.y) }
        }

        // F6: drag bubble above the thumb.
        Rectangle {
            id: valueBubble
            visible: root.dragging && root.editable
            width: bubbleLabel.implicitWidth + Theme.fanTempChipPadH * 2
            height: Theme.labelLineHeight + 6
            radius: Theme.pillRadius
            color: Theme.text
            x: (trackWrap.width - width) / 2
            y: Math.max(0, Theme.fanSliderEndPad
                           + root.trackHeight * (1 - root.ratio)
                           - root.knobSize / 2 - height - 4)
            z: 6

            Text {
                id: bubbleLabel
                anchors.centerIn: parent
                text: Strings.percent(root.value)
                color: Theme.selectedText
                font.family: Theme.fontMono
                font.pixelSize: Theme.labelFontSize
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.labelLineHeight
            }
        }
    }

    Text {
        id: valueText
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredHeight: Theme.rowTitleLineHeight
        verticalAlignment: Text.AlignVCenter
        text: Strings.percent(root.value)
        color: Theme.text
        font.family: Theme.fontBody
        font.pixelSize: Theme.rowTitleFontSize
        lineHeightMode: Text.FixedHeight
        lineHeight: Theme.rowTitleLineHeight
    }

    Item {
        Layout.fillHeight: true
        Layout.minimumHeight: 0
    }

    Keys.onUpPressed: (event) => {
        if (root.editable) {
            root.moved(Math.min(root.to, root.value + root.step))
            event.accepted = true
        }
    }
    Keys.onRightPressed: (event) => {
        if (root.editable) {
            root.moved(Math.min(root.to, root.value + root.step))
            event.accepted = true
        }
    }
    Keys.onDownPressed: (event) => {
        if (root.editable) {
            root.moved(Math.max(root.from, root.value - root.step))
            event.accepted = true
        }
    }
    Keys.onLeftPressed: (event) => {
        if (root.editable) {
            root.moved(Math.max(root.from, root.value - root.step))
            event.accepted = true
        }
    }
}
