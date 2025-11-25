# AGENTS.md

## 목적
이 문서는 Spec Driven Development(SDD)와 MVVM 아키텍처 기반으로 게임을 개발할 때, 요구사항을 명확히 수집·정제하고 스펙-모델-뷰-테스트까지 일관되게 운영하기 위한 실무 가이드입니다.

---

## 기본 원칙과 체크리스트
1) 유저와 충분히 대화해 모호성을 제거한다. 확정되지 않은 내용은 추정하지 않는다.  
2) 확정된 사실만 문서화하고, 불확실한 항목은 반드시 `OPEN`에 남긴다.  
3) 각 단계 산출물은 사용자 확인 후 `[CONFIRMED]`로 고정한다. 변경은 `[REVISED]`로 관리한다.  
4) 아래 체크리스트를 선확인한다.

- 목표와 성공 기준(수용 기준)
- 도메인 모델 핵심 규칙·경계값
- 유스케이스 사전/후조건 및 실패 케이스
- 화면 구성과 상호작용, 접근성
- ViewModel의 UiState / UiEvent / Effect
- Commands(쓰기) / Queries(읽기)
- GWT(Given-When-Then) 테스트 시나리오

### Git 작업 규칙(필수)
- 원격 푸시 금지: 사용자가 명시적으로 요청/승인하기 전에는 `git push`를 절대 실행하지 않는다.
- 브랜치/히스토리: 강제 푸시, 히스토리 재작성, 태그 조작 등의 파괴적 작업은 사전 승인 없이는 금지.
- 커밋: 로컬 커밋은 작업 단위로 분리하되, 사용자가 원치 않으면 커밋도 보류할 수 있다.
- 보고: 푸시 필요 시 사유/영향을 먼저 제시하고 승인을 요청한다.

---

## 대화 규칙(요구사항 수집)
- 질문은 한 번에 하나(많아도 두 문항).
- 답변은 요약·재진술 후 사용자 확인, 확정 시 `[CONFIRMED]` 표기.
- 변경 요청은 `[REVISED]`와 이유를 남긴다.
- 모호·추정 항목은 `OPEN`에 기록한다.

미니 프롬프트 예시
```
1. 특정 질문
1-1. 옵션1
1-2. 옵션2
1-3. 옵션3
1-4. 자유 기술
```

---

## 운영 절차(6단계 모드)
요구사항은 아래 6단계를 순차 진행한다. 각 단계 산출물은 `[CONFIRMED]` 후 다음 단계로 이동한다.

0) Foundation — 환경 제약 정의 → `/foundation/environment.yaml`  
1) Use Case — 목표·성공기준·사전/후조건·실패·경계 → `/usecases/UC-0001.yaml`  
2) Modeling — 타입·가드·전이·불변성(YAML) → `/models/<model>.yaml`  
3) View Design — 화면·UI 구성요소 → `/views/<component>.yaml`  
4) Commands / ModelView — 쓰기/읽기 인터페이스·상태머신 → `/commands/<command>.yaml`, `/modelview/<view>.yaml`  
5) Test / Debug — UI 테스트 및 피드백 → `index.html`

게이트 규칙
- Use Case가 `[CONFIRMED]` 되기 전 구현 금지.  
- 해당 모델과 GWT가 `[CONFIRMED]` 되기 전 런타임 구현 금지.  
- 스펙에 없는 기능은 STUB 또는 보류 처리.

---

## 상세 가이드 및 예시

### 0. Foundation
목적: 프로젝트의 기본 제약 조건을 선언한다.

YAML 예시
```yaml
platforms: [iOS, Android]
orientation: [portrait, landscape]
inputs: [touch, keyboard, gamepad]
performance:
  target_fps: 60
  min_device: "A12 / Snapdragon 730"
  resolution_min: "1280x720"
accessibility:
  wcag: "2.1-AA"
  screen_reader: true
  captions: true
notes: []
OPEN: []
```

체크리스트: 플랫폼·방향·입력, 최소 성능/해상도, WCAG 목표, `OPEN` 근거 기록.

---

### 1. Use Case
YAML 예시
```yaml
id: UC-0001
trigger: "게임을 켰을 때"
title: "게임 시작 초기화"
goal: "게임이 시작 가능한 초기 상태로 준비된다"
success_criteria:
  - "초기 점수는 0점이다"
  - "목숨은 3개다"
  - "일시정지 상태가 아니다"
preconditions:
  - "앱이 실행 가능 상태다"
postconditions:
  - "score == 0"
  - "life == 3"
  - "isPaused == false"
main_flow:
  - "사용자: 앱 실행"
  - "시스템: 필수 리소스 로드"
  - "시스템: GameState 초기화(score=0, life=3, isPaused=false)"
  - "시스템: 초기 화면 표시(메뉴 또는 첫 씬)"
failure_cases:
  - code: INIT_FAILED
    when: "필수 리소스 로드 실패"
    then: "오류 메시지와 재시도 옵션 제공"
  - code: CORRUPTED_SAVE
    when: "저장 데이터가 손상됨"
    then: "초기화 후 새 게임 시작 안내"
boundaries:
  score_min: 0
  life_min: 0
  life_default: 3
  isPaused_default: false
OPEN:
  - "초기 진입 화면: 메인 메뉴 vs 바로 게임 시작"
  - "저장 데이터 존재 시 이어하기 제공 여부"
  - "튜토리얼 자동 진입 여부"
```

