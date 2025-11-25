-- Math Quiz Game - Server Main Script (Simple Version)
print("🎮 Math Quiz Game Server Started!")

-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Load modules
local MathQuestions = require(ReplicatedStorage.Shared.Modules.MathQuestions)

-- Create remote events
local answerEvent = Instance.new("RemoteEvent")
answerEvent.Name = "AnswerClicked"
answerEvent.Parent = ReplicatedStorage

-- Player data
local playerData = {}

-- Initialize player
game.Players.PlayerAdded:Connect(function(player)
	print(player.Name .. " joined!")

	playerData[player.UserId] = {
		currentStage = 1,
		score = 0
	}

	-- Create leaderstats
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local scoreValue = Instance.new("IntValue")
	scoreValue.Name = "Score"
	scoreValue.Value = 0
	scoreValue.Parent = leaderstats

	local stageValue = Instance.new("IntValue")
	stageValue.Name = "Stage"
	stageValue.Value = 1
	stageValue.Parent = leaderstats
end)

-- Cleanup player
game.Players.PlayerRemoving:Connect(function(player)
	playerData[player.UserId] = nil
end)

-- Handle answer clicks
answerEvent.OnServerEvent:Connect(function(player, stageNumber, answer)
	local data = playerData[player.UserId]
	if not data then return end

	-- Get the correct answer for this stage
	local stage = workspace.Stages:FindFirstChild("Stage" .. stageNumber)
	if not stage then return end

	local correctAnswer = stage:GetAttribute("CorrectAnswer")

	if answer == correctAnswer then
		-- Correct!
		print(player.Name .. " got stage " .. stageNumber .. " correct!")

		data.score = data.score + 10
		data.currentStage = stageNumber + 1

		player.leaderstats.Score.Value = data.score
		player.leaderstats.Stage.Value = data.currentStage

		-- Teleport to next stage
		if stageNumber < 10 then
			local nextStage = workspace.Stages:FindFirstChild("Stage" .. (stageNumber + 1))
			if nextStage and nextStage:FindFirstChild("SpawnPoint") then
				player.Character:SetPrimaryPartCFrame(nextStage.SpawnPoint.CFrame + Vector3.new(0, 3, 0))
			end
		else
			-- Finished all stages!
			print(player.Name .. " completed all stages!")
		end
	else
		-- Wrong
		print(player.Name .. " got stage " .. stageNumber .. " wrong")
	end
end)

print("✅ Math Quiz Game ready!")
