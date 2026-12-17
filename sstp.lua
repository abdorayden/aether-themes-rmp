-- sstl: super simple toml parser

local OOP = require("rmp.oop")
local lines = io.lines

--- @class SuperSimpleTomlParser
--- @field configs string[]
local SuperSimpleTomlParser = OOP.class("SuperSimpleTomlParser")
do
	function SuperSimpleTomlParser:constructor(path)
		self.configs = {}
		for line in lines(path) do
			local key, value = line:match('([%w_]+) = "([^"]+)"')
			if key then
				self.configs[key] = value
			end
		end
	end

    ---comment
    ---@param key string
    ---@return string
	function SuperSimpleTomlParser:get(key)
		return self.configs[key]
	end
end

return SuperSimpleTomlParser
