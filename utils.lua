local tmpname = os.tmpname
local execute = os.execute
local remove = os.remove
local open = io.open
local format = string.format

return {

	--- @param str string
	--- @return string
	trim = function(str)
		local forRet = ""
		local i
		for i = 1, #str do
			if not str[i]:match("%s") then
				forRet = forRet .. str[i]
			end
		end
		return forRet
	end,

	--- @param theme_object ThemeTemplateObject
	--- @return boolean
	all_ok = function(theme_object)
		return not (
			theme_object.BackGround == nil
			or theme_object.BorderColor == nil
			or theme_object.TitleBackGround == nil
			or theme_object.TitleText == nil
			or theme_object.PrimaryContent == nil
			or theme_object.SecondaryContent == nil
			or theme_object.AccentElements == nil
			or theme_object.Highlight == nil
			or theme_object.MutedElements == nil
		)
	end,

	--- @param cmd string
	--- @return string?
    run_command_and_get_output = function (cmd)
        local tmp_file = tmpname()
        local ok = execute( format("%s > %s", cmd , tmp_file))
        local f = open(tmp_file, "r")
        local output = nil

        if f then
            output = f:read("*a")
            f:close()
        end
        remove(tmp_file)

        -- In Lua 5.2+, os.execute returns `true` on 0 exit code; in Lua 5.1/LuaJIT it returns `0`
        if not ok or not output then
            return nil
        end

        output = output:match("^%s*(.-)%s*$")
        return output ~= "" and output or nil

    end
}
