import QtQuick

Rectangle {
    id: root
    property string text: ""
    property string icon: "" // "", "minus", "plus"
    property bool primary: false
    property bool danger: false
    property bool busy: false
    property bool enabled: true
    readonly property bool hovered: mouse.containsMouse
    readonly property bool pressed: mouse.pressed
    signal clicked()

    activeFocusOnTab: enabled
    readonly property bool hasIcon: icon.length > 0
    implicitWidth: hasIcon ? Theme.stepperButtonSize
                           : label.implicitWidth + Theme.buttonPadH * 2 + Theme.cardBorderWidth * 2
    implicitHeight: hasIcon ? Theme.stepperButtonSize
                            : label.implicitHeight + Theme.buttonPadV * 2 + Theme.cardBorderWidth * 2
    radius: Theme.pillRadius
    // Disabled buttons use the explicit #555 / #2A2A2A palette (F4) instead of
    // compounding the parent's dim opacity.
    color: !enabled
           ? "transparent"
           : primary
             ? (pressed ? Theme.primaryPressed : (hovered ? Theme.primaryHover : Theme.text))
             : (pressed ? Theme.pressedSurface : (hovered ? Theme.hoverSurface : "transparent"))
    border.width: Theme.cardBorderWidth
    border.color: !enabled
                  ? Theme.controlBorder
                  : primary
                    ? color
                    : (danger && hovered ? Theme.accent
                                         : (hovered ? Theme.toggleHoverBorder : Theme.controlBorder))

    Behavior on color { ColorAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }
    Behavior on border.color { ColorAnimation { duration: Theme.animDuration; easing.type: Easing.OutCubic } }

    FocusRing { active: root.activeFocus }

    Text {
        id: label
        anchors.centerIn: parent
        visible: !root.hasIcon && !root.busy
        text: root.text
        color: !root.enabled ? Theme.disabledText
                             : (root.primary ? Theme.selectedText
                                             : (root.danger && root.hovered ? Theme.accent : Theme.text))
        font.family: Theme.fontBody
        font.pixelSize: Theme.bodyFontSize
        lineHeightMode: Text.FixedHeight
        lineHeight: Theme.bodyLineHeight
    }

    // A2: short spinner state for Refresh.
    Canvas {
        id: spinner
        anchors.centerIn: parent
        visible: root.busy
        width: Theme.spinnerSize
        height: Theme.spinnerSize
        rotation: 0
        property color strokeColor: root.primary ? Theme.selectedText : Theme.text
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = strokeColor
            ctx.lineWidth = Theme.spinnerStroke
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.arc(width / 2, height / 2, width / 2 - 2, -Math.PI / 2, Math.PI * 0.9)
            ctx.stroke()
        }
        RotationAnimation on rotation {
            from: 0
            to: 360
            duration: Theme.spinnerRotationMs
            loops: Animation.Infinite
            running: root.busy
        }
    }

    Canvas {
        id: iconCanvas
        anchors.centerIn: parent
        visible: root.hasIcon
        width: Theme.stepperIconSize
        height: Theme.stepperIconSize
        property color strokeColor: !root.enabled ? Theme.disabledText
                                                  : (root.primary ? Theme.selectedText : Theme.text)
        onStrokeColorChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = strokeColor
            ctx.lineWidth = Theme.stepperIconStroke
            ctx.lineCap = "round"
            const mid = width / 2
            const edge = Theme.stepperIconStroke / 2 + 0.5
            ctx.beginPath()
            if (root.icon === "minus" || root.icon === "plus") {
                ctx.moveTo(edge, mid)
                ctx.lineTo(width - edge, mid)
            }
            if (root.icon === "plus") {
                ctx.moveTo(mid, edge)
                ctx.lineTo(mid, height - edge)
            }
            ctx.stroke()
        }
    }

    Keys.onSpacePressed: (event) => {
        if (root.enabled) {
            root.clicked()
            event.accepted = true
        }
    }
    Keys.onReturnPressed: (event) => {
        if (root.enabled) {
            root.clicked()
            event.accepted = true
        }
    }
    Keys.onEnterPressed: (event) => {
        if (root.enabled) {
            root.clicked()
            event.accepted = true
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
