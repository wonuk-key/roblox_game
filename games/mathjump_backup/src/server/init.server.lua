-- Math Jump Game - Server Main Script
print("🎮 Math Jump Game Server Started!")
print("✅ Rojo connection working!")

-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Load systems
local CheckpointSystem = require(script.Systems.CheckpointSystem)
local ScoreSystem = require(script.Systems.ScoreSystem)
local QuestionStageSystem = require(script.Systems.QuestionStageSystem)
local MapGenerator = require(script.Systems.MapGenerator)

-- Create remote events for client communication
local questionAnsweredEvent = Instance.new("RemoteEvent")
questionAnsweredEvent.Name = "QuestionAnswered"
questionAnsweredEvent.Parent = ReplicatedStorage

local updateStatsEvent = Instance.new("RemoteEvent")
updateStatsEvent.Name = "UpdateStats"
updateStatsEvent.Parent = ReplicatedStorage

-- Player joined event
game.Players.PlayerAdded:Connect(function(player)
	print(player.Name .. " joined Math Jump Game!")

	-- Initialize systems for player
	CheckpointSystem.InitializePlayer(player)
	ScoreSystem.InitializePlayer(player)

	-- Welcome message
	local message = Instance.new("Message")
	message.Text = "환영합니다, " .. player.Name .. "! 수학 문제를 풀며 골인 지점까지 달려보세요!"
	message.Parent = workspace
	task.wait(4)
	message:Destroy()

	-- Handle character respawn
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid")

		-- When player dies, respawn at checkpoint
		humanoid.Died:Connect(function()
			task.wait(3)
			CheckpointSystem.RespawnAtCheckpoint(player)
		end)
	end)
end)

-- Player leaving event
game.Players.PlayerRemoving:Connect(function(player)
	print(player.Name .. " left the game!")

	-- Cleanup systems
	CheckpointSystem.CleanupPlayer(player)
	ScoreSystem.CleanupPlayer(player)
end)

-- Initialize game stages
-- This will be called after the map is set up
function InitializeStages()
	-- Wait for workspace setup
	local stagesFolder = workspace:WaitForChild("Stages", 10)
	if not stagesFolder then
		warn("Stages folder not found in workspace! Please create it in Roblox Studio.")
		return
	end

	-- Create question stages (10 stages total)
	for i = 1, 10 do
		local stageName = "Stage" .. i
		local stageFolder = stagesFolder:FindFirstChild(stageName)

		if stageFolder then
			-- Find the center position of the stage
			local centerPart = stageFolder:FindFirstChild("Center")
			if centerPart then
				QuestionStageSystem.CreateStage(i, centerPart.Position)
			else
				warn("Stage " .. i .. " is missing a 'Center' part!")
			end
		else
			warn("Stage " .. i .. " folder not found!")
		end
	end

	print("All stages initialized!")
end

-- Setup checkpoints
function InitializeCheckpoints()
	local checkpointsFolder = workspace:WaitForChild("Checkpoints", 10)
	if not checkpointsFolder then
		warn("Checkpoints folder not found! Please create it in Roblox Studio.")
		return
	end

	for i = 0, 10 do
		local checkpointName = "Checkpoint" .. i
		local checkpoint = checkpointsFolder:FindFirstChild(checkpointName)

		if checkpoint then
			CheckpointSystem.SetupCheckpointPart(checkpoint, i)
			print("Checkpoint " .. i .. " setup complete")
		end
	end
end

-- Handle question answered event
questionAnsweredEvent.OnServerEvent:Connect(function(player, isCorrect, stageNumber)
	if isCorrect then
		local points = ScoreSystem.RecordCorrectAnswer(player, stageNumber)
		print(player.Name .. " earned " .. points .. " points!")
	else
		ScoreSystem.RecordWrongAnswer(player)
	end

	-- Send stats update to client
	local stats = ScoreSystem.GetStats(player)
	local score = ScoreSystem.GetScore(player)
	local accuracy = ScoreSystem.GetAccuracy(player)

	updateStatsEvent:FireClient(player, score, stats.currentStreak, accuracy)
end)

-- Wait a bit for workspace to load, then initialize
task.wait(2)
print("Initializing game...")

-- Check if map needs to be generated
local stagesFolder = workspace:FindFirstChild("Stages")
local checkpointsFolder = workspace:FindFirstChild("Checkpoints")

if not stagesFolder or not checkpointsFolder then
	print("🏗️ Map not found, generating automatically...")
	MapGenerator.GenerateMap()
	task.wait(1)  -- Wait for map to be created
end

-- Initialize game systems
InitializeCheckpoints()
InitializeStages()

print("✅ Math Jump Game ready!")
print("📚 Players can now join and play!")
