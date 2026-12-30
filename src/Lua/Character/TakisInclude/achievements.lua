-- Original Takis achievement identifiers and metadata.\nlocal ACHIEVEMENT_PATH = "client/summa.dat"
-- Awards are kept in SoapYAR's shared player table; disk persistence and
-- the legacy trophy/HUD presentation are handled in a later parity pass.

local names = {
	"COMBO", "BANANA", "RAKIS", "PARTYPOOPER", "TAKISFEST", "HOMERUN",
	"JUMPSCARE", "CLUTCHSPAM", "COMBOALMOST", "BOOMSTICK", "BOWLINGBALL",
	"FIREASS", "PANCAKE", "METALSIGMA", "SPIRIT", "BRAKMAN",
	"OFFICER", "RIPANDTEAR", "PACIFIST", "VERYLAME", "SPECKI", "STRIKE",
}
local info = {
	{"Ultimate Combo", "Get a high combo without dropping it.", 0},
	{"Banana Man", "Slip on Soap's banana.", 0},
	{"Alter Ego", "Meet Rakis or use the Salmon color.", 0},
	{"Party Pooper", "Hurt someone doing a partner taunt.", 1},
	{"Takis Fest", "Have six or more Takis in a server.", 1},
	{"MLB MVP", "Hit someone with the Homerun bat.", 1},
	{"That Didn't Scare Me!", "Get jumpscared.", 0},
	{"Amateur Clutcher", "Repeatedly mistime the clutch.", 0},
	{"Almost Had It..!", "Start a combo just after losing a high one.", 0},
	{"Behold, My Boomstick!", "Acquire the shotgun.", 0},
	{"Let's Go Bowling!", "Turn into the ball transformation.", 0},
	{"Wood-Fired Takis", "Turn into the Fireass transformation.", 0},
	{"Batter Up!", "Turn into the pancake transformation.", 0},
	{"SILVER SIGMA", "Turn into the metallic Takis transformation.", 0},
	{"Spirits Get!", "Retrieve all the lost spirits.", 0},
	{"Tougher Than the Rest!", "Deal the finishing blow to Brak Eggman.", 2},
	{"That's the One, Officer!", "Get hit over 100 times.", 4},
	{"Rip and Tear", "Use the Chaingun Shotgun.", 4},
	{"Pacifist", "Clear a level without getting a combo.", 2},
	{"Very Lame...", "Get a Very on your combo.", 0},
	{"Better in Black", "Switch to Carbon with Specki loaded.", 1},
	{"Strike!", "Complete the original strike challenge.", 0},
}
rawset(_G, "NUMACHIEVEMENTS", #names)
rawset(_G, "AF_SECRET", 4)
rawset(_G, "AF_MP", 1)
rawset(_G, "AF_SP", 2)
rawset(_G, "TAKIS_ACHIEVEMENTINFO", {})
for i, name in ipairs(names)
	local bit = 1 << (i-1)
	rawset(_G, "ACHIEVEMENT_"..name, bit)
	local row = info[i]
	local icons = {
		"ACH_COMBO", "ACH_BANANA", "ACH_RAKIS", "ACH_PARTYPOOPER",
		"ACH_TAKISFEST", "ACH_HOMERUN", "ACH_JUMPSCARE", "ACH_CLUTCHSPAM",
		"ACH_ALMOST", "ACH_BOOMSTICK", "ACH_BOWLING", "ACH_FIREASS",
		"ACH_BATTERUP", "ACH_METALSIGMA", "ACH_SPIRITS", "ACH_BRAKMAN",
		"ACH_OFFICER", "ACH_OFFICER", "ACH_OFFICER", "ACH_OFFICER",
		"ACH_OFFICER", "ACH_INVALID",
	}
	TAKIS_ACHIEVEMENTINFO[bit] = {
		name = row[1],
		text = row[2],
		icon = icons[i],
		scale = FU/4,
		flags = row[3],
	}
end

rawset(_G, "TakisLoadAchievements", function(p)
	if not (p and p.valid and p.soaptable) then return false end
	local soap = p.soaptable
	if soap.achievementsLoaded then return true end
	soap.achievementsLoaded = true
	if p ~= consoleplayer or not io or not io.openlocal then return false end
	local file = io.openlocal(ACHIEVEMENT_PATH, "r")
	if not file then return true end
	local value = tonumber(file:read("*a"))
	file:close()
	if value and value >= 0 then soap.achievements = value end
	return true
end)

rawset(_G, "TakisSaveAchievements", function(p)
	if not (p and p.valid and p.soaptable) then return false end
	if p ~= consoleplayer or not io or not io.openlocal then return false end
	local soap = p.soaptable
	if not soap.achievementsLoaded then return false end
	local file = io.openlocal(ACHIEVEMENT_PATH, "w+")
	if not file then return false end
	file:write(tostring(soap.achievements or 0))
	file:close()
	return true
end)

rawset(_G, "TakisAwardAchievement", function(p, achievement)
	if not (p and p.valid and p.soaptable) then return false end
	local data = TAKIS_ACHIEVEMENTINFO[achievement]
	if not data then return false end
	if p.bot or p.spectator or modeattacking then return false end
	-- Match the source's tutorial/no-ability exclusion without requiring its
	-- optional globals to exist in every SoapYAR configuration.
	if p.takis_noabil or rawget(_G, "TAKIS_TUTORIALSTAGE") then return false end
	if (data.flags & AF_MP) and not (netgame or multiplayer) then return false end
	if (data.flags & AF_SP) and (netgame or multiplayer) then return false end
	if p.quittime then return false end

	local soap = p.soaptable
	if p == consoleplayer and not soap.achievementsLoaded then
		TakisLoadAchievements(p)
	end
	soap.achievements = soap.achievements or 0
	if soap.achievements & achievement then return false end
	soap.achievements = $|achievement
	soap.achievementQueue = soap.achievementQueue or {}
	table.insert(soap.achievementQueue, {bit = achievement, tics = 5*TR})
	if p.mo and p.mo.valid
		local trophy = P_SpawnMobjFromMobj(p.mo, 0, 0, 0, MT_RAY)
		if trophy and trophy.valid
			trophy.state = S_TAKIS_TROPHY
			trophy.tracer = p.mo
			P_MoveOrigin(trophy, p.mo.x, p.mo.y, p.mo.z + p.mo.height)
		end
		if TakisSpawnConfetti then TakisSpawnConfetti(p.mo) end
	end
	if p == consoleplayer then
		CONS_Printf(p, "\\x82Achievement unlocked: \\x83"..data.name)
		TakisSaveAchievements(p)
	end
	S_StartSound(nil, sfx_achern or sfx_itemup, p)
	return true
end)


-- The original Takis Fest achievement is awarded when at least six
-- Takis players are present in a multiplayer server.
addHook("PlayerThink", function(p)
	if not (p and p.valid and p.soaptable and p.mo and p.mo.valid) then return end
	if p.mo.skin ~= TAKIS_SKIN or not (netgame or multiplayer) then return end
	local count = 0
	for other in players.iterate
		if other and other.valid and not other.spectator
		and other.mo and other.mo.valid and other.mo.skin == TAKIS_SKIN
			count = $+1
		end
	end
	if count >= 6 and TakisAwardAchievement then
		TakisAwardAchievement(p, ACHIEVEMENT_TAKISFEST)
	end
end)


-- Compact per-player unlock banner. The original Steam-style HUD is being
-- adapted to the target HUD rather than copying its old global state.
addHook("HUD", function(v, p)
	if not (p and p.valid and p.soaptable) then return end
	local queue = p.soaptable.achievementQueue
	if not (queue and #queue) then return end
	local item = queue[1]
	local data = TAKIS_ACHIEVEMENTINFO[item.bit]
	if not data then
		table.remove(queue, 1)
		return
	end
	local alpha = 0
	if item.tics < 10 then alpha = (10-item.tics)<<V_ALPHASHIFT end
	local y = 168
	v.drawFill(4, y-3, 152, 27, 31, V_SNAPTOLEFT|V_SNAPTOBOTTOM|alpha)
	v.drawString(9, y, "ACHIEVEMENT UNLOCKED", V_SNAPTOLEFT|V_SNAPTOBOTTOM|V_ALLOWLOWERCASE|alpha, "thin-fixed")
	v.drawString(9, y+10, data.name, V_SNAPTOLEFT|V_SNAPTOBOTTOM|V_ALLOWLOWERCASE|V_YELLOWMAP|alpha, "thin")
	if data.icon then
		local patch = v.cachePatch(data.icon)
		if patch then v.drawScaled(142*FU, (y+11)*FU, FU/4, patch, V_SNAPTOLEFT|V_SNAPTOBOTTOM|alpha) end
	end
	item.tics = $-1
	if item.tics <= 0 then table.remove(queue, 1) end
end, "game")
