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
			and theme_object.BorderColor == nil
			and theme_object.TitleBackGround == nil
			and theme_object.TitleText == nil
			and theme_object.PrimaryContent == nil
			and theme_object.SecondaryContent == nil
			and theme_object.AccentElements == nil
			and theme_object.Highlight == nil
			and theme_object.MutedElements == nil
		)
	end,
}
