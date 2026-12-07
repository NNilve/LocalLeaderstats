-- super simple utility modules
const Players = game:GetService("Players")
const Utils = {}

function Utils.IsPlayerConnected(player: Player)
    return player.Parent == Players
end

return Utils