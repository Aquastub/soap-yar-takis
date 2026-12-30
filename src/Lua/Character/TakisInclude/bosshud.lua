-- Takis boss encounter meter.
-- SoapYAR does not expose the original Takis boss-card HUD, so this restores
-- the encounter tracking and health presentation using the target HUD API.

local function TakisBossValid(mo)
	return mo and mo.valid and mo.health and mo.health > 0
		and mo.info and mo.info.spawnhealth and mo.info.spawnhealth > 0
		and (mo.flags & MF_BOSS)
end

local function TakisBossName(mo)
	if mo.info and mo.info.name and mo.info.name ~= ""
		return mo.info.name
	end
	local names = {
		[MT_EGGMOBILE] = "Egg Zapper",
		[MT_EGGMOBILE2] = "Egg Slimer",
		[MT_EGGMOBILE3] = "Sea Egg",
		[MT_EGGMOBILE4] = "E. Colosseum",
		[MT_FANG] = "Fang",
		[MT_METALSONIC_BATTLE] = "Metal Sonic",
		[MT_CYBRAKDEMON] = "Brak Eggman",
		[MT_BLACKEGGMAN] = "Brak Eggman",
	}
	return names[mo.type] or "BOSS"
end

local function TakisSetBoss(p, boss)
	if not (p and p.valid and p.soaptable) then return end
	local soap = p.soaptable
	if soap.takisBoss == boss then return end
	soap.takisBoss = boss
	soap.takisBossShake = 3*TR/4
end

addHook("BossThinker", function(boss)
	if not TakisBossValid(boss) then return end
	for p in players.iterate
		if not (p and p.valid and p.mo and p.mo.valid and p.soaptable) then continue end
		if p.spectator or p.mo.health <= 0 then continue end
		local current = p.soaptable.takisBoss
		if current and current.valid and current.health > 0
			if current == boss or P_CheckSight(current, p.mo) then continue end
		end
		if P_CheckSight(boss, p.mo) then TakisSetBoss(p, boss) end
	end
end)

addHook("MobjDamage", function(boss, inflictor, source)
	if not (boss and boss.valid and (boss.flags & MF_BOSS)) then return end
	if source and source.valid and source.player and source.player.valid
		TakisSetBoss(source.player, boss)
	end
	for p in players.iterate
		if p and p.valid and p.soaptable and p.soaptable.takisBoss == boss
			p.soaptable.takisBossShake = TAKIS_HEARTCARDS_SHAKETIME or 8
		end
	end
end)

addHook("MobjDeath", function(boss)
	for p in players.iterate
		if p and p.valid and p.soaptable and p.soaptable.takisBoss == boss
			p.soaptable.takisBossDeathTics = 2*TR
		end
	end
end)

addHook("PlayerThink", function(p)
	if not (p and p.valid and p.soaptable) then return end
	local soap = p.soaptable
	if soap.takisBossShake and soap.takisBossShake > 0
		soap.takisBossShake = $-1
	end
	local boss = soap.takisBoss
	if boss and (not boss.valid or boss.health <= 0)
		if soap.takisBossDeathTics and soap.takisBossDeathTics > 0
			soap.takisBossDeathTics = $-1
		else
			soap.takisBoss = nil
		end
	end
end)

addHook("HUD", function(v, p, cam)
	if not (p and p.valid and p.soaptable and p.mo and p.mo.valid) then return end
	if p.mo.skin ~= TAKIS_SKIN then return end
	local boss = p.soaptable.takisBoss
	if not (boss and boss.valid) then return end
	local maxhealth = max(1, boss.info.spawnhealth or 1)
	local health = clamp(0, boss.health or 0, maxhealth)
	local frac = FixedDiv(health*FU, maxhealth*FU)
	local w = 160
	local x = (v.width()/v.dupx() - w)/2
	local y = v.height()/v.dupy() - 34
	local shake = p.soaptable.takisBossShake or 0
	if shake > 0
		x = $ + P_RandomRange(-2,2)
		y = $ + P_RandomRange(-1,1)
	end
	v.drawString(x + w/2, y - 12, TakisBossName(boss), V_ALLOWLOWERCASE|V_YELLOWMAP, "thin-center")
	v.drawFill(x, y, w, 7, 31)
	if health > 0
		v.drawFill(x + 1, y + 1, max(0, FixedMul((w-2)*FU, frac)/FU), 5, 35)
	end
end)
