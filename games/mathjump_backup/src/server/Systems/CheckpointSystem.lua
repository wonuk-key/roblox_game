-- Checkpoint System
-- Handles player respawn points

local CheckpointSystem = {}

-- Store player checkpoints
local playerCheckpoints = {}

-- Initialize checkpoint for a player
function CheckpointSystem.InitializePlayer(player)
	playerCheckpoints[player.UserId] = nil
	print("Checkpoint initialized for " .. player.Name)
end

-- Set a player's checkpoint
function CheckpointSystem.SetCheckpoint(player, checkpointNumber)
	playerCheckpoints[player.UserId] = checkpointNumber
	print(player.Name .. " reached checkpoint " .. checkpointNumber)
end

-- Get a player's current checkpoint
function CheckpointSystem.GetCheckpoint(player)
	return playerCheckpoints[player.UserId] or 0
end

-- Respawn player at their checkpoint
function CheckpointSystem.RespawnAtCheckpoint(player)
	local checkpointNumber = CheckpointSystem.GetCheckpoint(player)

	-- Find the checkpoint part in workspace
	local checkpointName = "Checkpoint" .. checkpointNumber
	local checkpoint = workspace:FindFirstChild("Checkpoints") and workspace.Checkpoints:FindFirstChild(checkpointName)

	if checkpoint and player.Character then
		local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
		if humanoidRootPart then
			-- Teleport player to checkpoint
			humanoidRootPart.CFrame = checkpoint.CFrame + Vector3.new(0, 5, 0)
			print(player.Name .. " respawned at " .. checkpointName)
		end
	else
		-- If no checkpoint found, respawn at spawn location
		player:LoadCharacter()
		print(player.Name .. " respawned at start")
	end
end

-- Clean up when player leaves
function CheckpointSystem.CleanupPlayer(player)
	playerCheckpoints[player.UserId] = nil
end

-- Setup checkpoint part
function CheckpointSystem.SetupCheckpointPart(checkpointPart, checkpointNumber)
	-- Make sure the part has proper properties
	checkpointPart.Name = "Checkpoint" .. checkpointNumber
	checkpointPart.CanCollide = false
	checkpointPart.Transparency = 0.5
	checkpointPart.BrickColor = BrickColor.new("Bright green")
	checkpointPart.Material = Enum.Material.Neon

	-- Touch detection
	checkpointPart.Touched:Connect(function(hit)
		local player = game.Players:GetPlayerFromCharacter(hit.Parent)
		if player then
			local currentCheckpoint = CheckpointSystem.GetCheckpoint(player)
			if checkpointNumber > currentCheckpoint then
				CheckpointSystem.SetCheckpoint(player, checkpointNumber)

				-- Visual feedback
				checkpointPart.BrickColor = BrickColor.new("Bright blue")
				task.wait(0.3)
				checkpointPart.BrickColor = BrickColor.new("Bright green")
			end
		end
	end)
end

return CheckpointSystem
