-- Weapon hide/restore helper for VI Emotes.
-- Two menu options:
--   hide_hand (on by default): the weapon in the hand is hidden during the emote;
--   hide_back (off by default): weapons carried on the body (back sling, holsters) are hidden.
-- 2.0.1: both use WEAPON::_SET_PED_WEAPON_ATTACH_POINT_VISIBILITY (ped, attach point, visible), which
-- hides at once. _DISABLE_WEAPON_SELECTION_FOR_PED took ~1.4 s to take the back weapon off and
-- GET_CURRENT_PED_WEAPON in its 4-argument form always answered "unarmed", so neither is used now.
-- Attach point numbers follow RAGE's eWeaponAttachPoint as in RDR2 (0/1 = hands, the rest on the
-- body); this is not yet confirmed on GTA VI, so every stow logs what each point holds.

local M = {}

local UNARMED_FALLBACK = 0xA2719263
local HAND_APS = { 0, 1 }
local BODY_AP_FIRST, BODY_AP_LAST = 2, 20

local st = {
	ped = nil :: string?,
	held = 0,
	unarmed = UNARMED_FALLBACK,
	hand = false,
	back = false,
	active = false,
}

local function call(name: string, sig: string, ...): (boolean, any)
	local ok, res = pcall(vise.native.call, name, sig, ...)
	return ok, res
end

local function exists(h: string?): boolean
	if not h or not vise.native.handle_valid(h) then
		return false
	end
	local ok, r = call("ENTITY::DOES_ENTITY_EXIST", "h->b", h)
	return ok and r == true
end

local function unarmed_hash(ped: string): number
	local ok, h = call("WEAPON::_GET_DEFAULT_UNARMED_WEAPON_HASH", "h->u32", ped)
	if ok and type(h) == "number" and h ~= 0 then
		return h
	end
	return UNARMED_FALLBACK
end

-- RDR2-style form: (ped, Hash* out, BOOL p2, int attachPoint, BOOL p4)
local function weapon_at(ped: string, ap: number): number
	local out = buffer.create(4)
	buffer.writeu32(out, 0, 0)
	local ok, hit = call("WEAPON::GET_CURRENT_PED_WEAPON", "h,buf,b,i32,b->b", ped, out, false, ap, false)
	if ok and hit == true then
		return buffer.readu32(out, 0)
	end
	return 0
end

local function set_ap_visible(ped: string, ap: number, visible: boolean)
	call("WEAPON::_SET_PED_WEAPON_ATTACH_POINT_VISIBILITY", "h,i32,b->", ped, ap, visible)
end

local function apply(ped: string, visible: boolean, hand: boolean, back: boolean)
	if hand then
		for _, ap in ipairs(HAND_APS) do
			set_ap_visible(ped, ap, visible)
		end
	end
	if back then
		for ap = BODY_AP_FIRST, BODY_AP_LAST do
			set_ap_visible(ped, ap, visible)
		end
	end
end

function M.stow(ped: string, hide_hand: boolean, hide_back: boolean)
	if not exists(ped) then
		return
	end
	if st.ped == ped and st.active then
		return
	end
	if st.ped then
		M.restore(st.ped)
	end
	local ua = unarmed_hash(ped)
	local probe = {}
	for ap = 0, BODY_AP_LAST do
		local w = weapon_at(ped, ap)
		if w ~= 0 and w ~= ua then
			table.insert(probe, string.format("%d=0x%08X", ap, w))
		end
	end
	local in_hand = weapon_at(ped, 0)

	st.ped = ped
	st.held = 0
	st.unarmed = ua
	st.hand = hide_hand
	st.back = hide_back
	st.active = true

	if hide_hand and in_hand ~= 0 and in_hand ~= ua then
		-- put it away for real too, so the hands are free for the emote
		st.held = in_hand
		call("WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", ped, ua, true, 0, false, false, 4)
	end
	apply(ped, false, hide_hand, hide_back)
	vise.log(string.format("[VI Emotes] wpn stow: hand=%s back=%s in_hand=0x%08X unarmed=0x%08X carried={%s}",
		tostring(hide_hand), tostring(hide_back), in_hand, ua, table.concat(probe, " ")))
end

-- every 0.15 s during an emote: keeps the hidden points hidden (sets the same value, never toggles)
function M.tick(ped: string)
	if st.active and st.ped == ped and (st.hand or st.back) then
		apply(ped, false, st.hand, st.back)
	end
end

function M.restore(ped: string?)
	local h = st.ped or ped
	if not st.active then
		return
	end
	local held_u = st.held
	local ua = st.unarmed
	local hand, back = st.hand, st.back
	st.ped = nil
	st.held = 0
	st.hand = false
	st.back = false
	st.active = false

	if not exists(h) then
		return
	end
	if held_u ~= 0 and held_u ~= ua then
		local ok_c, has_w = call("WEAPON::IS_PED_CARRYING_WEAPON", "h,u32->b", h, held_u)
		if not ok_c or has_w ~= false then
			call("WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", h, held_u, true, 0, false, false, 4)
		end
	end
	apply(h, true, hand, back)
	vise.log(string.format("[VI Emotes] wpn restore: held=0x%08X hand=%s back=%s", held_u, tostring(hand), tostring(back)))
end

return M
