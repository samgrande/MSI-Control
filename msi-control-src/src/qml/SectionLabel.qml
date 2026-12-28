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
    wrapMode: Text.WordWrap
    Layout.preferredHeight: Math.max(1, lineCount) * Theme.labelLineHeight
}
