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



-- Original Takis heart-card collectible (visual and pickup logic).
SafeFreeslot("SPR_HTCD", "S_TAKIS_HEARTCARD_SPIN", "MT_TAKIS_HEARTCARD")
states[S_TAKIS_HEARTCARD_SPIN] = {
	sprite = SPR_HTCD,
	frame = A|FF_PAPERSPRITE,
	tics = -1,
}
mobjinfo[MT_TAKIS_HEARTCARD] = {
	doomednum = -1,
	spawnstate = S_TAKIS_HEARTCARD_SPIN,
	spawnhealth = 1000,
	height = 50*FU,
	radius = 25*FU,
	flags = MF_SLIDEME|MF_SPECIAL,
}

addHook("MobjSpawn", function(card)
	if not (card and card.valid) then return end
	card.timealive = 0
	card.groundtime = 0
	card.spritexscale = 2*FU
	card.spriteyscale = 2*FU
end, MT_TAKIS_HEARTCARD)

addHook("MapThingSpawn", function(card, mt)
	if not (card and card.valid) then return end
	card.spawnedfrommt = true
	card.cardhadambush = (mt.options & MTF_AMBUSH) ~= 0
	if card.cardhadambush then
		card.flags = $|MF_NOGRAVITY
	else
		card.flags = $ &~MF_NOGRAVITY
	end
	-- Map-placed cards do not use the temporary-spawn fuse.
	card.timealive = 0
	card.lastmomz = 0
end, MT_TAKIS_HEARTCARD)

addHook("MobjThinker", function(card)
	if not (card and card.valid) then return end
	card.timealive = (card.timealive or 0) + 1
	card.angle = $ + FixedAngle(5*FU)
	if not card.spawnedfrommt and card.timealive >= TAKIS_MAX_HEARTCARD_FUSE
		P_RemoveMobj(card)
		return
	end

	-- Keep the collectible visible only to Takis players, matching the
	-- original character-specific pickup presentation.
	if displayplayer and displayplayer.valid
	and skins[displayplayer.skin]
	and skins[displayplayer.skin].name ~= TAKIS_SKIN
		card.flags2 = $|MF2_DONTDRAW
	else
		card.flags2 = $ &~MF2_DONTDRAW
	end

	-- Small pink particles are optional so this remains compatible with
	-- builds that do not define the original sparkle object.
	local sparkletype = rawget(_G, "MT_BOXSPARKLE")
	if sparkletype and leveltime%10 == 0 and P_RandomChance(FU*3/4)
		local sparkle = P_SpawnMobjFromMobj(card,
			P_RandomRange(-card.radius, card.radius),
			P_RandomRange(-card.radius, card.radius),
			P_RandomRange(0, card.height),
			sparkletype)
		if sparkle and sparkle.valid
			sparkle.colorized = true
			sparkle.color = SKINCOLOR_ROSY
			P_SetObjectMomZ(sparkle, P_RandomRange(1,2)*FU)
			if card.flags2 & MF2_DONTDRAW
				sparkle.flags2 = $|MF2_DONTDRAW
			end
		end
	end

	if P_IsObjectOnGround(card)
		if card.eflags & MFE_JUSTHITFLOOR and -(card.lastmomz or 0) > 2*FU
			P_SetObjectMomZ(card, -FixedDiv(card.lastmomz, card.scale)/2)
			if sfx_hrtcdt then S_StartSound(card, sfx_hrtcdt) end
		end
		card.groundtime = $+1
		card.spriteyoffset = 3*FU + FixedMul(FU, sin(card.groundtime*3*ANG2))
	else
		card.groundtime = max(0, card.groundtime-1)
	end
	card.lastmomz = card.momz
end, MT_TAKIS_HEARTCARD)

addHook("MobjDeath", function(card, inf, source)
	if not (card and card.valid) then return end
	if not (source and source.valid and source.player and source.player.valid)
	or source.skin ~= TAKIS_SKIN
		card.health = 1000
		return true
	end
	local p = source.player
	local soap = p.soaptable
	if (card.timealive or 0) <= 4 or not TakisHealPlayer(p, source, soap, 1, 1)
		card.health = 1000
		return true
	end
	S_StartSound(source, sfx_takhel or sfx_itemup, p)
	return true
end, MT_TAKIS_HEARTCARD)

-- Remember original placement for the heart-crate's multiplayer respawn.
addHook("MobjSpawn", function(crate)
	crate.cratespawnpos = {crate.x, crate.y, crate.z}
end, MT_TAKIS_HEARTCRATE)
addHook("MobjDeath", function(crate)
	local cv = CV_FindVar and CV_FindVar("respawnitem")
	if not (cv and cv.value and (multiplayer or splitscreen)) then return end
	local timecv = CV_FindVar("respawnitemtime")
	local timer = P_SpawnMobj(crate.x, crate.y, crate.z, MT_THOK)
	if timer and timer.valid then
		timer.takis_craterespawn = true
		timer.takis_cratetype = MT_TAKIS_HEARTCRATE
		timer.takis_cratetime = (timecv and timecv.value or 30)*TR
		timer.takis_crateangle = crate.angle
		timer.takis_cratex, timer.takis_cratey, timer.takis_cratez = crate.x, crate.y, crate.z
		timer.flags = MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOGRAVITY|MF_NOCLIPTHING
	end
end, MT_TAKIS_HEARTCRATE)
addHook("MobjThinker", function(timer)
	if not timer.takis_craterespawn then return end
	timer.takis_cratetime = $ - 1
	if timer.takis_cratetime > 0 then return end
	local crate = P_SpawnMobj(timer.takis_cratex, timer.takis_cratey, timer.takis_cratez, timer.takis_cratetype)
	if crate and crate.valid then crate.angle = timer.takis_crateangle end
	P_RemoveMobj(timer)
end, MT_THOK)

-- Original Takis crate family. Sprite patches are kept in Sprites/Crates.
SafeFreeslot(
	"S_TAKIS_HEARTCRATE", "S_TAKIS_CRATE", "S_TAKIS_BIGCRATE",
	"S_TAKIS_CRATE_BREAK",
	"MT_TAKIS_HEARTCRATE", "MT_TAKIS_CRATE", "MT_TAKIS_BIGCRATE"
)
states[S_TAKIS_HEARTCRATE] = {
	sprite = SPR_HTCD,
	frame = C,
	tics = -1,
}
states[S_TAKIS_CRATE] = {
	sprite = SPR_HTCD,
	frame = I,
	tics = -1,
}
states[S_TAKIS_BIGCRATE] = {
	sprite = SPR_HTCD,
	frame = F,
	tics = -1,
}
states[S_TAKIS_CRATE_BREAK] = {
	sprite = SPR_HTCD,
	frame = C|FF_TRANS50,
	tics = 1,
	action = function(mo)
		mo.flags2 = $|MF2_DONTDRAW
		if mo.info and mo.info.deathsound
			S_StartSound(mo, mo.info.deathsound)
		end
	end,
	nextstate = S_NULL,
}
mobjinfo[MT_TAKIS_HEARTCRATE] = {
	doomednum = 7003,
	spawnstate = S_TAKIS_HEARTCRATE,
	deathstate = S_TAKIS_CRATE_BREAK,
	deathsound = sfx_takcbk or sfx_pop,
	spawnhealth = 1,
	height = 64*FU,
	radius = 32*FU,
	flags = MF_SOLID|MF_SHOOTABLE|MF_RUNSPAWNFUNC,
}
mobjinfo[MT_TAKIS_CRATE] = {
	doomednum = 7005,
	spawnstate = S_TAKIS_CRATE,
	deathstate = S_TAKIS_CRATE_BREAK,
	deathsound = sfx_pop,
	spawnhealth = 1,
	height = 32*FU,
	radius = 16*FU,
	flags = MF_MONITOR|MF_SOLID|MF_SHOOTABLE|MF_NOGRAVITY,
}
mobjinfo[MT_TAKIS_BIGCRATE] = {
	doomednum = 7006,
	spawnstate = S_TAKIS_BIGCRATE,
	deathstate = S_TAKIS_CRATE_BREAK,
	deathsound = sfx_pop,
	spawnhealth = 1,
	height = 64*FU,
	radius = 32*FU,
	flags = MF_SOLID|MF_SHOOTABLE|MF_NOGRAVITY,
}

