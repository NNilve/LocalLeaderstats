--!strict
const BaseStatHandle = {}
BaseStatHandle.__index = {}

export type BaseConfig = {
	DisplayName: string, -- the column name displayed to client
	Priority: number?,
	IsPrimary: boolean?,
}
export type StatHandle<T> = setmetatable<{
	SavedStats: {[Player]: T},
	DisplayName: string,
	Priority: number?,
	IsPrimary: boolean?
}, typeof(BaseStatHandle)>

const function CreateBaseStatHandle<T>(baseconfig: BaseConfig): StatHandle<T>
	return setmetatable({
		SavedStats = {},
		DisplayName = baseconfig.DisplayName,
		Priority = baseconfig.Priority,
		IsPrimary = baseconfig.IsPrimary
	}, BaseStatHandle)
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