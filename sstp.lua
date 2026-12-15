-- sstl: super simple toml parser

local OOP            = require("rmp.oop")
local open = io.open

--- @class SuperSimpleTomlParser
--- @field get fun(key: string): string

local SuperSimpleTomlParser = OOP.class("SuperSimpleTomlParser")
do
    function SuperSimpleTomlParser:constructor(path)
        self.configs = {}
        for line in io.lines(path) do
            local key, value = line:match("([%w_]+) = \"([^\"]+)\"")
            if key then
                self.configs[key] = value
            end
        end
    end

    function SuperSimpleTomlParser:get(key)
        return self.configs[key]
    end
end


return SuperSimpleTomlParser
