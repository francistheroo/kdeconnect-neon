# Ubuntu Connect feature status

This branch keeps the KDE Connect protocol and plugin identifiers compatible with the existing Android companion app.

## Available through the existing KDE Connect protocol

- **SMS:** The SMS plugin already requests conversation lists and message history, sends replies, and transfers supported attachments. The device page opens the existing SMS application.
- **Contacts:** The contacts plugin synchronizes vCards from the connected device. The device page now includes a manual **Sync Contacts** action as well as the existing automatic synchronization when the connection is established.
- **Lock / unlock:** The existing lock-device plugin uses the desktop login manager interface and the paired-device protocol. It does not bypass authentication.
- **Incoming and missed call notifications:** The telephony plugin reports incoming and missed calls and can send the existing mute request.

## Features that need additional work

- **Place calls and use the PC microphone/speakers:** The current telephony plugin only handles call notifications and mute requests. It does not provide a dial-call API or Bluetooth hands-free audio routing. A complete implementation needs a compatible Android companion extension plus BlueZ/PipeWire hands-free profile integration on the PC. The UI must not present a non-working call button as a completed feature.
- **Power off / restart the remote computer:** There is no dedicated power-control packet in the current KDE Connect protocol. The existing Run Command plugin can expose user-configured commands, but Ubuntu Connect should not silently add a remote shutdown command or allow arbitrary commands. A dedicated feature would need explicit opt-in, clear confirmation on the computer, and a narrowly scoped privileged helper.
- **A full contacts browser and contact-based dial/message actions:** The current contacts plugin synchronizes vCard files but does not expose a contacts-list D-Bus model to the QML application. A proper contacts screen needs a safe vCard reader/model and then integration with the SMS and calling flows.

## Testing status

GitHub source changes are not equivalent to a successful build or runtime test. Build and test this branch in CI and on a paired Android device before describing any new behavior as verified. Keep the system KDE Connect installation separate until Ubuntu Connect has passed those tests.
