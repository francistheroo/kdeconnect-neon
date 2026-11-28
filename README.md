# Ubuntu Connect

Ubuntu Connect is a planned desktop-first redesign of KDE Connect for Ubuntu, followed by a matching Android app redesign.

## Project order

1. **PC edition first** — redesign the Linux desktop application and Plasma widget.
2. **Android edition second** — redesign the Android interface to match the PC visual language.

## Design goals

- Modern neon-inspired interface.
- Light and dark themes.
- Clear paired-device status and device cards.
- Consistent navigation and controls.
- Preserve interoperability with existing KDE Connect devices and protocol.

## Compatibility and safety

This project is based on the KDE Connect 26.08.3 Linux source supplied for this work. The initial branding pass is not a completed redesign and has not yet been built or tested.

Core pairing, encryption, network protocol, D-Bus interfaces, and plugin behavior should remain compatible. Remote actions must use explicit user confirmation and the permissions/security model provided by KDE Connect; do not silently add privileged system actions.

## Current repository status

This repository is being initialized with project documentation and implementation planning. The complete modified source tree still needs to be committed. The Android source is a separate codebase and will be added only after the PC edition is established.

## Upstream

KDE Connect: https://invent.kde.org/network/kdeconnect-kde

Please retain applicable upstream copyright and license notices when modifying or redistributing source code.
