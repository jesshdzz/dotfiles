// Valor grande y su historia en una línea
import QtQuick
import QtQuick.Shapes

Item {
    id: root
    property string value
    property string label
    property string note
    property var history: []
    property real peak: 100           // valor que toca el borde de arriba
    signal clicked
    implicitHeight: 100
    readonly property var points: {
        const n = SystemInfo.samples, first = n - history.length
        return history.map((v, i) => Qt.point((first + i) * width / (n - 1), 38 - 36 * Math.min(1, v / Math.max(peak, 0.001))))
    }

    Row {
        spacing: 6
        Label { id: number; text: root.value; font.pixelSize: 18 }
        Label { text: root.label; color: Theme.dim; font.weight: Font.Normal; anchors.baseline: number.baseline }
    }
    Shape {
        y: 32; width: parent.width; height: 40
        visible: root.points.length > 1
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1; fillColor: Qt.alpha(Theme.pop, 0.18)
            PathPolyline { path: root.points.length > 1 ? [Qt.point(root.points[0].x, 40), ...root.points, Qt.point(root.width, 40), Qt.point(root.points[0].x, 40)] : [] }
        }
        ShapePath {
            strokeWidth: 2; strokeColor: Theme.pop; fillColor: "transparent"; joinStyle: ShapePath.RoundJoin; capStyle: ShapePath.RoundCap
            PathPolyline { path: root.points }
        }
    }
    Label { y: 78; text: root.note; color: Theme.dim; font.weight: Font.Normal; font.pixelSize: 13; width: parent.width; elide: Text.ElideRight }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
