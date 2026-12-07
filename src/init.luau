const Players = game:GetService("Players")


const LocalLeaderstats = {}
const Stat = require("@self/Stat")

type StatHandle<T> = Stat.StatHandle<T>
function LocalLeaderstats.DisplayStats(...: StatHandle<unknown>)
    print("destroying existing stats")
    
    print("displaying stats: ", ...)
end

Players.PlayerRemoving:Connect(function(player: Player)
    LeaderstatsFolder[player] = nil
end)

return LocalLeaderstats