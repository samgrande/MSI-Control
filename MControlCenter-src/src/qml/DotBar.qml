pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root
    property real progress: 0
    property bool accent: false
    // O3: optional charge-limit marker tick (0..1) with a label above it.
    property real marker: -1
    property string markerLabel: ""

    readonly property real clampedProgress: Math.max(0, Math.min(1, progress))
    readonly property bool hasMarker: marker >= 0 && marker <= 1
    readonly property bool hasMarkerLabel: hasMarker && markerLabel.length > 0
    readonly property real markerX: hasMarker
                                        ? Math.max(0, Math.min(Math.max(0, width - Theme.barMarkerWidth),
                                                               Math.round(width * marker) - Theme.barMarkerWidth / 2))
                                        : 0
    readonly property int stepWidth: Theme.dotWidth + Theme.dotGap
    readonly property int dotCount: Math.max(0, Math.floor((width + Theme.dotGap) / stepWidth))

    // O3: the tick and its label overflow the 8px bar without changing the
    // card height, so stat cards in the same row stay equal height.
    implicitHeight: Theme.dotBarHeight
    implicitWidth: stepWidth * 20
    clip: false

    Rectangle {
        id: bar
        x: 0
        y: 0
        width: root.width
        height: Theme.dotBarHeight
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
                    height: bar.height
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
                        height: bar.height
                        color: root.accent ? Theme.accent : Theme.text
                    }
                }
            }
        }
    }

    // O3: 2 x 14px accent tick that sticks out above and below the 8px bar.
    Rectangle {
        visible: root.hasMarker
        width: Theme.barMarkerWidth
        height: Theme.barMarkerHeight
        x: root.markerX
        y: -Theme.barMarkerOverhang
        radius: width / 2
        color: Theme.accent
        z: 3
    }

    Text {
        visible: root.hasMarkerLabel
        y: -Theme.barMarkerOverhang - Theme.barMarkerLabelGap - height
        x: Math.max(0, Math.min(Math.max(0, root.width - width),
                                root.markerX + Theme.barMarkerWidth / 2 - width / 2))
        z: 4
        width: implicitWidth
        height: Theme.labelLineHeight
        horizontalAlignment: Text.AlignHCenter
        text: root.markerLabel
        color: Theme.label
        font.family: Theme.fontMono
        font.pixelSize: Theme.labelFontSize
        font.letterSpacing: Theme.sublabelLetterSpacing
        lineHeightMode: Text.FixedHeight
        lineHeight: Theme.labelLineHeight
    }
}
