import QtQuick

Rectangle {
    id: root
    property bool active: false
    property real ringRadius: parent && parent.radius !== undefined
                              ? parent.radius + Theme.focusRingOffset
                              : Theme.pillRadius

    anchors.fill: parent
    anchors.margins: -Theme.focusRingOffset
    radius: ringRadius
    color: "transparent"
    border.width: Theme.focusRingWidth
    border.color: Theme.focusRingColor
    opacity: active ? 1 : 0
    visible: opacity > 0
    z: 10

    Behavior on opacity { NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
}
