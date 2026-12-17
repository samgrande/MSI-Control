pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    property var items: []
    property int currentIndex: 0
    property bool enabled: true
    // The reference wraps a segment onto a second line instead of widening the
    // row, so wrapping is the default; controls that must stay on one line opt
    // out and shrink their label instead.
    property bool allowWrap: true
    // K1: controls that must stay on one line can pin their horizontal padding
    // and size themselves to their content.
    property int horizontalPadding: Theme.segItemPadH
    // K1: segments keep their content width instead of sharing the row equally.
    property bool contentSized: false
    // B1: disabled rows render the current choice as muted text in a 1px
    // #333 outline instead of a filled pill.
    property bool disabledOutline: false
    // K3: keep the selected pill white even while the control is disabled.
    property bool preserveSelection: false
    signal activated(int index)

    readonly property Item activePill: currentIndex >= 0 && currentIndex < pillRepeater.count
                                       ? pillRepeater.itemAt(currentIndex)
                                       : null
    // Indicator geometry uses a clamped index so an unknown backend value
    // (for example userMode 4) cannot make the pill fly in from off-screen.
    readonly property int indicatorIndex: items.length > 0
                                           ? Math.max(0, Math.min(items.length - 1,
                                                                  currentIndex))
                                           : 0

    // CSS `flex: 1` gives every segment an equal share of the row, but a
    // segment never shrinks below its longest word (`min-width: auto`).
    property var shares: []

    // Responsive state, refreshed in refresh().
    property int fontTier: Theme.bodyFontSize
    property int itemPadH: Theme.segItemPadH
    property bool gridMode: false
    // Set while the control is being resized so the indicator doesn't animate
    // behind the layout.
    property bool resizing: false
    // Reentrancy guard: changing pillLines changes implicitHeight, which can
    // re-enter the layout while refresh() is still running.
    property bool refreshing: false

    // CSS wraps a segment onto extra lines instead of overflowing it, which
    // makes the control taller.
    property int pillLines: 1
    readonly property int pillHeight: Theme.segItemPadV * 2
                                      + pillLines * Theme.bodyLineHeight
    readonly property int rowCount: gridMode ? Math.ceil(items.length / 2) : 1
    readonly property int cellColumns: gridMode ? Math.min(2, items.length) : items.length

    activeFocusOnTab: enabled && items.length > 0

    FontMetrics {
        id: metricsRegular
        font.family: Theme.fontBodyMedium
        font.weight: Font.Medium
        font.pixelSize: Theme.bodyFontSize
    }

    FontMetrics {
        id: metricsCompact
        font.family: Theme.fontBodyMedium
        font.weight: Font.Medium
        font.pixelSize: Theme.segCompactFontSize
    }

    function metricsFor(size) {
        return size >= Theme.bodyFontSize ? metricsRegular : metricsCompact
    }

    function compactPadH() {
        return horizontalPadding === Theme.segItemPadH ? Theme.segCompactItemPadH
                                                       : horizontalPadding
    }

    function padHFor(size) {
        return size >= Theme.bodyFontSize ? horizontalPadding : compactPadH()
    }

    function contentWidth(text, size, padH) {
        return Math.ceil(metricsFor(size).advanceWidth(text)) + padH * 2
    }

    function minContentWidth(text, size, padH) {
        const words = text.split(" ")
        let widest = 0
        for (let i = 0; i < words.length; ++i)
            widest = Math.max(widest, Math.ceil(metricsFor(size).advanceWidth(words[i])))
        return widest + padH * 2
    }

    function naturalWidth(size, padH) {
        let total = 0
        for (let i = 0; i < items.length; ++i)
            total += contentWidth(items[i], size, padH)
        total += Theme.segGap * Math.max(0, items.length - 1)
        return total + 2 * (Theme.segPad + Theme.cardBorderWidth)
    }

    function computeShares(size, padH) {
        // Reading the family keeps this binding in sync with the lazy font load.
        if (Theme.fontBodyMedium.length === 0 || items.length === 0)
            return []

        // Read `width` directly: a helper property would still hold the
        // previous value while the width-change handler runs.
        const rowWidth = Math.max(0, width - 2 * (Theme.segPad + Theme.cardBorderWidth))
        const count = items.length
        const sizes = []
        const frozen = []
        let remaining = Math.max(0, rowWidth - Theme.segGap * (count - 1))
        let free = count

        for (let i = 0; i < count; ++i) {
            sizes.push(0)
            frozen.push(false)
        }

        // Freeze the overflowing segments at their minimum and share what is
        // left between the others, exactly like the CSS flex algorithm.
        let again = true
        while (again && free > 0) {
            again = false
            const share = remaining / free
            for (let i = 0; i < count; ++i) {
                if (frozen[i])
                    continue
                const minimum = minContentWidth(items[i], size, padH)
                if (minimum > share) {
                    frozen[i] = true
                    sizes[i] = minimum
                    remaining -= minimum
                    free -= 1
                    again = true
                }
            }
        }

        const share = free > 0 ? Math.max(0, remaining / free) : 0
        for (let i = 0; i < count; ++i) {
            if (!frozen[i])
                sizes[i] = share
        }
        return sizes
    }

    function wrapLineCount(text, maxWidth, size) {
        if (maxWidth <= 0)
            return 1
        const words = text.split(" ")
        let lines = 1
        let current = ""
        for (let i = 0; i < words.length; ++i) {
            const candidate = current.length > 0 ? current + " " + words[i] : words[i]
            if (current.length === 0 || metricsFor(size).advanceWidth(candidate) <= maxWidth) {
                current = candidate
            } else {
                lines += 1
                current = words[i]
            }
        }
        return lines
    }

    function countLines(size, padH) {
        let lines = 1
        for (let i = 0; i < shares.length; ++i)
            lines = Math.max(lines, wrapLineCount(items[i], shares[i] - padH * 2, size))
        return lines
    }

    // TextMetrics cannot be touched from inside a binding (it would re-enter
    // the very binding being evaluated), so the geometry is refreshed
    // explicitly whenever an input changes.
    function refresh() {
        if (refreshing)
            return
        refreshing = true
        if (items.length === 0 || Theme.fontBodyMedium.length === 0) {
            shares = []
            pillLines = 1
            refreshing = false
            return
        }

        let size = Theme.bodyFontSize
        let padH = horizontalPadding
        let grid = false

        if (contentSized) {
            if (width > 0 && width < naturalWidth(Theme.bodyFontSize, horizontalPadding)) {
                size = Theme.segCompactFontSize
                padH = compactPadH()
            }
            fontTier = size
            itemPadH = padH
            gridMode = false
            const widths = []
            for (let i = 0; i < items.length; ++i)
                widths.push(contentWidth(items[i], size, padH))
            shares = widths
            pillLines = 1
            refreshing = false
            return
        }

        // Keep the reference layout for as long as the labels fit the row.
        // Below that, step down to the compact label, and if even the longest
        // words no longer fit their share, fall back to a 2x2 grid. Controls
        // that allow wrapping use the taller, wrapped pill instead of
        // shrinking; controls that must not wrap shrink straight away.
        if (width > 0 && width < naturalWidth(Theme.bodyFontSize, horizontalPadding)) {
            const compactPad = compactPadH()
            const naturalCompact = naturalWidth(Theme.segCompactFontSize, compactPad)
            const minRegular = minTotalWidth(Theme.bodyFontSize, horizontalPadding)
            const minCompact = minTotalWidth(Theme.segCompactFontSize, compactPad)

            if (!allowWrap) {
                size = Theme.segCompactFontSize
                padH = compactPad
                grid = width < naturalCompact
            } else if (width < minRegular) {
                if (width >= minCompact) {
                    size = Theme.segCompactFontSize
                    padH = compactPad
                } else {
                    grid = true
                    size = Theme.segCompactFontSize
                    padH = compactPad
                }
            }
        }

        fontTier = size
        itemPadH = padH
        gridMode = grid

        if (grid) {
            shares = []
            pillLines = gridLines(size, padH)
            refreshing = false
            return
        }

        shares = computeShares(size, padH)
        pillLines = allowWrap ? countLines(size, padH) : 1
        refreshing = false
    }

    function minTotalWidth(size, padH) {
        let total = 0
        for (let i = 0; i < items.length; ++i)
            total += minContentWidth(items[i], size, padH)
        total += Theme.segGap * Math.max(0, items.length - 1)
        return total + 2 * (Theme.segPad + Theme.cardBorderWidth)
    }

    function gridLines(size, padH) {
        const cell = gridCellWidth()
        let lines = 1
        for (let i = 0; i < items.length; ++i)
            lines = Math.max(lines, wrapLineCount(items[i], cell - padH * 2, size))
        return lines
    }

    onWidthChanged: {
        // Don't animate the pill while the layout is being resized; it would
        // trail behind the segments and look detached.
        resizing = true
        resizeTimer.restart()
        refresh()
    }
    onItemsChanged: refresh()
    onAllowWrapChanged: refresh()
    onHorizontalPaddingChanged: refresh()
    onContentSizedChanged: refresh()
    Component.onCompleted: refresh()

    Timer {
        id: resizeTimer
        interval: Theme.animDuration * 2
        onTriggered: root.resizing = false
    }

    // Font metrics are only meaningful once the bundled fonts have loaded.
    Connections {
        target: Theme
        function onFontBodyMediumChanged() { root.refresh() }
    }

    function pillX(index) {
        let x = Theme.segPad + Theme.cardBorderWidth
        for (let i = 0; i < index && i < shares.length; ++i)
            x += shares[i] + Theme.segGap
        return x
    }

    function pillWidthAt(index) {
        return index < shares.length ? shares[index] : 0
    }

    function gridCellWidth() {
        const cols = Math.max(1, cellColumns)
        const inner = Math.max(0, width - 2 * (Theme.segPad + Theme.cardBorderWidth))
        return Math.max(0, (inner - (cols - 1) * Theme.segGap) / cols)
    }

    function pillY(index) {
        if (!gridMode)
            return Theme.segPad + Theme.cardBorderWidth
        return Theme.segPad + Theme.cardBorderWidth
               + Math.floor(index / Math.max(1, cellColumns)) * (pillHeight + Theme.segGap)
    }

    function pillPosX(index) {
        if (!gridMode)
            return pillX(index)
        return Theme.segPad + Theme.cardBorderWidth
               + (index % Math.max(1, cellColumns)) * (gridCellWidth() + Theme.segGap)
    }

    function pillPosWidth(index) {
        return gridMode ? gridCellWidth() : pillWidthAt(index)
    }

    radius: Theme.pillRadius
    color: Theme.bg
    border.width: Theme.cardBorderWidth
    border.color: Theme.segmentedBorder
    opacity: (enabled || disabledOutline || preserveSelection) ? 1 : Theme.dimOpacity

    implicitWidth: naturalWidth(Theme.bodyFontSize, horizontalPadding)
    implicitHeight: rowCount * pillHeight + Math.max(0, rowCount - 1) * Theme.segGap
                    + 2 * (Theme.segPad + Theme.cardBorderWidth)

    FocusRing { active: root.activeFocus }

    Rectangle {
        id: activeIndicator
        visible: root.activePill !== null && !root.disabledOutline
        x: root.pillPosX(root.indicatorIndex)
        y: root.pillY(root.indicatorIndex)
        width: root.pillPosWidth(root.indicatorIndex)
        height: root.pillHeight
        radius: Theme.pillRadius
        // G5: selected is always a white pill with black text; hover/press
        // must never make it look like an unselected hovered item.
        color: Theme.text
        z: 1

        Behavior on x { enabled: !root.resizing; NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
        Behavior on y { enabled: !root.resizing; NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
        Behavior on width { enabled: !root.resizing; NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
        Behavior on height { enabled: !root.resizing; NumberAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: Theme.animDuration } }
    }

    Repeater {
        id: pillRepeater
        model: root.items
        delegate: Rectangle {
            id: pill
            required property int index
            required property string modelData
            readonly property bool isActive: index === root.currentIndex
            readonly property bool hovered: pillMouse.containsMouse
            readonly property bool pressed: pillMouse.pressed

            x: root.pillPosX(index)
            y: root.pillY(index)
            width: root.pillPosWidth(index)
            height: root.pillHeight
            z: 2

            radius: Theme.pillRadius
            color: isActive
                   ? "transparent"
                   : (pressed && root.enabled
                      ? Theme.pressedSurface
                      : (hovered && root.enabled ? Theme.hoverSurface : "transparent"))
            border.width: root.disabledOutline && isActive ? 1 : 0
            border.color: Theme.disabledOutlineColor

            Behavior on color { ColorAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }

            Text {
                id: pillLabel
                anchors.centerIn: parent
                width: Math.max(0, pill.width - root.itemPadH * 2)
                text: pill.modelData
                horizontalAlignment: Text.AlignHCenter
                wrapMode: root.allowWrap || root.gridMode ? Text.WordWrap : Text.NoWrap
                elide: root.allowWrap || root.gridMode || root.contentSized ? Text.ElideNone
                                                                             : Text.ElideRight
                color: {
                    if (root.disabledOutline)
                        return pill.isActive ? Theme.muted : Theme.disabledText
                    if (pill.isActive)
                        return Theme.selectedText
                    if (!root.enabled)
                        return Theme.disabledText
                    return pill.hovered ? Theme.text : Theme.muted
                }
                font.family: pill.isActive ? Theme.fontBodyMedium : Theme.fontBody
                font.weight: pill.isActive ? Font.Medium : Font.Normal
                font.pixelSize: root.fontTier
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.bodyLineHeight

                Behavior on color { ColorAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
            }

            MouseArea {
                id: pillMouse
                anchors.fill: parent
                hoverEnabled: true
                enabled: root.enabled
                cursorShape: Qt.PointingHandCursor
                onClicked: root.activated(pill.index)
            }
        }
    }

    Keys.onLeftPressed: (event) => {
        if (root.enabled && root.items.length > 0) {
            const next = root.currentIndex >= 0
                         ? (root.currentIndex - 1 + root.items.length) % root.items.length
                         : 0
            root.activated(next)
            event.accepted = true
        }
    }
    Keys.onRightPressed: (event) => {
        if (root.enabled && root.items.length > 0) {
            const next = root.currentIndex >= 0
                         ? (root.currentIndex + 1) % root.items.length
                         : 0
            root.activated(next)
            event.accepted = true
        }
    }
}
