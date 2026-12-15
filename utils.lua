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
}
