# chaosVisualizer 작업 기록

## 2026-12-08 한 일

- GUI 에 "Keys / Mouse" 조작 안내 추가
- 앱을 켜면 SuperCollider 가 함께 켜지고, 앱을 끄면 같이 꺼지게 함 (`boot.scd`)
- 사운드 엔진을 `latoocarfian.scd` 에서 `engine.scd` 로 옮김
- 블랙홀 Synth 를 처음 만들 때 나던 에러, 앱을 꺼도 블랙홀 소리가 남던 문제 수정

`bin/data/sc.log` 로 SC 자동 실행·버퍼 로드·종료가 정상인 것까지 확인했다.

## SC 코드 고치기

| 상황 | 순서 |
|---|---|
| 작업할 때 | SC IDE 먼저 → `engine.scd` 괄호 블록 평가 → 앱 실행 (`SC: already open`) |
| 공연·전시할 때 | 앱만 실행 (`SC: auto`) |

- 수정 반영: `Cmd+.` 후 `engine.scd` 블록을 다시 평가한다. `Cmd+.` 없이 평가하면 이전 블랙홀 Synth 가 남아 겹쳐 울린다. 앱은 켜 둬도 된다.
- IDE 로 켜면 `startup.scd` 의 node tree·scope·미터 창을 그대로 볼 수 있다.

## 나중에 할 만한 것

### 자동 실행 때도 node tree 보기

지금은 `boot.scd` 가 창을 모두 닫는다. node tree 만 남기게 바꿀 수 있다. 앱이 전체화면이라 `Cmd+Tab` 이나 보조 모니터가 필요하다.

### 관객 핸드폰으로 블랙홀 조작 (아직 착수 안 함)

방향: oF 를 그대로 두고 핸드폰은 조작기로만 쓴다. three.js 로 옮겨도 연결용 서버는 똑같이 필요하고, 시뮬레이션을 새로 짜야 한다. 핸드폰 화면에도 시뮬레이션을 보여주고 싶어지면 그때 웹을 검토한다(2D 는 p5.js 로 충분).

```
핸드폰 브라우저 ──WebSocket──▶ 중계 서버(Node.js) ──OSC──▶ oF ──OSC──▶ SC
```

정할 것:
- 조작 대상: 세기(인력↔척력) 또는 위치. 제안은 세기부터(슬라이더 하나)
- 블랙홀 32개를 한 사람에게 하나씩 / 여럿이 한 구역
- 손을 떼면 몇 초 뒤 Perlin 노이즈 움직임으로 복귀
- 공연장 Wi-Fi 는 기기 간 연결을 막는 경우가 많아 전용 공유기 권장
- 기울기 센서를 쓰려면 HTTPS 필요 (화면 터치는 불필요)

첫 단계: 핸드폰 한 대로 되는 시제품.

### 남아 있는 문제

- `sc.log` 의 `FAILURE IN SERVER /n_set Node … not found`: 해제된 Synth(`~syn_latoo` 로 추정)에 값을 계속 보낸다
- `/seed/vel` 처리의 `postln` 때문에 로그가 빠르게 커진다
- 그 밖에 연결이 끊긴 코드는 `CLAUDE.md` 의 "주의할 점" 참고
