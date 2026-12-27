// SPDX-FileCopyrightText: 2021 Felipe Kinoshita <kinofhek@gmail.com>
// SPDX-FileCopyrightText: 2023 Michael Lang <criticaltemp@protonmail.com>
// SPDX-FileCopyrightText: 2025 Devin Lin <devin@kde.org>
// SPDX-FileCopyrightText: 2026 Kwi contributors
// SPDX-License-Identifier: LGPL-2.0-or-later

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.ki18n
import org.kde.kirigami as Kirigami
import org.kde.kwi

Controls.TabButton {
    id: control

    required property int index
    required property TerminalTab tab
    readonly property TerminalSession session: tab?.currentSession ?? null
    readonly property string title: tab?.title ?? ""
    readonly property string statusIcon: tab?.iconName ?? ""
    property real outerPadding: 0
    property int tabPosition: Controls.TabBar.Header
    property bool showStatusIcons: true
    property bool draggable: false
    property bool dragging: false
    readonly property bool dragGestureActive: tabDrag.active
    readonly property string monitoringDescription: !session ? "" : session.monitorActivity && session.monitorSilence ? KI18n.i18nc("@info:tooltip", "Monitoring activity and silence") : session.monitorActivity ? KI18n.i18nc("@info:tooltip", "Monitoring activity") : session.monitorSilence ? KI18n.i18nc("@info:tooltip", "Monitoring silence") : ""
    readonly property string progressDescription: tab?.statusDescription ?? ""

    signal closeRequested
    signal contextRequested
    signal renameRequested
    signal dragRequested(point hotSpot, point scenePosition)
    signal dragMoved(point scenePosition)
    signal dragReleased(bool accepted)
    signal navigationRequested(int key)

    objectName: "terminalTab" + index

    // Avoid painting the title twice with qqc2-desktop-style.
    // HACK: Union's QWidget style skips tab frames with empty native text.
    // Keep one space until it paints frames without native text or icons.
    text: " "
    leftPadding: Kirigami.Units.smallSpacing * 2
    rightPadding: leftPadding
    topPadding: Kirigami.Units.smallSpacing
    bottomPadding: Kirigami.Units.smallSpacing
    // HACK: Desktop's tab background uses anchors instead of control insets.
    background.anchors.topMargin: topInset
    background.anchors.bottomMargin: bottomInset
    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset, implicitContentWidth + leftPadding + rightPadding)
    // Reserve progress space even when hidden to keep the tab height stable.
    implicitHeight: Math.max(implicitBackgroundHeight, implicitContentHeight + topPadding + bottomPadding, titleLabel.implicitHeight + 2 * (progress.height + progress.frameMargin) + Kirigami.Units.smallSpacing / 2) + outerPadding
    Accessible.role: Accessible.PageTab
    Accessible.name: tab?.attention ? KI18n.i18nc("@info:accessibility", "%1, needs attention", title) : tab?.hasUnreadOutput ? KI18n.i18nc("@info:accessibility", "%1, new output", title) : title
    Accessible.description: statusToolTip.description
    Accessible.selected: checked

    // The desktop style delegates to QMacStyle on macOS, whose segmented
    // buttons do not join the terminal frame. Keep the Linux desktop tab
    // silhouette instead, using the same live Kirigami palette.
    Component.onCompleted: {
        if (Qt.platform.os === "osx")
            background = desktopTabBackground.createObject(control);
    }

    Component {
        id: desktopTabBackground

        Rectangle {
            implicitWidth: Kirigami.Units.gridUnit * 8
            implicitHeight: Kirigami.Units.gridUnit * 2
            Kirigami.Theme.colorSet: Kirigami.Theme.Window
            Kirigami.Theme.inherit: false

            readonly property bool footer: control.tabPosition === Controls.TabBar.Footer
            readonly property real cornerRadius: Kirigami.Units.smallSpacing

            topLeftRadius: footer ? 0 : cornerRadius
            topRightRadius: footer ? 0 : cornerRadius
            bottomLeftRadius: footer ? cornerRadius : 0
            bottomRightRadius: footer ? cornerRadius : 0
            color: control.checked ? Kirigami.Theme.backgroundColor : Qt.tint(Kirigami.Theme.backgroundColor, Qt.alpha(control.hovered ? Kirigami.Theme.hoverColor : Kirigami.Theme.textColor, control.hovered ? 0.12 : 0.06))
            border.width: control.checked ? 1 : 0
            border.color: control.visualFocus ? Kirigami.Theme.focusColor : Qt.alpha(Kirigami.Theme.textColor, 0.25)

            // Open the selected tab toward the terminal, just like the
            // toolbar separator's selected-tab gap, including bottom tabs.
            Rectangle {
                visible: control.checked
                x: 1
                y: parent.footer ? 0 : parent.height - height
                width: parent.width - 2
                height: 1
                color: parent.color
            }
        }
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Left || event.key === Qt.Key_Right || event.key === Qt.Key_Home || event.key === Qt.Key_End) {
            control.navigationRequested(event.key);
            event.accepted = true;
        }
    }

    contentItem: Item {
        implicitWidth: tabContents.implicitWidth
        implicitHeight: tabContents.implicitHeight

        RowLayout {
            id: tabContents

            y: control.topInset
            width: parent.width
            height: control.height - control.topInset - control.bottomInset - control.topPadding - control.bottomPadding
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                objectName: "terminalTabIcon" + control.index
                visible: control.showStatusIcons && control.statusIcon.length > 0
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
                source: control.statusIcon
                Kirigami.Theme.textColor: titleLabel.color
            }

            Controls.Label {
                id: titleLabel

                objectName: "terminalTabLabel" + control.index
                Layout.fillWidth: true
                text: control.title
                font: control.font
                textFormat: Text.PlainText
                elide: Text.ElideRight

                states: State {
                    when: control.tab?.hasUnreadOutput ?? false
                    PropertyChanges {
                        // HACK: Use a 50/50 blend of normal and active text colors. This works
                        // around many (especially light) color schemes not providing pleasing
                        // contrast between `activeTextColor` and the background. It's not great
                        // to let the color schemes get away with this, but it's pragmatic for
                        // now. On the back of Union theming, we may revisit tab button theming
                        // later on and perhaps move toward background effects.
                        titleLabel.color: Qt.tint(titleLabel.Kirigami.Theme.textColor, Qt.alpha(titleLabel.Kirigami.Theme.activeTextColor, 0.5))
                    }
                }
            }

            TabCloseButton {
                id: closeButton

                objectName: "closeTerminalTab" + control.index
                Kirigami.MnemonicData.enabled: false

                readonly property string closeLabel: KI18n.i18nc("@action:button", "Close %1", control.title)

                Layout.alignment: Qt.AlignVCenter
                selected: control.checked
                // Match QTabBar by leaving keyboard access to the Close Tab action.
                focusPolicy: Qt.NoFocus

                // A terminal title's ampersands must not create Qt button shortcuts.
                text: closeLabel.replace(/&/g, "&&")
                Accessible.name: closeLabel
                onClicked: control.closeRequested()

                Controls.ToolTip.text: TextFormatting.plainTextToHtml(closeLabel)
                Controls.ToolTip.visible: hovered
                Controls.ToolTip.delay: Kirigami.Units.toolTipDelay
            }
        }
    }

    SessionProgress {
        id: progress

        readonly property real frameMargin: 2

        objectName: "terminalTabProgress" + control.index
        y: control.Controls.TabBar.position === Controls.TabBar.Footer ? frameMargin : control.height - height - frameMargin
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: control.leftPadding
        anchors.rightMargin: control.rightPadding
        height: Kirigami.Units.smallSpacing
        session: control.tab?.statusSession ?? null
        Accessible.name: control.title
    }

    DragHandler {
        id: tabDrag

        target: null
        enabled: control.draggable
        acceptedButtons: Qt.LeftButton
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

        onActiveChanged: {
            if (active && !closeButton.contains(closeButton.mapFromItem(control, centroid.pressPosition)))
                control.dragRequested(centroid.pressPosition, centroid.scenePosition);
        }

        onCentroidChanged: {
            if (active)
                control.dragMoved(centroid.scenePosition);
        }

        onGrabChanged: transition => {
            if (transition === PointerDevice.UngrabExclusive)
                control.dragReleased(true);
        }

        onCanceled: control.dragReleased(false)
    }

    TapHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad | PointerDevice.Stylus
        acceptedButtons: Qt.MiddleButton

        onTapped: control.closeRequested()
    }

    TapHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad | PointerDevice.Stylus
        acceptedButtons: Qt.RightButton

        onTapped: control.contextRequested()
    }

    TapHandler {
        onDoubleTapped: control.renameRequested()
    }

    opacity: dragging ? 0.6 : 1

    SessionToolTip {
        id: statusToolTip

        objectName: "terminalTabToolTip" + control.index
        title: control.title
        description: [control.progressDescription, control.monitoringDescription].filter(line => line.length > 0).join("\n")
        visible: (control.hovered || control.pressed || (control.visualFocus && !control.Controls.TabBar.tabBar?.hovered))
            && !closeButton.hovered && !control.dragGestureActive && (titleLabel.truncated || description.length > 0)
    }
}
