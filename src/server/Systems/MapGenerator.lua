-- Map Generator
-- Automatically creates the game map with checkpoints and stages

local MapGenerator = {}

-- Configuration
local CONFIG = {
	STAGE_COUNT = 10,
	STAGE_SPACING = 50,  -- 스테이지 간격
	PLATFORM_SIZE = Vector3.new(30, 2, 30),  -- 큰 플랫폼
	CHECKPOINT_SIZE = Vector3.new(10, 1, 10),
	START_POSITION = Vector3.new(0, 5, 0),  -- 낮은 높이 (평평한 길)
}

-- Create a basic platform
local function createPlatform(position, size, color, name)
	local platform = Instance.new("Part")
	platform.Size = size
	platform.Position = position
	platform.Anchored = true
	platform.BrickColor = color or BrickColor.new("Medium stone grey")
	platform.Material = Enum.Material.SmoothPlastic
	platform.Name = name or "Platform"

	return platform
end

-- Create spawn point
local function createSpawnLocation(position)
	local spawn = Instance.new("SpawnLocation")
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.Position = position
	spawn.Anchored = true
	spawn.BrickColor = BrickColor.new("Bright green")
	spawn.Material = Enum.Material.Neon
	spawn.Transparency = 0.3
	spawn.CanCollide = true
	spawn.Name = "SpawnLocation"
	spawn.Duration = 0
	spawn.Enabled = true

	return spawn
end

-- Create checkpoint
local function createCheckpoint(number, position, checkpointsFolder)
	local checkpoint = Instance.new("Part")
	checkpoint.Size = CONFIG.CHECKPOINT_SIZE
	checkpoint.Position = position
	checkpoint.Anchored = true
	checkpoint.CanCollide = false
	checkpoint.BrickColor = BrickColor.new("Bright green")
	checkpoint.Material = Enum.Material.Neon
	checkpoint.Transparency = 0.5
	checkpoint.Name = "Checkpoint" .. number
	checkpoint.Parent = checkpointsFolder

	-- Add glow effect
	local pointLight = Instance.new("PointLight")
	pointLight.Color = Color3.new(0, 1, 0)
	pointLight.Brightness = 2
	pointLight.Range = 20
	pointLight.Parent = checkpoint

	return checkpoint
end

