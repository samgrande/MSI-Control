import QtQuick
import QtQuick.Layouts
import QtQuick.Window

// Scrollable page body.
//
// The content column is as tall as the viewport when the page fits, so cards
// with `Layout.fillHeight` still stretch exactly as they do at 1200x760; once
// the window gets smaller the column falls back to its implicit height and the
// view scrolls instead of drawing outside the card or the window.
Flickable {
    id: root
    default property alias contentData: pageColumn.data
    property int spacing: Theme.mainGap

    // Breakpoints are window-based: the reference design is the 1200px layout,
    // and the page body is ~290px narrower than the window.
    readonly property real windowWidth: Window.window ? Window.window.width : width

    readonly property bool scrollable: contentHeight > height + 1
    readonly property real maxContentY: Math.max(0, contentHeight - height)
    readonly property real scrollThumbHeight: {
        if (height <= 0 || contentHeight <= 0)
            return Theme.scrollBarMinHeight
        const ratio = Math.max(0, Math.min(1, height / contentHeight))
        return Math.max(Theme.scrollBarMinHeight, Math.round(height * ratio))
    }

    contentWidth: width
    contentHeight: Math.max(height, pageColumn.implicitHeight)
    // Keep the viewport inside the content when the page shrinks (for example
    // after switching pages or resizing while scrolled to the bottom).
    onContentHeightChanged: contentY = Math.max(0, Math.min(maxContentY, contentY))
    onHeightChanged: contentY = Math.max(0, Math.min(maxContentY, contentY))
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.VerticalFlick

    ColumnLayout {
        id: pageColumn
        width: root.width
        // Cards are content-sized and top aligned. Packing the column to its
        // implicit height keeps Qt from spreading extra viewport height into
        // the gaps between cards on tall windows.
        height: implicitHeight
        spacing: root.spacing
    }

    // Flickable has no wheel handling of its own; without this the page can
    // only be scrolled by dragging.
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: (event) => {
            if (!root.scrollable)
                return
            const dy = event.pixelDelta.y !== 0 ? event.pixelDelta.y
                                                : event.angleDelta.y / 2
            root.contentY = Math.max(0, Math.min(root.maxContentY,
                                                 root.contentY - dy))
            event.accepted = true
        }
    }

    // The reference chrome has no scrollbar track: just a thin rounded thumb,
    // inset from the card edges so it never sits on top of a card border.
    Rectangle {
        id: scrollThumb
        width: Theme.scrollBarWidth
        height: root.scrollThumbHeight
        radius: Theme.scrollBarWidth / 2
        color: Theme.scrollBarColor
        x: root.width - width - Theme.scrollBarInset
        y: {
            if (root.maxContentY <= 0)
                return 0
            const travel = Math.max(0, root.height - height)
            const progress = Math.max(0, Math.min(1, root.contentY / root.maxContentY))
            return Math.round(travel * progress)
        }
        z: 10
        opacity: root.scrollable ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.animDuration } }
        visible: opacity > 0

        MouseArea {
            anchors.fill: parent
            anchors.margins: -Theme.scrollBarMargin
            property real startContentY: 0
            property real startY: 0

            onPressed: (mouse) => {
                startY = mapToItem(root, mouse.x, mouse.y).y
                startContentY = root.contentY
            }
            onPositionChanged: (mouse) => {
                if (!pressed || root.maxContentY <= 0)
                    return
                const travel = Math.max(1, root.height - scrollThumb.height)
                const y = mapToItem(root, mouse.x, mouse.y).y
                root.contentY = Math.max(0, Math.min(root.maxContentY,
                                                     startContentY
                                                     + (y - startY) * (root.maxContentY / travel)))
            }
        }
    }
}
