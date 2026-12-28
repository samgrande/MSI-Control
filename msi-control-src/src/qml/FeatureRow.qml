import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    property string label: ""
    property bool supported: false

    spacing: Theme.featureLabelGap

    Rectangle {
        Layout.preferredWidth: Theme.featureDotSize
        Layout.preferredHeight: Theme.featureDotSize
        Layout.alignment: Qt.AlignVCenter
        radius: Theme.featureDotSize / 2
        color: root.supported ? Theme.featureDotOn : Theme.featureDotOff
    }

    Text {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        Layout.alignment: Qt.AlignVCenter
        text: root.label
        color: root.supported ? Theme.text : Theme.label
        font.family: Theme.fontBody
        font.pixelSize: Theme.featureFontSize
        lineHeightMode: Text.FixedHeight
        lineHeight: Theme.featureLineHeight
        wrapMode: Text.WordWrap
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        text: root.supported ? Strings.featureSupported : Strings.featureUnsupported
        color: root.supported ? Theme.muted : Theme.disabledText
        font.family: Theme.fontMono
        font.pixelSize: Theme.labelFontSize
        font.letterSpacing: Theme.sublabelLetterSpacing
        lineHeightMode: Text.FixedHeight
        lineHeight: Theme.labelLineHeight
    }
}
