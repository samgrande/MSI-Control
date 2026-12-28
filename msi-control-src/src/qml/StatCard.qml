import QtQuick
import QtQuick.Layouts

Card {
    id: root
    property string label: ""
    property string value: Strings.dash
    property string unit: ""
    property real progress: 0
    property bool accent: false
    property bool available: true
    property real marker: -1
    property string markerLabel: ""

    opacity: available ? 1 : Theme.dimOpacity

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Text {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(1, lineCount) * Theme.labelLineHeight
            verticalAlignment: Text.AlignVCenter
            text: root.label
            color: Theme.label
            font.family: Theme.fontMono
            font.pixelSize: Theme.labelFontSize
            font.letterSpacing: Theme.labelLetterSpacing
            font.capitalization: Font.AllUppercase
            wrapMode: Text.WordWrap
        }

        Item { Layout.preferredHeight: Theme.statMarginTop }

        Item {
            id: valueContainer
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.statFontSize

            Row {
                id: valueRow
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.statUnitGap
                transformOrigin: Item.Left
                scale: width > valueContainer.width && valueContainer.width > 0
                       ? valueContainer.width / width
                       : 1.0

                Text {
                    id: bigValue
                    text: root.value
                    color: Theme.text
                    font.family: Theme.fontDisplay
                    font.weight: Font.Black
                    font.pixelSize: Theme.statFontSize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.statFontSize * Theme.statLineHeight
                }
                Text {
                    anchors.baseline: bigValue.baseline
                    visible: root.unit.length > 0
                    // T2: unit sits on the number's baseline, 6px to its
                    // right, in 13px Space Mono at #8A8A8A. °C is uppercase.
                    text: root.unit
                    color: Theme.unitColor
                    font.family: Theme.fontMono
                    font.weight: Font.Normal
                    font.pixelSize: Theme.statUnitFontSize
                }
            }
        }

        Item { Layout.preferredHeight: Theme.statMarginBottom }

        DotBar {
            Layout.fillWidth: true
            progress: root.available ? root.progress : 0
            accent: root.accent
            marker: root.marker
            markerLabel: root.markerLabel
        }
    }
}
