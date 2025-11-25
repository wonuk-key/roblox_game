# 간단한 수학 퀴즈 게임 - Roblox Studio 맵 만들기 가이드

## 🎮 게임 컨셉
- WASD로 걸어다니기만 하면 됨 (점프 불필요)
- 각 스테이지에 문제판과 답 버튼 3개
- 버튼을 클릭해서 답 선택
- 맞히면 다음 스테이지로 텔레포트

## 📦 Roblox Studio에서 맵 만들기

### 1단계: 바닥 만들기
1. Insert → Part
2. 이름: `Baseplate`
3. Size: `512, 1, 512`
4. Position: `0, 0, 0`
5. Anchored: ✅ 체크
6. BrickColor: Bright green
7. Material: Grass

### 2단계: Stages 폴더 만들기
1. Workspace에서 우클릭 → Insert Object → Folder
2. 이름: `Stages`

### 3단계: Stage 1 만들기 (예시)

#### 3-1. Stage 폴더
1. Stages 폴더 안에 Folder 생성
2. 이름: `Stage1`

#### 3-2. 플랫폼
1. Insert → Part
2. Parent: `Stage1`
3. 이름: `Platform`
4. Size: `40, 2, 40` (큰 플랫폼)
5. Position: `0, 6, 0`
6. Anchored: ✅
7. BrickColor: Bright blue

#### 3-3. 문제판
1. Insert → Part
2. Parent: `Stage1`
3. 이름: `QuestionBoard`
4. Size: `25, 12, 1` (넓은 판)
5. Position: `0, 12, -18` (플랫폼 뒤쪽)
6. Anchored: ✅
7. BrickColor: Dark green

8. QuestionBoard에 SurfaceGui 추가:
   - Insert Object → SurfaceGui
   - Face: Front
   - SizingMode: PixelsPerStud

9. SurfaceGui에 TextLabel 추가:
   - Size: `{1, 0}, {1, 0}`
   - Text: `"5 + 3 = ?"`
   - TextScaled: ✅
   - Font: GothamBold
   - TextColor3: White
   - BackgroundTransparency: 1

#### 3-4. 답 버튼 3개 만들기

**버튼 1 (오답)**
1. Insert → Part
2. Parent: `Stage1`
3. 이름: `AnswerButton`
4. Size: `8, 5, 4`
5. Position: `-12, 8, 0` (왼쪽)
6. Anchored: ✅
7. BrickColor: Bright yellow
8. Attributes 추가:
   - `StageNumber` (Number): `1`
   - `Answer` (Number): `7`
9. Insert Object → ClickDetector (버튼 안에)
10. ClickDetector MaxActivationDistance: `20`
11. SurfaceGui + TextLabel 추가 (답 표시):
    - Text: `"7"`
    - TextScaled: ✅

**버튼 2 (정답)**
1. 위와 같은 방법으로 만들기
2. Position: `0, 8, 0` (가운데)
3. Attributes:
   - `StageNumber`: `1`
   - `Answer`: `8`
4. TextLabel Text: `"8"`

**버튼 3 (오답)**
1. 위와 같은 방법으로 만들기
2. Position: `12, 8, 0` (오른쪽)
3. Attributes:
   - `StageNumber`: `1`
   - `Answer`: `9`
4. TextLabel Text: `"9"`

#### 3-5. Stage 1 Attribute 설정
**Stage1 폴더에 Attribute 추가:**
- `CorrectAnswer` (Number): `8`

#### 3-6. SpawnPoint 추가
1. Insert → Part
2. Parent: `Stage1`
3. 이름: `SpawnPoint`
4. Size: `2, 1, 2`
5. Position: `0, 7, 15` (플랫폼 앞쪽)
6. Transparency: `1` (투명)
7. CanCollide: ❌
8. Anchored: ✅

### 4단계: Stage 2~10 만들기
Stage1을 복사해서 다음 스테이지들 만들기:
- Stage2 Position: `0, 6, 60`
- Stage3 Position: `0, 6, 120`
- Stage4 Position: `0, 6, 180`
- ... (Z축으로 60씩 증가)

각 스테이지마다:
- 문제판 텍스트 변경
- 답 버튼 숫자 변경
- Stage 폴더의 `CorrectAnswer` Attribute 변경

### 5단계: 스폰 위치 설정
1. Workspace에서 SpawnLocation 찾기
2. Position: `0, 7, -30` (Stage1 앞쪽)

## ✅ 완료!
이제 Play를 눌러서 게임을 테스트하세요!

- WASD로 이동
- 마우스로 답 버튼 클릭
- 정답을 맞히면 다음 스테이지로 텔레포트

## 🎨 커스터마이징 팁
- 문제를 더 어렵게 만들기
- 버튼 색상 바꾸기
- 스테이지 꾸미기 (기둥, 장식 등)
- BGM 추가하기
