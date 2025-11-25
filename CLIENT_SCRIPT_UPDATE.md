# 클라이언트 스크립트 업데이트 필요

`src/client/init.client.lua` 파일을 다음 내용으로 업데이트해주세요:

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
		GameUI.ShowFeedback(false, "오답! 다시 시도하세요!")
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

## 또는 Roblox Studio에서 직접:

1. ServerScriptService > Server 옆에 있는 Client 스크립트를 찾으세요
2. 위 코드로 교체하세요

파일 저장 후 게임을 다시 시작하세요!
