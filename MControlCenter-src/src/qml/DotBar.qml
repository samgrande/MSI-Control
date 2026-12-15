pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root
    property real progress: 0
    property bool accent: false

    readonly property real clampedProgress: Math.max(0, Math.min(1, progress))
    readonly property int stepWidth: Theme.dotWidth + Theme.dotGap
    readonly property int dotCount: Math.max(0, Math.floor((width + Theme.dotGap) / stepWidth))

    implicitHeight: Theme.dotBarHeight
    implicitWidth: stepWidth * 20
    clip: true

    Rectangle {
        anchors.fill: parent
        radius: Theme.barRadius
        color: "transparent"
        clip: true

        Row {
            id: trackRow
            anchors.fill: parent
            spacing: Theme.dotGap

            Repeater {
                model: root.dotCount
                delegate: Rectangle {
                    width: Theme.dotWidth
                    height: root.height
                    color: Theme.dotTrack
                }
            }
        }

        Item {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: parent.width * root.clampedProgress
            clip: true

            Row {
                width: trackRow.width
                height: parent.height
                spacing: Theme.dotGap

                Repeater {
                    model: root.dotCount
                    delegate: Rectangle {
                        width: Theme.dotWidth
                        height: root.height
                        color: root.accent ? Theme.accent : Theme.text
                    }
                }
            }
        }
    }
}
