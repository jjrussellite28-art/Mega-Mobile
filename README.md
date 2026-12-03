# Mega Mobile (Mega Hub + app)

Companion app for [Mega Hub +](https://github.com/jjrussellite28-art/Mega-hub-) on Android phones, iPhones and tablets. One app, one code base (Flutter).

Status: early. Connect works (find your PC on home Wi-Fi, type the 6-digit code from Mega Hub + › Settings › Network & Power › Phone app). Games and Remote play are next.

- Android: every push builds `MegaHubPlus-App.apk` and puts it on the **Beta** release.
- Apple: every push checks that the iPhone/iPad version builds. Installing it on an iPhone or iPad needs a paid Apple developer account (signing and TestFlight); not set up yet.

## Credits and licences

Mega Mobile is free software under the GNU GPL v3 (see LICENSE).

- **Moonlight** (GPL-3.0) by the Moonlight Game Streaming Project: the streaming part of the Android app is Moonlight's open-source code, copied in at build time. Source: https://github.com/moonlight-stream/moonlight-android . Moonlight's name and logo belong to its authors; Mega Mobile uses its own icon and is not affiliated with Moonlight.
- **Sunshine** (GPL-3.0) by LizardByte: the streaming server on the PC. https://github.com/LizardByte/Sunshine
- Moonlight's own libraries: BouncyCastle, jcodec, OkHttp, jmdns (each under its own open-source licence; see their projects).
- **Flutter** and its packages (BSD-3-Clause).

Not affiliated with, endorsed by or certified by any of the projects above.

## Signing
Test builds are signed with `tools/mega-mobile-test.keystore` (a public test key, password `android`) so each build installs over the last one. This is only for test builds; a store release would use a private key.