---

### 2. Modeling
산출물: `/models/<model_name>.yaml`, `/model_tests/<model_name>.yaml`

YAML 스키마 예시
```yaml
model: Score
types:
  GameState:
    score: { type: number, min: 0, default: 0 }
    life: { type: number, min: 0, default: 3 }
    isPaused: { type: boolean, default: false }

guards:
  - name: POSITIVE_POINTS
    when: "points > 0"
    error: INVALID_POINTS

transitions:
  - name: reset
    in: GameState
    out: GameState
    do:
      score: 0
      life: 3
      isPaused: false

  - name: addScore
    in: GameState
    params:
      points: { type: number, min: 1 }
    require: [POSITIVE_POINTS]
    out: GameState
    do:
      score: "score + points"

errors:
  - code: INVALID_POINTS
    message: "양수만 허용"
```

테스트 YAML 예시
```yaml
suite: Score
tests:
  - id: GWT-001
    name: "Given fresh, When addScore(10), Then score==10"
    arrange:
      state:
        score: 0
        life: 3
        isPaused: false
    act:
      transition: addScore
      params: { points: 10 }
    assert:
      equals:
        score: 10
        life: 3
        isPaused: false
      immutability: true
```

---

### 3. View / UI Design
YAML 예시
```yaml
component: ScoreBoard
role: region
aria_label: "점수 보드"
props:
  - name: score
    type: number
    required: true
keyboard:
  - key: "Tab"
    action: "포커스 순환"
a11y:
  landmarks: ["header", "main"]
states:
  - name: default
    data_attrs: { "data-score": "{{score}}" }
events:
  - ui: "click#reset"
    effect: RESET_GAME
```

---

### 4. Commands / ModelView
Commands 예시
```yaml
name: AddScore
input:
  points: { type: number, min: 1 }
guards:
  - "points > 0"
failures:
  - code: INVALID_POINTS
    message: "양수만 허용"
emits:
  - event: SCORE_ADDED
    payload: { points: "{{points}}" }
```

ModelView 예시
```yaml
name: GameVM
state:
  score: 0
  isPaused: false
events:
  - name: SCORE_ADDED
    transition: "score = score + payload.points"
effects:
  - on: SCORE_ADDED
    do: "announce '점수 +{{points}}'"
```

관례: 이벤트는 UPPER_SNAKE_CASE, 부작용은 effects로 분리, 디바운스/스로틀/스케줄 명시.

---

### 5. Test / Debug
- `index.html`로 실제 UI 테스트 및 피드백 수집.
- 발견 이슈는 `OPEN` 또는 `[REVISED]`로 역기록하여 스펙에 반영.

---

## 디렉터리 구조
```
/foundation/environment.yaml
/usecases/*.yaml
/models/*.yaml
/model_tests/*.yaml
/views/*.yaml
/commands/*.yaml
/modelview/*.yaml
index.html
```

---

## 최종 산출물
```
/model/domain_model.yaml
index.html
/model_views/*
/models/*
/model_tests/*.yaml
```

---

## 운영 플레이북(요약)
1) Foundation 점검 → 부족 시 1~2문항 질문 → 요약·재진술 → `[CONFIRMED]`/`OPEN` 기록.  
2) Use Case 분석(최우선) → 수용 기준 포함 → `[CONFIRMED]` 전 구현 금지.  
3) Modeling + GWT → 타입/가드/전이/에러 → 불변성·경계값 테스트 → `[CONFIRMED]` 전 런타임 구현 금지.  
4) View / UI Design → a11y 반영, 입력/제스처 명시 → `OPEN`에 근거 기록.  
5) Commands / ModelView → 입력·가드·실패·이벤트 명세 → 이벤트 대문자 스네이크.  
6) Test / Debug → 스펙 반영 확인·피드백 수집 → 스펙 외 기능은 STUB/보류.

부가 원칙: 추정 금지, 변경 이력은 `[REVISED]`, 테스트 파일 접미어 `.yaml`, 파일 경로는 본 문서 구조 준수, 질문은 최소 단위 유지.

---

## Unity 아키텍처 가이드(필수)

본 프로젝트는 SDD 흐름을 따르되, 런타임은 Unity 컴포넌트/이벤트 아키텍처로 구현한다. 아래 규칙을 엄격 준수한다.

### S.O.L.I.D 요약과 적용
- 단일 책임(S): 컴포넌트는 한 가지 역할만. 예) `MatchBoxSpawner`는 “보드 생성”만, 팝업·타이머 등은 관여 금지.
- 개방-폐쇄(O): 확장은 이벤트/인터페이스 추가로, 기존 코드 수정 최소화. 예) 새 팝업은 `RequestShowPopup` 소비자 추가.
- 리스코프 치환(L): 인터페이스 구현은 언제든 치환 가능. 예) `IBoardGenerator`/`IMatchResolver` 교체 가능 설계.
- 인터페이스 분리(I): 거대 인터페이스 금지. 진행/힌트/타이머 등 역할별 인터페이스 분리.
- 의존 역전(D): 상위 정책은 추상에 의존. 서비스는 `ServiceLocator`(또는 주입)로 해석, 이벤트로 간접 통신.

