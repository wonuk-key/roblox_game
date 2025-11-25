-- Question Stage System
-- Manages question stages and answer platforms

local QuestionStageSystem = {}

local MathQuestions = require(game.ReplicatedStorage.Shared.Modules.MathQuestions)

-- Store active stages
local activeStages = {}

-- Create a 3D text label
local function create3DText(text, position, color, size)
	local part = Instance.new("Part")
	part.Size = size or Vector3.new(10, 5, 0.1)  -- 훨씬 크게!
	part.Position = position
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 1
	part.Name = "TextDisplay"

	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Parent = part
	surfaceGui.Face = Enum.NormalId.Front
	surfaceGui.AlwaysOnTop = true
	surfaceGui.CanvasSize = Vector2.new(200, 100)

	local textLabel = Instance.new("TextLabel")
	textLabel.Parent = surfaceGui
	textLabel.Size = UDim2.new(1, 0, 1, 0)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = text
	textLabel.TextColor3 = color or Color3.new(1, 1, 1)
	textLabel.TextScaled = true
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextStrokeTransparency = 0

	return part
end

-- Create answer platform
local function createAnswerPlatform(position, answer, isCorrect, stage)
	local platform = Instance.new("Part")
	platform.Size = Vector3.new(10, 1, 10)  -- 더 크게
	platform.Position = position
	platform.Anchored = true
	platform.BrickColor = BrickColor.new("Bright yellow")  -- 눈에 잘 띄는 색
	platform.Material = Enum.Material.SmoothPlastic
	platform.Name = "AnswerPlatform"

	-- Add answer text above platform (더 크고 위에)
	local textPosition = position + Vector3.new(0, 5, 0)
	local textSize = Vector3.new(8, 4, 0.1)
	local textPart = create3DText(tostring(answer), textPosition, Color3.new(1, 1, 0), textSize)
	textPart.Parent = platform

	-- Store answer data
	platform:SetAttribute("Answer", answer)
	platform:SetAttribute("IsCorrect", isCorrect)
	platform:SetAttribute("StageNumber", stage)

	return platform
end

-- Setup a question stage
function QuestionStageSystem.CreateStage(stageNumber, centerPosition)
	local difficulty = MathQuestions.GetDifficultyForStage(stageNumber)
	local questionData = MathQuestions.GenerateQuestion(difficulty)

	-- Create question display (플레이어 앞, 눈높이에)
	local questionPosition = centerPosition + Vector3.new(0, 8, -8)  -- 앞쪽, 눈높이
	local questionSize = Vector3.new(15, 6, 0.1)  -- 훨씬 크게!
	local questionText = create3DText(questionData.question, questionPosition, Color3.new(1, 1, 0), questionSize)
	questionText.Name = "QuestionDisplay_" .. stageNumber
	questionText.Parent = workspace.Stages["Stage" .. stageNumber]

	-- Create 3 answer platforms
	local platforms = {}
	local spacing = 13  -- 더 넓게 배치

	for i, choice in ipairs(questionData.choices) do
		local isCorrect = choice == questionData.answer
		local offsetX = (i - 2) * spacing  -- -13, 0, 13
		local platformPosition = centerPosition + Vector3.new(offsetX, 0, 15)  -- 앞쪽에 배치

		local platform = createAnswerPlatform(platformPosition, choice, isCorrect, stageNumber)
		platform.Parent = workspace.Stages["Stage" .. stageNumber]
		table.insert(platforms, platform)

		-- Setup touch detection for answer
		QuestionStageSystem.SetupAnswerPlatform(platform)
	end

	-- Store stage data
	activeStages[stageNumber] = {
		question = questionData,
		platforms = platforms,
		questionDisplay = questionText
	}

	print("Created stage " .. stageNumber .. " with question: " .. questionData.question)

	return activeStages[stageNumber]
end

-- Setup answer platform touch detection
function QuestionStageSystem.SetupAnswerPlatform(platform)
	local debounce = {}

	platform.Touched:Connect(function(hit)
		local player = game.Players:GetPlayerFromCharacter(hit.Parent)
		if not player then return end

		-- Debounce check
		if debounce[player.UserId] then return end
		debounce[player.UserId] = true

		local isCorrect = platform:GetAttribute("IsCorrect")
		local answer = platform:GetAttribute("Answer")
		local stageNumber = platform:GetAttribute("StageNumber")

		if isCorrect then
			-- Correct answer!
			print(player.Name .. " answered correctly: " .. answer)

			-- Visual feedback - green flash
			platform.BrickColor = BrickColor.new("Bright green")
			platform.Material = Enum.Material.Neon

			-- Play success sound (will add later)
			-- Fire event to client for UI feedback
			local event = game.ReplicatedStorage:FindFirstChild("QuestionAnswered")
			if event then
				event:FireClient(player, true, stageNumber)
			end

			-- Advance to next checkpoint
			local CheckpointSystem = require(script.Parent.CheckpointSystem)
			CheckpointSystem.SetCheckpoint(player, stageNumber)

			task.wait(0.5)
			platform.BrickColor = BrickColor.new("Bright yellow")
			platform.Material = Enum.Material.SmoothPlastic

		else
			-- Wrong answer!
			print(player.Name .. " answered incorrectly: " .. answer)

			-- Visual feedback - red flash
			platform.BrickColor = BrickColor.new("Bright red")
			platform.Material = Enum.Material.Neon

			-- Fire event to client for UI feedback
			local event = game.ReplicatedStorage:FindFirstChild("QuestionAnswered")
			if event then
				event:FireClient(player, false, stageNumber)
			end

			-- Show X mark on wrong platform
			local xMark = Instance.new("Part")
			xMark.Size = Vector3.new(8, 0.2, 8)
			xMark.Position = platform.Position + Vector3.new(0, 0.7, 0)
			xMark.Anchored = true
			xMark.CanCollide = false
			xMark.BrickColor = BrickColor.new("Bright red")
			xMark.Material = Enum.Material.Neon
			xMark.Shape = Enum.PartType.Cylinder
			xMark.Parent = platform

			task.wait(1)

			-- Remove X mark and reset platform
			xMark:Destroy()
			platform.BrickColor = BrickColor.new("Bright yellow")
			platform.Material = Enum.Material.SmoothPlastic

			-- Player can try again! (no death)
		end

		task.wait(1)
		debounce[player.UserId] = nil
	end)
end

-- Get stage data
function QuestionStageSystem.GetStage(stageNumber)
	return activeStages[stageNumber]
end

return QuestionStageSystem
