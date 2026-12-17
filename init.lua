local Promise = raymp.Promise
local api = raymp.api
local Path = api.Path
local getOs = api.getOs
local PlatformType = api.PlatformType
local execute = os.execute
local tmpname = os.tmpname
local remove = os.remove
local open = io.open
local format = string.format
local engine = raymp.engine
local settings = engine.settings

if getOs() ~= PlatformType.LINUX then
	raymp:logerror("aether-themes-rmp plugin is for linux omarchy distro only")
	return
end

--- @class ThemeTemplateObject
--- @field BackGround string
--- @field BorderColor string
--- @field TitleBackGround string
--- @field TitleText string
--- @field PrimaryContent string
--- @field SecondaryContent string
--- @field AccentElements string
--- @field Highlight string
--- @field MutedElements string

local AetherState = require("aether-themes-rmp.state")
local SuperSimpleTomlParser = require("aether-themes-rmp.sstp")
local Utils = require("aether-themes-rmp.utils")

local trim = Utils.trim
local all_ok = Utils.all_ok
local run_command_and_get_output = Utils.run_command_and_get_output

local INTERNA_THEMES_PATH = "/usr/share/omarchy/themes/"
local EXTERNA_THEMES_PATH = Path:getHomePath() .. "/.config/omarchy/themes/"

---@param theme_name string
---@return string?
local check_theme_path = function(theme_name)
    local safe_theme = theme_name:gsub("'", "'\\''")
    local cmd = format("omarchy theme dir %s", safe_theme)
    local output =  run_command_and_get_output(cmd)
    return format("%s/colors.toml", output)
end

---extract_theme_object used to extract theme colors and converted to ThemeTemplateObject
---whatever theme external or internal
--- @param theme_name string
--- @return ThemeTemplateObject?
local extract_theme_object = function(theme_name)
	local theme_obj = {}
    -- TODO: change check_theme_path because it's not always theme name as same as theme folder name
    -- TODO: found another  standard way using omarchy command to get actual path and load colors.toml file
	local colors_path = check_theme_path(theme_name)
    -- print(colors_path)

	if not colors_path then
		raymp:notify("aether-themes-rmp current omarchy theme could not be found", {
			status = "warning",
			duration = 3,
		})
		return nil
	end

	local toml_parser = SuperSimpleTomlParser(colors_path)
	theme_obj.BackGround = toml_parser:get("background")
	theme_obj.BorderColor = toml_parser:get("foreground")
	theme_obj.TitleBackGround = toml_parser:get("dark_background")
	theme_obj.TitleText = toml_parser:get("bright_foreground")
	theme_obj.PrimaryContent = toml_parser:get("red")
	theme_obj.SecondaryContent = toml_parser:get("yellow")
	theme_obj.AccentElements = toml_parser:get("accent")
	theme_obj.Highlight = toml_parser:get("selection")
	theme_obj.MutedElements = toml_parser:get("muted")

	return theme_obj
end

return function()
    local cmd = "cat ~/.local/state/omarchy/current/theme.name"
    local output = run_command_and_get_output(cmd)
    AetherState.extract_theme = output ~= AetherState.current_theme_name
    AetherState.current_theme_name = output

	if AetherState.extract_theme then
		AetherState.theme_object = extract_theme_object(AetherState.current_theme_name)
	end

	if AetherState.theme_object and 
        all_ok(AetherState.theme_object)
    then
		raymp:onTemplate(function(template)
			if template then
				raymp:applyTheme(template, { main = AetherState.theme_object }, "main")
			end
		end)
	end

    raymp:addEventListener(api.EventType.TransformDataGet, function(data)
        if data and data.ThemeManagerObj then
            data.ThemeManagerObj:addMyTheme(AetherState.current_theme_name, AetherState.theme_object)
        end
    end)

    settings.theme = AetherState.current_theme_name
end
