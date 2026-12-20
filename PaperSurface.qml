import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

PanelWindow {
  id: surface

  required property var modelData
  required property bool effectActive
  required property real strength
  required property int texture
  required property bool liftShadows
  required property int lamp
  required property int lampPosition

  readonly property var monitor: Hyprland.monitorFor(screen)
  readonly property var workspace: monitor?.activeWorkspace
  readonly property string specialName: monitor?.lastIpcObject?.specialWorkspace?.name ?? ""
  // Hyprland's workspace flag also includes maximized windows. Use each
  // visible workspace's actual window mode (1 is maximized; 2 and 3 are full).
  readonly property bool fullscreen: Hyprland.toplevels.values.some(window => {
    const desk = window.workspace
    if (!desk || (desk.id !== workspace?.id && desk.name !== specialName)) return false
    const client = window.lastIpcObject
    return client?.mapped === true && !client.hidden
      && (client.fullscreen >= 2 || client.fullscreenClient >= 2)
  })

  visible: effectActive && !!workspace && !fullscreen
  color: "transparent"
  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  mask: Region {}
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  WlrLayershell.namespace: "telchar-works-paper"

  ShaderEffect {
    anchors.fill: parent
    fragmentShader: Qt.resolvedUrl("paper.frag.qsb")

    readonly property vector2d pixelSize: Qt.vector2d(width * surface.devicePixelRatio, height * surface.devicePixelRatio)
    readonly property real strength: surface.strength
    readonly property int grainMode: surface.texture
    readonly property int lamp: surface.lamp
    readonly property int liftShadows: surface.liftShadows ? 1 : 0
    readonly property int lightBar: surface.lampPosition === 4 ? 1 : 0
    readonly property vector2d lampCenter: [
      Qt.vector2d(0.50, 0.34), Qt.vector2d(0.34, 0.50),
      Qt.vector2d(0.66, 0.50), Qt.vector2d(0.50, 0.66)
    ][surface.lampPosition] ?? Qt.vector2d(0.50, 0.34)
  }
}
