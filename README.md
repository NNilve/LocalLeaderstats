# LocalLeaderstats
Leaderstats for LocalPlayer only
Leaderstats that are unique each player
## Setup
1. Remove code:
- Creating `leaderstats` folder, or its child Value objects
- Any access of leaderstats folder from SERVER
2. Install the module somewhere else, such as `ReplicatedStorage.Packages`
3. Create a LocalScript with this code: 
```luau
local LocalLeaderstats = require("./")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local CoinsStats = LocalLeaderstats.Stat.Number({ -- Leaderstats of NumberValue
    DisplayName = "Distance from you" -- NumberValue's Name
}, function(_)
    return 0
end)
LocalPlayer.CharacterAdded:Connect(function(character)
    local root: BasePart = character:WaitForChild("HumanoidRootPart")
    local function updateDistance()
        const rootPos = root.Position
        for _, player2 in Players:GetPlayers() do
            if player2 == LocalPlayer then
                continue
            end
            const character2 = player2.Character
            const root2: Part = character2:FindFirstChild("HumanoidRootPart")
            if root2 == nil then
                CoinsStats:Set(player2, 0)
                continue
            end
            CoinsStats:Set(player2, (rootPos - root2.Position).Magnitude)
        end
    end
    RunService:BindToRenderStep("DistanceUpdate", updateDistance)
    LocalLeaderstats:DisplayStats(CoinsStats) -- displays coins stats
end)

LocalPlayer.CharacterRemoving:Connect(function(_)
    RunService:UnbindFromRenderStep("DistanceUpdate")
    LocalLeaderstats:DisplayStats() -- displays no leaderstats
end)
```