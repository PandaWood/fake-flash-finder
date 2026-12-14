// SPDX-License-Identifier: GPL-3.0-or-later
// Tintable line icon drawn from a 24x24 SVG path, so it stays crisp at any
// scale and follows the theme's colors.
import QtQuick
import QtQuick.Shapes

Item {
    id: root

    property string name: ""
    property color color: Theme.text
    // In design units; drawn at Theme.px(size) so icons grow with the text.
    property int size: 20
    property real strokeWidth: 1.8
    readonly property int drawnSize: Theme.px(size)

    implicitWidth: drawnSize
    implicitHeight: drawnSize

    readonly property var paths: ({
        "usb": "M7 10h10v9.5a2.5 2.5 0 0 1-2.5 2.5h-5A2.5 2.5 0 0 1 7 19.5z M9 10V3h6v7 M11 6v1 M13 6v1",
        "sd": "M8 2.5h7l4.5 4.5v12.5a2 2 0 0 1-2 2h-9.5a2 2 0 0 1-2-2v-15a2 2 0 0 1 2-2z M9.5 6v3 M12.5 6v3 M15.5 7.5v1.5",
        "check": "M5 12.5l4.5 4.5L19 7.5",
        "x": "M6.5 6.5l11 11 M17.5 6.5l-11 11",
        "alert": "M12 3.5L2.8 19.5h18.4z M12 9.5v4.5 M12 16.8v0.2",
        "info": "M12 2.5a9.5 9.5 0 1 0 0.01 0z M12 11v6 M12 7.5v0.2",
        "help": "M12 2.5a9.5 9.5 0 1 0 0.01 0z M9.4 9.3a2.7 2.7 0 1 1 3.8 2.5c-0.7 0.3-1.2 1-1.2 1.8v0.6 M12 17.2v0.2",
        "refresh": "M19.5 12a7.5 7.5 0 1 1-2.2-5.3 M19.5 4.5v4.5H15",
        "back": "M14.5 5.5L8 12l6.5 6.5",
        "forward": "M9.5 5.5L16 12l-6.5 6.5",
        "chevronDown": "M6 9.5l6 6 6-6",
        "chevronUp": "M6 14.5l6-6 6 6",
        "shieldAlert": "M12 2.8l7.5 2.8v6c0 4.6-3.2 8-7.5 9.6-4.3-1.6-7.5-5-7.5-9.6v-6z M12 8v4.5 M12 15.6v0.2",
        "bolt": "M13.5 2.5L5 13.5h6.5l-1 8 8.5-11h-6.5z",
        "shield": "M12 2.8l7.5 2.8v6c0 4.6-3.2 8-7.5 9.6-4.3-1.6-7.5-5-7.5-9.6v-6z M8.8 12l2.3 2.3 4.2-4.4",
        "copy": "M9 9h10.5v10.5H9z M5.5 15H4.5V4.5H15v1",
        "tool": "M14.7 6.3a4 4 0 0 0 5 5l-8.9 8.9a2 2 0 0 1-2.9-2.9z M14.7 6.3a4 4 0 0 1 5-3.3l-2.6 2.6 0.4 2.3 2.3 0.4 2.6-2.6a4 4 0 0 1-3.3 5",
        "terminal": "M3.5 5h17v14h-17z M7 9.5l2.8 2.5L7 14.5 M12.5 14.5h4.5",
        "lock": "M6 10.5h12v10H6z M8.5 10.5V7.5a3.5 3.5 0 0 1 7 0v3",
        "drive": "M3.5 13.5l2.6-7.2a2 2 0 0 1 1.9-1.3h8a2 2 0 0 1 1.9 1.3l2.6 7.2 M3.5 13.5h17v5a1.5 1.5 0 0 1-1.5 1.5H5a1.5 1.5 0 0 1-1.5-1.5z M16.5 17h0.2",
        "stop": "M7 7h10v10H7z",
        "clock": "M12 2.5a9.5 9.5 0 1 0 0.01 0z M12 7v5l3.2 2"
    })

    // Drawn at its real size and smoothed by multisampling. (The curve renderer
    // leaves stray copies behind inside clipped scroll areas.)
    Shape {
        id: shape
        readonly property real factor: root.drawnSize / 24
        width: root.drawnSize
        height: root.drawnSize
        layer.enabled: true
        layer.samples: 4
        layer.smooth: true

        ShapePath {
            scale: Qt.size(shape.factor, shape.factor)
            strokeColor: root.color
            strokeWidth: root.strokeWidth * shape.factor
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.paths[root.name] ?? "" }
        }
    }
}
