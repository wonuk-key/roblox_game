-- Math Quiz Game - Client Script (Simple Version)
local player = game.Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")

print("Math Quiz Game client started for " .. player.Name)

-- Wait for remote events
local answerEvent = ReplicatedStorage:WaitForChild("AnswerClicked")

-- Setup click detectors for answer buttons
workspace.DescendantAdded:Connect(function(descendant)
	if descendant.Name == "AnswerButton" and descendant:IsA("Part") then
		local clickDetector = descendant:FindFirstChildOfClass("ClickDetector")
		if clickDetector then
			clickDetector.MouseClick:Connect(function()
				local stageNumber = descendant:GetAttribute("StageNumber")
				local answer = descendant:GetAttribute("Answer")

				if stageNumber and answer then
					-- Send to server
					answerEvent:FireServer(stageNumber, answer)

					-- Visual feedback
					local originalColor = descendant.BrickColor
					descendant.BrickColor = BrickColor.new("Bright blue")
					task.wait(0.2)
					descendant.BrickColor = originalColor
				end
			end)
		end
	end
end)

-- Check existing buttons
for _, button in ipairs(workspace:GetDescendants()) do
	if button.Name == "AnswerButton" and button:IsA("Part") then
		local clickDetector = button:FindFirstChildOfClass("ClickDetector")
		if clickDetector then
			clickDetector.MouseClick:Connect(function()
				local stageNumber = button:GetAttribute("StageNumber")
				local answer = button:GetAttribute("Answer")

				if stageNumber and answer then
					answerEvent:FireServer(stageNumber, answer)

					local originalColor = button.BrickColor
					button.BrickColor = BrickColor.new("Bright blue")
					task.wait(0.2)
					button.BrickColor = originalColor
				end
			end)
		end
	end
end

print("Math Quiz Game client ready!")
