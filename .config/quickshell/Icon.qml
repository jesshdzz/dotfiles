// Iconos de línea, todos del mismo trazo (dibujados sobre 24×24)
import QtQuick
import QtQuick.Shapes

Item {
    id: root
    property string name
    property string path: paths[name] ?? ""
    property color color: Theme.fg
    property real size: 17
    implicitWidth: size
    implicitHeight: size

    readonly property var paths: ({
        arch: "M12 3.5 4 20.5c2.500-1.700 4.500-2.500 5.700-2.700-.3-2.300.8-4.300 2.300-4.300s2.600 2 2.300 4.300c1.200.2 3.200 1 5.700 2.700z",
        left: "M15 5.500 8.500 12l6.500 6.500",
        cpu: "M7 7h10v10H7zM10 3.500V7M14 3.500V7M10 17v3.500M14 17v3.500M3.500 10H7M3.500 14H7M17 10h3.500M17 14h3.500",
        camera: "M4 8h3.500L9 5.500h6L16.500 8H20v11H4zM8.700 13a3.300 3.300 0 1 0 6.600 0a3.300 3.300 0 1 0-6.600 0",
        saver: "M4.500 17a8.500 8.500 0 1 1 15 0M12 14 8 9.500",
        balanced: "M4.500 17a8.500 8.500 0 1 1 15 0M12 14V8",
        performance: "M4.500 17a8.500 8.500 0 1 1 15 0M12 14l3.500-5",
        sun: "M8.200 12a3.800 3.800 0 1 0 7.600 0a3.800 3.800 0 1 0-7.600 0M12 3v2M12 19v2M3 12h2M19 12h2M5.600 5.600 7 7M17 17l1.400 1.400M5.600 18.400 7 17M17 7l1.400-1.400",
        moon: "M19.500 14.500A8 8 0 0 1 9.500 4.500a8 8 0 1 0 10 10z",
        cloud: "M7.500 18.500a4 4 0 0 1-.4-8 5.500 5.500 0 0 1 10.500 1.200 3.500 3.500 0 0 1-.6 6.800z",
        rain: "M7.500 15.500a4 4 0 0 1-.4-8 5.500 5.500 0 0 1 10.500 1.200 3.500 3.500 0 0 1-.6 6.800M9 15l-1 4M13 15l-1 4M17 15l-1 4",
        storm: "M7.500 15.500a4 4 0 0 1-.4-8 5.500 5.500 0 0 1 10.500 1.200 3.500 3.500 0 0 1-.6 6.800M13 12l-2.500 4h3L11 20.500",
        snow: "M12 3.500v17M4.600 7.700l14.800 8.600M19.400 7.700 4.600 16.300",
        fog: "M4 8h16M6 12h12M4 16h16",
        volume: "M4 9.500v5h3.500L12 18.500v-13L7.500 9.500zM15.500 9a4.300 4.300 0 0 1 0 6M18.300 6.500a8 8 0 0 1 0 11",
        quiet: "M4 9.500v5h3.500L12 18.500v-13L7.500 9.500zM15.500 9a4.300 4.300 0 0 1 0 6",
        muted: "M4 9.500v5h3.500L12 18.500v-13L7.500 9.500zM16 9.500l5 5M21 9.500l-5 5",
        wifi: "M2.500 9.500a14 14 0 0 1 19 0M6 13.300a9 9 0 0 1 12 0M9.400 17a4 4 0 0 1 5.200 0",
        wifi2: "M6 13.300a9 9 0 0 1 12 0M9.400 17a4 4 0 0 1 5.200 0",
        wifi1: "M9.400 17a4 4 0 0 1 5.200 0",
        offline: "M2.500 9.500a14 14 0 0 1 19 0M6 13.300a9 9 0 0 1 12 0M9.400 17a4 4 0 0 1 5.200 0M4 4l16 16",
        wired: "M9 4h6v5H9zM12 9v4M6 13h12M6 13v3M18 13v3M4 16h4v4H4zM16 16h4v4h-4z",
        bluetooth: "m7 8 10 8-5 4.500v-17L17 8 7 16",
        bell: "M6 16.500V11a6 6 0 0 1 12 0v5.500l1.500 1.500h-15zM10.500 20.500h3",
        silent: "M6 16.500V11a6 6 0 0 1 12 0v5.500l1.500 1.500h-15zM10.500 20.500h3M4 4l16 16",
        battery: "M5 7.500h11.500a2.500 2.500 0 0 1 2.500 2.500v4a2.500 2.500 0 0 1-2.500 2.500H5a2.500 2.500 0 0 1-2.500-2.500v-4A2.500 2.500 0 0 1 5 7.500zM21.500 11v2",
        power: "M12 3.500v8M7 6.500a8 8 0 1 0 10 0",
        cup: "M5 9.500h11.500V14a5 5 0 0 1-5 5H10a5 5 0 0 1-5-5zM16.500 11H18a2.300 2.300 0 0 1 0 4.600h-1.800M8.500 4v2.500M12.500 4v2.500",
        play: "M8 5.500v13l10.500-6.500z"
    })

    Shape {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.7
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.path }
        }
    }
}