-- Heart crates restore one heart-card charge for Takis, if not already full.
addHook("MobjDeath", function(crate, inflictor, source)
	if not (source and source.valid and source.player and source.player.valid) then return end
	if source.skin ~= TAKIS_SKIN then return end
	local p = source.player
	local soap = p.soaptable
	if soap and soap.heartcards ~= TAKIS_MAX_HEARTCARDS
		TakisHealPlayer(p, source, soap, 1, 1)
		S_StartSound(source, sfx_takhel or sfx_itemup, p)
	end
end, MT_TAKIS_HEARTCRATE)

-- Adapt the source crate-impact response to SoapYAR's movement state.
local function Takis_CrateImpact(crate, inflictor)
	if not (inflictor and inflictor.valid and inflictor.player and inflictor.player.valid) then return end
	local p = inflictor.player
	local soap = p.soaptable
	if not soap then return end

	if Soap_StartQuake then
		Soap_StartQuake(15*FU, 14,
			{inflictor.x, inflictor.y, inflictor.z},
			512*inflictor.scale)
	end

	soap.dived = false
	if Takis_ResetHammerTime then Takis_ResetHammerTime(p) end
	if not P_IsObjectOnGround(inflictor) then
		p.pflags = $|PF_JUMPED &~(PF_THOKKED|PF_SHIELDABILITY|PF_NOJUMPDAMAGE)
	end
end
addHook("MobjDeath", function(crate, inflictor)
	Takis_CrateImpact(crate, inflictor)
end, MT_TAKIS_HEARTCRATE)
addHook("MobjDeath", function(crate, inflictor)
	Takis_CrateImpact(crate, inflictor)
end, MT_TAKIS_CRATE)
addHook("MobjDeath", function(crate, inflictor)
	Takis_CrateImpact(crate, inflictor)
end, MT_TAKIS_BIGCRATE)

-- Build the original paper-sprite crate as six camera-independent 3D planes.
-- The original camera helper is intentionally not required here: the native
-- crate remains visible and the planes are cheap, non-interactive renderers.
local crate3dframes = {
	[MT_TAKIS_HEARTCRATE] = {side = C, top = D, bottom = E, half = 32*FU, height = 64*FU},
	[MT_TAKIS_CRATE] = {side = I, top = J, bottom = K, half = 16*FU, height = 32*FU},
	[MT_TAKIS_BIGCRATE] = {side = F, top = G, bottom = H, half = 32*FU, height = 64*FU},
}
local function Takis_RemoveCratePlanes(crate)
	if not crate.crateplanes then return end
	for _, plane in ipairs(crate.crateplanes) do
		if plane and plane.valid then P_RemoveMobj(plane) end
	end
	crate.crateplanes = nil
	crate.flags2 = $ &~MF2_DONTDRAW
end
local function Takis_UpdateCratePlanes(crate, cfg)
	local half = FixedMul(cfg.half, crate.scale)
	local height = FixedMul(cfg.height, crate.scale)
	if not crate.crateplanes then
		crate.crateplanes = {}
		for i = 1, 6 do
			local plane = P_SpawnMobjFromMobj(crate, 0, 0, 0, MT_RAY)
			if not (plane and plane.valid) then
				Takis_RemoveCratePlanes(crate)
				return
			end
			plane.tics, plane.fuse = -1, -1
			plane.flags = MF_NOBLOCKMAP|MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING|MF_NOGRAVITY|MF_NOSECTOR
			plane.renderflags = $|RF_PAPERSPRITE|RF_NOSPLATBILLBOARD
			plane.radius = 0
			crate.crateplanes[i] = plane
		end
		crate.flags2 = $|MF2_DONTDRAW
	end
	local planes = crate.crateplanes
	for i = 1, 4 do
		local plane = planes[i]
		if not (plane and plane.valid) then Takis_RemoveCratePlanes(crate); return end
		local angle = crate.angle + FixedAngle(90*FU*(i-1))
		plane.sprite, plane.frame = SPR_HTCD, cfg.side
		plane.renderflags = RF_PAPERSPRITE|RF_NOSPLATBILLBOARD
		plane.angle = angle + ANGLE_90
		plane.height = height
		plane.scale = crate.scale
		P_MoveOrigin(plane,
			crate.x + P_ReturnThrustX(nil, angle, half),
			crate.y + P_ReturnThrustY(nil, angle, half),
			crate.z)
	end
	for i = 5, 6 do
		local plane = planes[i]
		if not (plane and plane.valid) then Takis_RemoveCratePlanes(crate); return end
		plane.sprite = SPR_HTCD
		plane.frame = (i == 5) and cfg.top or cfg.bottom
		plane.renderflags = RF_FLOORSPRITE|RF_NOSPLATBILLBOARD
		plane.angle = crate.angle
		plane.height = 0
		plane.scale = crate.scale
		local z = (i == 5) and crate.z + height or crate.z
		P_MoveOrigin(plane, crate.x, crate.y, z)
	end
end
for mt, cfg in pairs(crate3dframes) do
	addHook("MobjThinker", function(crate)
		if not (crate and crate.valid) then return end
		if crate.health <= 0 then Takis_RemoveCratePlanes(crate); return end
		Takis_UpdateCratePlanes(crate, cfg)
	end, mt)
	addHook("MobjRemoved", Takis_RemoveCratePlanes, mt)
	addHook("MobjDeath", function(crate)
		Takis_RemoveCratePlanes(crate)
		-- Eight original paper-sprite fragments using non-solid ray objects.
		for i = 1, 8 do
			local gib = P_SpawnMobj(crate.x, crate.y, crate.z + crate.height/2, MT_RAY)
			if gib and gib.valid then
				gib.sprite = SPR_HTCD
				gib.frame = (L + i - 1)|FF_PAPERSPRITE
				gib.flags = MF_NOBLOCKMAP|MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING|MF_NOGRAVITY
				gib.fuse = 20*TR
				gib.scale = crate.scale
				gib.momx = P_RandomRange(-6, 6)*FU
				gib.momy = P_RandomRange(-6, 6)*FU
				P_SetObjectMomZ(gib, P_RandomRange(2, 7)*FU)
				gib.angle = P_RandomRange(0, 359)*ANG1
			end
		end
	end, mt)
