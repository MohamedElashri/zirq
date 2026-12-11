// SPDX-FileCopyrightText: 2026 Kwi contributors
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.ki18n
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.formcard as FormCard

FormCard.AboutPage {
    id: root

    required property Controls.Action tipAction

    globalToolBarStyle: Kirigami.ApplicationHeaderStyle.None

    header: Controls.ToolBar {
        padding: Kirigami.Units.smallSpacing

        contentItem: RowLayout {
            Kirigami.Heading {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.smallSpacing
                level: 2
                text: root.title
                elide: Text.ElideRight
            }

            Controls.Button {
                objectName: "aboutTipButton"
                action: root.tipAction
                icon.name: "favorite"
                highlighted: true
            }

            Controls.ToolButton {
                objectName: "aboutCloseButton"
                Kirigami.MnemonicData.enabled: false
                text: KI18n.i18nc("@action:button", "Close About")
                icon.name: "dialog-close"
                display: Controls.AbstractButton.IconOnly
                onClicked: root.Kirigami.PageStack.closeDialog()

                Controls.ToolTip.text: text
                Controls.ToolTip.visible: hovered
                Controls.ToolTip.delay: Kirigami.Units.toolTipDelay
            }
        }
    }

    // The upstream library delegates eagerly lay out every license, including
    // hidden dialogs. Keep one shared viewer and populate it only on request.
    showLibraries: false

    FormCard.FormGridContainer {
        Layout.topMargin: Kirigami.Units.largeSpacing

        FormCard.FormLinkDelegate {
            text: KI18n.i18nc("@action:button", "Source code")
            icon.name: "code-context-symbolic"
            url: "https://github.com/MohamedElashri/zirq"
        }
        FormCard.FormLinkDelegate {
            text: KI18n.i18nc("@action:button", "Release notes")
            icon.name: "documentinfo-symbolic"
            url: "https://github.com/MohamedElashri/zirq/releases"
        }
    }

    FormCard.FormCard {
        Layout.topMargin: Kirigami.Units.largeSpacing
        autoSeparators: true

        FormCard.FormButtonDelegate {
            id: librariesToggle

            objectName: "aboutLibrariesToggle"
            text: KI18n.i18nd("kirigami-addons6", "Libraries in use")
            checkable: true
            trailingLogo.direction: checked ? Qt.UpArrow : Qt.DownArrow
        }

        FormCard.FormButtonDelegate {
            visible: librariesToggle.checked
            text: KI18n.i18nc("@action:button", "Copy system information")
            icon.name: "edit-copy-symbolic"
            trailingLogo.visible: false

            onClicked: {
                FormCard.AboutComponent.copyToClipboard();
                root.Controls.ApplicationWindow.window.showPassiveNotification(KI18n.i18ndc("kirigami-addons6", "@info", "System information copied to clipboard."), "short");
            }
        }

        Repeater {
            model: librariesToggle.checked ? FormCard.AboutComponent.components : null

            FormCard.AbstractFormDelegate {
                id: library
                required property var modelData
                Layout.fillWidth: true
                background: null
                contentItem: RowLayout {
                    ColumnLayout {
                        Layout.fillWidth: true
                        Controls.Label {
                            Layout.fillWidth: true
                            text: library.modelData.name + " " + library.modelData.version
                            wrapMode: Text.WordWrap
                        }
                        Controls.Label {
                            Layout.fillWidth: true
                            text: library.modelData.description
                            color: Kirigami.Theme.disabledTextColor
                            font: Kirigami.Theme.smallFont
                            wrapMode: Text.WordWrap
                            visible: text.length > 0
                        }
                    }
                    Controls.ToolButton {
                        objectName: "libraryLicenseButton_" + library.modelData.name
                        visible: library.modelData.licenses.key !== 0
                        text: library.modelData.licenses.name
                        display: Controls.AbstractButton.IconOnly
                        icon.name: "license-symbolic"
                        Controls.ToolTip.text: text
                        Controls.ToolTip.visible: hovered
                        onClicked: {
                            libraryLicense.title = library.modelData.licenses.name;
                            libraryLicense.licenseText = library.modelData.licenses.text;
                            libraryLicense.open();
                        }
                    }
                    Controls.ToolButton {
                        visible: (library.modelData.webAddress ?? "").length > 0
                        text: library.modelData.webAddress ?? ""
                        display: Controls.AbstractButton.IconOnly
                        icon.name: "globe-symbolic"
                        Controls.ToolTip.text: text
                        Controls.ToolTip.visible: hovered
                        onClicked: Qt.openUrlExternally(library.modelData.webAddress)
                    }
                }
            }
        }
    }

    Controls.Dialog {
        id: libraryLicense

        objectName: "libraryLicenseDialog"
        property string licenseText: ""
        parent: root.Controls.Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(Kirigami.Units.gridUnit * 30, parent.width - Kirigami.Units.largeSpacing * 2)
        height: Math.min(Kirigami.Units.gridUnit * 24, parent.height - Kirigami.Units.largeSpacing * 2)
        modal: true
        standardButtons: Controls.Dialog.Close
        onClosed: licenseText = ""

        contentItem: Controls.ScrollView {
            id: licenseScroll
            contentWidth: availableWidth
            Controls.TextArea {
                objectName: "libraryLicenseText"
                width: licenseScroll.availableWidth
                text: libraryLicense.licenseText
                textFormat: TextEdit.PlainText
                readOnly: true
                selectByMouse: true
                wrapMode: TextEdit.Wrap
            }
        }
    }
}
