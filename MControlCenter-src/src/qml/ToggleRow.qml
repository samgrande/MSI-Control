import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    property var theme: Theme
    property string label: ""
    property string detail: ""
    property bool checked: false
    property bool enabled: true
    signal toggled(bool checked)

    spacing: Theme.rowGap

    // Toggles stay vertically centred on a single-line row (matching the
    // reference); once the copy wraps they align with the title instead.
    readonly property bool wrapped: titleText.lineCount > 1 || detailText.lineCount > 1

    ColumnLayout {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        Layout.alignment: Qt.AlignVCenter
        spacing: Theme.rsMarginTop

        Text {
            id: titleText
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            text: root.label
            color: root.enabled ? Theme.text : Theme.disabledText
            font.family: Theme.fontBody
            font.pixelSize: Theme.rowTitleFontSize
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.rowTitleLineHeight
            Layout.preferredHeight: Math.max(1, lineCount) * Theme.rowTitleLineHeight
            wrapMode: Text.WordWrap
        }

        Text {
            id: detailText
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            text: root.detail
            visible: root.detail.length > 0
            color: root.enabled ? Theme.label : Theme.disabledText
            font.family: Theme.fontMono
            font.pixelSize: Theme.labelFontSize
            font.letterSpacing: Theme.sublabelLetterSpacing
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.labelLineHeight
            Layout.preferredHeight: Math.max(1, lineCount) * Theme.labelLineHeight
            wrapMode: Text.WordWrap
        }
    }

    ToggleSwitch {
        Layout.alignment: root.wrapped ? Qt.AlignTop : Qt.AlignVCenter
        checked: root.checked
        enabled: root.enabled
        onToggled: (value) => root.toggled(value)
    }
}