end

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
	damage = 1,
	height = 32*FU,
	radius = 16*FU,
	speed = 120*FU,
	flags = MF_MISSILE|MF_NOGRAVITY|MF_RUNSPAWNFUNC,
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


-- Keep the shotgun model attached to its owner, or make dropped weapons collectible.
addHook("MobjThinker", function(gun)
	if gun.dropped
		gun.flags = MF_SPECIAL|MF_NOGRAVITY
		gun.momz = $*70/71
		gun.angle = $ + FixedAngle(5*FU)
		if gun.pickupfuse == nil then gun.pickupfuse = 1 else gun.pickupfuse = $+1 end
		if gun.pickupfuse > 60*TR
			P_RemoveMobj(gun)
			return
		end
		return
	end
	if gun.ragdoll
		gun.timealive = (gun.timealive or 0) + 1
		gun.pitch = 0
		gun.roll = 0
		return
	end
	local owner = gun.target
	if not (owner and owner.valid and owner.player and owner.player.valid)
		P_RemoveMobj(gun)
		return
	end
	local p = owner.player
	local soap = p.soaptable
	if not soap or not soap.shotgunned
		P_RemoveMobj(gun)
		return
	end
	local ang = p.drawangle - ANGLE_90
	gun.angle = p.drawangle
	gun.scale = owner.scale
	P_MoveOrigin(gun,
		owner.x + P_ReturnThrustX(nil,ang,18*owner.scale),
		owner.y + P_ReturnThrustY(nil,ang,18*owner.scale),
		owner.z + owner.height/2
	)
end, MT_TAKIS_SHOTGUN)

addHook("MobjDeath", function(gun, inf, source)
	if not gun.dropped then return end
	if not (source and source.valid and source.player and source.player.valid)
		gun.health = 1
		return true
	end
	local p = source.player
	if source.skin ~= TAKIS_SKIN or not Takis_Shotgunify(p, gun.forceon == true)
		gun.health = 1
		return true
	end
	return true
end, MT_TAKIS_SHOTGUN)


-- Clear the transformation when its player dies. The weapon is removed
-- directly here so the breakaway ragdoll hook is not triggered by cleanup.
addHook("MobjDeath", function(me)
	if not (me and me.valid and me.player and me.player.valid) then return end
	if me.skin ~= TAKIS_SKIN then return end
	local soap = me.player.soaptable
	if not soap or not soap.shotgunned then return end
	local gun = soap.shotgun
	if gun and gun.valid then P_RemoveMobj(gun) end
	soap.shotgun = nil
	soap.shotgunned = false
	soap.shotgunforceon = false
	soap.shotguncooldown = 0
	soap.timesincelastshot = 0
	soap.transfo = $ &~TRANSFO_SHOTGUN
end, MT_PLAYER)


-- Shotgun projectile impact handling. Keep this local to the new projectile
-- rather than depending on effects/helpers from the legacy Takis codebase.
addHook("MobjMoveCollide", function(shot, target)
	if not (shot and shot.valid and target and target.valid) then return end
	if not shot.parent or not shot.parent.valid then return end
	if target == shot.parent then return false end
	if not target.health or target.health <= 0 then return end
	-- Match the legacy projectile's vertical-overlap test; horizontal contact
	-- alone should not hit an object on a different floor.
	if shot.z > target.z + target.height then return end
	if target.z > shot.z + shot.height then return end
	if target.flags & MF_SHOOTABLE
		P_DamageMobj(target, shot, shot.parent, 1)
		if shot and shot.valid then P_RemoveMobj(shot) end
		return true
	end
end, MT_TAKIS_GUNSHOT)

-- Do not let a projectile damage its owner through the generic missile path.
addHook("MobjDeath", function(shot, inflictor, source)
	if not shot or not shot.valid then return end
	if source == shot.parent or inflictor == shot.parent
		shot.health = 1
		return true
	end
end, MT_TAKIS_GUNSHOT)


-- Golden shotgun monitor variant and mapthing argument support.
SafeFreeslot("S_SHOTGUN_GOLDBOX", "MT_SHOTGUN_GOLDBOX")
states[S_SHOTGUN_GOLDBOX] = {
	sprite = SPR_TVSG,
	frame = B,
	tics = 2,
	nextstate = S_GOLDBOX_FLICKER,
}
mobjinfo[MT_SHOTGUN_GOLDBOX] = {
	doomednum = -1,
	spawnstate = S_SHOTGUN_GOLDBOX,
	painstate = S_SHOTGUN_GOLDBOX,
	deathstate = S_GOLDBOX_OFF1,
	deathsound = sfx_pop,
	reactiontime = 8,
	speed = 1,
	damage = MT_SHOTGUN_ICON,
	mass = 100,
	flags = MF_SOLID|MF_SHOOTABLE|MF_MONITOR|MF_GRENADEBOUNCE,
	height = 44*FU,
	radius = 20*FU,
}
addHook("MapThingSpawn", function(mo, mt)
	if not (mo and mo.valid and mt and mt.args) then return end
	local args = mt.args[0] or 0
	if args & 1
		mo.type = MT_SHOTGUN_GOLDBOX
	end
	if args & 2
		mo.forcebox = true
	end
end, MT_SHOTGUN_BOX)

-- The original weapon breaks away as a small spinning ragdoll when its
-- transformation is interrupted by damage or another engine event.
addHook("MobjDeath", function(gun, inflictor)
	if gun.dropped or gun.ragdoll then return end
	local rag = P_SpawnMobjFromMobj(gun, 0, 0, 0, MT_TAKIS_SHOTGUN)
	if not (rag and rag.valid) then return end
	rag.ragdoll = true
	rag.timealive = 0
	rag.flags = $ &~MF_NOGRAVITY
	rag.fuse = 4*TR
	rag.frame = B
	rag.rollangle = ANGLE_90-(ANG10*3)
	P_SetObjectMomZ(rag, 10*FU)
	if inflictor and inflictor.valid
		P_Thrust(rag, R_PointToAngle2(rag.x, rag.y, inflictor.x, inflictor.y), -5*rag.scale)
	end
	S_StartSound(inflictor, sfx_shgnk)
end, MT_TAKIS_SHOTGUN)


