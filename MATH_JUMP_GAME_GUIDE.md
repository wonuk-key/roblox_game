# 수학 점프 게임 - 구현 가이드

## 개요
초등학생을 위한 수학 교육 게임입니다. 플레이어는 수학 문제를 풀면서 장애물 코스를 통과합니다.

## 프로젝트 구조

```
src/
├── server/
│   ├── init.server.lua                 # 메인 서버 스크립트
│   └── Systems/
│       ├── CheckpointSystem.lua        # 체크포인트 시스템
│       ├── ScoreSystem.lua             # 점수 및 통계 시스템
│       └── QuestionStageSystem.lua     # 문제 스테이지 시스템
├── client/
│   ├── init.client.lua                 # 메인 클라이언트 스크립트
│   └── UI/
│       └── GameUI.lua                  # 게임 UI 시스템
└── shared/
    └── Modules/
        └── MathQuestions.lua           # 수학 문제 생성기
```

## 시스템 설명

### 1. MathQuestions (수학 문제 생성기)
**위치**: `src/shared/Modules/MathQuestions.lua`

**기능**:
- 난이도별 수학 문제 자동 생성
- 덧셈, 뺄셈, 곱셈 지원
- 3개의 선택지 (정답 1개 + 오답 2개) 제공

**난이도 레벨**:
- **EASY (1-2학년)**: 한 자리 수 (1-10)
- **MEDIUM (3-4학년)**: 두 자리 수 (10-50)
- **HARD (5-6학년)**: 세 자리 수 (20-100)

**사용 예시**:
```lua
local MathQuestions = require(game.ReplicatedStorage.Shared.MathQuestions)

-- 쉬운 문제 생성
local question = MathQuestions.GenerateQuestion(MathQuestions.Difficulty.EASY)
print(question.question)  -- "7 + 5 = ?"
print(question.answer)    -- 12
print(question.choices)   -- {12, 15, 10} (랜덤 순서)

-- 스테이지 기반 난이도
local difficulty = MathQuestions.GetDifficultyForStage(5)
```

### 2. CheckpointSystem (체크포인트 시스템)
**위치**: `src/server/Systems/CheckpointSystem.lua`

**기능**:
- 플레이어의 진행 상황 저장
- 죽었을 때 마지막 체크포인트로 리스폰
- 체크포인트 터치 감지 및 시각적 피드백

**사용 예시**:
```lua
local CheckpointSystem = require(script.Systems.CheckpointSystem)

-- 플레이어 초기화
CheckpointSystem.InitializePlayer(player)

-- 체크포인트 설정
CheckpointSystem.SetCheckpoint(player, 3)

-- 체크포인트로 리스폰
CheckpointSystem.RespawnAtCheckpoint(player)
```

### 3. QuestionStageSystem (문제 스테이지 시스템)
**위치**: `src/server/Systems/QuestionStageSystem.lua`

**기능**:
- 각 스테이지에 문제 표시
- 3개의 답 플랫폼 생성
- 정답/오답 처리 및 피드백

**동작 방식**:
1. 스테이지에 3D 텍스트로 문제 표시
2. 3개의 플랫폼에 각각 다른 답 표시
3. 플레이어가 플랫폼을 밟으면:
   - **정답**: 초록색 효과, 다음 스테이지로 진행
   - **오답**: 빨간색 효과, 플레이어 사망 (체크포인트로 리스폰)

### 4. ScoreSystem (점수 시스템)
**위치**: `src/server/Systems/ScoreSystem.lua`

**기능**:
- 점수 관리 및 리더보드 표시
- 정답/오답 통계 기록
- 연속 정답 스트릭(Streak) 추적
- 정확도 계산

**점수 계산**:
```lua
기본 점수 = 10점
스트릭 보너스 = 현재 스트릭 × 2
총 점수 = 기본 점수 + 스트릭 보너스

예시:
- 1번 정답: 10 + (1 × 2) = 12점
- 2번 연속 정답: 10 + (2 × 2) = 14점
- 3번 연속 정답: 10 + (3 × 2) = 16점
```

### 5. GameUI (게임 UI)
**위치**: `src/client/UI/GameUI.lua`

