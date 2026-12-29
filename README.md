# K36G Radio

An unofficial iPhone remote for the KEZERS K36G laser level. Built with SwiftUI and Core Bluetooth. The nine illustrated guide cards are available offline, even when Bluetooth is off.

| Control | How to use it |
| --- | --- |
| **Horizontal** | Tap once to toggle the horizontal line. |
| **Vertical** | Tap once to cycle the vertical lines. |
| **Manual mode** | Tap and confirm to switch between self-leveling and manual mode. Wait ten seconds before switching again. |

**Check the projected lines after each command.** The phone reports when it finishes sending. It cannot tell which beams are on, whether the level received a command, or whether self-leveling is active. The diagram labels the planes.

## Before turning on the level

- Read the [K36G safety and operating instructions](https://device.report/m/f8cac789795b071ed73707c6148cc44fa201389e3d256b7028abc667f6391dd4). This is a Class 2 laser. Put it on a stable surface below eye height. Clear beam paths in every direction. Never stare into a beam or view it through optics.
- Use only with your own equipment. The remote broadcasts without choosing a device. Other compatible levels in range could respond. Keep them switched off.
- **Manual mode disables self-leveling.** A steady line can be tilted. Verify self-leveling before using the tool for level marks. Closing the app does not switch off the laser.

## Build on a Mac

You need Xcode with an iOS SDK, an Apple Account and a physical iPhone running iOS 17 or later. There are no third-party dependencies.

1. Download the source or clone this repository. Open `K36G Radio.xcodeproj`.
2. Select the **K36G Radio** target and open **Signing & Capabilities**. Choose your own team and replace `org.example.K36GRadio` with a unique bundle identifier. Leave automatic signing enabled.
3. Connect and unlock the iPhone. Follow [Apple’s device setup](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices), select it as the run destination and press **Run**. [Free Personal Team signing](https://developer.apple.com/help/account/basics/about-your-developer-account/) requires periodic renewal.
4. Allow Bluetooth when prompted. With the level off, check that **Remote** and **Guide** open. Opening the app sends no commands.
5. After safe setup, switch on the level and let it settle. Tap **Horizontal** once. Watch the wall and wait for the send to finish. A repeated tap may undo a successful change.

## Compatibility and troubleshooting

The three controls were tested on one K36G. Hardware revisions and iOS versions may behave differently. Keep the app in front while sending. Switching tabs or leaving the app interrupts the send. The level may already have responded. There are no automatic retries.

If the lines do not change, check the tool’s power and the phone’s Bluetooth permission, close other remote apps, and move closer. Use the tool’s own buttons if the phone cannot control it reliably.

## Code

- [RadioApp.swift](RadioApp.swift) handles the controls, confirmation and foreground-only transmissions.
- [Frames.swift](Frames.swift) defines ordered Bluetooth advertisement values and relative timing.
- [Guide.swift](Guide.swift) contains the illustrated guide and plane key.

The transmitter uses the solicited service UUID key. Apple’s [peripheral advertising documentation](https://developer.apple.com/documentation/corebluetooth/cbperipheralmanager/startadvertising(_:)) does not list that key as a supported advertising input. This behavior is experimental. Recheck the physical result after iOS updates.

## Offline checks

Run these commands from the project root on macOS with Xcode selected. The checks do not transmit or require signing.

```sh
mkdir -p .build
xcrun swiftc -parse-as-library Frames.swift Tests/CheckFrames.swift -o .build/check-frames
.build/check-frames
xcodebuild -project 'K36G Radio.xcodeproj' -scheme 'K36G Radio' \
  -configuration Release -destination 'generic/platform=iOS' \
  -derivedDataPath .build/DerivedData CODE_SIGNING_ALLOWED=NO build
```

## License

[MIT](LICENSE). Independent community project. KEZERS has no affiliation with this project.
