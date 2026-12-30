local voices = {
	-- sfx name		   sound flags		caption
	sfx_tk_v00      = {0,               "Ehh!"},
}

for k, props in pairs(voices)
	k = tostring($)
	local sfx = SafeFreeslot(k)
	sfxinfo[sfx] = {
		flags = props[1],
		caption = "\x8F"..(props[2]).."\x80"
	}
end

SafeFreeslot("sfx_tk_djm")
sfxinfo[sfx_tk_djm].caption = "Double jump"

for i = 0, 4
	sfxinfo[SafeFreeslot("sfx_tk_cl"..i)] = {
		caption = (i == 4) and "Misfire" or "Clutch Boost",
		flags = (i == 1) and SF_X2AWAYSOUND|SF_TOTALLYSINGLE or 0
	}
end

SafeFreeslot("sfx_tk_fst")
sfxinfo[sfx_tk_fst].caption = "/"

SafeFreeslot("sfx_tk_div")
sfxinfo[sfx_tk_div].caption = "Dive"
SafeFreeslot("sfx_tk_fdv")
sfxinfo[sfx_tk_fdv].caption = "Dive"

SafeFreeslot("sfx_tk_ahm")
sfxinfo[sfx_tk_ahm].caption = "Swing"

SafeFreeslot("sfx_tk_sld")
sfxinfo[sfx_tk_sld].caption = "Slide"

SafeFreeslot("sfx_tk_lfh")
sfxinfo[sfx_tk_lfh].caption = "Land"
SafeFreeslot("sfx_tk_ceh")
sfxinfo[sfx_tk_ceh].caption = "/"

SafeFreeslot("sfx_tk_hmd")
sfxinfo[sfx_tk_hmd].caption = "/"
SafeFreeslot("sfx_tk_hml")
sfxinfo[sfx_tk_hml].caption = "Clang"

SafeFreeslot("sfx_tk_skd")
sfxinfo[sfx_tk_skd].caption = "Skid"

SafeFreeslot("sfx_tk_whp")
sfxinfo[sfx_tk_whp].caption = "Whipcrack"

SafeFreeslot("sfx_tk_omg")
sfxinfo[sfx_tk_omg].caption = "Shock"
SafeFreeslot("sfx_tk_om2")
sfxinfo[sfx_tk_om2] = {
	caption = "Shock",
	flags = SF_X4AWAYSOUND
}

SafeFreeslot("sfx_tk_bnk")
sfxinfo[sfx_tk_bnk].caption = "Bonk!"


-- Original Takis shotgun sounds (DSSHGN* assets in src/Sounds/Shotgun).
SafeFreeslot("sfx_shgnl", "sfx_shgns", "sfx_shgnk")
sfxinfo[sfx_shgnl].caption = "Time to kick ass!"
sfxinfo[sfx_shgns].caption = "BLAMMO!!"
sfxinfo[sfx_shgnk].caption = "Detransfo"


-- Original Takis crate break sound (DSTAKCBK.ogg in src/Sounds/Crates).
SafeFreeslot("sfx_takcbk")
sfxinfo[sfx_takcbk].caption = "Crate break"


-- Original achievement unlock sound (DSACHERN.ogg).
SafeFreeslot("sfx_achern")
sfxinfo[sfx_achern].caption = "Achievement unlocked"

SafeFreeslot("sfx_sptclt")
sfxinfo[sfx_sptclt].caption = "Got it!"


SafeFreeslot("sfx_ponglr")
sfxinfo[sfx_ponglr].caption = "/"
