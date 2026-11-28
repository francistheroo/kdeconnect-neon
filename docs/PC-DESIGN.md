# Ubuntu Connect PC — Design and implementation plan

## Scope

The first release targets the Linux desktop application and Plasma widget. Android work comes after the PC interface is implemented and validated.

## Visual direction

- Neon accent treatment with restrained glow effects.
- Light and dark themes, including readable contrast in both.
- Rounded device cards and clear connection states.
- Consistent iconography, spacing, typography, and button sizing.
- Respect desktop scaling and keyboard navigation.

## Main application

- Device overview with paired and available devices.
- Device detail view with plugin actions.
- Pairing and connection status.
- Settings and theme selection.
- Clear empty state when no device is paired.

## Plasma widget

- Compact device status.
- Expandable device list.
- Quick access to supported device features.
- Keep the widget package identity separate from upstream KDE Connect.

## Compatibility requirements

- Preserve KDE Connect packet protocol and pairing flow.
- Preserve encryption and trust verification.
- Preserve D-Bus interfaces and plugin architecture.
- Test against the existing KDE Connect Android app before claiming interoperability.
- Do not replace or uninstall the user's existing KDE Connect installation during development.

## Remote controls

Potential controls such as lock, unlock, restart, and power off must only be exposed when the underlying host integration supports them, with clear permission checks and confirmation. Bluetooth calling is not assumed to be available through the Linux desktop source and requires separate capability investigation.

## Current status

The supplied Linux source archive is KDE Connect 26.08.3. A preliminary branding pass changes the app window title, welcome text, adds a Ubuntu Connect launcher entry, and assigns a distinct Plasma applet ID. This is only a starting point: no neon UI implementation or build validation has been completed.
