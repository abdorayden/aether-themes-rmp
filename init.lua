local Promise = raymp.Promise
local api = raymp.api
local Path = api.Path
local getOs = api.getOs
local PlatformType = api.PlatformType
local execute = os.execute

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

local INTERNA_THEMES_PATH = "/usr/share/omarchy/themes/"
local EXTERNA_THEMES_PATH = Path:getHomePath() .. "/.config/omarchy/themes/"

--- @param theme_name string
--- @return string?
local check_theme_path = function(theme_name)
	local int_path = string.format("test -e %s/%s/colors.toml", INTERNA_THEMES_PATH, theme_name)
	local ret = execute(int_path)

	if ret == 0 then
		return int_path
	end
	local ext_path = string.format("test -e %s/%s/colors.toml", EXTERNA_THEMES_PATH, theme_name)

	ret = execute(int_path)
	if ret == 0 then
		return ext_path
	end
	return nil
end

---extract_theme_object used to extract theme colors and converted to ThemeTemplateObject
---whatever theme external or internal
--- @param theme_name string
--- @return ThemeTemplateObject?
local extract_theme_object = function(theme_name)
    local theme_obj = {}
	local colors_path = check_theme_path(theme_name)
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
    theme_obj.PrimaryContent =  toml_parser:get("red")
    theme_obj.SecondaryContent =  toml_parser:get("yellow")
    theme_obj.AccentElements =  toml_parser:get("accent")
    theme_obj.Highlight =  toml_parser:get("selection")
    theme_obj.MutedElements =  toml_parser:get("muted")

	return theme_obj
end

return function()
	--- TODO: run commands using Promise class
	--- TODO: get current omarchy theme name
	--- TODO: extract theme colors and build Theme Object
	--- TODO: share the created theme

	promise = Promise.spawn("omarchy", {
		args = {
			"theme",
			"current",
		},
		capture = true,
	})

	promise:tthen(function(result)
		local output = trim(result.stdout)
		AetherState.extract_theme = output ~= AetherState.current_theme_name
		AetherState.current_theme_name = output
	end)

	if AetherState.extract_theme then
		AetherState.theme_object = extract_theme_object(AetherState.current_theme_name)
	end

    if AetherState.theme_object and all_ok(AetherState.theme_object) then
        -- apply the  theme
        print("hello")
    end
end
