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

-- Create answer button (clickable)
local function createAnswerPlatform(position, answer, isCorrect, stage)
	-- Create button base
	local platform = Instance.new("Part")
	platform.Size = Vector3.new(6, 4, 3)  -- 버튼 모양
	platform.Position = position
	platform.Anchored = true
	platform.BrickColor = BrickColor.new("Bright yellow")
	platform.Material = Enum.Material.SmoothPlastic
	platform.Name = "AnswerButton"

	-- Add answer text on the button
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Parent = platform
	surfaceGui.Face = Enum.NormalId.Front
	surfaceGui.CanvasSize = Vector2.new(200, 100)

	local textLabel = Instance.new("TextLabel")
	textLabel.Parent = surfaceGui
	textLabel.Size = UDim2.new(1, 0, 1, 0)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = tostring(answer)
	textLabel.TextColor3 = Color3.new(0, 0, 0)
	textLabel.TextScaled = true
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextStrokeTransparency = 0.8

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

	-- Create question board (땅에 서있는 보드)
	local boardPosition = centerPosition + Vector3.new(0, 0, -10)  -- 뒤쪽에 배치
	local board = Instance.new("Part")
	board.Size = Vector3.new(20, 10, 1)
	board.Position = boardPosition + Vector3.new(0, 5, 0)  -- 땅 위에
	board.Anchored = true
	board.BrickColor = BrickColor.new("Dark green")
	board.Material = Enum.Material.SmoothPlastic
	board.Name = "QuestionBoard"
	board.Parent = workspace.Stages["Stage" .. stageNumber]

	-- Add question text to board
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Parent = board
	surfaceGui.Face = Enum.NormalId.Front
	surfaceGui.CanvasSize = Vector2.new(400, 200)

	local questionLabel = Instance.new("TextLabel")
	questionLabel.Parent = surfaceGui
	questionLabel.Size = UDim2.new(1, 0, 1, 0)
	questionLabel.BackgroundTransparency = 1
	questionLabel.Text = questionData.question
	questionLabel.TextColor3 = Color3.new(1, 1, 1)
	questionLabel.TextScaled = true
	questionLabel.Font = Enum.Font.GothamBold
	questionLabel.TextStrokeTransparency = 0

	-- Create 3 answer buttons (클릭 가능한 버튼)
	local platforms = {}
	local spacing = 8  -- 답 버튼 간격

	for i, choice in ipairs(questionData.choices) do
		local isCorrect = choice == questionData.answer
		local offsetX = (i - 2) * spacing  -- -8, 0, 8
		local platformPosition = centerPosition + Vector3.new(offsetX, 2, 0)  -- 플랫폼 위에

		local platform = createAnswerPlatform(platformPosition, choice, isCorrect, stageNumber)
		platform.Parent = workspace.Stages["Stage" .. stageNumber]
		table.insert(platforms, platform)

		-- Setup CLICK detection for answer (not touch!)
		QuestionStageSystem.SetupAnswerButton(platform)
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

-- Setup answer button CLICK detection
function QuestionStageSystem.SetupAnswerButton(platform)
	-- Add ClickDetector for mouse click
	local clickDetector = Instance.new("ClickDetector")
	clickDetector.MaxActivationDistance = 15  -- 15 studs away
	clickDetector.Parent = platform

	local debounce = {}

	clickDetector.MouseClick:Connect(function(player)
		-- Debounce check
		if debounce[player.UserId] then return end
		debounce[player.UserId] = true

		local isCorrect = platform:GetAttribute("IsCorrect")
		local answer = platform:GetAttribute("Answer")
		local stageNumber = platform:GetAttribute("StageNumber")

		if isCorrect then
			-- Correct answer!
			print(player.Name .. " clicked correct answer: " .. answer)

			-- Visual feedback - green flash
			platform.BrickColor = BrickColor.new("Bright green")
			platform.Material = Enum.Material.Neon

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
			print(player.Name .. " clicked wrong answer: " .. answer)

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
			xMark.Size = Vector3.new(5, 0.2, 5)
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

			-- Player can try again!
		end

		task.wait(1)
		debounce[player.UserId] = nil
	end)
end

-- OLD: Setup answer platform touch detection (DEPRECATED)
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
