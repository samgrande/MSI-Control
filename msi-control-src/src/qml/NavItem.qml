import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    property string text: ""
    property bool active: false
    property bool enabled: true
    readonly property bool hovered: mouse.containsMouse
    readonly property bool pressed: mouse.pressed
    signal clicked()

    activeFocusOnTab: enabled
    radius: Theme.pillRadius
    // Selected is always the white pill; hover only affects unselected items.
    color: active
           ? Theme.text
           : (pressed && enabled
              ? Theme.pressedSurface
              : (hovered && enabled ? Theme.hoverSurface : "transparent"))
    opacity: enabled ? 1 : Theme.dimOpacity

    implicitWidth: row.implicitWidth + Theme.navPadH * 2
    implicitHeight: row.implicitHeight + Theme.navPadV * 2

    Behavior on color { ColorAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }

    FocusRing { active: root.activeFocus }

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.leftMargin: Theme.navPadH
        anchors.rightMargin: Theme.navPadH
        anchors.topMargin: Theme.navPadV
        anchors.bottomMargin: Theme.navPadV
        spacing: Theme.navGap

        Rectangle {
            Layout.preferredWidth: Theme.dotSize
            Layout.preferredHeight: Theme.dotSize
            radius: Theme.dotSize / 2
            color: root.active ? Theme.accent : Theme.navDotOff
            Layout.alignment: Qt.AlignVCenter
            Behavior on color { ColorAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
        }

        Text {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            text: root.text
            color: root.active ? Theme.selectedText
                               : (!root.enabled ? Theme.disabledText
                                                : (root.hovered ? Theme.text : Theme.muted))
            font.family: root.active ? Theme.fontBodyMedium : Theme.fontBody
            font.weight: root.active ? Font.Medium : Font.Normal
            font.pixelSize: Theme.bodyFontSize
            wrapMode: Text.WordWrap
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.bodyLineHeight
            Behavior on color { ColorAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
        }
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