**기능**:
- 점수, 스트릭, 정확도 표시
- 정답/오답 피드백 메시지
- 실시간 통계 업데이트

**UI 요소**:
- **피드백 라벨**: 정답/오답 시 화면 중앙에 표시
- **통계 프레임** (우측 상단):
  - Score: 현재 점수
  - Streak: 현재 연속 정답 수
  - Accuracy: 정확도 퍼센트

## Roblox Studio 설정

### 1. Workspace 구조

게임이 작동하려면 Roblox Studio에서 다음과 같은 구조를 만들어야 합니다:

```
Workspace
├── Checkpoints/              # 체크포인트 폴더
│   ├── Checkpoint0          # 시작 지점
│   ├── Checkpoint1          # 스테이지 1 체크포인트
│   ├── Checkpoint2          # 스테이지 2 체크포인트
│   └── ...
└── Stages/                   # 스테이지 폴더
    ├── Stage1/
    │   └── Center           # 중심 Part (문제가 여기에 표시됨)
    ├── Stage2/
    │   └── Center
    └── ...
```

### 2. 체크포인트 만들기

각 체크포인트는 다음과 같이 설정:

1. **Part 생성**
   - 이름: `Checkpoint0`, `Checkpoint1`, etc.
   - 크기: 10 x 1 x 10 정도
   - Anchored: true
   - CanCollide: false

2. **Checkpoints 폴더에 넣기**
   - Workspace에 "Checkpoints" 폴더 생성
   - 모든 체크포인트를 이 폴더 안에 넣기

### 3. 스테이지 만들기

각 스테이지는 다음과 같이 설정:

1. **Folder 생성**
   - 이름: `Stage1`, `Stage2`, etc.
   - Workspace에 "Stages" 폴더 생성
   - 각 스테이지 폴더를 Stages 안에 넣기

2. **Center Part 만들기**
   - 각 스테이지 폴더 안에 "Center"라는 Part 생성
   - 이 Part의 위치에 문제와 답 플랫폼이 생성됨
   - Transparency: 1 (보이지 않게)
   - CanCollide: false

3. **스테이지 플랫폼 (선택사항)**
   - 플레이어가 서 있을 플랫폼 추가
   - Center Part 아래에 배치

### 4. 예시 레이아웃

```
스테이지 1:
  [시작 플랫폼]
       ↓
  [문제 표시: "3 + 4 = ?"]
       ↓
  [답 플랫폼]  [답 플랫폼]  [답 플랫폼]
      5            7            9
       ↓
  [체크포인트 1]
```

### 5. 빠른 설정 팁

**방법 1: 수동 설정**
1. Workspace에 Checkpoints 폴더 생성
2. Workspace에 Stages 폴더 생성
3. Part를 생성하고 이름을 Checkpoint0로 변경
4. Checkpoints 폴더로 드래그
5. 복사해서 Checkpoint1, 2, 3... 만들기
6. Stages 폴더 안에 Stage1, Stage2... 폴더 생성
7. 각 Stage 폴더에 Center Part 추가

**방법 2: 스크립트 자동 생성 (추후 추가 가능)**
- 서버 스크립트에서 자동으로 체크포인트와 스테이지 생성

## 클라이언트 스크립트 업데이트

`src/client/init.client.lua` 파일을 다음 내용으로 업데이트하세요:

```lua
-- Math Jump Game - Client Main Script
local player = game.Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")

print("Math Jump Game client started for " .. player.Name)

-- Load UI module
local GameUI = require(script.UI.GameUI)

-- Create the game UI
local ui = GameUI.CreateUI()

-- Wait for remote events
local questionAnsweredEvent = ReplicatedStorage:WaitForChild("QuestionAnswered")
local updateStatsEvent = ReplicatedStorage:WaitForChild("UpdateStats")

-- Handle question answered feedback
questionAnsweredEvent.OnClientEvent:Connect(function(isCorrect, stageNumber)
	if isCorrect then
		GameUI.ShowFeedback(true, "정답! 🎉")
		print("Stage " .. stageNumber .. " completed!")
	else
		GameUI.ShowFeedback(false, "오답! 다시 도전하세요!")
	end
end)

-- Handle stats update
updateStatsEvent.OnClientEvent:Connect(function(score, streak, accuracy)
	GameUI.UpdateStats(score, streak, accuracy)
end)

-- Character loaded
player.CharacterAdded:Connect(function(character)
	print("Character loaded!")

	-- Reset UI on spawn
	GameUI.UpdateStats(0, 0, 0)
end)

print("Math Jump Game client ready!")
```

