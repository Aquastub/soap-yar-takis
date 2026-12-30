SafeFreeslot("S_TAKIS_CDUST1")
states[S_TAKIS_CDUST1] = {
	sprite = SPR_SOAP_GFX,
	frame = 4|FF_PAPERSPRITE|FF_ANIMATE,
	var1 = 8,
	var2 = 2,
	tics = 8*2,
	action = function(mo)
		P_SetScale(mo, mo.scale * 3/2, true)
	end
}

SafeFreeslot("S_TAKIS_CDUST2")
states[S_TAKIS_CDUST2] = {
	sprite = SPR_SOAP_GFX,
	frame = 12|FF_PAPERSPRITE|FF_ANIMATE|FF_FULLBRIGHT,
	var1 = 6,
	var2 = 2,
	tics = 6*2,
}

SafeFreeslot("S_TAKIS_SLINGFX")
states[S_TAKIS_SLINGFX] = {
	sprite = SPR_SOAP_GFX,
	frame = 18|FF_PAPERSPRITE|FF_ANIMATE|FF_FULLBRIGHT,
	var1 = 6,
	var2 = 1,
	tics = 7,
}

SafeFreeslot("S_TAKIS_BONKFX1")
SafeFreeslot("S_TAKIS_BONKFX2") -- bruh
states[S_TAKIS_BONKFX1] = {
	sprite = SPR_SOAP_GFX,
	frame = 38|FF_FULLBRIGHT,
	tics = 3,
	nextstate = S_TAKIS_BONKFX2
}
states[S_TAKIS_BONKFX2] = {
	sprite = SPR_SOAP_GFX,
	frame = 39|FF_FULLBRIGHT,
	tics = 3 * TR,
}

-- Ninja Belt bottomlayer
SafeFreeslot("S_TAKIS_NBR_B")
states[S_TAKIS_NBR_B] = {
	sprite = SPR_SOAP_GFX,
	frame = 41|FF_PAPERSPRITE|FF_ANIMATE|FF_FULLBRIGHT,
	tics = -1,
}
-- Ninja Belt toplayer
SafeFreeslot("S_TAKIS_NBR_T")
states[S_TAKIS_NBR_T] = {
	sprite = SPR_SOAP_GFX,
	frame = 42|FF_PAPERSPRITE|FF_ANIMATE|FF_FULLBRIGHT,
	tics = -1,
}


-- Original Takis shotgun object definitions. Gameplay hooks are ported separately.
SafeFreeslot("SPR_SHGN", "SPR_TVSG")
SafeFreeslot("S_TAKIS_SHOTGUN", "S_TAKIS_GUNSHOT")
states[S_TAKIS_SHOTGUN] = {
	sprite = SPR_SHGN,
	frame = A,
	tics = -1,
}
states[S_TAKIS_GUNSHOT] = {
	sprite = SPR_SHGN,
	frame = D|FF_FULLBRIGHT,
	action = function(mo)
		A_ThrownRing(mo)
		mo.color = ({SKINCOLOR_FLAME, SKINCOLOR_GARNET, SKINCOLOR_KETCHUP})[P_RandomRange(1, 3)]
		mo.flags2 = $|MF2_RAILRING
	end,
	tics = 1,
	nextstate = S_TAKIS_GUNSHOT,
}
SafeFreeslot("MT_TAKIS_SHOTGUN", "MT_TAKIS_GUNSHOT")
mobjinfo[MT_TAKIS_SHOTGUN] = {
	doomednum = -1,
	spawnstate = S_TAKIS_SHOTGUN,
	flags = MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING|MF_NOGRAVITY,
	height = 5*FU,
	radius = 5*FU,
}
mobjinfo[MT_TAKIS_GUNSHOT] = {
	doomednum = -1,
	spawnstate = S_TAKIS_GUNSHOT,
	spawnhealth = 1,
	height = 32*FU,
	radius = 16*FU,
	speed = 120*FU,
	flags = MF_NOBLOCKMAP|MF_MISSILE|MF_NOGRAVITY|MF_RUNSPAWNFUNC,
}

SafeFreeslot("S_SHOTGUN_BOX", "S_SHOTGUN_ICON1", "S_SHOTGUN_ICON2")
states[S_SHOTGUN_BOX] = {
	sprite = SPR_TVSG,
	frame = A,
	tics = 2,
	nextstate = S_BOX_FLICKER,
}
states[S_SHOTGUN_ICON1] = {
	sprite = SPR_TVSG,
	frame = FF_ANIMATE|C,
	tics = 18,
	var1 = 3,
	var2 = 4,
	nextstate = S_SHOTGUN_ICON2,
}
states[S_SHOTGUN_ICON2] = {
	sprite = SPR_TVSG,
	frame = C,
	tics = 18,
	action = function(mo)
		local gun = P_SpawnMobjFromMobj(mo, 0, 0, 0, MT_TAKIS_SHOTGUN)
		gun.dropped = true
		local oldscale = gun.scale
		gun.scale = $/20
		P_SetObjectMomZ(gun, 4*FU)
		gun.destscale = oldscale
		if mo.forcebox then gun.forceon = true end
		if mo.info.seesound then S_StartSound(mo, mo.info.seesound) end
	end,
	nextstate = S_NULL,
}
SafeFreeslot("MT_SHOTGUN_BOX", "MT_SHOTGUN_ICON")
mobjinfo[MT_SHOTGUN_BOX] = {
	doomednum = -1,
	spawnstate = S_SHOTGUN_BOX,
	painstate = S_SHOTGUN_BOX,
	deathstate = S_BOX_POP1,
	deathsound = sfx_pop,
	reactiontime = 8,
	speed = 1,
	damage = MT_SHOTGUN_ICON,
	mass = 100,
	flags = MF_SOLID|MF_SHOOTABLE|MF_MONITOR,
	height = 40*FU,
	radius = 18*FU,
}
mobjinfo[MT_SHOTGUN_ICON] = {
	doomednum = -1,
	spawnstate = S_SHOTGUN_ICON1,
	seesound = sfx_ncitem,
	reactiontime = 10,
	speed = 2*FU,
	flags = MF_NOBLOCKMAP|MF_NOGRAVITY|MF_NOCLIP|MF_NOCLIPHEIGHT,
	height = 8*FU,
	radius = 8*FU,
}
