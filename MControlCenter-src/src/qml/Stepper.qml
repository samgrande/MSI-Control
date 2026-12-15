import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    property int value: 0
    property int from: 0
    property int to: 100
    property int step: 1
    property string suffix: ""
    property bool enabled: true
    signal edited(int value)

    spacing: Theme.stepperGap
    opacity: enabled ? 1 : Theme.dimOpacity

    StepperButton {
        text: "−"
        enabled: root.enabled && root.value > root.from
        onClicked: root.edited(Math.max(root.from, root.value - root.step))
    }

    Text {
        Layout.preferredWidth: Math.max(Theme.stepperValueMinWidth, implicitWidth)
        horizontalAlignment: Text.AlignHCenter
        text: root.value + root.suffix
        color: Theme.text
        font.family: Theme.fontBody
        font.pixelSize: Theme.rowTitleFontSize
    }

    StepperButton {
        text: "+"
        enabled: root.enabled && root.value < root.to
        onClicked: root.edited(Math.min(root.to, root.value + root.step))
    }
}
