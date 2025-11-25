-- Game UI
-- Handles client-side UI for the math game

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local GameUI = {}

-- Create main UI
function GameUI.CreateUI()
	-- Create ScreenGui
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "MathGameUI"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	-- Feedback label (for correct/wrong answers)
	local feedbackLabel = Instance.new("TextLabel")
	feedbackLabel.Name = "FeedbackLabel"
	feedbackLabel.Size = UDim2.new(0, 400, 0, 100)
	feedbackLabel.Position = UDim2.new(0.5, -200, 0.3, 0)
	feedbackLabel.BackgroundColor3 = Color3.new(0, 0, 0)
	feedbackLabel.BackgroundTransparency = 0.5
	feedbackLabel.TextColor3 = Color3.new(1, 1, 1)
	feedbackLabel.TextScaled = true
	feedbackLabel.Font = Enum.Font.GothamBold
	feedbackLabel.Text = ""
	feedbackLabel.Visible = false
	feedbackLabel.Parent = screenGui

	-- Stats display (top right)
	local statsFrame = Instance.new("Frame")
	statsFrame.Name = "StatsFrame"
	statsFrame.Size = UDim2.new(0, 250, 0, 120)
	statsFrame.Position = UDim2.new(1, -260, 0, 10)
	statsFrame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
	statsFrame.BackgroundTransparency = 0.3
	statsFrame.BorderSizePixel = 0
	statsFrame.Parent = screenGui

	-- Round corners
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = statsFrame

	-- Score label
	local scoreLabel = Instance.new("TextLabel")
	scoreLabel.Name = "ScoreLabel"
	scoreLabel.Size = UDim2.new(1, -20, 0, 30)
	scoreLabel.Position = UDim2.new(0, 10, 0, 10)
	scoreLabel.BackgroundTransparency = 1
	scoreLabel.TextColor3 = Color3.new(1, 0.9, 0)
	scoreLabel.TextScaled = true
	scoreLabel.Font = Enum.Font.GothamBold
	scoreLabel.Text = "Score: 0"
	scoreLabel.TextXAlignment = Enum.TextXAlignment.Left
	scoreLabel.Parent = statsFrame

	-- Streak label
	local streakLabel = Instance.new("TextLabel")
	streakLabel.Name = "StreakLabel"
	streakLabel.Size = UDim2.new(1, -20, 0, 30)
	streakLabel.Position = UDim2.new(0, 10, 0, 45)
	streakLabel.BackgroundTransparency = 1
	streakLabel.TextColor3 = Color3.new(0, 1, 0.5)
	streakLabel.TextScaled = true
	streakLabel.Font = Enum.Font.GothamBold
	streakLabel.Text = "Streak: 0"
	streakLabel.TextXAlignment = Enum.TextXAlignment.Left
	streakLabel.Parent = statsFrame

	-- Accuracy label
	local accuracyLabel = Instance.new("TextLabel")
	accuracyLabel.Name = "AccuracyLabel"
	accuracyLabel.Size = UDim2.new(1, -20, 0, 30)
	accuracyLabel.Position = UDim2.new(0, 10, 0, 80)
	accuracyLabel.BackgroundTransparency = 1
	accuracyLabel.TextColor3 = Color3.new(0.5, 0.8, 1)
	accuracyLabel.TextScaled = true
	accuracyLabel.Font = Enum.Font.GothamBold
	accuracyLabel.Text = "Accuracy: 0%"
	accuracyLabel.TextXAlignment = Enum.TextXAlignment.Left
	accuracyLabel.Parent = statsFrame

	print("Game UI created")
	return screenGui
end

-- Show feedback message
function GameUI.ShowFeedback(isCorrect, message)
	local ui = playerGui:FindFirstChild("MathGameUI")
	if not ui then return end

	local feedbackLabel = ui:FindFirstChild("FeedbackLabel")
	if not feedbackLabel then return end

	-- Set message and color
	feedbackLabel.Text = message or (isCorrect and "정답!" or "오답!")
	feedbackLabel.TextColor3 = isCorrect and Color3.new(0, 1, 0) or Color3.new(1, 0, 0)
	feedbackLabel.BackgroundColor3 = isCorrect and Color3.new(0, 0.5, 0) or Color3.new(0.5, 0, 0)

	-- Show with animation
	feedbackLabel.Visible = true
	feedbackLabel.TextTransparency = 0
	feedbackLabel.BackgroundTransparency = 0.3

	-- Fade out after delay
	task.wait(1.5)

	for i = 0, 1, 0.1 do
		feedbackLabel.TextTransparency = i
		feedbackLabel.BackgroundTransparency = 0.3 + (0.7 * i)
		task.wait(0.05)
	end

	feedbackLabel.Visible = false
end

-- Update stats display
function GameUI.UpdateStats(score, streak, accuracy)
	local ui = playerGui:FindFirstChild("MathGameUI")
	if not ui then return end

	local statsFrame = ui:FindFirstChild("StatsFrame")
	if not statsFrame then return end

	local scoreLabel = statsFrame:FindFirstChild("ScoreLabel")
	local streakLabel = statsFrame:FindFirstChild("StreakLabel")
	local accuracyLabel = statsFrame:FindFirstChild("AccuracyLabel")

	if scoreLabel then
		scoreLabel.Text = "Score: " .. (score or 0)
	end

	if streakLabel then
		streakLabel.Text = "Streak: " .. (streak or 0)
	end

	if accuracyLabel then
		accuracyLabel.Text = "Accuracy: " .. (accuracy or 0) .. "%"
	end
end

return GameUI
