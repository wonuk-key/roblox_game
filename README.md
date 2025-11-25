# Roblox Game Project

이 프로젝트는 Rojo를 사용하여 외부 에디터에서 Roblox 게임을 개발합니다.

## 필수 도구

1. **Roblox Studio** - 이미 설치됨
2. **Rojo** - 코드 동기화 도구
   - 다운로드: https://github.com/rojo-rbx/rojo/releases
   - 설치 후 PATH에 추가

## 프로젝트 구조

```
roblox/
├── src/
│   ├── server/      # 서버 사이드 스크립트
│   ├── client/      # 클라이언트 사이드 스크립트
│   └── shared/      # 공유 모듈
├── default.project.json  # Rojo 프로젝트 설정
└── README.md
```

## 사용 방법

### 1. Rojo 서버 시작
```bash
rojo serve
```

### 2. Roblox Studio에서 연결
1. Roblox Studio 열기
2. Plugins 탭에서 "Rojo" 플러그인 설치 (처음 한 번만)
3. Rojo 플러그인에서 "Connect" 클릭
4. 기본 포트(34872)로 연결

### 3. 개발 워크플로우
- 외부 에디터(VS Code, Claude Code 등)에서 Lua 파일 수정
- Rojo가 자동으로 변경사항을 Roblox Studio에 동기화
- Roblox Studio에서 실시간으로 테스트

## 빌드
```bash
rojo build -o game.rbxl
```

## 팁
- `src/server/` - ServerScriptService에 동기화
- `src/client/` - StarterPlayerScripts에 동기화
- `src/shared/` - ReplicatedStorage에 동기화