-- Create a stage with platform and center marker
local function createStage(number, position, stagesFolder)
	-- Create stage folder
	local stageFolder = Instance.new("Folder")
	stageFolder.Name = "Stage" .. number
	stageFolder.Parent = stagesFolder

	-- Main platform
	local platform = createPlatform(
		position,
		CONFIG.PLATFORM_SIZE,
		BrickColor.new("Bright blue"),
		"MainPlatform"
	)
	platform.Parent = stageFolder

	-- Add stage number text
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(0, 100, 0, 50)
	billboard.StudsOffset = Vector3.new(0, 5, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = platform

	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.new(1, 0, 1, 0)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = "Stage " .. number
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.TextScaled = true
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextStrokeTransparency = 0.5
	textLabel.Parent = billboard

	-- Center marker (invisible, used for positioning)
	local center = Instance.new("Part")
	center.Size = Vector3.new(1, 1, 1)
	center.Position = position + Vector3.new(0, 5, 0)
	center.Anchored = true
	center.CanCollide = false
	center.Transparency = 1
	center.Name = "Center"
	center.Parent = stageFolder

	-- Add decorative pillars
	for i = -1, 1, 2 do
		for j = -1, 1, 2 do
			local pillar = Instance.new("Part")
			pillar.Size = Vector3.new(1, 10, 1)
			pillar.Position = position + Vector3.new(i * 7, -4, j * 7)
			pillar.Anchored = true
			pillar.BrickColor = BrickColor.new("Light blue")
			pillar.Material = Enum.Material.Marble
			pillar.Name = "Pillar"
			pillar.Parent = stageFolder
		end
	end

	return stageFolder
end

-- Create path between stages
local function createPath(startPos, endPos, pathFolder)
	local distance = (endPos - startPos).Magnitude
	local midPoint = (startPos + endPos) / 2

	local path = createPlatform(
		midPoint,
		Vector3.new(25, 1, distance),  -- 매우 넓은 통로!
		BrickColor.new("Dark stone grey"),
		"PathSegment"
	)

	-- Rotate to connect stages
	local direction = (endPos - startPos).Unit
	path.CFrame = CFrame.new(midPoint, midPoint + direction)
	path.Parent = pathFolder

	return path
end

-- Generate the entire map
function MapGenerator.GenerateMap()
	print("🏗️ Generating Math Jump Game map...")

	-- Clear existing map elements
	local oldCheckpoints = workspace:FindFirstChild("Checkpoints")
	if oldCheckpoints then oldCheckpoints:Destroy() end

	local oldStages = workspace:FindFirstChild("Stages")
	if oldStages then oldStages:Destroy() end

	local oldPaths = workspace:FindFirstChild("Paths")
	if oldPaths then oldPaths:Destroy() end

	-- Create or keep baseplate (바닥)
	local baseplate = workspace:FindFirstChild("Baseplate") or workspace:FindFirstChild("Base")
	if not baseplate then
		-- Create new baseplate
		baseplate = Instance.new("Part")
		baseplate.Name = "Baseplate"
		baseplate.Size = Vector3.new(512, 1, 512)  -- 큰 바닥
		baseplate.Position = Vector3.new(0, 0, 0)
		baseplate.Anchored = true
		baseplate.BrickColor = BrickColor.new("Bright green")
		baseplate.Material = Enum.Material.Grass
		baseplate.Parent = workspace
		print("Created new Baseplate")
	else
		-- Update existing baseplate
		baseplate.Size = Vector3.new(512, 1, 512)
		baseplate.Position = Vector3.new(0, 0, 0)
		baseplate.BrickColor = BrickColor.new("Bright green")
		baseplate.Material = Enum.Material.Grass
		print("Using existing Baseplate")
	end

	-- Create folders
	local checkpointsFolder = Instance.new("Folder")
	checkpointsFolder.Name = "Checkpoints"
	checkpointsFolder.Parent = workspace

	local stagesFolder = Instance.new("Folder")
	stagesFolder.Name = "Stages"
	stagesFolder.Parent = workspace

	local pathsFolder = Instance.new("Folder")
	pathsFolder.Name = "Paths"
	pathsFolder.Parent = workspace

	-- Create spawn area
	print("Creating spawn area...")
	local spawnPosition = CONFIG.START_POSITION
	local spawnPlatform = createPlatform(
		spawnPosition,
		Vector3.new(20, 2, 20),
		BrickColor.new("Bright green"),
		"SpawnPlatform"
	)
	spawnPlatform.Parent = workspace

	-- Add spawn location (플랫폼 바로 위에)
	local spawn = createSpawnLocation(spawnPosition + Vector3.new(0, 1.5, 0))  -- 플랫폼 바로 위
	spawn.Parent = workspace

	-- Create welcome sign
	local signPart = Instance.new("Part")
	signPart.Size = Vector3.new(10, 5, 0.5)
	signPart.Position = spawnPosition + Vector3.new(0, 5, -12)
	signPart.Anchored = true
	signPart.BrickColor = BrickColor.new("Bright yellow")
	signPart.Material = Enum.Material.Neon
	signPart.Name = "WelcomeSign"
	signPart.Parent = workspace

	local signGui = Instance.new("SurfaceGui")
	signGui.Face = Enum.NormalId.Front
	signGui.Parent = signPart

	local signText = Instance.new("TextLabel")
	signText.Size = UDim2.new(1, 0, 1, 0)
	signText.BackgroundTransparency = 1
	signText.Text = "수학 점프 게임\n문제를 풀며 골인까지!"
	signText.TextColor3 = Color3.new(0, 0, 0)
	signText.TextScaled = true
	signText.Font = Enum.Font.GothamBold
	signText.Parent = signGui

	-- Checkpoint 0 (spawn point)
	createCheckpoint(0, spawnPosition + Vector3.new(0, 1, 0), checkpointsFolder)

	-- Generate stages and checkpoints (straight line, same height)
	local previousPosition = spawnPosition

	for i = 1, CONFIG.STAGE_COUNT do
		print("Creating stage " .. i .. "...")

		-- Calculate position (straight line, same Y level - no jumping!)
		local stagePosition = previousPosition + Vector3.new(
			0,
			0,  -- Same height!
			CONFIG.STAGE_SPACING
		)

		-- Create path to this stage
		if i > 1 then
			createPath(previousPosition, stagePosition, pathsFolder)
		else
			-- First path from spawn
			local pathStart = spawnPosition + Vector3.new(0, 0, 15)
			createPath(pathStart, stagePosition, pathsFolder)
		end

		-- Create stage
		createStage(i, stagePosition, stagesFolder)

		-- Create checkpoint
		local checkpointPos = stagePosition + Vector3.new(0, 2, 0)
		createCheckpoint(i, checkpointPos, checkpointsFolder)

		previousPosition = stagePosition
	end

	-- Create finish line
	print("Creating finish area...")
	local finishPosition = previousPosition + Vector3.new(0, 0, CONFIG.STAGE_SPACING)
	local finishPlatform = createPlatform(
		finishPosition,
		Vector3.new(25, 3, 25),
		BrickColor.new("Bright yellow"),
		"FinishPlatform"
	)
	finishPlatform.Material = Enum.Material.Neon
	finishPlatform.Parent = workspace

	-- Finish sign
	local finishSign = Instance.new("Part")
	finishSign.Size = Vector3.new(15, 8, 0.5)
	finishSign.Position = finishPosition + Vector3.new(0, 8, 0)
	finishSign.Anchored = true
	finishSign.BrickColor = BrickColor.new("Bright yellow")
	finishSign.Material = Enum.Material.Neon
	finishSign.Name = "FinishSign"
	finishSign.Parent = workspace

	local finishGui = Instance.new("SurfaceGui")
	finishGui.Face = Enum.NormalId.Front
	finishGui.Parent = finishSign

	local finishText = Instance.new("TextLabel")
	finishText.Size = UDim2.new(1, 0, 1, 0)
	finishText.BackgroundTransparency = 1
	finishText.Text = "🎉 FINISH 🎉\n완주 축하합니다!"
	finishText.TextColor3 = Color3.new(0, 0, 0)
	finishText.TextScaled = true
	finishText.Font = Enum.Font.GothamBold
	finishText.Parent = finishGui

	-- Add sparkle effect to finish
	for i = 1, 20 do
		local sparkle = Instance.new("Part")
		sparkle.Size = Vector3.new(1, 1, 1)
		sparkle.Shape = Enum.PartType.Ball
		sparkle.Position = finishPosition + Vector3.new(
			math.random(-10, 10),
			math.random(5, 15),
			math.random(-10, 10)
		)
		sparkle.Anchored = true
		sparkle.CanCollide = false
		sparkle.BrickColor = BrickColor.random()
		sparkle.Material = Enum.Material.Neon
		sparkle.Transparency = 0.3
		sparkle.Name = "Sparkle"
		sparkle.Parent = workspace

		-- Add point light
		local light = Instance.new("PointLight")
		light.Brightness = 3
		light.Range = 15
		light.Color = sparkle.Color
		light.Parent = sparkle
	end

	-- Create sky and lighting
	local lighting = game:GetService("Lighting")
	lighting.Ambient = Color3.fromRGB(70, 70, 70)
	lighting.Brightness = 2
	lighting.OutdoorAmbient = Color3.fromRGB(100, 100, 100)

	-- Add sky
	local sky = lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
	sky.SkyboxBk = "rbxasset://textures/sky/sky512_bk.tex"
	sky.SkyboxDn = "rbxasset://textures/sky/sky512_dn.tex"
	sky.SkyboxFt = "rbxasset://textures/sky/sky512_ft.tex"
	sky.SkyboxLf = "rbxasset://textures/sky/sky512_lf.tex"
	sky.SkyboxRt = "rbxasset://textures/sky/sky512_rt.tex"
	sky.SkyboxUp = "rbxasset://textures/sky/sky512_up.tex"
	sky.Parent = lighting

	print("✅ Map generation complete!")
	print("📊 Created:")
	print("   - " .. (CONFIG.STAGE_COUNT + 1) .. " checkpoints")
	print("   - " .. CONFIG.STAGE_COUNT .. " stages")
	print("   - Spawn area and finish line")

	return true
end

return MapGenerator
