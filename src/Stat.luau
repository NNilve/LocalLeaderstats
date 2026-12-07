--!strict
const Players = game:GetService("Players")

const BaseStatHandle = {}
BaseStatHandle.__index = {}

export type BaseConfig = {
	DisplayName: string, -- the column name displayed to client
	Priority: number?,
	IsPrimary: boolean?,
}
export type StatHandleData<T, V=ValueBase> = {
	read SavedStats: {[Player]: T},
	read DisplayName: string,
	read Priority: number?,
	read IsPrimary: boolean?,
	read Default: (Player) -> T,

	ValueObjectsDisplayed: {[Player]: V}?,

	PlayerAddedConnection: RBXScriptConnection,
	PlayerRemovingConnection: RBXScriptConnection,
}

export type StatHandle<T, V=ValueBase> = setmetatable<StatHandleData<T, V>, typeof(BaseStatHandle)>

const function CreateBaseStatHandle<T, V>(baseconfig: BaseConfig, default: (Player) -> T): StatHandle<T, V>
	const savedStats: {[Player]: T} = {}
	return setmetatable({
		SavedStats = savedStats,
		DisplayName = baseconfig.DisplayName,
		Priority = baseconfig.Priority,
		IsPrimary = baseconfig.IsPrimary,
		Default = default,
		ValueObjectsDisplayed = {},
		PlayerAddedConnection = Players.PlayerAdded:Connect(function(player: Player)
			-- if displaying, create value objects with default. if not, nothing to do
		end),
		PlayerRemovingConnection = Players.PlayerRemoving:Connect(function(player: Player)
			savedStats[player] = nil
		end)
	}, BaseStatHandle)
end

function BaseStatHandle.SetPlayer<T, V>(self: StatHandle<T, V>, player: Player, value: T): ()
end

function BaseStatHandle.ResetPlayer<T, V>(self: StatHandle<T, V>, player: Player): ()

end

function BaseStatHandle._displayStats<T, V>(self: StatHandle<T, V>): ()

end

function BaseStatHandle._destroyStats<T, V>(self: StatHandle<T, V>): ()
	
end

function BaseStatHandle._createValueObject<T, V>(self: StatHandle<T, V>, player: Player): V?
	error("must be implemented by child class")
end

function BaseStatHandle._destroyValueObject<T, V>(self: StatHandle<T, V>, valueObject: V): ()
	error("must be implemented by child class")
end

const Stat = {}
do -- string stat
	const StringStatHandle = setmetatable({}, {__index = BaseStatHandle})
	StringStatHandle.__index = StringStatHandle
	export type StringStatHandle<T> = setmetatable<StatHandle<T, StringValue>, typeof(StringStatHandle)>

	function Stat.String<T>(baseconfig: BaseConfig, typeconfig: {
		read Default: (Player) -> T
	}): StringStatHandle<T>
		const base = CreateBaseStatHandle(baseconfig, typeconfig.Default) :: StatHandle<T, StringValue>
		return setmetatable(base, StringStatHandle)
	end
end
do -- number 
	const NumberStatHandle = setmetatable({}, {__index = BaseStatHandle})
	NumberStatHandle.__index = NumberStatHandle
	export type NumberStatHandle = setmetatable<StatHandle<number, NumberValue>, typeof(NumberStatHandle)>
	function Stat.Number(baseconfig: BaseConfig, typeconfig: {
		read Default: (Player) -> number
	}): NumberStatHandle
		const base = CreateBaseStatHandle(baseconfig, typeconfig.Default) :: StatHandle<number, NumberValue>
		return setmetatable(base, NumberStatHandle)
	end	
end
do -- int stat
	const IntStatHandle = setmetatable({}, {__index = BaseStatHandle})
	IntStatHandle.__index = IntStatHandle
	export type IntStatHandle = setmetatable<StatHandle<number, IntValue>, typeof(IntStatHandle)>

	function Stat.Int(baseconfig: BaseConfig, typeconfig: {
		read Default: (Player) -> number
	}): IntStatHandle
		const base = CreateBaseStatHandle(baseconfig, typeconfig.Default) :: StatHandle<number, IntValue>
		return setmetatable(base, IntStatHandle)
	end
end
return Stat