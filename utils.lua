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
}
