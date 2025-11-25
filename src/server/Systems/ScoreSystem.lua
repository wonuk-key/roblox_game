-- Score System
-- Manages player scores and statistics

local ScoreSystem = {}

-- Store player scores
local playerScores = {}
local playerStats = {}

-- Initialize score for a player
function ScoreSystem.InitializePlayer(player)
	playerScores[player.UserId] = 0
	playerStats[player.UserId] = {
		correctAnswers = 0,
		wrongAnswers = 0,
		currentStreak = 0,
		bestStreak = 0,
		totalQuestions = 0
	}

	-- Create leaderstats
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local score = Instance.new("IntValue")
	score.Name = "Score"
	score.Value = 0
	score.Parent = leaderstats

	local stage = Instance.new("IntValue")
	stage.Name = "Stage"
	stage.Value = 0
	stage.Parent = leaderstats

	print("Score initialized for " .. player.Name)
end

-- Add points to player
function ScoreSystem.AddScore(player, points)
	if not playerScores[player.UserId] then return end

	playerScores[player.UserId] = playerScores[player.UserId] + points

	-- Update leaderstats
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		local score = leaderstats:FindFirstChild("Score")
		if score then
			score.Value = playerScores[player.UserId]
		end
	end

	print(player.Name .. " earned " .. points .. " points! Total: " .. playerScores[player.UserId])
end

-- Get player score
function ScoreSystem.GetScore(player)
	return playerScores[player.UserId] or 0
end

-- Record correct answer
function ScoreSystem.RecordCorrectAnswer(player, stageNumber)
	if not playerStats[player.UserId] then return end

	local stats = playerStats[player.UserId]
	stats.correctAnswers = stats.correctAnswers + 1
	stats.totalQuestions = stats.totalQuestions + 1
	stats.currentStreak = stats.currentStreak + 1

	if stats.currentStreak > stats.bestStreak then
		stats.bestStreak = stats.currentStreak
	end

	-- Calculate points based on streak
	local basePoints = 10
	local streakBonus = stats.currentStreak * 2
	local totalPoints = basePoints + streakBonus

	ScoreSystem.AddScore(player, totalPoints)

	-- Update stage in leaderstats
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		local stage = leaderstats:FindFirstChild("Stage")
		if stage then
			stage.Value = stageNumber
		end
	end

	return totalPoints
end

-- Record wrong answer
function ScoreSystem.RecordWrongAnswer(player)
	if not playerStats[player.UserId] then return end

	local stats = playerStats[player.UserId]
	stats.wrongAnswers = stats.wrongAnswers + 1
	stats.totalQuestions = stats.totalQuestions + 1
	stats.currentStreak = 0  -- Reset streak

	print(player.Name .. " streak reset")
end

-- Get player statistics
function ScoreSystem.GetStats(player)
	return playerStats[player.UserId]
end

-- Calculate accuracy percentage
function ScoreSystem.GetAccuracy(player)
	local stats = playerStats[player.UserId]
	if not stats or stats.totalQuestions == 0 then return 0 end

	return math.floor((stats.correctAnswers / stats.totalQuestions) * 100)
end

-- Clean up when player leaves
function ScoreSystem.CleanupPlayer(player)
	-- Could save to DataStore here
	playerScores[player.UserId] = nil
	playerStats[player.UserId] = nil
end

return ScoreSystem