## 게임 테스트

### 1. Studio에서 테스트

1. **Roblox Studio 확인**
   - Rojo가 연결되어 있는지 확인
   - Output 창에 "Math Jump Game Server Started!" 메시지 확인

2. **Workspace 설정 확인**
   - Checkpoints 폴더와 Stages 폴더가 있는지 확인
   - 경고 메시지가 있다면 누락된 항목 생성

3. **Play 버튼 클릭 (F5)**
   - 환영 메시지 확인
   - UI가 우측 상단에 나타나는지 확인

4. **첫 스테이지 테스트**
   - Stage1로 이동
   - 문제가 표시되는지 확인
   - 답 플랫폼이 3개 나타나는지 확인
   - 정답 플랫폼 밟기 → 초록색 효과, 다음 진행
   - 오답 플랫폼 밟기 → 빨간색 효과, 리스폰

### 2. 문제 해결

**문제**: "Stages folder not found" 경고
- **해결**: Workspace에 "Stages" 폴더 생성

**문제**: "Stage X is missing a 'Center' part!"
- **해결**: 해당 Stage 폴더 안에 "Center"라는 Part 생성

**문제**: 문제가 표시되지 않음
- **해결**: Center Part의 위치 확인 (높이 조정 필요할 수 있음)

**문제**: 답 플랫폼이 안 보임
- **해결**: Center Part의 위치를 더 높게 설정

**문제**: UI가 보이지 않음
- **해결**: Output 창에서 에러 확인, client 스크립트 업데이트 확인

## 확장 아이디어

### 1. 추가 기능
- [ ] 골인 지점 및 완료 보상
- [ ] 타이머 시스템 (제한 시간 내에 풀기)
- [ ] 힌트 시스템 (포인트 사용해서 힌트 얻기)
- [ ] 난이도 선택 (쉬움/보통/어려움)
- [ ] 배지 시스템 (10문제 클리어, 오답 없이 클리어 등)

### 2. 멀티플레이어
- [ ] 친구와 함께 레이스
- [ ] 협동 모드 (함께 문제 풀기)
- [ ] 리더보드 (전체 플레이어 순위)

### 3. 교육 콘텐츠
- [ ] 다른 과목 추가 (영어, 과학, 역사)
- [ ] 선생님 모드 (커스텀 문제 추가)
- [ ] 학습 리포트 (어떤 문제를 틀렸는지 기록)
- [ ] 오답노트 기능

### 4. 비주얼 개선
- [ ] 파티클 효과 (정답 시 별 효과 등)
- [ ] 효과음 및 배경음악
- [ ] 캐릭터 커스터마이징
- [ ] 테마별 맵 디자인

## 다음 단계

1. **Roblox Studio에서 맵 만들기**
   - Checkpoints 폴더 및 체크포인트 생성
   - Stages 폴더 및 10개 스테이지 생성
   - 각 스테이지에 플랫폼과 장애물 배치

2. **클라이언트 스크립트 업데이트**
   - `src/client/init.client.lua` 파일 수정

3. **테스트 및 디버깅**
   - 각 스테이지 테스트
   - 문제 난이도 조절
   - UI 위치 및 크기 조정

4. **퍼블리시**
   - 게임 저장
   - Roblox에 퍼블리시
   - 친구 초대해서 테스트

## 참고사항

- 모든 코드는 Rojo를 통해 자동 동기화됩니다
- Roblox Studio에서 직접 스크립트를 수정하면 Claude Code의 파일과 충돌할 수 있습니다
- 맵과 오브젝트는 Studio에서, 코드는 Claude Code에서 작업하는 것을 추천합니다