체크리스트
- [ ] 기능은 이벤트/인터페이스 경계로 분리되었는가?
- [ ] 씬 참조는 런타임 조회/등록 후 캐시되는가?
- [ ] 데이터·설정은 SO/Resources/Manager로 분리되었는가?
- [ ] 코루틴은 비활성 오브젝트에서 시작되지 않는가(AppRoot 호스팅)?

### 싱글톤/구성 루트(AppRoot)
- 전역 수명 오브젝트는 `AppRoot`에 부착하고 `DontDestroyOnLoad`로 보존한다.
- `AppRoot`는 다음을 보장한다: `TimerServiceDriver`, `MatchSystem`, `PopupServiceBridge`, (옵션) `GameFlowManager` 자동 부착 및 서비스 등록.
- 전역 접근은 정적 필드 남발 대신 인터페이스 + `ServiceLocator` 또는 이벤트로 제공한다.

### 프리팹/씬 참조 규칙
- 금지: 프리팹 “컴포넌트”의 직렬화 참조(예: 스크립트 컴포넌트를 프리팹 자산에서 끌어와 필드에 넣는 행위).
- 허용: 프리팹 GameObject, ScriptableObject, 리소스 경로 참조.
- 권장: 씬 컴포넌트는 런타임에 `FindFirstObjectByType(Include Inactive)`로 1회 조회 후 캐시, 또는 `Register*` 패턴으로 주입.

### 코루틴 호스팅 규약
- 비활성화될 수 있는 컴포넌트는 `StartCoroutine`를 자기 자신에서 호출하지 않는다.
- 코루틴은 항상 활성 보장 호스트(`AppRoot`)에서 시작/중지한다.

### 팝업/이벤트
- 팝업 프리팹은 `PopupSettings(SO)`에서 공급한다. 우선순위: `GameSettingsManager.popups` → `Resources/PopupSettings`.
- 팝업 실행은 이벤트 `RequestShowPopup`로 요청하고, `PopupServiceBridge`가 `PopupManager`로 라우팅한다.

---

## 프로젝트 개선 권고(이 문서 준수 기준)

단기(우선)
- GameFlowManager 서비스화: `IGameFlowManager` 인터페이스 도입 후 `ServiceLocator`에 등록. 사용처는 런타임 조회 대신 인터페이스로 해석.
- 코루틴 유틸: `CoroutineHost.Run(IEnumerator)` 헬퍼 추가해 AppRoot 호스팅을 표준화(중복 제거).
- 에디터 검증: 프리팹 자산 내 “컴포넌트 직렬화 참조(type:3)” 탐지 스캐너/메뉴 추가, 발견 시 경고 및 고치기 링크 제공.
- 참조 캐싱: `GameFlowManager`가 찾은 `MatchBoxSpawner`/`Title UI`는 1회 조회 후 캐시하고, 파괴 이벤트에서 무효화.

중기
- PopupSettings 확장: 공통 팝업(Confirm/Toast/Snackbar)과 옵션(레이어, 정렬, 애니메이션) 표준화.
- 테스트: `DefaultBoardGenerator`/`IMatchResolver` 제약(GUARD) 검증용 간단 플레이모드 테스트 추가.
- 설정 인터페이스: `IGameSettingsProvider`로 `GameSettingsManager` 추상화해 테스트/치환 용이성 향상.

장기
- 명시적 DI로 점진 전환(필요 시): `ServiceLocator` 패턴을 유지하되, 핵심 경계는 생성자 주입/팩토리로 이행.
- UI 네비게이션 상태기계 문서화: Title↔InGame 전이, 팝업 스택 정책을 모델(YAML)로 병기.

---

## Strict Linking Rules (필수)

- 이름 기반 탐색 금지: Transform.Find("..."), GameObject.Find("...") 등 문자열 경로 의존 금지.
- 프리팹 내부 구조 접근은 직렬화 필드로 직접 연결. 필요 시 전용 앵커/레퍼런스 컴포넌트(예: MatchBoxPreviewAnchor, PreviewNode) 추가.
- 외부 프리팹 참조는 ScriptableObject(설정/주소)나 ServiceLocator/이벤트 경유로 간접 참조.
- 타입 기반 조회는 초기화 시 1회만 허용(FindFirstObjectByType), 이후 캐시. 반복 조회 금지.
- 예외: 런타임에 코드가 직접 생성/관리하는 내부 노드(예: Drag Layer)는 이름 태그 사용 가능. 외부 프리팹 구조에는 적용하지 않음.

## 변경 이력(추가)
- 2025-09-14: Unity 아키텍처 가이드 편입
  - S.O.L.I.D 요약/체크리스트, 싱글톤/구성 루트(AppRoot), 프리팹/씬 참조 규칙, 코루틴 호스팅 규약, 프로젝트 개선 권고 추가
