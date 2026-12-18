# Android Wi-Fi debugging

A small window with a QR code: scan it with an Android phone, and adb is connected to the phone over Wi-Fi. Android
Studio is not needed, only `adb` from Google's
[platform-tools](https://developer.android.com/tools/releases/platform-tools) (`brew install android-platform-tools`).
Written in [CeeSafe](https://ceesafe.github.io/CeeSafe/) with [CeeUI](https://github.com/CeeSafe/CeeUI)'s views.

## Use

1. Join the phone (Android 11 or later) to the same Wi-Fi as this computer.
2. On the phone: Settings, Developer options, Wireless debugging, on.
3. Tap "Pair device with QR code" and scan the window's code.

Scan it on that screen of the Android phone, not with a camera app: an iPhone's camera, or Android's, reads the code as
a Wi-Fi network to join, which does not exist, and asks to try again.

The window says when the phone is connected; `adb devices` lists it from then on. A phone paired once connects again by
itself while its wireless debugging is on.

## Build

```sh
ceesafec fetch
ceesafec build                  # out/androidwifi
ceesafec test
```

With a checkout of [CeeUI](https://github.com/CeeSafe/CeeUI) beside this one and its `ceeui-pack` built, pack it as a Mac
app:

```sh
../CeeUI/ceeui-pack/out/ceeui_pack macos --name "Android WiFi" --id com.ceesafe.androidwifi   # out/pack/Android WiFi.app
```

For other Macs (Apple silicon), `sh scripts/notarize.sh` signs it with the Developer ID, has Apple notarize it and makes
`out/dist/Android-WiFi-<version>.zip`.

adb is looked for at `ADB` when that is set, then on the PATH, under `ANDROID_HOME`, and where the SDK, Homebrew and an
unpacked platform-tools in the home or Downloads folder have it. `CEEUI_LIGHT=1` starts the window light.

## How it works

| File | What it is |
|---|---|
| `src/adb.cee` | The code's name and password, running adb, and reading what it prints |
| `src/pairing.cee` | The thread: finds the phone that scanned (`adb mdns services`), pairs (`adb pair`), connects |
| `src/app.cee` | The window's state and views |
| `src/main.cee` | The window itself |

The QR code says `WIFI:T:ADB;S:<name>;P:<password>;;`, both random and new for each code. The phone that scans it
announces a pairing service of that name on the network, which is how the app knows it.

## License

GNU General Public License, version 2 only: see [COPYING](COPYING). The QR code library it is built with
([CeeSafeLibs](https://github.com/CeeSafe/CeeSafeLibs)) is under the same; CeeUI is MIT.
