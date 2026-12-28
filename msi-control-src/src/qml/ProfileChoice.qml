import QtQuick
import QtQuick.Layouts

Item {
    id: root
    property var items: []
    property int currentIndex: 0
    property bool enabled: true
    signal activated(int index)

    readonly property string currentLabel: currentIndex >= 0 && currentIndex < items.length
                                           ? items[currentIndex]
                                           : Strings.dash

    implicitWidth: seg.implicitWidth
    implicitHeight: seg.implicitHeight

    // B1: enabled rows are the normal segmented control.
    SegmentedControl {
        id: seg
        anchors.left: parent.left
        anchors.right: parent.right
        items: root.items
        currentIndex: root.currentIndex
        enabled: root.enabled
        opacity: root.enabled ? 1 : 0
        onActivated: (index) => root.activated(index)

        Behavior on opacity {
            NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic }
        }
    }

    // B1: disabled profile rows fade to 0.5 opacity and show the saved choice
    // as plain text with a 6px dot, no outlined pill.
    Item {
        id: savedRow
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: Math.max(Theme.bodyLineHeight, savedRowLayout.implicitHeight)
        opacity: root.enabled ? 0 : Theme.autoDisabledOpacity
        visible: opacity > 0
        Behavior on opacity {
            NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic }
        }

        RowLayout {
            id: savedRowLayout
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.autoChoiceGap

            Rectangle {
                Layout.preferredWidth: Theme.autoChoiceDotSize
                Layout.preferredHeight: Theme.autoChoiceDotSize
                Layout.alignment: Qt.AlignVCenter
                radius: width / 2
                color: Theme.muted
            }

            Text {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredHeight: Math.max(1, lineCount) * Theme.bodyLineHeight
                text: root.currentLabel
                color: Theme.text
                font.family: Theme.fontBody
                font.pixelSize: Theme.bodyFontSize
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.bodyLineHeight
                wrapMode: Text.WordWrap
            }
        }
    }
}
