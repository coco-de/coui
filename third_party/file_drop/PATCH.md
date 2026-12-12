# 이식 사본의 수정 내용

업스트림 [infradise/file_drop](https://github.com/infradise/file_drop) 1.0.1(pub.dev, 2026-11-16)을 가져온 사본입니다. 예제(`example/`)만 뺐고 나머지는 원본 그대로입니다. 원본과 다른 곳은 아래 표가 전부입니다.

| 파일 | 수정 | 이유 |
| --- | --- | --- |
| `windows/file_drop_plugin.cpp` | 플러그인 소멸자에서 `channel_->SetMethodCallHandler(nullptr)` 호출을 뺐다 | 아래 설명 |
| `pubspec.yaml` | `publish_to: none`, SDK 하한 3.6, `resolution: workspace` 추가 | 워크스페이스 멤버 요건 |
| `analysis_options.yaml` | 새로 추가 | 이 저장소의 린트를 업스트림 코드에 적용하지 않는다 |

## 왜 고쳤나

`coui_flutter` 가 `file_drop` 을 끌어오므로, `coui_flutter` 를 쓰는 Windows 앱에는 이 플러그인이 들어갑니다(이 저장소의 `docs_app`·`coui_widgetbook` 도 같습니다). 플러그인 소멸자는 Flutter 엔진이 종료되는 도중(`FlutterWindowsEngine::Stop()`)에 실행되는데, 이때 엔진은 이미 메신저에서 떨어져 나간 뒤입니다. 소멸자가 `SetMethodCallHandler(nullptr)` 로 메신저를 다시 건드리면 `FlutterDesktopMessengerSetCallback` 이 비어 있는 엔진 포인터를 읽다가 접근 위반(0xc0000005)으로 죽습니다. 그래서 창을 닫을 때마다 Windows 릴리스 앱이 비정상 종료합니다.

엔진은 종료하면서 모든 채널 핸들러를 스스로 버리므로, 소멸자에서 해제할 것이 남아 있지 않습니다.

## 근거

Flutter 3.50.0 의 엔진 리비전 `371f77202a73e8dff57a8b3bff75bca55c090aee` 기준입니다(`engine/src/flutter/shell/platform/windows/`).

- `flutter_windows_engine.cc` 270~273행: 엔진 소멸자가 `messenger_->SetEngine(nullptr)` 를 먼저 하고 `Stop()` 을 부릅니다.
- `flutter_windows_engine.cc` 568~580행: `Stop()` 이 플러그인 소멸 콜백을 실행합니다. 플러그인은 여기서 소멸합니다.
- `flutter_windows.cc` 443~454행: `FlutterDesktopMessengerSetCallback` 은 엔진이 살아 있는지를 `FML_DCHECK` 로만 확인합니다. 릴리스 빌드에서는 검사가 빠져, 엔진이 null 이어도 450행에서 그대로 역참조합니다.
- 크래시 보고(WER)의 `flutter_windows.dll+0x15cdf` 를 같은 DLL 의 PDB 로 풀면 `FlutterDesktopMessengerSetCallback`(`flutter_windows.cc:450`) 입니다.

## 이 사본의 한계

이 사본은 이 저장소의 워크스페이스 안에서만 `file_drop` 을 대신합니다. pub.dev 에 올라가는 `coui_flutter` 의 `pubspec.yaml` 은 그대로 `file_drop: ^1.0.1` 이라, `coui_flutter` 를 가져다 쓰는 앱은 호스팅된 1.0.1 을 받습니다. 그런 앱이 같은 수정을 받으려면 이 디렉터리를 자기 워크스페이스에 두거나 `dependency_overrides` 로 경로를 가리켜야 합니다. 모든 앱을 한꺼번에 고치려면 업스트림이 같은 수정을 낸 버전을 내고 `coui_flutter` 가 그 버전을 요구해야 합니다.

## 되돌릴 때

업스트림이 소멸자를 고친 버전을 내면 `packages/coui_flutter/pubspec.yaml` 과 `docs_site/pubspec.yaml` 의 `file_drop` 하한을 그 버전으로 올리고, 이 디렉터리와 루트 `pubspec.yaml` 의 `workspace` 항목을 지웁니다.
