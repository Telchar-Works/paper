import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root

  moduleName: "telchar-works.paper"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight
  property bool opened: false
  readonly property var paper: bar?.shell?.serviceFor?.(moduleName)
  readonly property string screenName: root.QsWindow.window?.screen?.name ?? ""
  readonly property string statusKey: paper?.displayState(screenName) ?? "off"
  readonly property string grainIcon: "󰵼"

  function toggleEffect() { paper?.setEffect(!paper.effectOn) }

  function open() { if (!underFullscreen) opened = true }
  function close() { opened = false }
  function toggle() {
    if (opened) close()
    else open()
  }
  onUnderFullscreenChanged: if (underFullscreen) close()

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.statusKey === "on" || root.statusKey === "off" ? root.grainIcon : "󰏦"
    dimmed: root.statusKey === "off"
    tooltipText: strings.t("tooltip").arg(strings.t(root.statusKey))
    Accessible.name: strings.t("title")
    Accessible.role: Accessible.Button
    Accessible.onPressAction: root.toggle()
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.LeftButton) root.toggle()
      if (mouseButton === Qt.RightButton) root.toggleEffect()
    }
  }

  component Label: Text {
    textFormat: Text.PlainText
    wrapMode: Text.Wrap
    color: Commons.Color.popups.text
    font.family: Style.font.family
    font.pixelSize: Style.font.body
  }

  component SettingLabel: PanelSectionHeader {
    font.capitalization: Font.AllUppercase
    foreground: Commons.Color.popups.text
    fontFamily: root.bar?.fontFamily || Style.font.family
  }

  component RadioRow: Column {
    id: group
    required property string label
    required property var options
    required property int selectedIndex
    property string detail: ""
    signal picked(int index)
    width: parent.width
    spacing: Style.space(10)

    RowLayout {
      width: parent.width
      SettingLabel { Layout.fillWidth: true; text: group.label }
      SettingLabel { visible: group.detail !== ""; text: group.detail }
    }
    RowLayout {
      width: parent.width
      spacing: Style.space(6)
      Repeater {
        model: group.options
        Button {
          required property string modelData
          required property int index
          readonly property bool chosen: index === group.selectedIndex
          Layout.fillWidth: true
          Layout.preferredWidth: 1
          Layout.minimumWidth: 0
          text: strings.t(modelData)
          enabled: !!root.paper
          focusable: true
          bordered: true
          active: chosen
          foreground: Commons.Color.popups.text
          fontFamily: root.bar?.fontFamily || Style.font.family
          fontSize: Style.font.bodySmall
          verticalPadding: Style.spacing.controlPaddingY + Style.space(2)
          Accessible.name: text
          Accessible.role: Accessible.RadioButton
          Accessible.checked: chosen
          Accessible.onPressAction: clicked()
          onClicked: group.picked(index)
        }
      }
    }
  }

  KeyboardPanel {
    id: panel
    anchorItem: button
    bar: root.bar
    owner: root
    open: root.opened
    focusTarget: loadedContent?.powerToggle ?? null
    contentWidth: fittedContentWidth(Style.space(420))
    contentHeight: fittedContentHeight(loadedContentHeight)

    content: Column {
      property alias powerToggle: power
      width: parent.width
      spacing: Style.space(12)
      Keys.onEscapePressed: root.close()

      RowLayout {
        width: parent.width
        spacing: Style.space(8)
        PanelHero {
          Layout.fillWidth: true
          title: strings.t("title").toLocaleUpperCase()
          meta: strings.t(root.statusKey)
          foreground: Commons.Color.popups.text
          iconComponent: Text {
            textFormat: Text.PlainText
            text: root.grainIcon
            color: Commons.Color.popups.text
            font.family: Style.font.family
            font.pixelSize: Style.font.display
          }
        }
        ToggleSwitch {
          id: power
          checked: root.paper?.effectOn ?? false
          enabled: !!root.paper
          foreground: Commons.Color.popups.text
          activeFocusOnTab: true
          hasCursor: activeFocus
          Accessible.name: strings.t("title")
          Accessible.description: strings.t(root.statusKey)
          Accessible.role: Accessible.CheckBox
          Accessible.checked: checked
          Accessible.onPressAction: toggled()
          Keys.onSpacePressed: toggled()
          Keys.onReturnPressed: toggled()
          Keys.onEnterPressed: toggled()
          onToggled: root.toggleEffect()
        }
      }
      Button {
        anchors.right: parent.right
        visible: root.paper?.effectOn ?? false
        text: strings.t(root.paper?.snoozing ? "resume" : "snooze")
        focusable: true
        verticalPadding: Style.space(3)
        foreground: Commons.Color.popups.text
        Accessible.name: text
        Accessible.role: Accessible.Button
        Accessible.onPressAction: clicked()
        onClicked: root.paper.toggleSnooze()
      }
      Label {
        width: parent.width
        visible: root.paper?.saveFailed ?? false
        text: strings.t("saveFailed")
      }

      PanelSeparator { foreground: Commons.Color.popups.text }
      Column {
        width: parent.width
        spacing: Style.space(10)
        RowLayout {
          width: parent.width
          SettingLabel { Layout.fillWidth: true; text: strings.t("strength") }
          SettingLabel { text: strengthSlider.strengthLabel }
        }
        PanelSlider {
          id: strengthSlider
          width: parent.width
          bar: root.bar
          enabled: !!root.paper
          activeFocusOnTab: true
          minimum: 0
          maximum: 2
          step: 1
          integer: true
          tickCount: 3
          value: (root.paper?.strength ?? 8) / 8 - 1
          readonly property string strengthLabel: strings.t(["gentle", "medium", "strong"][Math.round(liveValue)])
          function saveLevel(level) {
            const clamped = Math.max(minimum, Math.min(maximum, level))
            if (clamped !== value) root.paper?.setOption("strength", (clamped + 1) * 8)
          }
          Accessible.name: strings.t("strength")
          Accessible.description: strengthLabel
          Accessible.role: Accessible.Slider
          Accessible.onIncreaseAction: saveLevel(value + 1)
          Accessible.onDecreaseAction: saveLevel(value - 1)
          Keys.onLeftPressed: saveLevel(value + (mirrored ? 1 : -1))
          Keys.onRightPressed: saveLevel(value + (mirrored ? -1 : 1))
          Keys.onUpPressed: saveLevel(value + 1)
          Keys.onDownPressed: saveLevel(value - 1)
          onReleased: level => saveLevel(level)
          Binding {
            target: root.paper
            property: "previewStrength"
            when: root.opened && strengthSlider.dragging && !!root.paper
            value: (strengthSlider.liveValue + 1) * 8
          }
          CursorSurface {
            anchors.fill: parent
            z: -1
            hasCursor: strengthSlider.activeFocus
            foreground: Commons.Color.popups.text
          }
        }
      }
      RadioRow {
        label: strings.t("texture")
        options: ["smooth", "fine", "fiber"]
        selectedIndex: root.paper?.texture ?? 1
        onPicked: index => root.paper?.setOption("texture", index)
      }
      RadioRow {
        readonly property var modes: ["theme", "shade", "lift"]
        label: strings.t("blend")
        options: ["followTheme", "shade", "lift"]
        selectedIndex: modes.indexOf(root.paper?.blendMode ?? "theme")
        detail: selectedIndex === 0 ? strings.t(root.paper?.liftShadows ? "lift" : "shade") : ""
        onPicked: index => root.paper?.setOption("blendMode", modes[index])
      }
      PanelSeparator { foreground: Commons.Color.popups.text }
      RadioRow {
        label: strings.t("lamp")
        options: ["off", "soft", "amber"]
        selectedIndex: root.paper?.lamp ?? 0
        onPicked: index => root.paper?.setOption("lamp", index)
      }
      RowLayout {
        width: parent.width
        spacing: Style.space(12)
        visible: (root.paper?.lamp ?? 0) !== 0
        SettingLabel { Layout.fillWidth: true; text: strings.t("lampPosition") }
        Dropdown {
          Layout.preferredWidth: parent.width * 0.65
          label: strings.t("lampPosition")
          showLabel: false
          value: String(root.paper?.lampPosition ?? 0)
          options: ["top", "left", "right", "bottom", "lightBar"].map((key, index) => ({ value: index, label: strings.t(key) }))
          onChanged: value => root.paper?.setOption("lampPosition", Number(value))
        }
      }
    }
  }
}
