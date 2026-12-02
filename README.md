# Phh IMS for LG U+

[Korean](README.ko.md)

This fork of [phhusson/ims](https://github.com/phhusson/ims) adds SIP, SMS and
call audio fixes and packages the app as a Magisk module. The source
implementation was tested on a Samsung Galaxy S7 (SM-G930K, Exynos),
LineageOS 20, with Magisk and LG U+ in Korea.

| Feature | Status |
| --- | --- |
| SMS send and receive | Verified |
| Outgoing and incoming VoLTE | Verified with two-way audio |
| Hangup from either side and redial | Verified |
| RCS | Unsupported |

## Requirements

- An unlocked bootloader and Magisk
- A ROM without working vendor IMS
- JDK 17 and Android SDK 33 to build the APK
- Android NDK 25.1 and the RNNoise submodule if building with noise suppression

## Build and install

1. Set the Android SDK path in `local.properties` or the Android SDK environment.
2. Run `scripts/build-magisk-zip.sh -PnoRnnoise` from the repository.
3. In Magisk, install `out/phh-ims-volte-1.0.zip` from storage. A prebuilt zip is attached to the [v1.0 release](https://github.com/repairer5812/ims/releases/tag/v1.0).
4. Reboot and wait for the module to register the IMS service for SIM slot 0.

For a build with RNNoise, initialize `app/jni/rnnoise` with
`git submodule update --init app/jni/rnnoise` and omit `-PnoRnnoise`.
The upstream Gradle and AOSP app configurations remain available.

## Check registration and calls

- Run `adb shell dumpsys telephony.registry` and check that the active SIM's
  voice registration state is in service (`mVoiceRegState=0`).
- Check SIP registration with `adb logcat -s 'PHH SipHandler'`. Successful SIP
  registration shows a final `200 OK` for `REGISTER`.
- Send and receive an SMS. Make and receive a VoLTE call, check audio both ways,
  then hang up and redial.
- The module records IMS restarts in `/data/local/tmp/ims-watchdog.log`.

## Known limitations

The validation covers one device, ROM and carrier. Other carriers, dual-SIM
operation, Wi-Fi calling and emergency calling have not been tested. The module
configures slot 0 and its watchdog checks IPv6 UDP bindings.

## Submitted upstream

- [#36](https://github.com/phhusson/ims/pull/36) Close the incoming SDP expression
- [#37](https://github.com/phhusson/ims/pull/37) Echo the RP-DATA reference in SMS acknowledgements
- [#38](https://github.com/phhusson/ims/pull/38) Report supported MMTEL features to Android
- [#39](https://github.com/phhusson/ims/pull/39) Serialize SDP with CRLF and keep the local answer
- [#40](https://github.com/phhusson/ims/pull/40) Allow calls without the RNNoise JNI library
- [#41](https://github.com/phhusson/ims/pull/41) Acknowledge final INVITE failure responses
- [#42](https://github.com/phhusson/ims/pull/42) Pack AMR-NB RTP by frame type and bound codec input
- [#43](https://github.com/phhusson/ims/pull/43) Track SIP call dialogs through answer and teardown

## License and credit

[GPL-2.0](LICENSE). Thanks to Pierre-Hugues Husson and the upstream contributors.

Maintained by Kyungchan Choi, SW·AI Convergence Graduate School, 61st (GitHub: repairer5812)
