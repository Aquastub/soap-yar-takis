-- Compatibility constants and shared tuning values from the original
-- Takis the Fox implementation. Keep these names available to ported
-- gameplay modules without replacing SoapYAR's shared player state.

local function legacyconst(name, value)
	if rawget(_G, name) == nil then
		rawset(_G, name, value)
	end
end

legacyconst("TAKIS_MAX_HEARTCARDS", 6)
legacyconst("TAKIS_MAX_HEARTCARD_FUSE", 30*TR)
legacyconst("TAKIS_HEARTCARDS_SHAKETIME", 17)
legacyconst("TAKIS_MAX_COMBOTIME", 7*TR)
legacyconst("TAKIS_MAX_TRANSFOTIME", 20*TR)
legacyconst("TAKIS_PART_COMBOTIME", 4*TR/5)
legacyconst("TAKIS_TOOLTIP_TIME", 5*TR)
legacyconst("TAKIS_3D_FLAGS", MF_NOGRAVITY|MF_NOCLIPTHING|MF_NOCLIP|MF_SCENERY)
legacyconst("TAKIS_SKIN", "takisthefox")
legacyconst("TAKIS_TAUNT_DIST", 75*FU)
legacyconst("TF_TAUNTKILL", 1<<0)
legacyconst("TF_MOBILE", 1<<1)
legacyconst("CR_TAKISKART", 20)

local transformations = {
	"SHOTGUN",
	"PANCAKE",
	"BALL",
	"ELEC",
	"TORNADO",
	"FIREASS",
	"KART",
	"METAL",
}
for i, name in ipairs(transformations) do
	legacyconst("TRANSFO_"..name, 1<<(i-1))
end

local hurt_messages = {
	"CLUTCH",
	"SLIDE",
	"HAMMERBOX",
	"HAMMERQUAKE",
	"ARMA",
	"BALL",
	"NADO",
}
for i, name in ipairs(hurt_messages) do
	legacyconst("HURTMSG_"..name, i-1)
end

-- Preserve the original combo-rank progression and text styling.
legacyconst("TAKIS_COMBO_RANKS", {
	"Lame...",
	"\x83Soapy",
	"\x88Alright...",
	"\x8BGoing Places!",
	"\x82Nice!",
	"\x84Gamer!",
	"\x8DDestructive!",
	"\x87Demo Expert!",
	"\x85Menacing!",
	"\x86WICKED!!",
	"\x85Adobe Flash!",
	"\x88Aseprite!!",
	"\x86Robo!",
	"\x88BLAST!!",
	"F\x8Eu\x80n\x8En\x80y\x8E!",
	"\x86Unfunny.",
	"\x8BEAT EAT EAT!",
	"\x82Holy Moly!",
	"\x86Please, no more!",
	"\x84BALLER!",
	"\x82Super Cool!",
	"\x87Combo Fodder",
	"\x85DEATH MACHINE!",
	"\x8DNow THAT'S Hardcore!!",
	"\x86Boring...",
	"\x82Delusional!",
	"\x85Property DAMAGE!!",
	"\x8ELovely!",
	"\x83Lookin' Good!",
	"\x8EFun-\x81ky!",
})
legacyconst("TAKIS_COMBO_UP", 5)
legacyconst("TAKIS_MAX_COMBO_RANK", #TAKIS_COMBO_RANKS)

print("\x83TAKIS:\x80 Original gameplay compatibility constants loaded.")
