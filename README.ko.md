# LG U+용 Phh IMS

[English](README.md)

[phhusson/ims](https://github.com/phhusson/ims)를 바탕으로 SIP, 문자, 통화
음성 처리를 수정하고 Magisk 모듈을 추가했다. 삼성 갤럭시 S7(SM-G930K,
엑시노스), LineageOS 20, Magisk 환경에서 국내 LG U+ 회선으로 확인했다.

| 기능 | 확인 결과 |
| --- | --- |
| 문자 발신과 수신 | 동작 확인 |
| VoLTE 발신과 수신 | 양방향 음성 확인 |
| 양쪽에서 통화 종료, 다시 걸기 | 동작 확인 |
| RCS | 미지원 |

## 요구 사항

- 잠금이 해제된 부트로더와 Magisk
- 제조사 IMS가 동작하지 않는 롬
- APK 빌드에 필요한 JDK 17과 Android SDK 33
- 잡음 제거 기능을 포함하는 경우 Android NDK 25.1과 RNNoise 하위 모듈

## 빌드와 설치

1. `local.properties` 또는 Android SDK 환경 변수에 SDK 경로를 설정한다.
2. 저장소에서 `scripts/build-magisk-zip.sh -PnoRnnoise`를 실행한다.
3. Magisk에서 `out/phh-ims-volte-1.0.zip`을 선택해 설치한다. 빌드한 zip은 [v1.0 릴리스](https://github.com/repairer5812/ims/releases/tag/v1.0)에도 있다.
4. 재부팅하고 모듈이 첫 번째 SIM 슬롯에 IMS 서비스를 등록할 때까지 기다린다.

잡음 제거 기능을 포함하려면 `git submodule update --init app/jni/rnnoise`로
하위 모듈을 준비하고 `-PnoRnnoise`를 빼고 빌드한다. 기존 Gradle과
AOSP 빌드 설정도 사용할 수 있다.

## 등록과 통화 확인

- `adb shell dumpsys telephony.registry`에서 사용 중인 SIM의 음성 서비스가
  등록 상태(`mVoiceRegState=0`)인지 확인한다.
- `adb logcat -s 'PHH SipHandler'`에서 SIP 등록을 확인한다.
  `REGISTER`의 최종 응답이 `200 OK`면 등록된 상태다.
- 문자를 보내고 받는다. VoLTE로 전화를 걸고 받아 양방향 음성을 확인한 뒤,
  통화를 끊고 다시 건다.
- IMS 재시작 기록은 `/data/local/tmp/ims-watchdog.log`에 남는다.

## 알려진 제한

위 기기, 롬과 통신사 조합에서 확인했다. 다른 통신사, 듀얼 SIM, 와이파이 통화,
긴급 통화는 확인하지 않았다. 모듈은 첫 번째 SIM 슬롯을 사용하며 IPv6 UDP
소켓을 점검한다.

## 원본 프로젝트에 제출한 변경

- [#36](https://github.com/phhusson/ims/pull/36) Close the incoming SDP expression
- [#37](https://github.com/phhusson/ims/pull/37) Echo the RP-DATA reference in SMS acknowledgements
- [#38](https://github.com/phhusson/ims/pull/38) Report supported MMTEL features to Android
- [#39](https://github.com/phhusson/ims/pull/39) Serialize SDP with CRLF and keep the local answer
- [#40](https://github.com/phhusson/ims/pull/40) Allow calls without the RNNoise JNI library
- [#41](https://github.com/phhusson/ims/pull/41) Acknowledge final INVITE failure responses
- [#42](https://github.com/phhusson/ims/pull/42) Pack AMR-NB RTP by frame type and bound codec input
- [#43](https://github.com/phhusson/ims/pull/43) Track SIP call dialogs through answer and teardown

## 라이선스와 원작자

[GPL-2.0](LICENSE). 원작자 Pierre-Hugues Husson과 원본 프로젝트 기여자에게
감사드린다.

관리: SW AI 융합정보대학원 61기 최경찬 (GitHub: repairer5812)
