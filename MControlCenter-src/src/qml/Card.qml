import QtQuick

Rectangle {
    id: root
    property var theme: Theme
    property string title: ""
    property string subtitle: ""
    property int headerGap: Theme.gridGap
    default property alias contentData: contentItem.data

    readonly property int pad: Theme.cardPad

    color: Theme.card
    radius: Theme.cardRadius
    border.width: Theme.cardBorderWidth
    border.color: Theme.border
    // Content is sized by the layouts; clipping is only a safety net for the
    // narrowest windows so nothing can bleed over the card edge.
    clip: true

    implicitWidth: {
        let w = 0
        for (let i = 0; i < contentItem.children.length; ++i)
            w = Math.max(w, contentItem.children[i].implicitWidth)
        return Math.max(w, headerBlock.visible ? headerBlock.implicitWidth : 0)
               + pad * 2 + Theme.cardBorderWidth * 2
    }
    implicitHeight: {
        let h = 0
        for (let i = 0; i < contentItem.children.length; ++i)
            h = Math.max(h, contentItem.children[i].implicitHeight)
        const headerH = headerBlock.visible ? (headerBlock.implicitHeight + headerGap) : 0
        return headerH + h + pad * 2 + Theme.cardBorderWidth * 2
    }

    Column {
        id: headerBlock
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: root.pad + Theme.cardBorderWidth
        anchors.leftMargin: root.pad + Theme.cardBorderWidth
        anchors.rightMargin: root.pad + Theme.cardBorderWidth
        spacing: Theme.rsMarginTop
        visible: root.title.length > 0

        Text {
            text: root.title
            color: Theme.label
            font.family: Theme.fontMono
            font.pixelSize: Theme.labelFontSize
            font.letterSpacing: Theme.labelLetterSpacing
            font.capitalization: Font.AllUppercase
            height: Theme.labelLineHeight
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.labelLineHeight
        }
        Text {
            text: root.subtitle
            visible: root.subtitle.length > 0
            color: Theme.label
            font.family: Theme.fontMono
            font.pixelSize: Theme.labelFontSize
            font.letterSpacing: Theme.sublabelLetterSpacing
        }
    }

    Item {
        id: contentItem
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.top: headerBlock.visible ? headerBlock.bottom : parent.top
        anchors.leftMargin: root.pad + Theme.cardBorderWidth
        anchors.rightMargin: root.pad + Theme.cardBorderWidth
        anchors.bottomMargin: root.pad + Theme.cardBorderWidth
        anchors.topMargin: headerBlock.visible ? root.headerGap : root.pad + Theme.cardBorderWidth
    }
}
