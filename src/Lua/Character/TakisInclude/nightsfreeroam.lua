-- SoapYAR-native adaptation of the optional Takis NiGHTS free-roam helper.
-- The original behavior was contributed to Takis by BuggieTheBug:
-- https://mb.srb2.org/addons/nights-free-roam.5657/
--
-- This module deliberately uses SoapYAR's shared player table and does not
-- replace the normal NiGHTS thinker or load the legacy Takis implementation.

local function validplayer(p)
	return p and p.valid
		and not p.spectator
		and p.mo and p.mo.valid
		and p.soaptable
end

local function stopfreeroam(p, fall)
	local t = p.soaptable
	if not t then return end
	t.nightsfreeroam = false
	t.nightsfreeroamtime = 0
	if fall and CR_NIGHTSFALL and CR_NIGHTSMODE
		and p.powers[pw_carry] ~= CR_NIGHTSMODE then
		p.powers[pw_carry] = CR_NIGHTSFALL
	end
end

rawset(_G, "Takis_NiGHTSFreeroam", function(p)
	if not validplayer(p) then return false end
	local mo = p.mo
	local t = p.soaptable

	t.nightsfreeroam = true
	t.nightsfreeroamtime = max(p.nightstime or 0, 0)
	p.powers[pw_carry] = 0
	mo.target = nil
	mo.flags = $ &~MF_NOGRAVITY
	mo.color = p.skincolor
	mo.state = S_PLAY_STND
	mo.rollangle = 0
	p.flyangle = 0
	p.nightsuntransform = 0

	if P_FlashPal then P_FlashPal(p, 1, 3) end
	if MT_SUPERSPARK
		for i = 0, 15
			local angle = p.drawangle + FixedAngle(360*FU*i/16)
			local spark = P_SpawnMobjFromMobj(mo, 0, 0, mo.height/2, MT_SUPERSPARK)
			if spark and spark.valid
				P_InstaThrust(spark, angle, 16*mo.scale)
			end
		end
	end
	t.nightsfreeroamcooldown = TR
	S_StartSound(mo, sfx_s1a8)
	return true
end)

addHook("PlayerSpawn", function(p)
	if not (p and p.valid) then return end
	if p.soaptable
		p.soaptable.nightsfreeroam = false
		p.soaptable.nightsfreeroamtime = 0
		p.soaptable.nightsfreeroamcooldown = 0
	end
end)

addHook("PlayerThink", function(p)
	if not validplayer(p) then return end
	local t = p.soaptable
	local mo = p.mo
	t.nightsfreeroamcooldown = max((t.nightsfreeroamcooldown or 0) - 1, 0)
	if not t.nightsfreeroam then return end

	-- Entering normal NiGHTS flight ends the temporary free-roam override.
	if p.powers[pw_carry] == CR_NIGHTSMODE
		stopfreeroam(p, false)
		return
	end

	if p.nightstime ~= t.nightsfreeroamtime
		p.nightstime = t.nightsfreeroamtime
	end
	t.nightsfreeroamtime = $ - 1

	if MT_NIGHTSPARKLE and (leveltime & 1)
		local angle = R_PointToAngle2(0, 0, mo.momx, mo.momy)
		local dist = 16*mo.scale
		for side = -1, 1, 2
			local sparkle = P_SpawnMobjFromMobj(mo,
				P_ReturnThrustX(mo, angle + side*ANGLE_90, dist),
				P_ReturnThrustY(mo, angle + side*ANGLE_90, dist),
				mo.height/2, MT_NIGHTSPARKLE)
			if sparkle and sparkle.valid
				sparkle.target = mo
			end
		end
	end

	if t.nightsfreeroamtime <= 0 and not p.exiting
		stopfreeroam(p, true)
		p.nightstime = 0
		S_StartSound(nil, sfx_timeup)
	end
end)

if MT_NIGHTSDRONE
	addHook("TouchSpecial", function(drone, mo)
		if not (mo and mo.valid and mo.player and validplayer(mo.player)) then return end
		local p = mo.player
		local t = p.soaptable
		if (t.nightsfreeroamcooldown or 0) > 0
			t.nightsfreeroamcooldown = TR
			return true
		end
		if t.nightsfreeroam
			local remaining = t.nightsfreeroamtime
			t.nightsfreeroam = false
			t.nightsfreeroamtime = 0
			p.nightstime = remaining
			-- Let the engine's normal drone touch behavior finish.
		end
	end, MT_NIGHTSDRONE)
end
