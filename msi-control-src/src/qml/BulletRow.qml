import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    property string text: ""

    spacing: Theme.featureLabelGap

    Rectangle {
        Layout.preferredWidth: Theme.featureDotSize
        Layout.preferredHeight: Theme.featureDotSize
        Layout.alignment: Qt.AlignTop
        Layout.topMargin: Theme.featureDotTopMargin
        radius: Theme.featureDotSize / 2
        color: Theme.label
    }

    Text {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        text: root.text
        color: Theme.muted
        font.family: Theme.fontBody
        font.pixelSize: Theme.bodyFontSize
        lineHeightMode: Text.FixedHeight
        lineHeight: Theme.setupBodyLineHeight
        wrapMode: Text.WordWrap
    }
}
