import QtQuick
import QtQuick.Controls

TextField {
    id: root

    implicitHeight: Theme.inputHeight
    leftPadding: Theme.inputPadH
    rightPadding: Theme.inputPadH
    verticalAlignment: TextInput.AlignVCenter
    color: Theme.text
    placeholderTextColor: Theme.inputPlaceholder
    selectionColor: Theme.accent
    selectedTextColor: Theme.text
    selectByMouse: true
    font.family: Theme.fontMono
    font.pixelSize: Theme.inputTextSize

    background: Rectangle {
        radius: Theme.inputRadius
        color: Theme.inputBackground
        border.width: Theme.inputBorderWidth
        border.color: root.activeFocus ? Theme.inputFocusBorder : Theme.inputBorder
    }
}
