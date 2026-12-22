# AppBase

Shared parts for the Mac apps. Each app keeps its own start code and its own core.

## Rules

- Before you write interface or system code in an app, read the list below. If a part does the job, use it.
- Add a part here only when two apps need it. Code that one app needs stays in that app.
- A part does not know an app. The app gives the part its text, data and actions.
- Take sizes and colors from `Style`. Do not put a second value for the same thing in an app.
- Make a declaration `public` only when an app uses it.
- The package uses the main actor as the default, the same as the apps.

## Parts

| Need | Part | Folder |
|---|---|---|
| Global shortcuts: save, register, find clashes | `Shortcuts`, `Hotkey` | Shortcuts |
| Record a shortcut in settings | `Recorder`, `Recording` | Settings, Shortcuts |
| Find the key code for a character | `Keyboard` | Shortcuts |
| Keys inside a panel | `Keys` | Style |
| Accessibility permission | `Permission`, `AccessRow` | App, Settings |
| Open at login | `LoginToggle` | Settings |
| Menu bar icon and its menu | `StatusItem`, `NSMenuItem.action`, `NSMenuItem.bound(to:)` | App |
| Main menu with Settings, Edit and Window | `NSMenu.main` | App |
| Search in a list of commands | `Search.fold`, `Array.matching` | App |
| Floating glass panel that gets the keys | `KeyPanel` | Panel |
| Panel with search field, content, footer and actions menu | `SearchPanel`, `SearchHeader`, `ActionFooter` | Panel |
| List with sections, selection and key caps | `ItemList`, `ItemCell`, `ListRow` | Panel |
| Actions menu (⌘K) | `ActionMenu`, `Action`, `Page` | Panel |
| Text for an empty list | `NoticeView` | Panel |
| Short message on the screen | `Toast` | Panel |
| Settings window with tabs | `PaneWindow`, `Pane`, `PaneForm` | Settings |
| Welcome window | `WelcomeForm`, `NSWindow.welcome` | Settings |
| Sizes and colors | `Style` | Style |
| Labels, text fields, symbols, layout, lines, overlay panels | `NSTextField.label`, `NSTextField.input`, `NSImage.symbol`, `NSView.pin`, `NSView.addSubviews`, `Hairline`, `NSPanel.overlay` | Style |
| Build, sign and publish a release | `release.yml` | .github/workflows |
| Install an app from its latest release | `install.sh` | Repository root |
