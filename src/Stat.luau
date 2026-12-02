const BaseStatHandle = {}
BaseStatHandle.__index = {}

export type CreateStatBaseConfig = {
	DisplayName: string, -- the column name displayed to client
	Priority: number?,
	IsPrimary: boolean?,
}


const Stat = {}
do -- string stat
	const StringStatHandle = setmetatable({}, {__index = BaseStatHandle})
	StringStatHandle.__index = StringStatHandle

	function Stat.String<T>(baseconfig: CreateStatBaseConfig, typeconfig: {
		read Default: (Player) -> T
	})

	end
end
do -- number 
	const NumberStatHandle = setmetatable({}, {__index = BaseStatHandle})
	NumberStatHandle.__index = NumberStatHandle

	function Stat.Number(baseconfig: CreateStatBaseConfig, typeconfig: {
		read Default: (Player) -> number
	})

	end
end
do -- int stat
	const IntStatHandle = setmetatable({}, {__index = BaseStatHandle})
	IntStatHandle.__index = IntStatHandle

	function Stat.Int(baseconfig: CreateStatBaseConfig, typeconfig: {
		read Default: (Player) -> number
	})

	end
end
