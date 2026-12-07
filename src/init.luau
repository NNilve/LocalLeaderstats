const Players = game:GetService("Players")

const LeaderstatsFolder: {[Player]: Folder} = {}
const function GetLeaderstatsFolder(player: Player): Folder
    const existingFolder = LeaderstatsFolder[player]
    if existingFolder then
        return existingFolder
    end

    const new = Instance.new("Folder")
    new.Name = "leaderstats"
    new.Parent = player

    LeaderstatsFolder[player] = new
    return new
end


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