-- Additive colored trail, adapted from the original projectile's visual style.
local shotguntrailcolors = {SKINCOLOR_FLAME, SKINCOLOR_GARNET, SKINCOLOR_KETCHUP}
addHook("MobjThinker", function(shot)
	if not (shot and shot.valid) then return end
	shot.timealive = (shot.timealive or 0) + 1
	shot.color = shotguntrailcolors[P_RandomRange(1, #shotguntrailcolors)]
	local ghost = P_SpawnGhostMobj(shot)
	if ghost and ghost.valid
		ghost.fuse = TR/2
		ghost.colorized = true
		ghost.blendmode = AST_ADD
		ghost.destscale = ghost.scale
		ghost.angle = shot.angle + FixedAngle(P_RandomRange(-20, 20)*FU)
		P_Thrust(ghost, ghost.angle, -P_RandomRange(10, 20)*shot.scale)
		P_SetObjectMomZ(ghost, P_RandomRange(-3, 3)*ghost.scale)
	end
end, MT_TAKIS_GUNSHOT)


-- Original Takis achievement trophy and confetti effects.
SafeFreeslot("SPR_TKFT", "S_TAKIS_TROPHY", "S_TAKIS_FETTI", "MT_TAKIS_FETTI")
states[S_TAKIS_TROPHY] = {
	sprite = SPR_TKFT,
	frame = E|FF_FULLBRIGHT,
	tics = 1,
	nextstate = S_TAKIS_TROPHY,
	action = function(trophy)
		if not (trophy and trophy.valid) then return end
		if not trophy.takis_trophyinit
			trophy.takis_trophyinit = true
			trophy.flags = MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOGRAVITY
			trophy.fuse = 6*TR
			trophy.timealive = 1
		end
		local me = trophy.tracer
		if not (me and me.valid)
			P_RemoveMobj(trophy)
			return
		end
		if trophy.timealive <= 3*TR
			P_MoveOrigin(trophy, me.x, me.y, me.z + me.height)
			if P_MobjFlip(me) == 1
				trophy.eflags = $ &~MFE_VERTICALFLIP
			else
				trophy.eflags = $|MFE_VERTICALFLIP
			end
		elseif trophy.flags & MF_NOGRAVITY
			trophy.flags = $ &~MF_NOGRAVITY
			trophy.momx, trophy.momy = me.momx, me.momy
			trophy.momz = me.momz
			P_SetObjectMomZ(trophy, 10*trophy.scale, false)
		end
		trophy.timealive = $+1
	end,
}
states[S_TAKIS_FETTI] = {
	sprite = SPR_TKFT,
	frame = A|FF_PAPERSPRITE,
	tics = -1,
}
mobjinfo[MT_TAKIS_FETTI] = {
	doomednum = -1,
	spawnstate = S_TAKIS_FETTI,
	flags = MF_NOCLIP|MF_NOCLIPTHING,
	height = 4*FU,
	radius = 4*FU,
	speed = 2*FU,
	mass = FU,
}


-- Shared afterimage actor used by the original Takis visual helpers.
-- The caller supplies the copied player sprite/frame/color and lifetime.
SafeFreeslot("MT_TAKIS_AFTERIMAGE")
mobjinfo[MT_TAKIS_AFTERIMAGE] = {
	doomednum = -1,
	spawnstate = S_PLAY_WAIT,
	radius = 12*FU,
	height = 10*FU,
	flags = MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOGRAVITY|MF_NOBLOCKMAP,
}

-- Original Takis metal detector. The static frame is assembled from ray
-- sprites so it remains a 3D object without adding collision to its panels.
SafeFreeslot("SPR_MTLD", "S_TAKIS_METALDETECTOR", "MT_TAKIS_METALDETECTOR")
states[S_TAKIS_METALDETECTOR] = {
	sprite = SPR_MTLD,
	frame = C,
	tics = -1,
	nextstate = S_TAKIS_METALDETECTOR,
}
mobjinfo[MT_TAKIS_METALDETECTOR] = {
	doomednum = 7004,
	spawnstate = S_TAKIS_METALDETECTOR,
	deathstate = S_TAKIS_METALDETECTOR,
	spawnhealth = 1000,
	activesound = sfx_gbeep,
	height = 140*FU,
	radius = 32*FU,
	flags = MF_SLIDEME|MF_SPECIAL|MF_NOGRAVITY,
}

local function Takis_RemoveDetectorParts(door)
	if not (door and door.valid) then return end
	if door.detectorparts
		for i,part in ipairs(door.detectorparts)
			if part and part.valid then P_RemoveMobj(part) end
		end
	end
	door.detectorparts = nil
	door.made3d = false
	door.flags2 = $ &~MF2_DONTDRAW
end

local function Takis_DetectorPart(door, frame, angle, distance, zoff, renderflag, height, floor)
	local part = P_SpawnMobjFromMobj(door,
		P_ReturnThrustX(nil, angle, distance),
		P_ReturnThrustY(nil, angle, distance),
		zoff, MT_RAY)
	if not (part and part.valid) then return nil end
	part.sprite = SPR_MTLD
	part.frame = frame
	part.tics, part.fuse = -1, -1
	part.flags = TAKIS_3D_FLAGS|MF_NOTHINK
	part.renderflags = $|renderflag|RF_NOSPLATBILLBOARD
	part.angle = angle
	part.height = height or 0
	part.radius = 0
	part.scale = door.scale
	if floor then part.renderflags = $|RF_FLOORSPRITE end
	return part
end

local function Takis_BuildDetector(door)
	if door.made3d then return end
	local parts = {}
	door.detectorparts = parts
	local flip = P_MobjFlip(door)
	local bottom = (flip == 1) and 0 or door.height
	local top = (flip == 1) and door.height or 0
	local baseangle = door.angle

	-- Ceiling and floor plates.
	parts[#parts+1] = Takis_DetectorPart(door, A, baseangle, 0, bottom, RF_FLOORSPRITE, 0, true)
	parts[#parts+1] = Takis_DetectorPart(door, B, baseangle, 0, top, RF_FLOORSPRITE, 0, true)

	-- Four portal sides, with the original detector's frame/side textures.
	for i = 0, 3
		local angle = baseangle + FixedAngle(i*90*FU)
		parts[#parts+1] = Takis_DetectorPart(door, C, angle, 30*FU, 0, RF_PAPERSPRITE, 140*FU)
	end
	-- Outer support posts and the front warning plate.
	for i = 0, 3
		local angle = baseangle + FixedAngle(i*90*FU)
		parts[#parts+1] = Takis_DetectorPart(door, D, angle, 32*FU, 0, RF_PAPERSPRITE, 110*FU)
	end
	parts[#parts+1] = Takis_DetectorPart(door, E, baseangle+ANGLE_90, 27*FU, 0, RF_FLOORSPRITE, 0, true)
	parts[#parts+1] = Takis_DetectorPart(door, G, baseangle+ANGLE_90, 0, 0, RF_PAPERSPRITE, 140*FU)
	parts[#parts+1] = Takis_DetectorPart(door, H, baseangle, 0, top, RF_PAPERSPRITE, 16*FU)
	parts[#parts+1] = Takis_DetectorPart(door, I, baseangle, 0, top, RF_PAPERSPRITE, 16*FU)
	door.alarmindex = #parts
	door.made3d = true
	door.flags2 = $|MF2_DONTDRAW
end

addHook("MobjThinker", function(door)
	if not (door and door.valid) then return end
	if not door.made3d then Takis_BuildDetector(door) end
	if door.flashing and door.flashing > 0
		door.flashing = $-1
		local alarm = door.detectorparts and door.detectorparts[door.alarmindex]
		if alarm and alarm.valid
			alarm.frame = (door.flashing & 1) and H or I
		end
	end
end, MT_TAKIS_METALDETECTOR)

addHook("MobjRemoved", function(door)
	if not (door and door.valid) then return end
	Takis_RemoveDetectorParts(door)
end, MT_TAKIS_METALDETECTOR)

addHook("TouchSpecial", function(door, mo)
	if not (door and door.valid and mo and mo.valid and mo.player and mo.player.valid) then return true end
	local p = mo.player
	local soap = p.soaptable
	if not soap then return true end
	if mo.takisdetectorcooldown and leveltime < mo.takisdetectorcooldown then return true end

	local hasmetal = (soap.transfo & TRANSFO_SHOTGUN) ~= 0
	if p.charflags & SF_MACHINE then hasmetal = true end
	if p.mm and p.mm.weapon and not p.mm.weapon.hidden
	and p.mm.weapon.mobj and p.mm.weapon.mobj.valid
		hasmetal = true
	end
	if not hasmetal then return true end

	S_StartSound(door, door.info.activesound or sfx_gbeep)
	if soap.shotgunned and Takis_DeShotgunify
		Takis_DeShotgunify(p)
	end
	-- Other metal-bearing forms are stopped by the alarm but are not
	-- forcibly rewritten; the original metal form is managed elsewhere.
	mo.takisdetectorcooldown = leveltime + 3
	door.flashing = 10
	return true
end, MT_TAKIS_METALDETECTOR)


-- Keep the original short recovery flash even when the legacy global is absent.
local takis_dummy_flash_tics = (rawget(_G, "flashingtics") or 8*TR)/4

-- Original Takis punching dummy: a returning, knockback-reactive practice
-- target that can execute a linedef tag when struck.
SafeFreeslot("SPR_TMIS", "S_TAKIS_DUMMY", "MT_TAKIS_DUMMY")
states[S_TAKIS_DUMMY] = {
	sprite = SPR_TMIS,
	frame = T,
	tics = -1,
	action = function(dummy)
		dummy.health = 0
		dummy.flags = $ &~MF_SHOOTABLE
		dummy.flashingtics = takis_dummy_flash_tics
	end,
}
mobjinfo[MT_TAKIS_DUMMY] = {
	doomednum = 7007,
	spawnstate = S_TAKIS_DUMMY,
	deathstate = S_TAKIS_DUMMY,
	spawnhealth = 1,
	height = 48*FU,
	radius = 16*FU,
	flags = MF_SHOOTABLE|MF_NOGRAVITY,
}

local takis_dummycolors = {}
addHook("MapChange", function()
	takis_dummycolors = {}
end)

addHook("MobjSpawn", function(dummy)
	if not (dummy and dummy.valid) then return end
	local anchor = P_SpawnMobjFromMobj(dummy, 0, 0, 0, MT_THOK)
	if anchor and anchor.valid
		anchor.tics = -1
		anchor.flags2 = $|MF2_DONTDRAW
	end
	dummy.spawnthok = anchor
	dummy.takis_metalgibs = false
	dummy.flashingtics = takis_dummy_flash_tics
	dummy.awayfromhome = 0
	dummy.waveoffset = P_RandomRange(-50, 50)*FU

	-- Give each dummy a distinct palette color where possible.
	local first = SKINCOLOR_LAVENDER
	local last = #skincolors - SKINCOLOR_SUPERSILVER1
	local chosen = P_RandomRange(first, last)
	for attempt = 1, 32
		local used = false
		for _, color in ipairs(takis_dummycolors)
			if color == chosen then used = true; break end
		end
		if not used then break end
		chosen = P_RandomRange(first, last)
	end
	dummy.color = chosen
	takis_dummycolors[#takis_dummycolors+1] = chosen
end, MT_TAKIS_DUMMY)

addHook("MobjThinker", function(dummy)
	if not (dummy and dummy.valid) then return end
	if dummy.flashingtics and dummy.flashingtics > 0
		dummy.flashingtics = $-1
		dummy.flags2 = $^^MF2_DONTDRAW
		dummy.flags = $ &~MF_SHOOTABLE
	else
		dummy.health = dummy.info.spawnhealth
		dummy.flags2 = $ &~MF2_DONTDRAW
		dummy.flags = $|MF_SHOOTABLE
	end
	dummy.friction = (232 << (FRACBITS-8))

	local anchor = dummy.spawnthok
	if not (anchor and anchor.valid) then return end
	local dist = P_AproxDistance(P_AproxDistance(anchor.x-dummy.x, anchor.y-dummy.y), anchor.z-dummy.z)
	local move = P_AproxDistance(P_AproxDistance(dummy.momx, dummy.momy), dummy.momz)
	local accel = 4
	local accelscale = accel*dummy.scale
	if dist < accelscale and move < accelscale
		P_SetOrigin(dummy, anchor.x, anchor.y, anchor.z)
		dummy.momx, dummy.momy, dummy.momz = 0, 0, 0
		dummy.awayfromhome = 0
		dummy.flags = $ &~(MF_NOCLIP|MF_NOCLIPHEIGHT)
	else
		dummy.awayfromhome = $+1
		if dummy.awayfromhome >= 3*TR
			dummy.flags = $|MF_NOCLIP|MF_NOCLIPHEIGHT
		end
		local accelsteps = {3*FU/4, 3*FU/16}
		local friction = 99*FU/100
		dummy.momx = FixedMul($, friction)
		dummy.momy = FixedMul($, friction)
		dummy.momz = FixedMul($, friction)
		local function sign(value)
			if value > 0 then return 1 end
			if value < 0 then return -1 end
			return 0
		end
		local xs = sign(anchor.x-dummy.x)
		local ys = sign(anchor.y-dummy.y)
		local zs = sign(anchor.z-dummy.z)
		local xa = (sign(dummy.momx) == xs) and 2 or 1
		local ya = (sign(dummy.momy) == ys) and 2 or 1
		local za = (sign(dummy.momz) == zs) and 2 or 1
		dummy.momx = $+FixedMul(accelsteps[xa], accelscale)*xs
		dummy.momy = $+FixedMul(accelsteps[ya], accelscale)*ys
		dummy.momz = $+FixedMul(accelsteps[za], accelscale)*zs
		dummy.angle = $+FixedAngle(move*2)
		if dist > dummy.radius*2
			P_Thrust(dummy, dummy.angle, (move/accel)*2/3)
		end
	end
	dummy.spriteyoffset = FixedMul(3*FU, sin(FixedAngle(leveltime*10*FU + dummy.waveoffset)))
end, MT_TAKIS_DUMMY)

addHook("MobjDeath", function(dummy, inflictor)
	if not (dummy and dummy.valid and inflictor and inflictor.valid) then return end
	P_Thrust(dummy,
		R_PointToAngle2(inflictor.x, inflictor.y, dummy.x, dummy.y),
		FixedHypot(inflictor.momx, inflictor.momy)*5)
	dummy.momz = inflictor.momz*5
	if dummy.spawnpoint and dummy.spawnpoint.args and dummy.spawnpoint.args[0]
		P_LinedefExecute(dummy.spawnpoint.args[0], dummy, nil)
	end
end, MT_TAKIS_DUMMY)

addHook("TouchSpecial", function(dummy)
	return true
end, MT_TAKIS_DUMMY)

addHook("NetVars", function(net)
	takis_dummycolors = net($)
end)


-- Original one-shot gameplay event hooks adapted to the shared Soap player state.
-- Fire Flower kills can restore one Takis heart charge.
addHook("MobjDeath", function(target, inflictor, source)
	if not (source and source.valid and source.player) then return end
	local p = source.player
	if source.skin ~= TAKIS_SKIN then return end
	local soap = p.soaptable
	if not soap then return end
	-- The original event also extends an active combo when the Fire Flower
	-- itself is defeated by Takis, independently of the healing reward.
	if soap.clutch and soap.clutch.combotime and soap.clutch.combotime > 0
		soap.clutch.combo = (soap.clutch.combo or 0) + 1
		soap.clutch.combotime = max(soap.clutch.combotime, 2*TR)
	end
	if p.powers[pw_shield] & SH_FIREFLOWER
	and soap.heartcards ~= TAKIS_MAX_HEARTCARDS
		TakisHealPlayer(p, source, soap, 1, 1)
		S_StartSound(source, sfx_takhel, p)
	end
end, MT_FIREFLOWER)

-- Preserve the original spikeball death burst without importing the old dust system.
addHook("MobjDeath", function(mo, inflictor, source)
	if not (mo and mo.valid) then return end
	local ghost = P_SpawnGhostMobj(mo)
	if ghost and ghost.valid
		ghost.flags2 = $|MF2_DONTDRAW
		ghost.fuse = 3*TR
		local deathSound = mobjinfo[MT_SPIKE] and mobjinfo[MT_SPIKE].deathsound
		if deathSound then S_StartSound(ghost, deathSound) end
	end
	for i = 0, 5
		local dust = P_SpawnMobjFromMobj(mo,
			P_RandomRange(-10,10)*mo.scale,
			P_RandomRange(-10,10)*mo.scale,
			P_RandomRange(0,10)*mo.scale,
			MT_THOK)
		if dust and dust.valid
			dust.flags = $|MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING
			dust.sprite = SPR_PLAY
			dust.frame = A|FF_TRANS50
			dust.tics, dust.fuse = 20, 20
			dust.color = SKINCOLOR_WHITE
			dust.colorized = true
			dust.momx = P_RandomRange(-5,5)*mo.scale
			dust.momy = P_RandomRange(-5,5)*mo.scale
			P_SetObjectMomZ(dust, P_RandomRange(-5,10)*mo.scale)
		end
	end
end, MT_SPIKEBALL)


addHook("MobjThinker", function(ai)
	if not (ai and ai.valid) then return end
	if not (ai.target and ai.target.valid)
		P_RemoveMobj(ai)
		return
	end
	ai.timealive = (ai.timealive or 0) + 1
	local trans = ({[0]=0,[1]=FF_TRANS10,[2]=FF_TRANS20,[3]=FF_TRANS30,[4]=FF_TRANS40,[5]=FF_TRANS50})[min(ai.timealive,5)] or FF_TRANS50
	ai.frame = (ai.takis_frame or ai.frame) &~FF_TRANSMASK | trans
	ai.spritexoffset = ai.takis_spritexoffset or 0
	ai.spriteyoffset = ai.takis_spriteyoffset or 0
	ai.spritexscale = ai.takis_spritexscale or FU
	ai.spriteyscale = ai.takis_spriteyscale or FU
	ai.rollangle = ai.takis_rollangle or 0
	ai.pitch = ai.takis_pitch or 0
	ai.roll = ai.takis_roll or 0
	if ai.timealive > 5
		P_RemoveMobj(ai)
	end
end, MT_TAKIS_AFTERIMAGE)

addHook("MobjRemoved", function(ai)
	if ai.takis_countreleased then return end
	ai.takis_countreleased = true
	local p = ai.takis_owner
	if p and p.soaptable
		p.soaptable.afterimagecount = max(0, (p.soaptable.afterimagecount or 1) - 1)
	end
end, MT_TAKIS_AFTERIMAGE)


-- Original Takis bumper gimmick, adapted to the shared Soap player table.
SafeFreeslot("SPR_PGLR", "S_TAKIS_PONGLER", "MT_TAKIS_PONGLER")
states[S_TAKIS_PONGLER] = {sprite = SPR_PGLR, frame = A, tics = 3*TR/2}
mobjinfo[MT_TAKIS_PONGLER] = {doomednum = -1, spawnstate = S_TAKIS_PONGLER, spawnhealth = 1, height = 6*FU, radius = 6*FU, flags = MF_NOCLIP|MF_NOGRAVITY|MF_NOCLIPHEIGHT}

addHook("MobjThinker", function(pong)
	if not (pong and pong.valid) then return end
	local age = (states[S_TAKIS_PONGLER].tics + 1) - pong.tics
	pong.spritexoffset = sin(FixedAngle(5*FU*age))*12
	if age <= 10
		pong.scalespeed = (pong.scalespeed or 0)
		if pong.scalespeed == 0 then pong.scalespeed = FU/20 end
		pong.scalespeed = $*6/5
		if age <= 8 then pong.frame = (pong.frame & FF_FRAMEMASK)|FF_TRANS50 end
		pong.flags2 = $|MF2_DONTDRAW
	elseif age >= (states[S_TAKIS_PONGLER].tics + 1) - 9
		pong.destscale = 0
		if pong.scalespeed == 0 then pong.scalespeed = FU/20 end
		pong.scalespeed = $*6/5
	else
		pong.frame = pong.frame & FF_FRAMEMASK
		pong.destscale = 0
		pong.scalespeed = 0
	end
end, MT_TAKIS_PONGLER)

SafeFreeslot("S_TAKIS_BUMPERLMAO", "MT_TAKIS_BUMPERLMAO")
states[S_TAKIS_BUMPERLMAO] = {
	sprite = SPR_TMIS,
	frame = G|FF_FULLBRIGHT,
	tics = -1,
}
mobjinfo[MT_TAKIS_BUMPERLMAO] = {
	doomednum = -1,
	spawnstate = S_TAKIS_BUMPERLMAO,
	painstate = S_TAKIS_BUMPERLMAO,
	spawnhealth = 4,
	damage = 1,
	activesound = sfx_s3k96,
	height = 32*FU,
	radius = 45*FU,
	speed = 128*FU,
	flags = MF_SPECIAL|MF_SLIDEME,
	mass = 100,
}

addHook("TouchSpecial", function(drop, me)
	if not (drop and drop.valid and me and me.valid) then return end
	if me.eflags & MFE_SPRUNG then return true end
	if not me.player or not me.player.soaptable then return true end
	if drop.health <= 0 or me.health <= 0 then return true end
	local p = me.player
	local soap = p.soaptable
	local strength = 140
	P_Thrust(drop, R_PointToAngle2(drop.x, drop.y, me.x, me.y), strength*me.scale)
	local speed = FixedHypot(drop.momx, drop.momy) + FixedHypot(me.momx, me.momy)
	drop.health = $-1
	if drop.health == 3 then drop.color = SKINCOLOR_LIME
	elseif drop.health == 2 then drop.color = SKINCOLOR_GOLD
	elseif drop.health == 1 then drop.color = SKINCOLOR_CRIMSON end
	S_StartSound(me, sfx_s3k96)
	if p.inkart and me.tracer and me.tracer.valid
		P_Thrust(me.tracer, R_PointToAngle2(me.x, me.y, drop.x, drop.y), -speed)
	end
	P_Thrust(me, R_PointToAngle2(me.x, me.y, drop.x, drop.y), -speed)
	P_InstaThrust(drop, R_PointToAngle2(me.x, me.y, drop.x, drop.y), speed/2)
	me.momz = -me.momz
	me.eflags = $|MFE_SPRUNG
	drop.flags = drop.info.flags
	if drop.health == 0 then P_RemoveMobj(drop) end
	return true
end, MT_TAKIS_BUMPERLMAO)

addHook("MobjMoveBlocked", function(drop)
	if not (drop and drop.valid) then return end
	drop.momx = -drop.momx
	drop.momy = -drop.momy
end, MT_TAKIS_BUMPERLMAO)


-- Broly Ki: subtractive aura/afterimage around a Takis player.
SafeFreeslot("S_TAKIS_BROLYKI", "MT_TAKIS_BROLYKI")
states[S_TAKIS_BROLYKI] = {
	sprite = SPR_TMIS,
	frame = S|FF_FULLBRIGHT,
	tics = TR,
	nextstate = S_TAKIS_BROLYKI,
}
mobjinfo[MT_TAKIS_BROLYKI] = {
	doomednum = -1,
	spawnstate = S_TAKIS_BROLYKI,
	spawnhealth = 1000,
	height = 80*FU,
	radius = 40*FU,
	flags = MF_NOBLOCKMAP|MF_NOCLIP|MF_NOCLIPTHING|MF_NOCLIPHEIGHT|MF_NOGRAVITY,
	mass = 100,
}
addHook("MobjSpawn", function(ki)
	ki.dispoffset = -5
	ki.blendmode = AST_SUBTRACT
	ki.takis_age = 0
	ki.takis_lifetime = TR
end, MT_TAKIS_BROLYKI)
addHook("MobjThinker", function(ki)
	local me = ki.target
	if not (me and me.valid and me.health) then
		P_RemoveMobj(ki)
		return
	end
	ki.takis_age = $ + 1
	ki.color = me.color
	ki.blendmode = AST_SUBTRACT
	P_MoveOrigin(ki, me.x, me.y, me.z - ki.height/2)
	local life = ki.takis_lifetime or TR
	local age = ki.takis_age
	local scale = me.scale*32
	if age < 8
		scale = FixedMul(scale, FixedDiv(age*FU, 8*FU))
	elseif age > life*2/3
		local remain = max(0, life-age)
		scale = FixedMul(scale, FixedDiv(remain*FU, max(1, life/3)*FU))
	end
	P_SetScale(ki, max(1, scale))
	if age >= life then P_RemoveMobj(ki) end
end, MT_TAKIS_BROLYKI)
addHook("MobjDeath", function(ki) return true end, MT_TAKIS_BROLYKI)



-- Takis SPB (self-propelled bomb): score-leader targeting with smooth pursuit.
SafeFreeslot("S_TAKIS_BOMBLMAO", "MT_TAKIS_BOMBLMAO")
states[S_TAKIS_BOMBLMAO] = {
	sprite = SPR_PLAY,
	frame = A|FF_FULLBRIGHT,
	action = function(mo)
		mo.color = SKINCOLOR_WHITE
		mo.skin = TAKIS_SKIN
		mo.sprite = SPR_PLAY
		mo.sprite2 = SPR2_KART
	end,
	tics = -1,
}
mobjinfo[MT_TAKIS_BOMBLMAO] = {
	doomednum = -1,
	spawnstate = S_TAKIS_BOMBLMAO,
	spawnhealth = 1,
	height = 48*FU,
	radius = 24*FU,
	speed = 80*FU,
	flags = MF_NOGRAVITY|MF_NOCLIP|MF_NOCLIPHEIGHT|MF_SPECIAL,
	mass = 100,
}

local function TakisSPB_TargetValid(mo, owner)
	if not (mo and mo.valid and mo.health) then return false end
	local p = mo.player
	if not (p and p.valid) then return false end
	if p.spectator or p.playerstate == PST_DEAD then return false end
	if owner and p == owner then return false end
	return true
end

local function TakisSPB_FindTarget(spb)
	-- The original used the kart scoreboard's rank order. SoapYAR has no
	-- equivalent scoreboard, so select the living player with the highest
	-- score; prefer opponents, but allow the owner as a single-player fallback.
	local best, bestscore, fallback, fallbackscore
	for p in players.iterate do
		local mo = p.mo
		if TakisSPB_TargetValid(mo, nil) then
			local score = p.score or 0
			if p == spb.takis_owner then
				if fallback == nil or score > fallbackscore
					fallback, fallbackscore = mo, score
				end
			elseif best == nil or score > bestscore then
				best, bestscore = mo, score
			end
		end
	end
	return best or fallback
end

addHook("MobjSpawn", function(spb)
	spb.myspeed = 80*FU
	spb.cvmem = 0
	spb.movedir = 0
	spb.angle = spb.angle or 0
	spb.takis_age = 0
end, MT_TAKIS_BOMBLMAO)

addHook("MobjThinker", function(spb)
	if not (spb and spb.valid) then return end
	spb.takis_age = $ + 1
	local targ = spb.target
	if not TakisSPB_TargetValid(targ, spb.takis_owner) then
		targ = TakisSPB_FindTarget(spb)
		spb.target = targ
	end
	if not (targ and targ.valid) then
		P_RemoveMobj(spb)
		return
	end
	local p = targ.player
	local dist = P_AproxDistance(P_AproxDistance(spb.x-targ.x, spb.y-targ.y), spb.z-targ.z)
	local base = FixedMul(spb.myspeed, spb.scale)
	local range = max(FU, FixedDiv(100*targ.scale, FixedDiv(spb.myspeed, 48*FU)))
	local desired = FixedMul(base, FU + FixedDiv(dist-range, range))
	desired = min(max(desired, base), 3*base)
	desired = max(desired, 30*targ.scale)
	if p and (p.pflags & PF_SLIDING) then desired = max(FU, p.speed/2) end
	if desired > spb.cvmem then
		spb.cvmem = $ + (desired-spb.cvmem)/TR
	else
		spb.cvmem = desired
	end
	local hang = R_PointToAngle2(spb.x, spb.y, targ.x, targ.y)
	local vang = R_PointToAngle2(0, spb.z, max(1, dist), targ.z)
	local delta = hang-spb.angle
	if abs(AngleFixed(delta)) > 180*FU then delta = InvAngle(delta) end
	local turn = FixedAngle(AngleFixed(delta)/4)
	spb.angle = $ + turn
	local vdelta = vang-spb.movedir
	if abs(AngleFixed(vdelta)) > 180*FU then vdelta = InvAngle(vdelta) end
	spb.movedir = $ + FixedAngle(AngleFixed(vdelta)/4)
	local alignment = max(0, FixedDiv((195*FU)-abs(AngleFixed(delta)), 90*FU))
	local xy = FixedMul(spb.cvmem, alignment)
	spb.momx = FixedMul(xy, cos(spb.angle))
	spb.momy = FixedMul(xy, sin(spb.angle))
	spb.momz = FixedMul(spb.cvmem, sin(spb.movedir))
	spb.color = SKINCOLOR_WHITE
	spb.rollangle = -delta*2
	spb.frame = ($ &~FF_FRAMEMASK) | ((leveltime/2) % 2)
	if not spb.viewaway or not spb.viewaway.valid then
		spb.viewaway = P_SpawnMobjFromMobj(spb, -100*cos(spb.angle), -100*sin(spb.angle), 80*spb.scale, MT_THOK)
		if spb.viewaway and spb.viewaway.valid then
			spb.viewaway.flags2 = $|MF2_DONTDRAW
			spb.viewaway.fuse = -1
			spb.viewaway.tics = -1
		end
	elseif spb.viewaway and spb.viewaway.valid then
		P_MoveOrigin(spb.viewaway, spb.x-150*cos(spb.angle)+spb.momx, spb.y-150*sin(spb.angle)+spb.momy, spb.z+70*spb.scale+spb.momz)
		spb.viewaway.angle = spb.angle
		if p and p.spectator then
			p.awayviewmobj = spb.viewaway
			p.awayviewtics = 1
		end
	end
	if spb.takis_age % 2 == 0 then
		local ghost = P_SpawnGhostMobj(spb)
		if ghost and ghost.valid then
			ghost.colorized = true
			ghost.blendmode = AST_ADD
		end
	end
end, MT_TAKIS_BOMBLMAO)

addHook("TouchSpecial", function(spb, hit)
	if not (spb and spb.valid and hit and hit.valid) then return true end
	local owner = (spb.takis_owner and spb.takis_owner.valid) and spb.takis_owner.mo or spb.tracer
	if hit.player then
		if hit == spb.target then
			-- P_DamageMobj's fourth argument is damage amount; the
			-- instakill flag is the fifth (damage-type) argument.
			P_DamageMobj(hit, spb, owner, 10000, DMG_INSTAKILL)
			if spb.valid then P_RemoveMobj(spb) end
		else
			P_DamageMobj(hit, spb, owner)
		end
		return true
	end
	if hit.health and (hit.flags & (MF_ENEMY|MF_BOSS)) then
		P_KillMobj(hit, spb, owner)
		return true
	end
end, MT_TAKIS_BOMBLMAO)

addHook("ShouldDamage", function(spb, inflictor, source, damage, dmgt)
	if dmgt == DMG_DEATHPIT then return false end
end, MT_TAKIS_BOMBLMAO)
addHook("MobjDeath", function(spb, inflictor, source, damage, dmgt)
	if dmgt == DMG_DEATHPIT then return true end
end, MT_TAKIS_BOMBLMAO)
addHook("MobjRemoved", function(spb)
	if spb.viewaway and spb.viewaway.valid then P_RemoveMobj(spb.viewaway) end
end, MT_TAKIS_BOMBLMAO)



-- Emblem and token rewards from the original Takis event hooks.
addHook("MobjDeath", function(emblem, inflictor, source)
	if not (emblem and emblem.valid and source and source.valid) then return end
	local p = source.player
	if not (p and p.valid and source.skin == TAKIS_SKIN) then return end
	local soap = p.soaptable
	if not soap then return end
	-- The original emblem carries a soda child used by its display animation.
	-- Remove it on collection so it cannot remain behind as an orphan.
	if emblem.soda and emblem.soda.valid
		P_RemoveMobj(emblem.soda)
	end

	-- Original emblem reward: a burst of floating notes plus clutch combo.
	S_StartSound(source, sfx_sptclt)
	for n = 1, P_RandomRange(15, 20) do
		local note = P_SpawnMobjFromMobj(emblem, 0, 0, 0, MT_THOK)
		if note and note.valid then
			note.flags = $|MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING
			note.sprite = SPR_TMIS
			note.frame = P_RandomRange(K, M)
			note.tics = 3*TR
			note.fuse = 3*TR
			note.angle = FixedAngle(P_RandomRange(0, 360)*FU)
			P_Thrust(note, note.angle, P_RandomRange(5, 10)*note.scale)
			P_SetObjectMomZ(note, P_RandomRange(-10, 10)*FU)
		end
	end
	if soap.clutch then
		soap.clutch.combo = (soap.clutch.combo or 0) + 1
		soap.clutch.combotime = max(soap.clutch.combotime or 0, 2*TR)
	end
end, MT_EMBLEM)

addHook("MobjDeath", function(token, inflictor, source)
	if not (token and token.valid and source and source.valid) then return end
	if not (source.player and source.skin == TAKIS_SKIN) then return end
	-- The old status-face HUD is not present in SoapYAR; preserve the reward
	-- as a timed player-state signal for the current HUD/character systems.
	for p in players.iterate do
		if p and p.valid and p.soaptable then
			p.soaptable.tokenhappytime = 3*TR/2
		end
	end
end, MT_TOKEN)

addHook("PlayerThink", function(p)
	if p and p.valid and p.soaptable and (p.soaptable.tokenhappytime or 0) > 0 then
		p.soaptable.tokenhappytime = $ - 1
	end
end)


-- Persist local achievement progress on quit, mirroring the original
-- GameQuit autosave path without importing the legacy all-settings save file.
addHook("GameQuit", function(quit)
	local p = consoleplayer
	if p and p.valid and p.soaptable and TakisSaveAchievements then
		TakisSaveAchievements(p)
	end
end)


-- NiGHTS-map egg capsules are nudged back to avoid the original
-- OpenGL z-fighting issue. The old global drone registry is not needed here.
addHook("MobjSpawn", function(drone)
	if maptol and TOL_NIGHTS and (maptol & TOL_NIGHTS) then
		drone.dispoffset = -1
	end
end, MT_EGGCAPSULE)


-- Starposts also act as the original Takis resource checkpoints. Keep
-- separate per-player activation records so a post can refill hearts and
-- extend a combo independently.
addHook("MobjSpawn", function(post)
	post.takis_activators = {cards = {}, combo = {}, first = {}}
end, MT_STARPOST)

addHook("TouchSpecial", function(post, touch)
	if not (post and post.valid and touch and touch.valid and touch.player) then return end
	local p = touch.player
	if not (p.valid and p.soaptable and touch.skin == TAKIS_SKIN) then return end
	if (p.starpostnum or 0) < (post.health or 0) then return end
	if not post.takis_activators then
		post.takis_activators = {cards = {}, combo = {}, first = {}}
	end
	local soap = p.soaptable
	local activators = post.takis_activators
	if not activators.cards[touch] and (soap.heartcards or 0) < TAKIS_MAX_HEARTCARDS then
		activators.cards[touch] = true
		TakisHealPlayer(p, touch, soap, 2)
		soap.tokenhappytime = 3*TR/2
		if sfx_takhel then S_StartSound(post, sfx_takhel, p) end
	end
	if not activators.first[touch] and not circuitmap then
		activators.first[touch] = true
		if TakisSpawnPongler then
			local angle = R_PointToAngle2(touch.x, touch.y, post.x, post.y)
			TakisSpawnPongler(post, angle)
		end
		if sfx_ponglr then S_StartSound(post, sfx_ponglr, p) end
	end
	local clutch = soap.clutch
	if not activators.combo[touch] and clutch and (clutch.combotime or 0) > 0 then
		activators.combo[touch] = true
		clutch.combo = (clutch.combo or 0) + 1
		clutch.combotime = max(clutch.combotime or 0, 2*TR)
		if sfx_ptchkp then S_StartSound(post, sfx_ptchkp, p) end
	end
end, MT_STARPOST)

