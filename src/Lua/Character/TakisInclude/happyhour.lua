-- SoapYAR-native Happy Hour controller foundation.
-- This ports the shared state/configuration contract first. The original
-- map trigger, exit door, checkpoint sequence, and presentation are separate
-- follow-up work so they can use SoapYAR's own movement and HUD APIs.

local hh = {
	happyhour = false,
	autohh = false,
	headerstuff = false,
	timelimit = 0,
	timeleft = 0,
	time = 0,
	othergt = false,
	overtime = false,
	trigger = 0,
	exit = 0,
	gameover = false,
	gameovertics = 0,
	song = "hapyhr",
	songend = "hpyhre",
	nosong = false,
	noendsong = false,
}

rawset(_G, "HAPPY_HOUR", hh)

local function currentheader()
	if not (mapheaderinfo and gamemap) then return nil end
	return mapheaderinfo[gamemap]
end

rawset(_G, "GetHappyHourMusic", function()
	local header = currentheader() or {}
	local nomusic = tostring(header.takis_hh_nomusic or ""):lower() == "true"
	local noendmusic = tostring(header.takis_hh_noendmusic or ""):lower() == "true"
	local song = tostring(header.takis_hh_music or "hapyhr"):lower()
	local songend = tostring(header.takis_hh_endmusic or "hpyhre"):lower()
	return nomusic, noendmusic, song, songend
end)

rawset(_G, "HH_Reset", function()
	hh.happyhour = false
	hh.autohh = false
	hh.headerstuff = false
	hh.timelimit = 0
	hh.timeleft = 0
	hh.time = 0
	hh.othergt = false
	hh.overtime = false
	hh.trigger = 0
	hh.exit = 0
	hh.gameover = false
	hh.gameovertics = 0
	hh.nosong = false
	hh.noendsong = false
	hh.song = "hapyhr"
	hh.songend = "hpyhre"
end)

rawset(_G, "HH_CanDoHappyStuff", function(p)
	if not (p and p.valid and not p.spectator) then return false end
	local header = currentheader()
	if header and header.takis_hh_nohappyhour then return false end
	return true
end)

addHook("MapChange", HH_Reset)

addHook("MapLoad", function()
	hh.autohh = true
	hh.headerstuff = false
	hh.nosong, hh.noendsong, hh.song, hh.songend = GetHappyHourMusic()
	local header = currentheader()
	if header and header.takis_hh_nohappyhour then
		hh.autohh = false
	end
end)

addHook("ThinkFrame", function()
	hh.nosong, hh.noendsong, hh.song, hh.songend = GetHappyHourMusic()

	-- PTSR is optional. Mirror its authoritative round state only when the
	-- addon exposes the expected API; otherwise leave the local controller idle.
	local ptspicer = rawget(_G, "GT_PTSPICER")
	local ptsr = rawget(_G, "PTSR")
	local cv = rawget(_G, "CV_PTSR")
	if ptspicer ~= nil and gametype == ptspicer and ptsr and cv
	and cv.timelimit and cv.timelimit.value ~= nil then
		hh.othergt = true
		hh.happyhour = ptsr.pizzatime == true
		hh.timelimit = cv.timelimit.value * TICRATE * 60
		hh.timeleft = ptsr.timeleft or 0
		hh.time = ptsr.pizzatime_tics or 0
		hh.overtime = hh.timeleft <= 0 and hh.happyhour
		hh.gameover = ptsr.gameover == true
		hh.gameovertics = ptsr.intermission_tics or ptsr.gameover_tics or 0
	else
		hh.othergt = false
	end
end)

addHook("NetVars", function(net)
	local fields = {
		"happyhour", "autohh", "headerstuff",
		"timelimit", "timeleft", "time",
		"othergt", "overtime", "trigger", "exit",
		"gameover", "gameovertics", "song", "songend",
		"nosong", "noendsong",
	}
	for _, field in ipairs(fields) do
		hh[field] = net(hh[field])
	end
end)
