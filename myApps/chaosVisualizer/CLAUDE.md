# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 개요

openFrameworks 0.12.1(macOS) 시청각 퍼포먼스 작품. oF 앱이 시뮬레이션과 화면을 맡고, SuperCollider 가 OSC 로 소리를 낸다. 애드온은 `ofxGui`, `ofxOsc`.

git 루트는 두 단계 위 `oF_works/` 로, 여러 작품이 함께 있는 저장소다. 이 폴더 밖의 변경은 건드리거나 같이 커밋하지 않는다. 커밋 메시지는 `chaosVisualizer: <한국어 설명>` 형식, 코드 주석도 한국어다.

## 빌드·실행

```sh
make -j -s          # Release 빌드
make RunRelease     # 실행 (전체화면)
make Debug -j -s    # Debug 빌드
make RunDebug
make CleanRelease   # 또는 CleanDebug, clean
```

- 테스트와 린터는 없다. 확인은 빌드 후 실행해서 한다. 코드 스타일은 oF 루트의 `.clang-format`(탭 들여쓰기).
- `chaosVisualizer.xcodeproj` 도 있지만 git 에 없다. `Makefile` 도 루트 `.gitignore` 대상이다.

## 소리 (SuperCollider)

앱이 `setup()` 에서 `launchSuperCollider()` 로 `sclang src/boot.scd <앱 PID>` 를 띄운다. `boot.scd` 는 `engine.scd` 를 불러오고, 앱 프로세스가 사라지면 서버와 sclang 을 끝낸다. 출력은 `bin/data/sc.log`. 사용자의 SC `startup.scd` 도 먼저 실행된다.

sclang 이 이미 떠 있으면(SC IDE) 새로 띄우지 않으며 GUI 에 `SC: already open` 이 뜬다. 이때는 IDE 에서 `engine.scd` 를 직접 평가한다.

사운드 엔진은 `src/engine.scd` 하나다. sclang(57120)이 받고 oF(12000)로 되보낸다. `latoocarfian.scd` 는 시험용, `blackHoleSound.scd` 는 `\blackholeVoice` 만 따로 실험하는 파일이라 같은 SynthDef 가 `engine.scd` 에도 있다.

OSC 주소나 인자 순서를 바꾸면 `ofApp.cpp` 의 `send*` 함수와 `engine.scd` 의 `OSCdef` 를 함께 고친다.

| 주소 | 내용 |
|---|---|
| `/blackhole/state` | id, strength, mode(1 인력 / 0 척력), x, y — 매 프레임, 블랙홀마다 |
| `/latoo`, `/init/latoo`, `/rate/latoo`, `/latoo/mul` | Latoocarfian 계수 a b c d / 초기값 / rate / on·off |
| `/mover/collision` | idxA, idxB, mover 수, 좌표 4개 — 충돌이 시작될 때만 |
| `/mover/collision_count` | 0.1초 동안의 충돌 횟수 |
| `/seed/vel` | seed id, 속도 x y |
| `/shutdown` | 앱 종료 |
| `/amp` (SC → oF) | 음량 |

## 구조

`ofApp` 이 모든 객체를 소유하고, 한 프레임의 흐름은 `ofApp::update()` 에 있다.

- **블랙홀**: 메인 원(`MAIN_CIRCLE_RADIUS`) 바깥에 32개가 링으로 놓이고, 세기와 부호가 Perlin 노이즈로 매 프레임 바뀐다. 이 힘이 Mover 를 움직이고, 화면의 힘장(force field)을 만든다.
- **Mover**: `c` 로 만들고 `v` 로 지운다. 처음 만든 것(`controllerMoverIndex`)의 위치가 Latoocarfian 계수 a~d 를 정하고, 그 나이(`firstMoverAge`)가 `lat_rate` 와 충돌 보정값을 정한다.
- **AttractorPoint**(헤더만 사용): 위 계수로 도는 점 10,000개. "Draw Attractor" 를 켜야 보인다.

키: `c`/`v` mover 추가·삭제, `s` seed 방출, `z`/`x` seed 질량, `1`–`9` 해당 id 블랙홀 삭제·(마우스 위치에) 생성, `m` 선 모드. 블랙홀은 마우스로 끌 수 있다. 조작을 바꾸면 `setup()` 의 "Keys / Mouse" 안내(`helpGroup`)도 고친다.

## 주의할 점

- **Soft body**: `Mover::USE_SOFT_BODY` 가 true 라 실제 상태는 `softPoints`(24점)이고 `pos`/`vel` 은 그 평균이다. `pos` 에 직접 써도 덮어써지므로 `setPosition()` 이나 soft point 보조 함수를 쓴다.
- **`width`/`height` 가 두 벌**: `ofApp` 멤버는 실제 창 크기지만, `Globals.cpp` 전역은 1200×800 고정이다. `Seed` 와 `Mover::checkEdges`/`warp` 는 전역을 본다.
- **같은 계산이 두 곳**: 블랙홀 힘 공식은 `Mover.cpp` 의 `computeBlackholeForceAt` 과 `ofApp::draw()` 힘장 루프에, 동적 correctionFactor 는 `update()` 와 `drawUI()` 에 있다. 함께 고친다.
- **연결이 끊긴 것들**: GUI 의 "CorrectionFactor" 슬라이더 값은 쓰이지 않는다. `bin/data/settings.xml` 은 시작할 때 읽지 않으므로 초기값은 `setup()` 에서 정한다. `grid` 는 초기화 코드가 주석 처리돼 있다. `removeSeedAt()` 호출도 주석 처리라 seed 는 쌓이기만 한다. `UIControls.*`, `AttractorPoint.cpp` 는 전부 주석이다.

작업 기록과 보류한 계획(관객 핸드폰 조작 등)은 `NOTES.md` 에 있다.
