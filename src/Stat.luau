--!strict
const Players = game:GetService("Players")

const BaseStatHandle = {}
BaseStatHandle.__index = BaseStatHandle

const GetLeaderstatsFolder = require("./GetLeaderstatsFolder")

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
	local self: StatHandle<T, V>
	local handle: StatHandle<T, V> = setmetatable({
		SavedStats = savedStats,
		DisplayName = baseconfig.DisplayName,
		Priority = baseconfig.Priority,
		IsPrimary = baseconfig.IsPrimary,
		Default = default,
		ValueObjectsDisplayed = nil,
		PlayerAddedConnection = Players.PlayerAdded:Connect(function(player: Player)
			self:_createPlayerValueObject(player)
		end),
		PlayerRemovingConnection = Players.PlayerRemoving:Connect(function(player: Player)
			savedStats[player] = nil
		end)
	}, BaseStatHandle)
	self = handle
	return handle
end

const function AddValueChildObject(valueObject: ValueBase, priority: number?, isPrimary: boolean?)
	if isPrimary ~= nil then
		const isPrimaryValue = Instance.new("BoolValue")
		isPrimaryValue.Name = "IsPrimary"
		isPrimaryValue.Value = if isPrimary then true else false
		isPrimaryValue.Parent = valueObject
	end
	if priority ~= nil then
		const priorityValue = Instance.new("NumberValue")
		priorityValue.Name = "Priority"
		priorityValue.Value = priority
		priorityValue.Parent = valueObject
	end

end

function BaseStatHandle.Set<T, V>(self: StatHandle<T, V>, player: Player, value: T): ()
	self.SavedStats[player] = value

	const valueObjectsDisplayed = self.ValueObjectsDisplayed
	if not valueObjectsDisplayed then -- it's normal control flow, not exception
		return
	end
	const valueObject = valueObjectsDisplayed[player]
	if not valueObject then
		return
	end

	self._setValueObject(self, valueObject, value)
end

function BaseStatHandle.Reset<T, V>(self: StatHandle<T, V>, player: Player): ()
	self.SavedStats[player] = nil
	
	const valueObjectsDisplayed = self.ValueObjectsDisplayed
	if not valueObjectsDisplayed then -- it's normal control flow, not exception
		return
	end
	const valueObject = valueObjectsDisplayed[player]
	if not valueObject then
		return
	end

	self._setValueObject(self, valueObject, self.Default(player))
end

function BaseStatHandle._createPlayerValueObject<T,V>(self: StatHandle<T,V>, player: Player): V?
	const valueObjectsDisplayed = self.ValueObjectsDisplayed
	if valueObjectsDisplayed == nil then
		return nil
	end

	const valueObject = self._createValueObject(self, player)
	if valueObject then
		valueObjectsDisplayed[player] = valueObject
		self:_setValueObject(valueObject, self.SavedStats[player] or self.Default(player))
		return valueObject
	end
	return nil
end

function BaseStatHandle._displayStats<T, V>(self: StatHandle<T, V>): ()
	if self.ValueObjectsDisplayed then
		return -- already displayed
	end
	self.ValueObjectsDisplayed = {}
	for _, player in ipairs(Players:GetPlayers()) do
		self:_createPlayerValueObject(player)
	end
end

function BaseStatHandle._destroyStats<T, V>(self: setmetatable<StatHandleData<T, V>, typeof(BaseStatHandle)>): ()
	const valueObjectsDisplayed = self.ValueObjectsDisplayed
	if valueObjectsDisplayed == nil then
		return -- no things are displayed
	end
	for player, valueObject in pairs(valueObjectsDisplayed) do
		self:_destroyValueObject(valueObject)
	end
	self.ValueObjectsDisplayed = nil
end

function BaseStatHandle._createValueObject<T, V>(self: StatHandle<T, V>, player: Player): V?
	error("must be implemented by child class")
end

function BaseStatHandle._setValueObject<T, V>(self: StatHandle<T, V>, valueObject: V, value: T): ()
	error("must be implemented by child class")
end

function BaseStatHandle._destroyValueObject<T, V>(self: StatHandle<T, V>, valueObject: V): ()
	error("must be implemented by child class")
end

const Stat = {}
do -- string stat
	const StringStatHandle = setmetatable({}, {__index = BaseStatHandle})
	StringStatHandle.__index = StringStatHandle
	export type StringStatHandle<T> = setmetatable<StatHandleData<T, StringValue>, typeof(StringStatHandle)>

	function StringStatHandle._createValueObject<T>(self: StringStatHandle<T>, player: Player): StringValue?
		const leaderstatsFolder = GetLeaderstatsFolder(player)
		if not leaderstatsFolder then 
			return nil
		end

		const stringValue = Instance.new("StringValue")
		stringValue.Name = self.DisplayName
		AddValueChildObject(stringValue, self.Priority, self.IsPrimary)
		stringValue.Parent = leaderstatsFolder
		return stringValue
	end

	function StringStatHandle._destroyValueObject<T>(self: StringStatHandle<T>, value: StringValue)
		value:Destroy()
	end

	function StringStatHandle._setValueObject<T>(self: StringStatHandle<T>, valueObject: StringValue, value: T): ()
		valueObject.Value = value
	end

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
	export type NumberStatHandle = setmetatable<StatHandleData<number, NumberValue>, typeof(NumberStatHandle)>

	function NumberStatHandle._createValueObject(self: NumberStatHandle, player: Player): NumberValue?
		const leaderstatsFolder = GetLeaderstatsFolder(player)
		if not leaderstatsFolder then 
			return nil
		end

		const numberValue = Instance.new("NumberValue")
		numberValue.Name = self.DisplayName
		AddValueChildObject(numberValue, self.Priority, self.IsPrimary)
		numberValue.Parent = leaderstatsFolder
		return numberValue
	end

	function NumberStatHandle._setValueObject(self: NumberStatHandle, valueObject: NumberValue, value: number): ()
		valueObject.Value = value
	end

	function NumberStatHandle._destroyValueObject(self: NumberStatHandle, value: NumberValue)
		value:Destroy()
	end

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
	export type IntStatHandle = setmetatable<StatHandleData<number, IntValue>, typeof(IntStatHandle)>
	
	function IntStatHandle._createValueObject(self: IntStatHandle, player: Player): IntValue?
		const leaderstatsFolder = GetLeaderstatsFolder(player)
		if not leaderstatsFolder then 
			return nil
		end

		const intValue = Instance.new("IntValue")
		intValue.Name = self.DisplayName
		AddValueChildObject(intValue, self.Priority, self.IsPrimary)
		intValue.Parent = leaderstatsFolder
		return intValue
	end

	function IntStatHandle._setValueObject(self: IntStatHandle, valueObject: IntValue, value: number): ()
		valueObject.Value = value
	end

	function IntStatHandle._destroyValueObject(self: IntStatHandle, value: IntValue)
		value:Destroy()
	end

	function Stat.Int(baseconfig: BaseConfig, typeconfig: {
		read Default: (Player) -> number
	}): IntStatHandle
		const base = CreateBaseStatHandle(baseconfig, typeconfig.Default) :: StatHandle<number, IntValue>
		return setmetatable(base, IntStatHandle)
	end
end
return Stat