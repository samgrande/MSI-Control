import QtQuick
import QtQuick.Layouts

// A3: read-only version value that can be selected with the mouse.
TextEdit {
    id: root
    property string value: Strings.dash
    property bool copyHovered: false

    readOnly: true
    selectByMouse: true
    persistentSelection: true
    activeFocusOnPress: true
    text: value
    color: Theme.text
    selectionColor: Theme.accent
    selectedTextColor: Theme.text
    font.family: Theme.fontMono
    font.pixelSize: Theme.aboutValueFontSize
    padding: 0
    wrapMode: TextEdit.Wrap
    verticalAlignment: TextEdit.AlignVCenter
    Layout.preferredHeight: Math.max(Theme.aboutValueLineHeight, implicitHeight)
}
