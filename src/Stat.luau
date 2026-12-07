--!strict
const Players = game:GetService("Players")

const BaseStatHandle = {}
BaseStatHandle.__index = {}

export type BaseConfig = {
	DisplayName: string, -- the column name displayed to client
	Priority: number?,
	IsPrimary: boolean?,
}
export type StatHandle<T, V=ValueBase> = setmetatable<{
	SavedStats: {[Player]: T},
	DisplayName: string,
	Priority: number?,
	IsPrimary: boolean?,

	PlayerAddedConnection: RBXScriptConnection,
	PlayerRemovingConnection: RBXScriptConnection,
}, typeof(BaseStatHandle)>

const function CreateBaseStatHandle<T, V>(baseconfig: BaseConfig): StatHandle<T, V>
	const savedStats: {[Player]: T} = {}}
	return setmetatable({
		SavedStats = savedStats,
		DisplayName = baseconfig.DisplayName,
		Priority = baseconfig.Priority,
		IsPrimary = baseconfig.IsPrimary,
		PlayerAddedConnection = Players.PlayerAdded:Connect(function(player: Player)
			-- if displaying, create value objects with default. if not, nothing to do
		end),
		PlayerRemovingConnection = Players.PlayerRemoving:Connect(function(player: Player)
			savedStats[player] = nil
		end)
	}, BaseStatHandle)
end

function BaseStatHandle.SetPlayer<T>(self: StatHandle<T>, player: Player, value: T)

end

function BaseStatHandle.ResetPlayer<T>(self: StatHandle<T>, player: Player)

end

function BaseStatHandle._displayStats<T>(self: StatHandle<T>)

end

function BaseStatHandle._destroyStats<T>(self: StatHandle<T>)

end

const Stat = {}
do -- string stat
	const StringStatHandle = setmetatable({}, {__index = BaseStatHandle})
	StringStatHandle.__index = StringStatHandle
	export type StringStatHandle<T> = setmetatable<StatHandle<T> & {Default: (Player) -> T}, typeof(StringStatHandle)>

	function Stat.String<T>(baseconfig: BaseConfig, typeconfig: {
		read Default: (Player) -> T
	}): StringStatHandle<T>
		const base = CreateBaseStatHandle(baseconfig) :: StatHandle<T> & {Default: (Player) -> T}
		base.Default = typeconfig.Default
		return setmetatable(base, StringStatHandle)
	end
end
do -- number 
	const NumberStatHandle = setmetatable({}, {__index = BaseStatHandle})
	NumberStatHandle.__index = NumberStatHandle
	export type NumberStatHandle = setmetatable<StatHandle<number> & {Default: (Player) -> number}, typeof(NumberStatHandle)>
	function Stat.Number(baseconfig: BaseConfig, typeconfig: {
		read Default: (Player) -> number
	})
		const base = CreateBaseStatHandle(baseconfig) :: StatHandle<number> & {Default: (Player) -> number}
		base.Default = typeconfig.Default
		return setmetatable(base, NumberStatHandle)
	end	
end
do -- int stat
	const IntStatHandle = setmetatable({}, {__index = BaseStatHandle})
	IntStatHandle.__index = IntStatHandle

	function Stat.Int(baseconfig: BaseConfig, typeconfig: {
		read Default: (Player) -> number
	})
		const base = CreateBaseStatHandle(baseconfig) :: StatHandle<number> & {Default: (Player) -> number}
		base.Default = typeconfig.Default
		return setmetatable(base, IntStatHandle)
	end
end
return Stat