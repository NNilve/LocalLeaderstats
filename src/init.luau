--!strict
const LocalLeaderstats = {}
const Stat = require("@self/Stat")

type StatHandle<T> = Stat.StatHandle<T>

const DisplayedStats: {StatHandle<unknown>} = {}
function LocalLeaderstats.DisplayStats(...: StatHandle<unknown>): ()
    for _, existingStatHandle in ipairs(DisplayedStats) do -- destroy existing stats
        existingStatHandle:_destroyStats()
    end

    table.clear(DisplayedStats)

    for i = 1, select("#", ...) do
        const handle: StatHandle<unknown> = select(i, ...)
        DisplayedStats[i] = handle
        handle:_displayStats()
    end
end
LocalLeaderstats.Stat = Stat


return LocalLeaderstats