# Roblox Studio + Claude Code 연동 설정 기록

## 날짜
2025-11-14

## 설정 완료 항목

### 1. 프로젝트 구조 생성
- 위치: `H:/Project/roblox`
- 구조:
  ```
  roblox/
  ├── src/
  │   ├── server/
  │   │   └── init.server.lua      # 서버 메인 스크립트
  │   ├── client/
  │   │   └── init.client.lua      # 클라이언트 메인 스크립트
  │   └── shared/
  │       └── Config.lua            # 공유 설정 모듈
  ├── default.project.json          # Rojo 설정 파일
  ├── rojo.exe                      # Rojo 실행 파일 (v7.6.1)
  ├── .gitignore
  └── README.md
  ```

### 2. Rojo 설치 및 설정
- **버전**: Rojo 7.6.1
- **위치**: 프로젝트 최상위 폴더에 `rojo.exe` 복사
- **서버 실행**: `./rojo.exe serve`
- **포트**: 34872
- **상태**: ✅ 실행 중

### 3. Rojo 플러그인 설치
- **설치 방법**: `./rojo.exe plugin install`
- **플러그인 위치**: `%LOCALAPPDATA%/Roblox/Plugins/RojoManagedPlugin.rbxm`
- **상태**: ✅ 설치 완료

### 4. Roblox Studio 설정
- **설치 위치**: `C:\Users\최원욱_PC\AppData\Local\Roblox\Versions\version-874602c66c70451a\RobloxStudioBeta.exe`
- **Rojo 연결**: localhost:34872
- **상태**: ✅ 연결 완료

### 5. 동기화 테스트
- ServerScriptService > Server 스크립트 확인 완료
- Claude Code에서 수정한 내용이 Roblox Studio에 실시간 반영 확인
- **상태**: ✅ 정상 작동

## 현재 작성된 코드

### server/init.server.lua
```lua
-- Server Main Script
print("🎮 Roblox Game Server Started!")
print("✅ Rojo connection working!")

-- Example: Player joined event
game.Players.PlayerAdded:Connect(function(player)
    print(player.Name .. " joined the game!")

    -- Give player a welcome message
    local message = Instance.new("Message")
    message.Text = "Welcome to the game, " .. player.Name .. "!"
    message.Parent = workspace
    task.wait(3)
    message:Destroy()
end)

game.Players.PlayerRemoving:Connect(function(player)
    print(player.Name .. " left the game!")
end)
```

### client/init.client.lua
```lua
-- Client Main Script
local player = game.Players.LocalPlayer

print("Client started for " .. player.Name)

-- Wait for character to load
player.CharacterAdded:Connect(function(character)
    print("Character loaded!")
end)
```

### shared/Config.lua
```lua
-- Shared Configuration
local Config = {
    GameName = "My Roblox Game",
    Version = "0.1.0",
    Debug = true
}

return Config
```

## 개발 워크플로우

1. **코드 편집**: Claude Code에서 `src/` 폴더 내 Lua 파일 수정
2. **자동 동기화**: Rojo가 변경사항을 자동으로 Roblox Studio에 실시간 반영
3. **테스트**: Roblox Studio에서 Play(F5) 버튼으로 즉시 테스트
4. **반복**: 코드 수정 → 자동 동기화 → 테스트

## 유용한 명령어

### Rojo 서버 시작
```bash
./rojo.exe serve
```

### Rojo 서버 중지
- `/bashes` 명령어로 실행 중인 프로세스 확인 후 중지

### 빌드 (게임 파일 생성)
```bash
./rojo.exe build -o game.rbxl
```

## 주요 개념

### init.server.lua
- 서버에서만 실행되는 스크립트
- ServerScriptService에 배치
- 게임 로직, 데이터 관리 등

### init.client.lua
- 클라이언트(플레이어)에서만 실행되는 스크립트
- StarterPlayerScripts에 배치
- UI, 입력 처리 등

### 공유 모듈
- ReplicatedStorage에 배치
- 서버와 클라이언트 모두에서 접근 가능
- 설정, 유틸리티 함수 등

## 다음 단계

게임 개발을 시작할 준비 완료!

가능한 게임 아이디어:
1. 오비(Obby) 게임 - 장애물 코스
2. 클리커/타이쿤 게임
3. 태그/술래잡기 게임
4. 시뮬레이터 게임
5. 기타 커스텀 게임

## 트러블슈팅

### Roblox Studio 바로가기가 작동하지 않을 때
- 직접 실행: `C:\Users\최원욱_PC\AppData\Local\Roblox\Versions\version-874602c66c70451a\RobloxStudioBeta.exe`

### Rojo 연결이 안 될 때
1. Rojo 서버가 실행 중인지 확인
2. 포트 34872가 사용 가능한지 확인
3. Roblox Studio 재시작

### init 파일이 안 보일 때
- `init.server.lua` → 폴더 자체가 Script로 표시됨
- 폴더를 더블클릭해서 코드 확인

## 참고 링크
- Rojo 공식 문서: https://rojo.space/
- Roblox 개발자 허브: https://create.roblox.com/docs
