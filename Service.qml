import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons

Item {
  id: root

  readonly property string pluginId: "telchar-works.paper"
  property var settings: ({})
  property bool saveFailed: false

  readonly property bool effectOn: settings.effectOn === true
  readonly property int strength: [8, 16, 24].includes(settings.strength) ? settings.strength : 8
  property int previewStrength: 0
  readonly property int texture: [0, 1, 2].includes(settings.texture) ? settings.texture : 1
  readonly property string blendMode: ["theme", "shade", "lift"].includes(settings.blendMode)
    ? settings.blendMode
    : typeof settings.liftShadows === "boolean" ? (settings.liftShadows ? "lift" : "shade") : "theme"
  readonly property bool liftShadows: blendMode === "lift" || (blendMode === "theme" && themeProbe.dark)
  readonly property int lamp: [0, 1, 2].includes(settings.lamp) ? settings.lamp : 0
  readonly property int lampPosition: [0, 1, 2, 3, 4].includes(settings.lampPosition) ? settings.lampPosition : 0
  readonly property bool snoozing: snoozeTimer.running
  readonly property bool active: effectOn && !snoozing

  function setOption(key, value) {
    settings = Object.assign({}, settings, { [key]: value })
    saveFailed = false
    preferences.setText(JSON.stringify(settings) + "\n")
  }

  function setEffect(on) {
    snoozeTimer.stop()
    setOption("effectOn", on)
    return effectOn
  }

  function displayState(screenName) {
    if (!effectOn) return "off"
    if (snoozing) return "snoozed"
    const display = surfaces.instances.find(surface => surface.screen?.name === screenName)
    return display?.fullscreen ? "fullscreen" : display?.visible ? "on" : "waiting"
  }

  FileView {
    id: preferences
    path: Quickshell.env("HOME") + "/.config/omarchy/" + root.pluginId + ".json"
    blockLoading: true
    blockWrites: true
    atomicWrites: true
    printErrors: false
    onSaveFailed: {
      root.saveFailed = true
      console.warn("Paper: could not save preferences")
    }
  }

  Component.onCompleted: {
    try {
      const saved = JSON.parse(preferences.text() || "{}")
      if (Util.isPlainObject(saved)) settings = saved
    } catch (error) {
      console.warn("Paper: could not read preferences")
    }
    themeProbe.refresh()
  }

  // Omarchy updates the generation after publishing the new theme files.
  WatchedFile {
    path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme.generation"
    onTextChanged: themeProbe.refresh()
  }

  Process {
    id: themeProbe
    command: ["omarchy-theme-color", "mode"]
    property bool dark: false
    property bool pending: false

    function refresh() {
      if (running) pending = true
      else running = true
    }

    stdout: StdioCollector { id: themeOutput }
    onExited: function(exitCode) {
      const mode = themeOutput.text.trim()
      if (exitCode === 0 && (mode === "light" || mode === "dark")) dark = mode === "dark"
      if (pending) {
        pending = false
        Qt.callLater(refresh)
      }
    }
  }

  function toggleSnooze() {
    if (snoozing) snoozeTimer.stop()
    else if (effectOn) snoozeTimer.start()
    return snoozing
  }

  Timer {
    id: snoozeTimer
    interval: 5 * 60 * 1000
  }

  // Quickshell does not refresh window modes on fullscreen events.
  Connections {
    target: Hyprland
    function onRawEvent(event) {
      switch (event.name) {
      case "fullscreen":
        Hyprland.refreshToplevels()
        break
      case "activespecial":
      case "activespecialv2":
        Hyprland.refreshMonitors()
        break
      }
    }
  }

  Variants {
    id: surfaces
    model: Quickshell.screens

    PaperSurface {
      screen: modelData
      effectActive: root.active
      strength: (root.previewStrength || root.strength) / 64
      texture: root.texture
      liftShadows: root.liftShadows
      lamp: root.lamp
      lampPosition: root.lampPosition
    }
  }

  ShellIpc {
    target: root.pluginId
    function toggle(): string { return root.setEffect(!root.effectOn) ? "on" : "off" }
    function snooze(): string { return root.toggleSnooze() ? "snoozed" : "not snoozed" }
    function status(): string {
      return JSON.stringify({
        on: root.effectOn,
        snoozing: root.snoozing,
        strength: root.strength,
        texture: root.texture,
        blendMode: root.blendMode,
        liftShadows: root.liftShadows,
        lamp: root.lamp,
        lampPosition: root.lampPosition,
        saveFailed: root.saveFailed,
        displays: surfaces.instances.map(surface => ({
          name: surface.screen?.name,
          fullscreen: surface.fullscreen,
          active: surface.visible
        }))
      })
    }
  }
}
