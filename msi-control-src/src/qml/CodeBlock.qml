import QtQuick

Rectangle {
    id: root
    property string text: ""

    implicitHeight: codeText.implicitHeight + Theme.codeBlockPadV * 2
    radius: Theme.codeBlockRadius
    color: Theme.logBackground
    border.width: Theme.cardBorderWidth
    border.color: Theme.border

    TextEdit {
        id: codeText
        anchors.fill: parent
        anchors.margins: Theme.codeBlockPadV
        anchors.leftMargin: Theme.codeBlockPadH
        anchors.rightMargin: Theme.codeBlockPadH
        readOnly: true
        selectByMouse: true
        text: root.text
        color: Theme.text
        selectionColor: Theme.accent
        selectedTextColor: Theme.text
        font.family: Theme.fontMono
        font.pixelSize: Theme.setupCodeFontSize
        wrapMode: TextEdit.WrapAnywhere
        verticalAlignment: TextEdit.AlignVCenter
    }
}
