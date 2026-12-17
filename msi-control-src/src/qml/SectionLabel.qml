import QtQuick
import QtQuick.Layouts

Text {
    color: Theme.label
    font.family: Theme.fontMono
    font.pixelSize: Theme.labelFontSize
    font.letterSpacing: Theme.labelLetterSpacing
    font.capitalization: Font.AllUppercase
    // The browser line box is smaller than the font's natural height; fixing
    // it keeps stacked label blocks on the reference grid.
    lineHeightMode: Text.FixedHeight
    lineHeight: Theme.labelLineHeight
    Layout.preferredHeight: Theme.labelLineHeight
}
