-- Client Main Script
local player = game.Players.LocalPlayer

print("Client started for " .. player.Name)

-- Wait for character to load
player.CharacterAdded:Connect(function(character)
    print("Character loaded!")
end)
