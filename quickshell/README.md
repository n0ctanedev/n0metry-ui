# N0metry Quickshell consumer

This is an optional Quickshell 0.3.2+ desktop-shell consumer. It imports the same
public N0metry Components, Layouts, Primitives, Theme and Runtime modules as the
independent Qt Quick application. It does not import a provider package or
reimplement a theme.

The root `Scope` creates one top panel for every connected screen through
`Variants { model: Quickshell.screens }`. Quickshell creates and removes those
windows as screens are connected or disconnected.

## Run

Install N0metry and Quickshell, then run:

```sh
quickshell --path /usr/share/n0metry/examples/quickshell/shell.qml
```

The installed Runtime QML extension bootstraps the host-owned provider
composition for this engine. The public Runtime surface exposes status only.

Quickshell is intentionally optional. The standalone `n0metry_quickstart`
application does not link to or depend on Quickshell.
