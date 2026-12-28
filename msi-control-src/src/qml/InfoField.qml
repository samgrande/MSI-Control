import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    property string label: ""
    property string value: ""

    spacing: Theme.rsMarginTop

    SectionLabel {
        Layout.fillWidth: true
        text: root.label
    }

    SelectableValue {
        Layout.fillWidth: true
        value: root.value.length > 0 ? root.value : Strings.dash
    }
}
