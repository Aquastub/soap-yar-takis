--takis gets his noabil enums back lol
Soap_EnumFlags("NOABIL_", {
	"CLUTCH",
	"HAMMER",
	"DIVE",
	"SLIDE",
	"TAUNTS",
	"THOK",
	"AFTERIMAGE",
	"WAVEDASH",
	"SHOTGUN",
	"SHIELD",
	"TRANSFO",
})

-- Compatibility aliases/composites from the original Takis implementation.
-- TAUNTS is SoapYAR's equivalent of the old MOBILETAUNT flag.
rawset(_G, "NOABIL_MOBILETAUNT", NOABIL_TAUNTS)
rawset(_G, "NOABIL_SPIN", NOABIL_CLUTCH|NOABIL_HAMMER|NOABIL_SHOTGUN|NOABIL_WAVEDASH)
rawset(_G, "NOABIL_ALL", NOABIL_SPIN|NOABIL_SLIDE|NOABIL_SHIELD|NOABIL_DIVE|NOABIL_MOBILETAUNT)

rawset(_G, "TAKIS_HAMMERDISP", FixedMul(52*FU,9*FU/10))
rawset(_G, "TAKIS_AIRDRAGFRAC", FU - (FU * 979/1000))
rawset(_G, "TAKIS_AIRDRAGCAP", 39*FU)
rawset(_G, "TAKIS_AIRDRAGCAPWHIRL", 45*FU)

rawset(_G, "CLUTCH_MISFIRE", TR)
rawset(_G, "CLUTCH_TICS", TR)
-- wait this many tics for a good boost
rawset(_G, "CLUTCH_OKAY", 12)
rawset(_G, "CLUTCH_BAD", 7)

local includes = {
	"legacy.lua",
	"sounds.lua",
	"achievements.lua",
	"bosshud.lua",
	"player.lua",
	"mobjs.lua",
	"nightsfreeroam.lua",
	"happyhour.lua",
}
for k,file in ipairs(includes)
	dofile("Character/TakisInclude/"..file)
end