const LeaderstatsFolder: {[Player]: Folder} = {}
return function(player: Player): Folder?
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