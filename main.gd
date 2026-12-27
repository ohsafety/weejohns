extends Node
# Wee Johns Server Pack - optional client-side companion mod for Wee Johns servers.
#
# Adds an on-screen panel (button top-right, or F6), coloured &
# animated names/titles, in-world nametag colours with a title/role line, and
# prettified chat. The panel only shows while you're in a lobby/match. Players
# without this mod are unaffected.

const ACCENT := "ffb347"
const GOLD := "ffd700"
const MUTED := "9aa0aa"

# Windows XP (Luna Blue) menu palette. In-world bits keep ACCENT/GOLD.
# Menu palette - switchable between the light "XP" theme and a dark theme.
# These are vars (not consts) so _apply_theme() can repaint the menu; every
# Color(XP_*) reads the current value when the UI is (re)built.
var XP_TITLE := "0A54CC"       # title bar / strong accent
var XP_SEL := "2F6BD8"         # selected tab / focus
var XP_BODY := "ECE9D8"        # window body (silver/beige)
var XP_FIELD := "FFFFFF"       # fields / tiles
var XP_BTN := "ECE9D8"         # button face
var XP_BTN_HOVER := "FBFBF4"   # button hover
var XP_BTN_PRESS := "D7D3C2"   # button pressed face
var XP_BTN_DISABLED := "E3E0D2" # button disabled face
var XP_BORDER := "7F9DB9"      # field border (XP blue-gray)
var XP_BTN_BORDER := "8E8F8E"  # button border (gray)
var XP_TEXT := "1A1A1A"        # body text
var XP_MUTED := "5B5B50"       # muted body text
var XP_RED := "C75050"         # close button
var dark_mode := false         # false = light XP theme, true = dark theme
const REFRESH := 1.0
const RAINBOW_SPEED := 0.25   # full spectrum ~4s
const CYCLE_SPEED := 0.6      # ~1.7s per colour step

const COLORS := ["red", "orange", "yellow", "lime", "green", "teal", "cyan",
	"blue", "indigo", "purple", "pink", "magenta", "white", "silver", "gold", "brown"]
const COLOR_HEX := {
	"red": "f44336", "orange": "ff9800", "yellow": "ffeb3b", "lime": "cddc39",
	"green": "4caf50", "teal": "009688", "cyan": "00bcd4", "blue": "2196f3",
	"indigo": "5c6bc0", "purple": "ab47bc", "pink": "ec407a", "magenta": "e040fb",
	"white": "ffffff", "silver": "c0c0c0", "gold": "ffd700", "brown": "a1887f"}
# Animated colours offered in the shop (must match the host's ANIM_COLORS keys).
const ANIM := ["rainbow", "fire", "toxic", "police", "ice", "candy", "ghostly"]
const TITLES := ["rookie", "veteran", "legend", "boss", "clown", "ghost", "king", "sweat", "og", "menace"]

var cosmetics := {}
var name_to_id := {}
# Live chat lines whose sender has an animated colour - re-tinted every frame
# so rainbow/cycle/strobe names actually move in chat (BBCode is otherwise
# baked once at line creation and would sit frozen on a single colour).
var _anim_lines: Array = []
var badges: Array = []
var hooked_vbox = null
var since_refresh := 0.0
var alive := 0.0
var announced := false

# UI
var ui_layer: CanvasLayer = null
var menu_root: Control = null
var panel: PanelContainer = null
var content: VBoxContainer = null
var output_box: VBoxContainer = null
var output: RichTextLabel = null
var amount_field: LineEdit = null
var announce_field: LineEdit = null
var pl_title: LineEdit = null
var pl_mins: SpinBox = null
var pl_reason: LineEdit = null
var map_opt: OptionButton = null
var mode_opt: OptionButton = null
var stats_view: VBoxContainer = null
var settings_controls := {}
var settings_loading := false

# Named settings shown as real controls in the Admin panel (no CLI).
const SETTINGS_SCHEMA := [
	{"label": "End-of-round scoreboard", "sec": "scoreboard", "key": "enabled", "type": "bool"},
	{"label": "Scoreboard top N", "sec": "scoreboard", "key": "top", "type": "num", "min": 1, "max": 10, "step": 1},
	{"label": "Help reminder (seconds, 0=off)", "sec": "announce", "key": "help_interval", "type": "num", "min": 0, "max": 3600, "step": 30},
	{"label": "Install reminder (non-pack players)", "sec": "client", "key": "reminder", "type": "bool"},
	{"label": "XP / levelling", "sec": "xp", "key": "enabled", "type": "bool"},
	{"label": "Autopilot min players", "sec": "autopilot", "key": "min_players", "type": "num", "min": 1, "max": 16, "step": 1},
	{"label": "Autopilot start delay (s)", "sec": "autopilot", "key": "start_delay", "type": "num", "min": 0, "max": 120, "step": 5},
	{"label": "Autopilot rounds per map", "sec": "autopilot", "key": "max_rounds_per_map", "type": "num", "min": 1, "max": 30, "step": 1},
	{"label": "Colour price", "sec": "shop", "key": "color_price", "type": "num", "min": 0, "max": 100000, "step": 100},
	{"label": "Animated colour price", "sec": "shop", "key": "anim_color_price", "type": "num", "min": 0, "max": 100000, "step": 100},
	{"label": "Title price", "sec": "shop", "key": "title_price", "type": "num", "min": 0, "max": 100000, "step": 100},
]
var tab_buttons := {}
var tab_active_sb: StyleBoxFlat = null
var current_tab := "Stats"
var open := false
var capturing := false
var capture_until := 0.0

var feed_box: VBoxContainer = null
var shop_anim: Array = []      # colour-preview labels to animate while Shop is open
var flagged_lobby := 0         # lobby we've told the host "this player has the pack"

var _rx_rank := RegEx.new()
var _rx_chat := RegEx.new()
var _rx_kill := RegEx.new()
var _rx_balance := RegEx.new()
var _rx_flip := RegEx.new()
var _rx_slots := RegEx.new()

# Live coins (always shown in the title bar)
var my_coins := -1
var coins_label: Label = null
var coins_poll := 0.0

# Wallet UI
var bet_spin: SpinBox = null
var wallet_balance: Label = null
var wallet_coin: Label = null
var wallet_reels: Array = []
var wallet_msg: RichTextLabel = null
var wallet_anim_kind := ""        # "", "flip", "slots"
var wallet_anim_t := 0.0
var wallet_timeout := 0.0
var wallet_pending := false       # waiting on the host's game reply
var wallet_result := {}           # parsed outcome to settle the animation on

# Shop self-preview (try before you buy, no coins spent)
var preview_color := ""
var preview_title := ""
var preview_until := 0.0
var shop_pv: Label = null
var shop_pv_sub: Label = null

# Colour carousel
var owned_set := {}           # colour names the player owns (from WJD stats)
var owned_titles_set := {}    # title names the player can equip (from WJD stats)
var _inv_eq_color := ""        # inventory: equipped colour spec (optimistic)
var _inv_eq_title := ""        # inventory: equipped title label (optimistic)
var shop_sel := 0             # selected index into _all_colors()
var my_color_speed := 1.0     # player's chosen name-colour animation speed
var shop_speed_label: Label = null
var shop_speed_slider = null
var report_type_opt = null    # Report tab: Player vs Bug dropdown
var report_player_opt = null  # Report tab: offending-player dropdown
var report_player_row = null  # Report tab: player row (hidden for bug reports)
var report_reason = null      # Report tab: details field
var report_status: Label = null
var my_stats := {}            # latest parsed WJD stats, for the Level tab
var my_is_admin := false      # set from the direct stats whisper (reliable F7 gate)
var level_view = null         # Level (battlepass) tab container
var level_track_scroll: ScrollContainer = null   # horizontal reward strip
var _level_scroll_to := 0.0   # where to auto-scroll the strip (current tier)
# Reward track shown on the Level tab (mirrors the host's LEVEL_UNLOCKS labels).
const LEVEL_TRACK := [
	[2, "300 coins"], [3, "Lime name colour"], [5, "500 coins"], [7, "Cyan name colour"],
	[10, "Title: ROOKIE"], [13, "800 coins"], [16, "Crimson name colour"], [20, "1,200 coins"],
	[25, "Gold name colour"], [30, "Ember (animated)"], [35, "2,000 coins"], [40, "Title: VETERAN"],
	[45, "Emerald name colour"], [50, "Rainbow (animated)"], [60, "3,500 coins"], [70, "Galaxy (animated)"],
	[80, "Title: LEGEND"], [90, "6,000 coins"], [100, "Cosmic (animated)"],
]
# VIP++ custom colour/tag builder (Shop tab, shown only at tier 3 / admin)
var custom_type_opt = null
var custom_c1 = null
var custom_c2 = null
var custom_c3 = null
var custom_c3_on = null
var custom_glow = null
var custom_fast = null
var custom_outline_on = null
var custom_outline_size = null
var custom_outline_col = null
var custom_tag_field = null
var shop_big: Label = null    # big centre preview of the player's name
var shop_info: Label = null
var shop_action: Button = null
var shop_strip: HBoxContainer = null
var shop_swatches: Array = []
# Titles carousel (own tab, mirrors the colour carousel)
var title_sel := 0
var title_big: Label = null
var title_info: Label = null
var title_action: Button = null
var title_strip: HBoxContainer = null
var title_chips: Array = []
# name + kind ("buy" = buyable with coins, "vip" = VIP-exclusive). Mirrors host.
const TITLE_SHOP := [
	["rookie", "buy"], ["veteran", "buy"], ["legend", "buy"], ["boss", "buy"], ["clown", "buy"],
	["ghost", "buy"], ["king", "buy"], ["sweat", "buy"], ["og", "buy"], ["menace", "buy"],
	["vip", "vip"], ["elite", "vip"], ["patron", "vip"], ["icon", "vip"],
]

# Standalone admin window (separate from the F6 player menu, no theming)
var admin_layer: CanvasLayer = null
var admin_root: Control = null
var admin_content: VBoxContainer = null
var admin_out: RichTextLabel = null
var admin_open := false
var admin_section := "Server"
var admin_sec_buttons := {}
var capture_to_admin := false
var a_map: OptionButton = null
var a_mode: OptionButton = null
var a_player: OptionButton = null
var a_amount: SpinBox = null
var a_mins: SpinBox = null
var a_reason: LineEdit = null
var a_title: LineEdit = null
var a_cosmetic: LineEdit = null
var a_announce: LineEdit = null
var a_setsec: OptionButton = null
var a_setkey: LineEdit = null
var a_setval: LineEdit = null
var a_unban: LineEdit = null
const ADMIN_SECTIONS := ["Server", "Players", "Economy", "Moderation", "Settings"]
const CFG_SECTIONS := ["general", "admin", "announce", "scoreboard", "autopilot", "shop",
	"coins", "xp", "vip", "queue", "report", "discord", "daily", "vote", "lottery",
	"crash", "race", "performance", "client"]

# Queue banner (on-screen, shows even with the panel closed)
var queue_banner: PanelContainer = null
var queue_banner_label: Label = null
var queue_hide_t := 0.0       # seconds left to show a transient "you're in" message
var queue_last := 999.0       # seconds since the last queue update from the host
var info_report_field: LineEdit = null

const SLOT_SYMBOLS := ["7", "BAR", "BELL", "CHRY", "LMN"]

# Colour shop, tiered cheap -> wild. Each [name, spec] must match the host's catalog.
const COLOR_SHOP := [
	["Flat", [
		["red", "f44336"], ["orange", "ff9800"], ["yellow", "ffeb3b"], ["lime", "cddc39"],
		["green", "4caf50"], ["teal", "009688"], ["cyan", "00bcd4"], ["blue", "2196f3"],
		["indigo", "5c6bc0"], ["purple", "ab47bc"], ["pink", "ec407a"], ["magenta", "e040fb"],
		["white", "ffffff"], ["silver", "c0c0c0"], ["gold", "ffd700"], ["brown", "a1887f"],
		["scarlet", "ff2200"], ["tangerine", "ff7a18"], ["chartreuse", "aaff00"], ["aqua", "00e5ff"],
		["cobalt", "2962ff"], ["grape", "8e24aa"], ["bubblegum", "ff6fa3"], ["slate", "708090"],
		["sand", "d2b48c"], ["charcoal", "455a64"],
	]],
	["Rich", [
		["crimson", "d32f2f"], ["emerald", "00c853"], ["sky", "40c4ff"], ["coral", "ff7043"],
		["mint", "69f0ae"], ["lavender", "b388ff"], ["azure", "2979ff"], ["black", "1a1a1a"],
		["rose", "ff4081"], ["amber", "ffc107"],
		["jade", "00bfa5"], ["ruby", "e0115f"], ["sapphire", "0f52ba"], ["amethyst", "9966cc"],
		["tangelo", "fc4c02"], ["seagreen", "2e8b57"], ["hotmagenta", "ff1dce"], ["steel", "4682b4"],
		["copper", "b87333"], ["ivory", "fffff0"],
	]],
	["Animated", [
		["ember", "cycle:ff6f00,ffab40"], ["seafoam", "cycle:1de9b6,80d8ff"],
		["dusk", "cycle:7e57c2,ec407a"], ["mintwave", "cycle:69f0ae,b9f6ca"],
		["ice", "cycle:00bcd4,ffffff,2196f3"], ["ghostly", "cycle:9aa0aa,ffffff,5c6bc0"],
		["aurora", "cycle:00e5ff,b388ff,69f0ae"], ["ocean", "cycle:0277bd,00bcd4,4fc3f7"],
		["sunset", "cycle:ff6f00,ff1744,ab47bc"], ["neon", "cycle:39ff14,00e5ff"],
		["lava", "cycle:bf360c,ff6f00,ffca28"],
	]],
	["Fancy", [
		["rainbow", "rainbow"], ["fire", "cycle:f44336,ff9800,ffeb3b"],
		["toxic", "cycle:4caf50,cddc39,00e676"], ["police", "strobe:2196f3,ffffff,f44336"],
		["candy", "cycle:ec407a,e040fb,ab47bc"],
		["matrix", "cycle:00ff41,008f11,00ff41"], ["peppermint", "strobe:ff1744,ffffff"],
		["nebula", "cycle:3f51b5,e040fb,00bcd4"], ["frost", "cycle:e1f5fe,81d4fa,0288d1"],
	]],
	["Legendary", [
		["rave", "glow rainbow:fast"], ["glitch", "glow strobe:00ffff,ff00ff"],
		["inferno", "glow cycle:ff1744,ff9100,ffea00:fast"], ["vaporwave", "glow cycle:ff71ce,01cdfe,b967ff"],
		["toxicwaste", "glow strobe:76ff03,00e676,c6ff00"], ["galaxy", "glow cycle:311b92,7c4dff,ffffff"],
		["goldrush", "glow cycle:fff59d,ffd700,ff8f00:fast"],
		["cosmic", "glow cycle:311b92,e040fb,00e5ff,ffffff:fast"],
		["prism", "glow cycle:ff0000,ff9900,ffff00,33ff00,0099ff,6633ff:fast"],
		["hellfire", "glow cycle:4a0000,ff1744,ff6f00,ffea00:fast"],
		["cyberpunk", "glow strobe:f000ff,00fff0,ffe600"],
		["acid", "glow cycle:aeea00,00e676,76ff03:fast"],
		["starlight", "glow cycle:ffffff,fff59d,b3e5fc"],
	]],
]
const TITLE_DISPLAY := {
	"rookie": "ROOKIE", "veteran": "VET", "legend": "LEGEND", "boss": "BOSS",
	"clown": "CLOWN", "ghost": "GHOST", "king": "KING", "sweat": "SWEAT",
	"og": "OG", "menace": "MENACE",
	"merryman": "MERRY MAN",
}


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	# Guard against being loaded twice (e.g. via both ULM and the minimal loader).
	if Engine.has_meta("wjsp_loaded"):
		queue_free()
		return
	Engine.set_meta("wjsp_loaded", true)
	_rx_rank.compile("^(\\d+)\\. (.+) - (.+)$")
	_rx_chat.compile("^(.+?) : (.+)$")
	_rx_kill.compile("^KILL  (.+?) > (.+?)  \\((\\d+-\\d+)\\)$")
	_rx_balance.compile("balance (\\d+)")
	_rx_flip.compile("Coin lands (heads|tails) - you (win|lose)")
	_rx_slots.compile("\\[ (\\S+) \\| (\\S+) \\| (\\S+) \\]")
	get_tree().node_added.connect(_on_node_added)
	_load_prefs()
	print("[WeeJohnsServerPack] v1.28.0 Ready")


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if not (is_instance_valid(ui_layer) and ui_layer.visible):
		return
	if event.keycode == KEY_F6:
		_toggle_panel()
	elif event.keycode == KEY_F7 and _am_admin():
		_open_admin()


func _process(delta: float) -> void:
	if Globals.main == null:
		return
	_ensure_ui()
	_apply_visibility()
	# Dormant on anything that isn't a Wee Johns server: no commands, no chat
	# hook, no cosmetics, no menu. (_apply_visibility has already hidden the UI.)
	if not _is_wj_server():
		return
	if open:
		_set_free_mouse(true)

	alive += delta
	if not announced and alive > 3.0:
		announced = true
		_tip("Wee Johns Server Pack ready - press F6 to open the control panel (F7 for admin)")
	if capturing and Time.get_ticks_msec() / 1000.0 > capture_until:
		capturing = false
		capture_to_admin = false

	# Keep the title-bar balance fresh (silent data-channel poll).
	coins_poll -= delta
	if coins_poll <= 0.0:
		coins_poll = 8.0
		if Network.lobby_id != 0:
			_cmd_silent("!wjdata stats")

	# Expire a shop preview back to the equipped look.
	if preview_until > 0.0:
		preview_until -= delta
		if preview_until <= 0.0:
			preview_color = ""
			preview_title = ""
			if current_tab == "Colours":
				_sync_shop_preview()

	if wallet_anim_kind != "":
		_tick_wallet(delta)

	# Queue banner: hide the transient "you're in" message, and hide the banner
	# entirely if the host stops sending queue updates (slot granted / queue off).
	queue_last += delta
	if is_instance_valid(queue_banner) and queue_banner.visible:
		if queue_hide_t > 0.0:
			queue_hide_t -= delta
			if queue_hide_t <= 0.0:
				queue_banner.visible = false
		elif queue_last > 4.0:
			queue_banner.visible = false

	# Steam/JSON pulls stay at 1 Hz; colour application runs every frame so
	# animated (rainbow/cycle) colours actually animate.
	since_refresh -= delta
	if since_refresh <= 0.0:
		since_refresh = REFRESH
		# Flag ourselves in lobby member data so the host knows we have the pack
		# (and won't nag us with the "install the pack" reminder).
		if Network.lobby_id != 0 and flagged_lobby != Network.lobby_id and Steam.has_method("setLobbyMemberData"):
			Steam.setLobbyMemberData(Network.lobby_id, "wjsp", "1")
			flagged_lobby = Network.lobby_id
		_pull_cosmetics()
		_refresh_name_map()
		_update_admin_tab()
	_style_badges()
	_style_nametags()
	_tick_anim_lines()
	if open and current_tab == "Colours":
		_animate_shop()
		if is_instance_valid(shop_big) and shop_big.has_meta("st_spec"):
			_tint_label(shop_big, str(shop_big.get_meta("st_spec")))
	_hook_chat()


# --- Animated colour resolution ----------------------------------------------
# A cosmetic colour spec is one of:
#   "rrggbb"            static hex
#   "rainbow"           full-spectrum hue cycle
#   "cycle:aa,bb,cc"    smooth fade between a list of hexes

func _spec_parts(spec: String) -> Dictionary:
	var s := spec
	# Explicit outline token |o<size>,<hex> (VIP++ custom) overrides the tier default.
	var o_size := -1
	var o_color := Color.BLACK
	var opos := s.find("|o")
	if opos != -1:
		var otail := s.substr(opos + 2)
		s = s.substr(0, opos)
		var oparts := otail.split(",", false)
		if oparts.size() >= 1 and str(oparts[0]).is_valid_int():
			o_size = clampi(int(str(oparts[0])), 0, 12)
			if oparts.size() >= 2 and str(oparts[1]).is_valid_html_color():
				o_color = Color(str(oparts[1]))
	var glow := false
	if s.begins_with("glow "):
		glow = true
		s = s.substr(5)
	# Player-chosen speed multiplier, carried as a trailing @<mult> token.
	var mult := 1.0
	var at := s.rfind("@")
	if at != -1:
		var tail := s.substr(at + 1)
		if tail.is_valid_float():
			mult = clampf(tail.to_float(), 0.1, 6.0)
			s = s.substr(0, at)
	var fast := false
	if s.ends_with(":fast"):
		fast = true
		s = s.substr(0, s.length() - 5)
	return {"glow": glow, "fast": fast, "speed": mult, "base": s, "o_size": o_size, "o_color": o_color}


func _is_anim(spec: String) -> bool:
	var b: String = str(_spec_parts(spec)["base"])
	return b == "rainbow" or b.begins_with("cycle:") or b.begins_with("strobe:")


func _has_spec(spec: String) -> bool:
	if spec == "":
		return false
	if _is_anim(spec):
		return true
	return str(_spec_parts(spec)["base"]).is_valid_html_color()


func _parse_list(csv: String) -> Array:
	var out: Array = []
	for part in csv.split(",", false):
		var h := str(part).strip_edges()
		if h.is_valid_html_color():
			out.append(Color(h))
	return out


func _anim_color(spec: String) -> Color:
	var p := _spec_parts(spec)
	var base: String = str(p["base"])
	var speed: float = (2.4 if bool(p["fast"]) else 1.0) * float(p.get("speed", 1.0))
	var t := Time.get_ticks_msec() / 1000.0 * speed
	if base == "rainbow":
		return Color.from_hsv(fposmod(t * RAINBOW_SPEED, 1.0), 0.85, 1.0)
	if base.begins_with("cycle:"):
		var cols := _parse_list(base.substr(6))
		if cols.is_empty():
			return Color.WHITE
		if cols.size() == 1:
			return cols[0]
		var seg := fposmod(t * CYCLE_SPEED, float(cols.size()))
		var i := int(seg)
		return cols[i].lerp(cols[(i + 1) % cols.size()], seg - float(i))
	if base.begins_with("strobe:"):
		var scols := _parse_list(base.substr(7))
		if scols.is_empty():
			return Color.WHITE
		return scols[int(t * 5.0) % scols.size()]
	if base.is_valid_html_color():
		return Color(base)
	return Color.WHITE


func _siren_color() -> Color:
	# Hard flip between red and blue every ~0.45s - a siren flashes, not fades.
	if int(Time.get_ticks_msec() / 450) % 2 == 0:
		return Color(0.95, 0.11, 0.11)
	return Color(0.11, 0.33, 1.0)


func _parse_cycle(spec: String) -> Array:
	var out: Array = []
	for part in spec.trim_prefix("cycle:").split(",", false):
		var h := str(part).strip_edges()
		if h.is_valid_html_color():
			out.append(Color(h))
	return out


# --- Visibility + cursor ------------------------------------------------------

# True only on a Wee Johns server - the host (ServerTools) tags the lobby
# wjserver=1. The whole mod stays dormant on every other server so it never
# sends commands, styles chat, or shows its menu where it doesn't belong.
func _is_wj_server() -> bool:
	return Network.lobby_id != 0 and Steam.getLobbyData(Network.lobby_id, "wjserver") == "1"


func _apply_visibility() -> void:
	if not is_instance_valid(ui_layer):
		return
	var in_lobby: bool = _is_wj_server()
	if ui_layer.visible != in_lobby:
		ui_layer.visible = in_lobby
		if not in_lobby and open:
			open = false
			if is_instance_valid(menu_root):
				menu_root.visible = false
				menu_root.modulate.a = 0.0
			_set_free_mouse(false)


func _set_free_mouse(want: bool) -> void:
	var me = Globals.get_player_by_id(Network.steam_id)
	if me == null:
		return
	me.admin_menu_active = want
	if me.avatar is Human:
		me.avatar.free_mouse_override = want


# --- UI construction ----------------------------------------------------------

func _sb(bg: Color, radius: int = 5, bw: int = 0, bc: Color = Color(0, 0, 0, 0), ph: int = 10, pv: int = 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.content_margin_left = ph
	s.content_margin_right = ph
	s.content_margin_top = pv
	s.content_margin_bottom = pv
	if bw > 0:
		s.set_border_width_all(bw)
		s.border_color = bc
	return s


func _build_theme() -> Theme:
	var th := Theme.new()
	# XP-style buttons: light face, gray border, blue hover edge
	th.set_stylebox("normal", "Button", _sb(Color(XP_BTN), 3, 1, Color(XP_BTN_BORDER), 10, 5))
	th.set_stylebox("hover", "Button", _sb(Color(XP_BTN_HOVER), 3, 1, Color(XP_SEL), 10, 5))
	th.set_stylebox("pressed", "Button", _sb(Color(XP_BTN_PRESS), 3, 1, Color(XP_SEL), 10, 5))
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_stylebox("disabled", "Button", _sb(Color(XP_BTN_DISABLED), 3, 1, Color(XP_BTN_BORDER), 10, 5))
	th.set_color("font_color", "Button", Color(XP_TEXT))
	th.set_color("font_hover_color", "Button", Color(XP_TEXT))
	th.set_color("font_pressed_color", "Button", Color(XP_TEXT))
	th.set_color("font_disabled_color", "Button", Color(XP_MUTED))
	# White sunken fields
	th.set_stylebox("normal", "LineEdit", _sb(Color(XP_FIELD), 2, 1, Color(XP_BORDER), 7, 5))
	th.set_stylebox("focus", "LineEdit", _sb(Color(XP_FIELD), 2, 1, Color(XP_SEL), 7, 5))
	th.set_color("font_color", "LineEdit", Color(XP_TEXT))
	th.set_color("font_placeholder_color", "LineEdit", Color(XP_MUTED))
	th.set_color("caret_color", "LineEdit", Color(XP_TITLE))
	# Checkboxes + dropdown text read dark on the light body
	th.set_color("font_color", "CheckBox", Color(XP_TEXT))
	th.set_color("font_hover_color", "CheckBox", Color(XP_TEXT))
	th.set_color("font_color", "Label", Color(XP_TEXT))
	# The game outlines/shadows every glyph for the dark world - that turns dark
	# text to mud on the light XP body. Strip it so text is crisp.
	for t in ["Label", "Button", "CheckBox", "LineEdit", "OptionButton", "SpinBox", "RichTextLabel"]:
		th.set_constant("outline_size", t, 0)
		th.set_color("font_outline_color", t, Color(0, 0, 0, 0))
	th.set_constant("shadow_offset_x", "Label", 0)
	th.set_constant("shadow_offset_y", "Label", 0)
	th.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0))
	return th


func _ensure_ui() -> void:
	if is_instance_valid(ui_layer):
		return
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 50
	ui_layer.visible = false
	Globals.main.add_child(ui_layer)

	# Private kill feed, top-centre, separate from the panel.
	feed_box = VBoxContainer.new()
	feed_box.anchor_left = 0.5
	feed_box.anchor_right = 0.5
	feed_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	feed_box.offset_top = 64
	feed_box.add_theme_constant_override("separation", 3)
	feed_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(feed_box)

	# Queue banner, top-centre, shown while you're waiting for a slot.
	queue_banner = PanelContainer.new()
	queue_banner.anchor_left = 0.5
	queue_banner.anchor_right = 0.5
	queue_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	queue_banner.offset_top = 24
	queue_banner.visible = false
	queue_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var qb_sb := StyleBoxFlat.new()
	qb_sb.bg_color = Color(0.04, 0.05, 0.08, 0.86)
	qb_sb.set_corner_radius_all(8)
	qb_sb.set_border_width_all(2)
	qb_sb.border_color = Color(GOLD)
	qb_sb.set_content_margin_all(10)
	queue_banner.add_theme_stylebox_override("panel", qb_sb)
	queue_banner_label = Label.new()
	queue_banner_label.add_theme_font_size_override("font_size", 16)
	queue_banner_label.add_theme_color_override("font_color", Color.WHITE)
	queue_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	queue_banner.add_child(queue_banner_label)
	ui_layer.add_child(queue_banner)

	var theme := _build_theme()
	tab_active_sb = _sb(Color(XP_SEL), 3, 1, Color(XP_TITLE), 10, 5)

	# Fullscreen menu, reachable only via F6 / F7. Fades in and out.
	menu_root = Control.new()
	menu_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_root.visible = false
	menu_root.modulate.a = 0.0
	ui_layer.add_child(menu_root)

	var backdrop := ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0, 0, 0, 0.55)
	menu_root.add_child(backdrop)

	panel = PanelContainer.new()
	panel.theme = theme
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 48
	panel.offset_top = 36
	panel.offset_right = -48
	panel.offset_bottom = -36
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(XP_BODY)
	bg.set_border_width_all(3)
	bg.border_color = Color(XP_TITLE)
	bg.corner_radius_top_left = 8
	bg.corner_radius_top_right = 8
	bg.set_content_margin_all(0)
	bg.shadow_color = Color(0, 0, 0, 0.5)
	bg.shadow_size = 12
	panel.add_theme_stylebox_override("panel", bg)
	menu_root.add_child(panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 0)
	panel.add_child(root)

	# XP title bar (flush blue bar with white title + red close)
	var titlebar := PanelContainer.new()
	var tb_sb := _sb(Color(XP_TITLE), 0, 0, Color(0, 0, 0, 0), 10, 5)
	tb_sb.corner_radius_top_left = 5
	tb_sb.corner_radius_top_right = 5
	titlebar.add_theme_stylebox_override("panel", tb_sb)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	var title := Label.new()
	title.text = "WeeJohns.exe"
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color.WHITE)
	header.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var coin_icon := Label.new()
	coin_icon.text = "●"
	coin_icon.add_theme_color_override("font_color", Color(GOLD))
	coin_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(coin_icon)
	coins_label = Label.new()
	coins_label.text = "-- coins"
	coins_label.add_theme_font_size_override("font_size", 15)
	coins_label.add_theme_color_override("font_color", Color.WHITE)
	coins_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(coins_label)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(8, 0)
	header.add_child(gap)
	# Light / dark theme toggle. Labelled with the mode it switches TO.
	var theme_btn := Button.new()
	theme_btn.text = "Light" if dark_mode else "Dark"
	theme_btn.custom_minimum_size = Vector2(54, 24)
	theme_btn.tooltip_text = "Toggle dark mode"
	theme_btn.add_theme_stylebox_override("normal", _sb(Color(XP_SEL), 3, 1, Color(0, 0, 0, 0), 8, 2))
	theme_btn.add_theme_stylebox_override("hover", _sb(Color(XP_SEL).lightened(0.12), 3, 1, Color.WHITE, 8, 2))
	theme_btn.add_theme_stylebox_override("pressed", _sb(Color(XP_SEL).darkened(0.1), 3, 1, Color(0, 0, 0, 0), 8, 2))
	theme_btn.add_theme_color_override("font_color", Color.WHITE)
	theme_btn.add_theme_color_override("font_hover_color", Color.WHITE)
	theme_btn.pressed.connect(func(): _set_dark_mode(not dark_mode))
	header.add_child(theme_btn)
	var gap_t := Control.new()
	gap_t.custom_minimum_size = Vector2(6, 0)
	header.add_child(gap_t)
	var close := Button.new()
	close.text = "✕"
	close.custom_minimum_size = Vector2(30, 24)
	close.add_theme_stylebox_override("normal", _sb(Color(XP_RED), 3, 1, Color("8E3A3A"), 6, 2))
	close.add_theme_stylebox_override("hover", _sb(Color("E06666"), 3, 1, Color("8E3A3A"), 6, 2))
	close.add_theme_stylebox_override("pressed", _sb(Color("A83E3E"), 3, 1, Color("8E3A3A"), 6, 2))
	close.add_theme_color_override("font_color", Color.WHITE)
	close.add_theme_color_override("font_hover_color", Color.WHITE)
	close.pressed.connect(_toggle_panel)
	header.add_child(close)
	titlebar.add_child(header)
	root.add_child(titlebar)

	# Padded body
	var body := MarginContainer.new()
	body.add_theme_constant_override("margin_left", 16)
	body.add_theme_constant_override("margin_right", 16)
	body.add_theme_constant_override("margin_top", 12)
	body.add_theme_constant_override("margin_bottom", 14)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(body)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 12)
	body.add_child(inner)

	# Tabs
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	for tab in ["Stats", "Level", "Leaderboard", "Colours", "Titles", "Inventory", "Wallet", "Info", "Report"]:
		var b := Button.new()
		b.text = tab
		b.custom_minimum_size = Vector2(66, 32)
		b.pressed.connect(_show_tab.bind(tab))
		tab_buttons[tab] = b
		tabs.add_child(b)
	inner.add_child(tabs)

	var rule := Panel.new()
	rule.custom_minimum_size = Vector2(0, 2)
	rule.add_theme_stylebox_override("panel", _sb(Color(XP_TITLE), 1, 0, Color(0, 0, 0, 0), 0, 0))
	inner.add_child(rule)

	content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Tab content scrolls as a whole when it's taller than the panel.
	var content_scroll := ScrollContainer.new()
	content_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content_scroll.add_child(content)
	inner.add_child(content_scroll)

	# Output - a soft rounded card, hidden until a command replies
	output_box = VBoxContainer.new()
	output_box.add_theme_constant_override("separation", 6)
	output_box.visible = false
	var inset := PanelContainer.new()
	inset.add_theme_stylebox_override("panel", _sb(Color("1b1d28"), 10, 1, Color(XP_BORDER), 16, 13))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 150)
	output = RichTextLabel.new()
	output.bbcode_enabled = true
	output.fit_content = true
	output.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	output.custom_minimum_size = Vector2(524, 0)
	output.add_theme_color_override("default_color", Color("e7e7ec"))
	scroll.add_child(output)
	inset.add_child(scroll)
	output_box.add_child(inset)
	inner.add_child(output_box)

	_show_tab("Stats")


func _toggle_panel() -> void:
	if not is_instance_valid(menu_root) or not ui_layer.visible:
		return
	open = not open
	_fade_menu(open)
	_refresh_mouse()


func _apply_theme() -> void:
	if dark_mode:
		XP_TITLE = "1b3b63"; XP_SEL = "2f6bd8"
		XP_BODY = "20232b"; XP_FIELD = "2b2f3a"
		XP_BTN = "313642"; XP_BTN_HOVER = "3b4252"
		XP_BTN_PRESS = "262a33"; XP_BTN_DISABLED = "2a2d36"
		XP_BORDER = "3a4150"; XP_BTN_BORDER = "4a5160"
		XP_TEXT = "e6e8ee"; XP_MUTED = "9aa0ad"; XP_RED = "c75050"
	else:
		XP_TITLE = "0A54CC"; XP_SEL = "2F6BD8"
		XP_BODY = "ECE9D8"; XP_FIELD = "FFFFFF"
		XP_BTN = "ECE9D8"; XP_BTN_HOVER = "FBFBF4"
		XP_BTN_PRESS = "D7D3C2"; XP_BTN_DISABLED = "E3E0D2"
		XP_BORDER = "7F9DB9"; XP_BTN_BORDER = "8E8F8E"
		XP_TEXT = "1A1A1A"; XP_MUTED = "5B5B50"; XP_RED = "C75050"


func _set_dark_mode(on: bool) -> void:
	if on == dark_mode and is_instance_valid(ui_layer):
		return
	dark_mode = on
	_apply_theme()
	_save_prefs()
	_rebuild_menu()


func _rebuild_menu() -> void:
	# Palette lives in styleboxes baked at build time, so repaint by freeing the
	# whole F6 layer and rebuilding it, then restoring the open tab + state.
	var was_open := open
	var tab := current_tab
	if is_instance_valid(ui_layer):
		ui_layer.queue_free()
	ui_layer = null
	menu_root = null
	content = null
	_ensure_ui()
	if is_instance_valid(ui_layer):
		ui_layer.visible = true
	_show_tab(tab)
	open = was_open
	if is_instance_valid(menu_root):
		menu_root.visible = was_open
		menu_root.modulate.a = 1.0 if was_open else 0.0
	_refresh_mouse()


func _load_prefs() -> void:
	var cf := ConfigFile.new()
	if cf.load("user://wjsp_prefs.cfg") == OK:
		dark_mode = bool(cf.get_value("ui", "dark_mode", false))
	_apply_theme()


func _save_prefs() -> void:
	var cf := ConfigFile.new()
	cf.load("user://wjsp_prefs.cfg")
	cf.set_value("ui", "dark_mode", dark_mode)
	cf.save("user://wjsp_prefs.cfg")


func _fade_menu(show_it: bool) -> void:
	if not is_instance_valid(menu_root):
		return
	if show_it:
		menu_root.visible = true
		var tw := menu_root.create_tween()
		tw.tween_property(menu_root, "modulate:a", 1.0, 0.14)
	else:
		var tw := menu_root.create_tween()
		tw.tween_property(menu_root, "modulate:a", 0.0, 0.12)
		tw.tween_callback(func(): if not open and is_instance_valid(menu_root): menu_root.visible = false)


# Admin's dedicated key (F7): jump straight to the Admin tab, or close if already there.
func _open_admin() -> void:
	_toggle_admin()


func _highlight_tabs() -> void:
	for tab in tab_buttons:
		var b = tab_buttons[tab]
		if tab == current_tab:
			b.add_theme_stylebox_override("normal", tab_active_sb)
			b.add_theme_stylebox_override("hover", tab_active_sb)
			b.add_theme_color_override("font_color", Color.WHITE)
			b.add_theme_color_override("font_hover_color", Color.WHITE)
		else:
			b.remove_theme_stylebox_override("normal")
			b.remove_theme_stylebox_override("hover")
			b.remove_theme_color_override("font_color")
			b.remove_theme_color_override("font_hover_color")


func _clear_content() -> void:
	for c in content.get_children():
		c.queue_free()


func _mk_btn(label: String, cb: Callable, min_w: int = 0) -> Button:
	var b := Button.new()
	b.text = label
	b.pressed.connect(cb)
	if min_w > 0:
		b.custom_minimum_size = Vector2(min_w, 0)
	return b


func _mk_field(placeholder: String, w: int) -> LineEdit:
	var le := LineEdit.new()
	le.placeholder_text = placeholder
	le.custom_minimum_size = Vector2(w, 0)
	return le


func _show_tab(tab: String) -> void:
	if not is_instance_valid(content):
		return
	current_tab = tab
	_highlight_tabs()
	_hide_output()
	_clear_content()
	shop_anim.clear()
	content.modulate.a = 0.0
	var _ctw := content.create_tween()
	_ctw.tween_property(content, "modulate:a", 1.0, 0.12)
	match tab:
		"Stats":
			stats_view = VBoxContainer.new()
			stats_view.add_theme_constant_override("separation", 8)
			content.add_child(stats_view)
			var loading := Label.new()
			loading.text = "Loading your stats..."
			loading.add_theme_color_override("font_color", Color(XP_MUTED))
			stats_view.add_child(loading)
			content.add_child(HSeparator.new())
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			row.add_child(_mk_btn("Refresh", _cmd_silent.bind("!wjdata stats"), 90))
			row.add_child(_mk_btn("By Team", _cmd.bind("!teams"), 100))
			row.add_child(_mk_btn("Rivals", _cmd.bind("!rivals"), 90))
			row.add_child(_mk_btn("Achievements", _cmd.bind("!achievements"), 130))
			row.add_child(_mk_btn("Titles", _cmd.bind("!titles"), 90))
			content.add_child(row)
			_cmd_silent("!wjdata stats")
		"Level":
			level_view = VBoxContainer.new()
			level_view.add_theme_constant_override("separation", 8)
			content.add_child(level_view)
			if my_stats.is_empty():
				var loading := Label.new()
				loading.text = "Loading your level..."
				loading.add_theme_color_override("font_color", Color(XP_MUTED))
				level_view.add_child(loading)
			else:
				_render_level(my_stats)
			_cmd_silent("!wjdata stats")
		"Leaderboard":
			var lbhead := Label.new()
			lbhead.text = "Top players — pick a category"
			lbhead.add_theme_font_size_override("font_size", 15)
			lbhead.add_theme_color_override("font_color", Color(XP_TITLE))
			content.add_child(lbhead)
			var lbsub := Label.new()
			lbsub.text = "Results open below."
			lbsub.add_theme_color_override("font_color", Color(XP_MUTED))
			content.add_child(lbsub)
			var grid := GridContainer.new()
			grid.columns = 3
			grid.add_theme_constant_override("h_separation", 6)
			grid.add_theme_constant_override("v_separation", 6)
			for pair in [["Score", "!top"], ["Kills", "!top kills"], ["Wins", "!top wins"],
					["Coins", "!top coins"], ["Damage", "!top dmg"], ["Playtime", "!top playtime"]]:
				grid.add_child(_mk_btn(pair[0], _cmd.bind(pair[1]), 162))
			content.add_child(grid)
		"Colours":
			_build_color_carousel()
			if Network.lobby_id != 0:
				_cmd_silent("!wjdata stats")
		"Titles":
			_build_titles_carousel()
			if Network.lobby_id != 0:
				_cmd_silent("!wjdata stats")
		"Inventory":
			_inv_eq_color = _base_spec(_color_for(Network.steam_id))
			_inv_eq_title = _title_for(Network.steam_id)
			_build_inventory_tab()
			if Network.lobby_id != 0:
				_cmd_silent("!wjdata stats")
		"Wallet":
			_build_wallet_tab()
		"Info":
			_build_info_tab()
		"Report":
			_build_report_tab()


func _build_report_tab() -> void:
	var intro := Label.new()
	intro.text = "Report a player or a bug. Reports go straight to the admins."
	intro.add_theme_color_override("font_color", Color(XP_MUTED))
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.custom_minimum_size = Vector2(520, 0)
	content.add_child(intro)

	# Report type: Player vs Bug.
	var trow := HBoxContainer.new()
	trow.add_theme_constant_override("separation", 8)
	var tl := Label.new()
	tl.text = "Type"
	tl.custom_minimum_size = Vector2(72, 0)
	trow.add_child(tl)
	report_type_opt = OptionButton.new()
	report_type_opt.add_item("Player report")
	report_type_opt.add_item("Bug report")
	report_type_opt.custom_minimum_size = Vector2(200, 0)
	report_type_opt.item_selected.connect(_on_report_type)
	trow.add_child(report_type_opt)
	content.add_child(trow)

	# Offending player (shown only for player reports).
	report_player_row = HBoxContainer.new()
	report_player_row.add_theme_constant_override("separation", 8)
	var pl := Label.new()
	pl.text = "Player"
	pl.custom_minimum_size = Vector2(72, 0)
	report_player_row.add_child(pl)
	report_player_opt = OptionButton.new()
	report_player_opt.custom_minimum_size = Vector2(200, 0)
	report_player_row.add_child(report_player_opt)
	report_player_row.add_child(_mk_btn("Refresh", _fill_report_players, 72))
	content.add_child(report_player_row)

	var dl := Label.new()
	dl.text = "Details"
	dl.add_theme_color_override("font_color", Color(XP_MUTED))
	content.add_child(dl)
	report_reason = TextEdit.new()
	report_reason.placeholder_text = "What happened? Be specific - what they did, or how to trigger the bug."
	report_reason.custom_minimum_size = Vector2(520, 88)
	report_reason.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	content.add_child(report_reason)

	content.add_child(_mk_btn("Submit report", _submit_report, 160))
	report_status = Label.new()
	report_status.add_theme_color_override("font_color", Color(XP_MUTED))
	content.add_child(report_status)

	_fill_report_players()
	_on_report_type(report_type_opt.selected)


func _on_report_type(idx: int) -> void:
	if is_instance_valid(report_player_row):
		report_player_row.visible = (idx == 0)


func _fill_report_players() -> void:
	if not is_instance_valid(report_player_opt):
		return
	report_player_opt.clear()
	var lobby: int = Network.lobby_id
	if lobby == 0:
		return
	for i in Steam.getNumLobbyMembers(lobby):
		var mid: int = Steam.getLobbyMemberByIndex(lobby, i)
		if mid == Network.steam_id:
			continue
		var idx: int = report_player_opt.item_count
		report_player_opt.add_item(Steam.getFriendPersonaName(mid))
		report_player_opt.set_item_metadata(idx, mid)


func _submit_report() -> void:
	var text: String = report_reason.text.strip_edges() if is_instance_valid(report_reason) else ""
	if report_type_opt.selected == 0:
		if report_player_opt.item_count == 0 or report_player_opt.selected < 0:
			_set_report_status("No player selected - hit Refresh, then pick one.")
			return
		var pid: int = int(report_player_opt.get_item_metadata(report_player_opt.selected))
		if text == "":
			text = "(no reason given)"
		_cmd_silent("!report %d %s" % [pid, text])
		_set_report_status("Player report sent. Thanks.")
	else:
		if text == "":
			_set_report_status("Describe the bug first.")
			return
		_cmd_silent("!bug %s" % text)
		_set_report_status("Bug report sent. Thanks.")
	if is_instance_valid(report_reason):
		report_reason.text = ""


func _set_report_status(msg: String) -> void:
	if is_instance_valid(report_status):
		report_status.text = msg


func _set_coins(n: int) -> void:
	my_coins = n
	if is_instance_valid(coins_label):
		coins_label.text = ("%s coins" % _commas(n)) if n >= 0 else "-- coins"
	if is_instance_valid(wallet_balance):
		wallet_balance.text = _commas(n) if n >= 0 else "--"


func _commas(n: int) -> String:
	var s := str(abs(n))
	var out := ""
	var c := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		c += 1
		if c % 3 == 0 and i > 0:
			out = "," + out
	return ("-" + out) if n < 0 else out


func _build_wallet_tab() -> void:
	wallet_anim_kind = ""
	wallet_pending = false
	wallet_result = {}

	# Balance card
	var bal_card := PanelContainer.new()
	bal_card.add_theme_stylebox_override("panel", _sb(Color(XP_FIELD), 6, 1, Color(XP_BORDER), 14, 12))
	var bal_row := HBoxContainer.new()
	bal_row.add_theme_constant_override("separation", 10)
	var bl := Label.new()
	bl.text = "BALANCE"
	bl.add_theme_font_size_override("font_size", 12)
	bl.add_theme_color_override("font_color", Color(XP_MUTED))
	bl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bal_row.add_child(bl)
	wallet_balance = Label.new()
	wallet_balance.text = _commas(my_coins) if my_coins >= 0 else "--"
	wallet_balance.add_theme_font_size_override("font_size", 26)
	wallet_balance.add_theme_color_override("font_color", Color(XP_TITLE))
	bal_row.add_child(wallet_balance)
	var csp := Control.new()
	csp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bal_row.add_child(csp)
	bal_row.add_child(_mk_btn("Jackpot", _cmd.bind("!jackpot"), 100))
	bal_card.add_child(bal_row)
	content.add_child(bal_card)
	if Network.lobby_id != 0:
		_cmd_silent("!wjdata stats")

	# Bet control: spinbox + quick chips + presets.
	var betcard := PanelContainer.new()
	betcard.add_theme_stylebox_override("panel", _sb(Color(XP_FIELD), 6, 1, Color(XP_BORDER), 12, 10))
	var bcv := VBoxContainer.new()
	bcv.add_theme_constant_override("separation", 6)
	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 8)
	var blab := Label.new()
	blab.text = "Bet"
	blab.add_theme_color_override("font_color", Color(XP_MUTED))
	blab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	brow.add_child(blab)
	bet_spin = SpinBox.new()
	bet_spin.min_value = 1
	bet_spin.max_value = 1000000
	bet_spin.step = 10
	bet_spin.value = 50
	bet_spin.custom_minimum_size = Vector2(120, 0)
	brow.add_child(bet_spin)
	brow.add_child(_mk_btn("½", _wallet_bet_scale.bind(0.5), 40))
	brow.add_child(_mk_btn("2×", _wallet_bet_scale.bind(2.0), 40))
	brow.add_child(_mk_btn("Max", _wallet_bet_scale.bind(-1.0), 52))
	bcv.add_child(brow)
	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 6)
	for amt in [10, 50, 100, 500, 1000]:
		prow.add_child(_mk_btn(_commas(amt), _bet_set.bind(amt), 58))
	bcv.add_child(prow)
	betcard.add_child(bcv)
	content.add_child(betcard)

	# Single-player games (instant, play against the house).
	content.add_child(_wallet_head("SOLO GAMES"))
	content.add_child(_game_card("Coinflip", "Call it right — pays 2× your bet. 50/50.", [
		["Heads", _wallet_play.bind("flip", "heads")], ["Tails", _wallet_play.bind("flip", "tails")]]))
	content.add_child(_game_card("Slots", "Match 3 symbols for up to 25×. Triple 7s wins the whole jackpot.", [
		["Spin", _wallet_play.bind("slots", "")]]))
	content.add_child(_game_card("Dice", "Roll two dice: any double pays 3×, a total of 7 or 11 pays 2×.", [
		["Roll", _wallet_bet_cmd.bind("!dice", "")]]))
	content.add_child(_game_card("Roulette", "Pick a colour: red/black pay ~2×, green pays 36×.", [
		["Red", _wallet_bet_cmd.bind("!roulette", "red")], ["Black", _wallet_bet_cmd.bind("!roulette", "black")],
		["Green", _wallet_bet_cmd.bind("!roulette", "green")]]))
	content.add_child(_game_card("Crash", "Join the round; the multiplier climbs — cash out before it busts.", [
		["Join", _wallet_bet_cmd.bind("!crash", "")], ["Cash Out", _cmd.bind("!cashout")]]))

	# Multiplayer games (results announced in chat).
	content.add_child(_wallet_head("MULTIPLAYER"))
	content.add_child(_game_card("Lottery", "Buy a ticket; the whole pot is drawn for one winner.", [
		["Buy ticket", _cmd.bind("!lottery buy")]]))
	content.add_child(_game_card("Horse race", "Back a horse (1–4). Winner pays out from the pool.", [
		["Horse 1", _wallet_bet_cmd.bind("!race", "1")], ["Horse 2", _wallet_bet_cmd.bind("!race", "2")],
		["Horse 3", _wallet_bet_cmd.bind("!race", "3")], ["Horse 4", _wallet_bet_cmd.bind("!race", "4")]]))
	var duelnote := Label.new()
	duelnote.text = "Challenge a player directly in chat: !duel <player> <bet>  ·  !rps <player> <bet>"
	duelnote.add_theme_color_override("font_color", Color(XP_MUTED))
	duelnote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	duelnote.custom_minimum_size = Vector2(520, 0)
	content.add_child(duelnote)

	# Animated stage
	var stage := PanelContainer.new()
	stage.add_theme_stylebox_override("panel", _sb(Color(XP_FIELD), 6, 1, Color(XP_BORDER), 18, 18))
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 12)
	var reelrow := HBoxContainer.new()
	reelrow.alignment = BoxContainer.ALIGNMENT_CENTER
	reelrow.add_theme_constant_override("separation", 14)
	wallet_reels = []
	for i in range(3):
		var cell := PanelContainer.new()
		cell.add_theme_stylebox_override("panel", _sb(Color(XP_BODY), 6, 1, Color(XP_BORDER), 8, 4))
		var rl := Label.new()
		rl.text = "-"
		rl.add_theme_font_size_override("font_size", 28)
		rl.add_theme_color_override("font_color", Color(XP_MUTED))
		rl.custom_minimum_size = Vector2(72, 46)
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cell.add_child(rl)
		reelrow.add_child(cell)
		wallet_reels.append(rl)
	sv.add_child(reelrow)
	wallet_coin = Label.new()
	wallet_coin.text = ""
	wallet_coin.add_theme_font_size_override("font_size", 44)
	wallet_coin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sv.add_child(wallet_coin)
	wallet_msg = RichTextLabel.new()
	wallet_msg.bbcode_enabled = true
	wallet_msg.fit_content = true
	wallet_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wallet_msg.custom_minimum_size = Vector2(520, 0)
	wallet_msg.add_theme_color_override("default_color", Color(XP_TEXT))
	wallet_msg.text = "[color=#%s]Pick a bet and play.[/color]" % XP_MUTED
	sv.add_child(wallet_msg)
	stage.add_child(sv)
	content.add_child(stage)


func _bet_set(amount: int) -> void:
	if is_instance_valid(bet_spin):
		bet_spin.value = amount


func _wallet_head(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", Color(XP_TITLE))
	return l


func _game_card(title: String, desc: String, buttons: Array) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _sb(Color(XP_FIELD), 6, 1, Color(XP_BORDER), 12, 10))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 1)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var t := Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", 15)
	t.add_theme_color_override("font_color", Color(XP_TITLE))
	left.add_child(t)
	var d := Label.new()
	d.text = desc
	d.add_theme_color_override("font_color", Color(XP_MUTED))
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(300, 0)
	d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_child(d)
	row.add_child(left)
	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 6)
	btns.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for b in buttons:
		btns.add_child(_mk_btn(str(b[0]), b[1], 72))
	row.add_child(btns)
	card.add_child(row)
	return card


func _wallet_bet_scale(factor: float) -> void:
	if not is_instance_valid(bet_spin):
		return
	if factor < 0.0:
		bet_spin.value = float(max(1, my_coins)) if my_coins > 0 else bet_spin.max_value
	else:
		bet_spin.value = float(max(1, int(bet_spin.value * factor)))


func _wallet_play(kind: String, side: String) -> void:
	if wallet_pending:
		return
	var bet := int(bet_spin.value) if is_instance_valid(bet_spin) else 50
	if my_coins >= 0 and bet > my_coins:
		_wallet_show("[color=#%s]Not enough coins - you have %s.[/color]" % [XP_RED, _commas(my_coins)])
		return
	wallet_pending = true
	wallet_result = {}
	wallet_anim_t = 0.0
	wallet_timeout = 4.0
	if kind == "flip":
		wallet_anim_kind = "flip"
		for rl in wallet_reels:
			if is_instance_valid(rl):
				rl.text = ""
		_wallet_show("[color=#%s]Flipping...[/color]" % XP_MUTED)
		_cmd_silent("!flip %d %s" % [bet, side])
	else:
		wallet_anim_kind = "slots"
		if is_instance_valid(wallet_coin):
			wallet_coin.text = ""
		_wallet_show("[color=#%s]Spinning...[/color]" % XP_MUTED)
		_cmd_silent("!slots %d" % bet)


func _wallet_show(bb: String) -> void:
	if is_instance_valid(wallet_msg):
		wallet_msg.text = bb


func _wallet_bet_cmd(prefix: String, suffix: String) -> void:
	var bet := int(bet_spin.value) if is_instance_valid(bet_spin) else 50
	_cmd(("%s %d %s" % [prefix, bet, suffix]).strip_edges())


func _consume_wallet_reply(raw: String) -> bool:
	var f := _rx_flip.search(raw)
	if f:
		wallet_result = {"kind": "flip", "side": f.get_string(1), "win": f.get_string(2) == "win", "text": raw}
		return true
	var sm := _rx_slots.search(raw)
	if sm:
		var win := ("Win x" in raw) or ("777" in raw) or ("JACKPOT" in raw)
		var push := "Push" in raw
		wallet_result = {"kind": "slots", "faces": [sm.get_string(1), sm.get_string(2), sm.get_string(3)], "win": win, "push": push, "text": raw}
		return true
	var low := raw.to_lower()
	if ("coins are turned off" in low) or ("bet at once" in low) or ("only have" in low) or ("at least 1" in low) or ("whole number" in low):
		wallet_result = {"kind": "error", "text": raw}
		return true
	return false


func _strip_face(t: String) -> String:
	var i := t.find("]")
	return t.substr(i + 1).strip_edges() if i >= 0 else t


func _tick_wallet(delta: float) -> void:
	wallet_anim_t += delta
	wallet_timeout -= delta
	var kind: String = str(wallet_result.get("kind", ""))

	if kind == "error":
		_wallet_show("[color=#%s]%s[/color]" % [XP_RED, _esc(str(wallet_result["text"]))])
		_wallet_stop()
		return
	if wallet_result.is_empty() and wallet_timeout <= 0.0:
		_wallet_show("[color=#%s]No response - try again.[/color]" % XP_MUTED)
		_wallet_stop()
		return

	if wallet_anim_kind == "flip":
		if wallet_result.is_empty() or wallet_anim_t < 0.9:
			if is_instance_valid(wallet_coin):
				wallet_coin.text = "H" if int(wallet_anim_t * 12) % 2 == 0 else "T"
				wallet_coin.add_theme_color_override("font_color", Color(XP_TITLE))
		else:
			if is_instance_valid(wallet_coin):
				wallet_coin.text = "H" if str(wallet_result["side"]) == "heads" else "T"
				wallet_coin.add_theme_color_override("font_color", Color("2e8b57") if wallet_result["win"] else Color(XP_RED))
			_wallet_show("[color=#%s]%s[/color]" % ["2e8b57" if wallet_result["win"] else XP_RED, _esc(str(wallet_result["text"]))])
			if wallet_anim_t > 1.6:
				_wallet_stop()
	elif wallet_anim_kind == "slots":
		var faces: Array = wallet_result.get("faces", [])
		for i in range(wallet_reels.size()):
			var lbl = wallet_reels[i]
			if not is_instance_valid(lbl):
				continue
			var stop_at := 0.8 + i * 0.3
			if (not wallet_result.is_empty()) and wallet_anim_t >= stop_at and faces.size() == 3:
				lbl.text = str(faces[i])
				lbl.add_theme_color_override("font_color", Color(XP_TITLE))
			else:
				lbl.text = SLOT_SYMBOLS[int(wallet_anim_t * 16 + i * 3) % SLOT_SYMBOLS.size()]
				lbl.add_theme_color_override("font_color", Color(XP_MUTED))
		if (not wallet_result.is_empty()) and wallet_anim_t >= 1.4:
			var col := XP_MUTED
			if bool(wallet_result.get("win", false)):
				col = "2e8b57"
			elif not bool(wallet_result.get("push", false)):
				col = XP_RED
			_wallet_show("[color=#%s]%s[/color]" % [col, _esc(_strip_face(str(wallet_result["text"])))])
			if wallet_anim_t > 2.2:
				_wallet_stop()


func _wallet_stop() -> void:
	wallet_anim_kind = ""
	wallet_pending = false
	wallet_result = {}


# Shop: try a cosmetic on your own name for 20s without buying it.
func _title_disp(item: String) -> String:
	return str(TITLE_DISPLAY.get(item, item.to_upper()))


func _preview_cos(kind: String, value: String, item: String) -> void:
	preview_until = 20.0
	if kind == "color":
		preview_color = value
	else:
		preview_title = value
	_sync_shop_preview()
	_tip("Previewing %s for 20s - buy it with !buy %s" % [item, item])


func _sync_shop_preview() -> void:
	if is_instance_valid(shop_pv):
		shop_pv.remove_theme_color_override("font_color")
		var spec := _color_for(Network.steam_id)
		if _has_spec(spec):
			shop_pv.add_theme_color_override("font_color", _anim_color(spec))
			if _is_anim(spec):
				shop_pv.set_meta("st_spec", spec)
				if not shop_pv in shop_anim:
					shop_anim.append(shop_pv)
	if is_instance_valid(shop_pv_sub):
		var t := _title_for(Network.steam_id)
		shop_pv_sub.text = ("[" + t + "]") if t != "" else ""
		shop_pv_sub.visible = t != ""


func _mk_info_head(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", Color(XP_TITLE))
	return l


func _card(title: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _sb(Color(XP_FIELD), 6, 1, Color(XP_BORDER), 14, 11))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	if title != "":
		var h := Label.new()
		h.text = title
		h.add_theme_font_size_override("font_size", 13)
		h.add_theme_color_override("font_color", Color(XP_TITLE))
		v.add_child(h)
	panel.add_child(v)
	content.add_child(panel)
	return v


func _build_info_tab() -> void:
	var tier := _my_vip_tier()

	# VIP status
	var vc := _card("")
	var vh := Label.new()
	var tname: String = "VIP++" if tier >= 3 else ("VIP+" if tier == 2 else "VIP")
	vh.text = ("%s  —  ACTIVE" % tname) if tier > 0 else "VIP"
	vh.add_theme_font_size_override("font_size", 16)
	vh.add_theme_color_override("font_color", Color(GOLD) if tier > 0 else Color(XP_MUTED))
	vc.add_child(vh)
	var vt := Label.new()
	vt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vt.custom_minimum_size = Vector2(520, 0)
	vt.add_theme_color_override("font_color", Color(XP_TEXT))
	if tier >= 3:
		vt.text = "Full customisation: custom tags and custom colours/animations/outlines, every preset colour, double XP, flair, queue skip and higher bet limits."
	elif tier == 2:
		vt.text = "Every preset colour unlocked (including animated and legendary), plus double XP, flair, queue skip and higher bet limits."
	elif tier == 1:
		vt.text = "Double XP, a [VIP] tag, exclusive colours and titles, higher bet limits, and you skip the queue when the server's full."
	else:
		vt.text = "Three tiers: VIP, VIP+ (all preset colours), VIP++ (full custom tags and colours). Type !vip in chat to subscribe."
	vc.add_child(vt)

	# Players: commend / downvote
	var pc := _card("PLAYERS")
	var pnote := Label.new()
	pnote.text = "Commend good players or downvote bad ones. Reporting lives in the Report tab."
	pnote.add_theme_color_override("font_color", Color(XP_MUTED))
	pnote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pnote.custom_minimum_size = Vector2(520, 0)
	pc.add_child(pnote)
	var players := _lobby_players()
	if players.is_empty():
		var none := Label.new()
		none.text = "No other players in the lobby."
		none.add_theme_color_override("font_color", Color(XP_MUTED))
		pc.add_child(none)
	for pair in players:
		var pid: int = pair[0]
		if pid == Network.steam_id:
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var nm := Label.new()
		nm.text = str(pair[1])
		nm.custom_minimum_size = Vector2(220, 0)
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(nm)
		row.add_child(_mk_btn("Commend", _cmd_silent.bind("!commend %d" % pid), 92))
		row.add_child(_mk_btn("Downvote", _cmd_silent.bind("!downvote %d" % pid), 92))
		pc.add_child(row)

	# Commands
	var cc := _card("COMMANDS")
	var cheats := RichTextLabel.new()
	cheats.bbcode_enabled = true
	cheats.fit_content = true
	cheats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cheats.custom_minimum_size = Vector2(520, 0)
	cheats.add_theme_color_override("default_color", Color(XP_TEXT))
	var a := ACCENT
	cheats.text = ("[color=#%s]Stats & level:[/color] !stats  !level  !top  !achievements  !titles\n" % a) \
		+ ("[color=#%s]Cosmetics:[/color] !color <x>  !title <x>  !colorspeed <n>   (VIP++: !tag, !customcolor)\n" % a) \
		+ ("[color=#%s]Coins & games:[/color] !coins  !flip  !slots  !dice  !roulette  !crash  !daily  !jackpot\n" % a) \
		+ ("[color=#%s]Social:[/color] !commend <p>  !downvote <p>  !report <p>  !bug <text>\n" % a) \
		+ ("[color=#%s]Voting:[/color] !rtv  !votemap <n>  !nominate <map/mode>\n" % a) \
		+ ("[color=#%s]VIP:[/color] !vip  —  tiers, perks and how to support" % a)
	cc.add_child(cheats)

	# Rules
	var rc := _card("RULES")
	var rules := RichTextLabel.new()
	rules.bbcode_enabled = true
	rules.fit_content = true
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rules.custom_minimum_size = Vector2(520, 0)
	rules.add_theme_color_override("default_color", Color(XP_TEXT))
	rules.text = "[b]1.[/b] No cheating, exploiting or macros.\n[b]2.[/b] No team-killing or griefing.\n[b]3.[/b] Be civil — slurs and harassment get you removed.\n[b]4.[/b] No advertising or spam.\n[b]5.[/b] Admin decisions are final. Use the Report tab if someone breaks the rules."
	rc.add_child(rules)

	# Links
	var lc := _card("LINKS")
	var links := Label.new()
	links.text = "Mod: github.com/ohsafety/weejohns (Wee John's Procedures Pack).  Discord: discord.gg/XBVwaKEprP (or type !discord in chat)."
	links.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	links.custom_minimum_size = Vector2(520, 0)
	links.add_theme_color_override("font_color", Color(XP_TEXT))
	lc.add_child(links)


func _report_pid(pid: int) -> void:
	var reason := ""
	if is_instance_valid(info_report_field):
		reason = info_report_field.text.strip_edges()
	_cmd_silent(("!report %d %s" % [pid, reason]).strip_edges())
	_tip("Report sent to the admins.")


# ============================================================================
#  Standalone admin window (F7) - plain, high-contrast, every action covered.
# ============================================================================

func _toggle_admin() -> void:
	if not _am_admin():
		return
	_ensure_admin_ui()
	admin_open = not admin_open
	admin_root.visible = admin_open
	_refresh_mouse()
	if admin_open:
		_show_admin_section(admin_section)


func _refresh_mouse() -> void:
	_set_free_mouse(open or admin_open)


func _al(text: String, size: int = 0, col: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	if size > 0:
		l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l


func _ahead(text: String) -> Label:
	return _al(text, 13, Color(0.55, 0.78, 1.0))


func _arow() -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	return h


func _ensure_admin_ui() -> void:
	if is_instance_valid(admin_root):
		return
	admin_layer = CanvasLayer.new()
	admin_layer.layer = 60
	Globals.main.add_child(admin_layer)
	admin_root = Control.new()
	admin_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	admin_root.visible = false
	admin_layer.add_child(admin_root)
	var backdrop := ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0, 0, 0, 0.62)
	admin_root.add_child(backdrop)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 28
	panel.offset_top = 22
	panel.offset_right = -28
	panel.offset_bottom = -22
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("16181f")
	sb.set_border_width_all(2)
	sb.border_color = Color("3a3f4b")
	sb.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", sb)
	admin_root.add_child(panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	panel.add_child(root)
	# Title row
	var titlerow := HBoxContainer.new()
	titlerow.add_theme_constant_override("separation", 8)
	titlerow.add_child(_al("ADMIN CONTROL", 20))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titlerow.add_child(sp)
	titlerow.add_child(_al("F7 to close", 11, Color(0.6, 0.6, 0.7)))
	var x := Button.new()
	x.text = "X"
	x.custom_minimum_size = Vector2(34, 28)
	x.pressed.connect(_toggle_admin)
	titlerow.add_child(x)
	root.add_child(titlerow)
	# Section buttons
	var secrow := HBoxContainer.new()
	secrow.add_theme_constant_override("separation", 4)
	admin_sec_buttons = {}
	for s in ADMIN_SECTIONS:
		var b := Button.new()
		b.text = s
		b.custom_minimum_size = Vector2(118, 30)
		b.pressed.connect(_show_admin_section.bind(s))
		admin_sec_buttons[s] = b
		secrow.add_child(b)
	root.add_child(secrow)
	root.add_child(HSeparator.new())
	# Content
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	admin_content = VBoxContainer.new()
	admin_content.add_theme_constant_override("separation", 8)
	admin_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(admin_content)
	root.add_child(scroll)
	# Output
	root.add_child(_al("OUTPUT", 11, Color(0.6, 0.6, 0.7)))
	var oinset := PanelContainer.new()
	var osb := StyleBoxFlat.new()
	osb.bg_color = Color("0c0d12")
	osb.set_corner_radius_all(4)
	osb.set_content_margin_all(8)
	oinset.add_theme_stylebox_override("panel", osb)
	var oscroll := ScrollContainer.new()
	oscroll.custom_minimum_size = Vector2(0, 120)
	admin_out = RichTextLabel.new()
	admin_out.bbcode_enabled = true
	admin_out.fit_content = true
	admin_out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	admin_out.custom_minimum_size = Vector2(600, 0)
	admin_out.add_theme_color_override("default_color", Color("d8dbe6"))
	oscroll.add_child(admin_out)
	oinset.add_child(oscroll)
	root.add_child(oinset)


func _show_admin_section(s: String) -> void:
	admin_section = s
	for name in admin_sec_buttons:
		var b = admin_sec_buttons[name]
		if is_instance_valid(b):
			b.add_theme_color_override("font_color", Color.WHITE if name == s else Color(0.68, 0.68, 0.78))
	for c in admin_content.get_children():
		c.queue_free()
	match s:
		"Server": _admin_server()
		"Players": _admin_players()
		"Economy": _admin_economy()
		"Moderation": _admin_moderation()
		"Settings": _admin_settings()


func _acmd(command: String) -> void:
	var me = Globals.get_player_by_id(Network.steam_id)
	if me == null or me.comms_center == null or me.comms_center.current_comms_device == null:
		_admin_msg("[color=#ff6666]No active comms device - join a server first.[/color]")
		return
	capture_to_admin = true
	capturing = true
	capture_until = Time.get_ticks_msec() / 1000.0 + 2.5
	if is_instance_valid(admin_out):
		admin_out.text = ""
	Network.send(1, me.comms_center.current_comms_device, "RPC_parse_text", [command], Network.CHANNEL.COMMUNICATION)


func _admin_msg(bb: String) -> void:
	if is_instance_valid(admin_out):
		admin_out.text = bb + "\n"


# --- Admin sections -----------------------------------------------------------

func _admin_server() -> void:
	admin_content.add_child(_ahead("MAP & MODE"))
	var r := _arow()
	a_map = OptionButton.new()
	a_map.custom_minimum_size = Vector2(210, 30)
	for n in _ref_names(Globals.level_references):
		a_map.add_item(n)
	r.add_child(a_map)
	r.add_child(_mk_btn("Load Map", _set_from_opt.bind("!map", func(): return a_map), 110))
	admin_content.add_child(r)
	var r2 := _arow()
	a_mode = OptionButton.new()
	a_mode.custom_minimum_size = Vector2(210, 30)
	for n in _ref_names(Globals.gamemode_references):
		a_mode.add_item(n)
	r2.add_child(a_mode)
	r2.add_child(_mk_btn("Set Mode", _set_from_opt.bind("!mode", func(): return a_mode), 110))
	admin_content.add_child(r2)
	admin_content.add_child(_ahead("ROUND"))
	var r3 := _arow()
	r3.add_child(_mk_btn("End Round", _acmd.bind("!endround"), 100))
	r3.add_child(_mk_btn("Autopilot ON", _acmd.bind("!autopilot on"), 120))
	r3.add_child(_mk_btn("Autopilot OFF", _acmd.bind("!autopilot off"), 120))
	r3.add_child(_mk_btn("Status", _acmd.bind("!status"), 90))
	admin_content.add_child(r3)
	admin_content.add_child(_ahead("ANNOUNCE"))
	var r4 := _arow()
	a_announce = _mk_field("message to broadcast to everyone", 360)
	r4.add_child(a_announce)
	r4.add_child(_mk_btn("Send", func(): _acmd("!announce " + a_announce.text.strip_edges()), 80))
	admin_content.add_child(r4)
	admin_content.add_child(_ahead("QUICK ACTIONS"))
	var r5 := _arow()
	r5.add_child(_mk_btn("Force Vote (RTV)", _acmd.bind("!rtv"), 140))
	r5.add_child(_mk_btn("Draw Lottery", _acmd.bind("!lottery draw"), 120))
	r5.add_child(_mk_btn("Clear Queue", _acmd.bind("!queue clear"), 110))
	admin_content.add_child(r5)


func _admin_players() -> void:
	admin_content.add_child(_ahead("SELECT PLAYER"))
	var r := _arow()
	a_player = OptionButton.new()
	a_player.custom_minimum_size = Vector2(260, 30)
	r.add_child(a_player)
	r.add_child(_mk_btn("Refresh", _admin_refresh_players, 90))
	admin_content.add_child(r)
	_admin_refresh_players()
	admin_content.add_child(_ahead("INPUTS (used by the actions below)"))
	var fr := _arow()
	fr.add_child(_al("Amount / VIP days:"))
	a_amount = SpinBox.new()
	a_amount.min_value = 0
	a_amount.max_value = 1000000000
	a_amount.step = 100
	a_amount.value = 1000
	a_amount.custom_minimum_size = Vector2(140, 0)
	fr.add_child(a_amount)
	fr.add_child(_al("Timeout:"))
	a_mins = SpinBox.new()
	a_mins.min_value = 1
	a_mins.max_value = 1440
	a_mins.value = 5
	a_mins.suffix = "min"
	a_mins.custom_minimum_size = Vector2(100, 0)
	fr.add_child(a_mins)
	admin_content.add_child(fr)
	var fr2 := _arow()
	fr2.add_child(_al("Reason:"))
	a_reason = _mk_field("shown to the player", 220)
	fr2.add_child(a_reason)
	fr2.add_child(_al("Title/Tag:"))
	a_title = _mk_field("title or tag text", 150)
	fr2.add_child(a_title)
	admin_content.add_child(fr2)
	var fr3 := _arow()
	fr3.add_child(_al("Colour (name or spec):"))
	a_cosmetic = _mk_field("e.g. rainbow, ff8800, cycle:ff0000,0000ff", 300)
	fr3.add_child(a_cosmetic)
	admin_content.add_child(fr3)
	admin_content.add_child(_ahead("MODERATION"))
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	g.add_child(_mk_btn("Kick", _a_simple.bind("!kick"), 150))
	g.add_child(_mk_btn("Ban", _a_simple.bind("!ban"), 150))
	g.add_child(_mk_btn("Slay", _a_simple.bind("!slay"), 150))
	g.add_child(_mk_btn("Warn (reason)", _a_warn, 150))
	g.add_child(_mk_btn("Timeout", _a_timeout, 150))
	g.add_child(_mk_btn("Un-timeout", _a_simple.bind("!untimeout"), 150))
	admin_content.add_child(g)
	admin_content.add_child(_ahead("ECONOMY & COSMETICS"))
	var g2 := GridContainer.new()
	g2.columns = 3
	g2.add_theme_constant_override("h_separation", 6)
	g2.add_theme_constant_override("v_separation", 6)
	g2.add_child(_mk_btn("Give Coins", _a_amount_cmd.bind("!addcoins"), 150))
	g2.add_child(_mk_btn("Set Coins", _a_amount_cmd.bind("!setcoins"), 150))
	g2.add_child(_mk_btn("Reset Stats", _a_simple.bind("!resetstats"), 150))
	g2.add_child(_mk_btn("Give Title", _a_give_title, 150))
	g2.add_child(_mk_btn("Give Tag", _a_give_tag, 150))
	g2.add_child(_mk_btn("Give Colour", _a_give_color, 150))
	g2.add_child(_mk_btn("Grant VIP (days)", _a_grant_vip.bind("vip"), 150))
	g2.add_child(_mk_btn("Grant VIP+ (days)", _a_grant_vip.bind("vip+"), 150))
	g2.add_child(_mk_btn("Grant VIP++ (days)", _a_grant_vip.bind("vip++"), 150))
	g2.add_child(_mk_btn("Remove VIP", _a_simple.bind("!vipremove"), 150))
	admin_content.add_child(g2)


func _a_give_tag() -> void:
	var pid := _a_pid()
	if pid == 0:
		_admin_msg("Select a player first.")
		return
	var t := a_title.text.strip_edges()
	if t == "":
		_admin_msg("Enter tag text in the Title/Tag field first.")
		return
	_acmd("!givetag %d %s" % [pid, t])


func _a_give_color() -> void:
	var pid := _a_pid()
	if pid == 0:
		_admin_msg("Select a player first.")
		return
	var c := a_cosmetic.text.strip_edges()
	if c == "":
		_admin_msg("Enter a colour name or spec first.")
		return
	_acmd("!givecolor %d %s" % [pid, c])


func _a_grant_vip(tier: String) -> void:
	var pid := _a_pid()
	if pid == 0:
		_admin_msg("Select a player first.")
		return
	_acmd("!vipgrant %d %d %s" % [pid, int(a_amount.value), tier])


func _admin_refresh_players() -> void:
	if not is_instance_valid(a_player):
		return
	var prev := _a_pid()
	a_player.clear()
	var i := 0
	for pair in _lobby_players():
		a_player.add_item(str(pair[1]))
		a_player.set_item_metadata(i, int(pair[0]))
		if int(pair[0]) == prev:
			a_player.select(i)
		i += 1


func _a_pid() -> int:
	if is_instance_valid(a_player) and a_player.selected >= 0:
		var m = a_player.get_item_metadata(a_player.selected)
		return int(m) if m != null else 0
	return 0


func _a_simple(cmd: String) -> void:
	var pid := _a_pid()
	if pid == 0:
		_admin_msg("Select a player first.")
		return
	_acmd("%s %d" % [cmd, pid])


func _a_amount_cmd(cmd: String) -> void:
	var pid := _a_pid()
	if pid == 0:
		_admin_msg("Select a player first.")
		return
	_acmd("%s %d %d" % [cmd, pid, int(a_amount.value)])


func _a_timeout() -> void:
	var pid := _a_pid()
	if pid == 0:
		_admin_msg("Select a player first.")
		return
	_acmd(("!timeout %d %d %s" % [pid, int(a_mins.value), a_reason.text.strip_edges()]).strip_edges())


func _a_warn() -> void:
	var pid := _a_pid()
	if pid == 0:
		_admin_msg("Select a player first.")
		return
	_acmd(("!warn %d %s" % [pid, a_reason.text.strip_edges()]).strip_edges())


func _a_give_title() -> void:
	var pid := _a_pid()
	if pid == 0:
		_admin_msg("Select a player first.")
		return
	var t := a_title.text.strip_edges()
	if t == "":
		_admin_msg("Enter a title first.")
		return
	_acmd("!givetitle %d %s" % [pid, t])


func _admin_economy() -> void:
	admin_content.add_child(_ahead("JACKPOT"))
	var r := _arow()
	var jb := SpinBox.new()
	jb.min_value = 0
	jb.max_value = 1000000000
	jb.step = 100
	jb.custom_minimum_size = Vector2(150, 0)
	r.add_child(_al("Set jackpot to:"))
	r.add_child(jb)
	r.add_child(_mk_btn("Apply", func(): _acmd("!setjackpot %d" % int(jb.value)), 90))
	admin_content.add_child(r)
	admin_content.add_child(_ahead("SHOP PRICES"))
	var prices := [["Flat", "color_price"], ["Rich", "rich_price"], ["Animated", "anim_color_price"],
		["Fancy", "fancy_price"], ["Legendary", "legendary_price"], ["Title", "title_price"]]
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 6)
	for p in prices:
		g.add_child(_al(str(p[0]) + ":"))
		var sb := SpinBox.new()
		sb.min_value = 0
		sb.max_value = 1000000000
		sb.step = 50
		sb.custom_minimum_size = Vector2(130, 0)
		g.add_child(sb)
		var key: String = str(p[1])
		g.add_child(_mk_btn("Set", func(): _acmd("!set shop %s %d" % [key, int(sb.value)]), 70))
	admin_content.add_child(g)
	admin_content.add_child(_al("Give or set a player's coins from the Players tab.", 11, Color(0.6, 0.6, 0.7)))


func _admin_moderation() -> void:
	admin_content.add_child(_ahead("VIEW"))
	var r := _arow()
	r.add_child(_mk_btn("Reports", _acmd.bind("!reports"), 110))
	r.add_child(_mk_btn("Bans", _acmd.bind("!bans"), 110))
	r.add_child(_mk_btn("Timeouts", _acmd.bind("!timeouts"), 110))
	r.add_child(_mk_btn("VIPs", _acmd.bind("!vips"), 110))
	admin_content.add_child(r)
	admin_content.add_child(_ahead("UNBAN"))
	var r2 := _arow()
	a_unban = _mk_field("SteamID to unban", 220)
	r2.add_child(a_unban)
	r2.add_child(_mk_btn("Unban", func(): _acmd("!unban " + a_unban.text.strip_edges()), 90))
	admin_content.add_child(r2)
	admin_content.add_child(_ahead("VIP BY STEAMID"))
	var r3 := _arow()
	var vid := _mk_field("SteamID", 200)
	r3.add_child(vid)
	var vd := SpinBox.new()
	vd.min_value = 1
	vd.max_value = 3650
	vd.value = 30
	vd.suffix = "d"
	vd.custom_minimum_size = Vector2(90, 0)
	r3.add_child(vd)
	r3.add_child(_mk_btn("Grant VIP", func(): _acmd("!vipgrant %s %d" % [vid.text.strip_edges(), int(vd.value)]), 100))
	r3.add_child(_mk_btn("Remove VIP", func(): _acmd("!vipremove " + vid.text.strip_edges()), 110))
	admin_content.add_child(r3)


func _admin_settings() -> void:
	admin_content.add_child(_ahead("EDIT ANY SETTING"))
	admin_content.add_child(_al("Change any server setting live (keys are in settings.cfg).", 11, Color(0.6, 0.6, 0.7)))
	var r := _arow()
	r.add_child(_al("Section:"))
	a_setsec = OptionButton.new()
	a_setsec.custom_minimum_size = Vector2(150, 30)
	for s in CFG_SECTIONS:
		a_setsec.add_item(s)
	r.add_child(a_setsec)
	r.add_child(_al("Key:"))
	a_setkey = _mk_field("key", 170)
	r.add_child(a_setkey)
	admin_content.add_child(r)
	var r2 := _arow()
	r2.add_child(_al("Value:"))
	a_setval = _mk_field("value", 200)
	r2.add_child(a_setval)
	r2.add_child(_mk_btn("Set", _a_setcfg, 80))
	r2.add_child(_mk_btn("Get", _a_getcfg, 80))
	admin_content.add_child(r2)
	admin_content.add_child(_ahead("COMMON TOGGLES"))
	settings_controls.clear()
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 6)
	for item in SETTINGS_SCHEMA:
		grid.add_child(_al(str(item.label)))
		var ctrl: Control
		if item.type == "bool":
			var cb := CheckBox.new()
			cb.add_theme_color_override("font_color", Color.WHITE)
			cb.toggled.connect(_on_setting_bool.bind(str(item.sec), str(item.key)))
			ctrl = cb
		else:
			var sb := SpinBox.new()
			sb.min_value = item.min
			sb.max_value = item.max
			sb.step = item.step
			sb.custom_minimum_size = Vector2(120, 0)
			sb.value_changed.connect(_on_setting_num.bind(str(item.sec), str(item.key)))
			ctrl = sb
		settings_controls[str(item.sec) + "." + str(item.key)] = ctrl
		grid.add_child(ctrl)
	admin_content.add_child(grid)
	_cmd_silent("!wjdata settings")


func _a_setcfg() -> void:
	var sec := a_setsec.get_item_text(a_setsec.selected) if (is_instance_valid(a_setsec) and a_setsec.selected >= 0) else ""
	var key := a_setkey.text.strip_edges()
	var val := a_setval.text.strip_edges()
	if sec == "" or key == "" or val == "":
		_admin_msg("Fill section, key and value.")
		return
	_acmd("!set %s %s %s" % [sec, key, val])


func _a_getcfg() -> void:
	var sec := a_setsec.get_item_text(a_setsec.selected) if (is_instance_valid(a_setsec) and a_setsec.selected >= 0) else ""
	var key := a_setkey.text.strip_edges()
	if sec == "" or key == "":
		_admin_msg("Pick a section and key.")
		return
	_acmd("!config %s %s" % [sec, key])


func _build_admin_tab() -> void:
	var hint := Label.new()
	hint.text = "Controls whichever server you're on. Press F7 to jump here."
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(XP_MUTED))
	content.add_child(hint)

	# Status + autopilot + round control
	var r1 := HBoxContainer.new()
	r1.add_theme_constant_override("separation", 6)
	r1.add_child(_mk_btn("Status", _cmd.bind("!status"), 90))
	r1.add_child(_mk_btn("Autopilot ON", _cmd.bind("!autopilot on"), 118))
	r1.add_child(_mk_btn("Autopilot OFF", _cmd.bind("!autopilot off"), 118))
	r1.add_child(_mk_btn("End Round", _cmd.bind("!endround"), 108))
	content.add_child(r1)

	# Map / mode dropdowns
	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 6)
	map_opt = OptionButton.new()
	map_opt.custom_minimum_size = Vector2(170, 32)
	for n in _ref_names(Globals.level_references):
		map_opt.add_item(n)
	r2.add_child(map_opt)
	r2.add_child(_mk_btn("Load Map", _set_from_opt.bind("!map", func(): return map_opt), 100))
	mode_opt = OptionButton.new()
	mode_opt.custom_minimum_size = Vector2(170, 32)
	for n in _ref_names(Globals.gamemode_references):
		mode_opt.add_item(n)
	r2.add_child(mode_opt)
	r2.add_child(_mk_btn("Set Mode", _set_from_opt.bind("!mode", func(): return mode_opt), 100))
	content.add_child(r2)

	# Announce
	var r3 := HBoxContainer.new()
	r3.add_theme_constant_override("separation", 6)
	announce_field = _mk_field("message to broadcast", 300)
	r3.add_child(announce_field)
	r3.add_child(_mk_btn("Announce", _cmd_field.bind("!announce", func(): return announce_field), 110))
	content.add_child(r3)

	# Live player list - act on anyone in the lobby without typing names.
	var phead := HBoxContainer.new()
	phead.add_theme_constant_override("separation", 6)
	var plabel := Label.new()
	plabel.text = "PLAYERS"
	plabel.add_theme_font_size_override("font_size", 12)
	plabel.add_theme_color_override("font_color", Color(XP_TITLE))
	plabel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	phead.add_child(plabel)
	pl_title = _mk_field("title to give", 130)
	phead.add_child(pl_title)
	phead.add_child(_mk_btn("Refresh", _show_tab.bind("Admin"), 80))
	content.add_child(phead)

	# Shared timeout inputs used by each row's Timeout button.
	var trow := HBoxContainer.new()
	trow.add_theme_constant_override("separation", 6)
	var tl := Label.new()
	tl.text = "Timeout:"
	tl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	trow.add_child(tl)
	pl_mins = SpinBox.new()
	pl_mins.min_value = 1
	pl_mins.max_value = 1440
	pl_mins.value = 5
	pl_mins.suffix = "min"
	pl_mins.custom_minimum_size = Vector2(110, 0)
	trow.add_child(pl_mins)
	pl_reason = _mk_field("reason (shown to player)", 260)
	trow.add_child(pl_reason)
	content.add_child(trow)

	var inset := PanelContainer.new()
	inset.add_theme_stylebox_override("panel", _sb(Color(XP_FIELD), 2, 1, Color(XP_BORDER), 10, 8))
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 5)
	var players := _lobby_players()
	if players.is_empty():
		var none := Label.new()
		none.text = "No players in the lobby."
		none.add_theme_color_override("font_color", Color(XP_MUTED))
		list.add_child(none)
	for pair in players:
		var pid: int = pair[0]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var nm := Label.new()
		nm.text = str(pair[1])
		nm.custom_minimum_size = Vector2(190, 0)
		nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(nm)
		row.add_child(_mk_btn("Kick", _cmd.bind("!kick %d" % pid), 54))
		row.add_child(_mk_btn("Ban", _cmd.bind("!ban %d" % pid), 54))
		row.add_child(_mk_btn("Title", _cmd_give_pid.bind(pid), 56))
		row.add_child(_mk_btn("Timeout", _cmd_timeout_pid.bind(pid), 78))
		list.add_child(row)
	inset.add_child(list)
	content.add_child(inset)

	# Settings as named controls (toggles + steppers), populated from the server.
	var shead := Label.new()
	shead.text = "SETTINGS"
	shead.add_theme_font_size_override("font_size", 12)
	shead.add_theme_color_override("font_color", Color(XP_TITLE))
	content.add_child(shead)
	settings_controls.clear()
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 6)
	for item in SETTINGS_SCHEMA:
		var lab := Label.new()
		lab.text = str(item.label)
		lab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		grid.add_child(lab)
		var ctrl: Control
		if item.type == "bool":
			var cb := CheckBox.new()
			cb.toggled.connect(_on_setting_bool.bind(str(item.sec), str(item.key)))
			ctrl = cb
		else:
			var sb := SpinBox.new()
			sb.min_value = item.min
			sb.max_value = item.max
			sb.step = item.step
			sb.custom_minimum_size = Vector2(120, 0)
			sb.value_changed.connect(_on_setting_num.bind(str(item.sec), str(item.key)))
			ctrl = sb
		settings_controls[str(item.sec) + "." + str(item.key)] = ctrl
		grid.add_child(ctrl)
	content.add_child(grid)
	# Pull current values so the controls show real state.
	_cmd_silent("!wjdata settings")


func _lobby_players() -> Array:
	var out: Array = []
	var lobby: int = Network.lobby_id
	if lobby == 0:
		return out
	for i in Steam.getNumLobbyMembers(lobby):
		var mid: int = Steam.getLobbyMemberByIndex(lobby, i)
		out.append([mid, Steam.getFriendPersonaName(mid)])
	return out


func _ref_names(refs) -> Array:
	var out: Array = []
	if refs == null:
		return out
	for r in refs:
		if r != null and str(r.name).strip_edges() != "":
			out.append(str(r.name))
	return out


func _set_from_opt(prefix: String, getter: Callable) -> void:
	var opt = getter.call()
	if not is_instance_valid(opt) or opt.selected < 0:
		return
	_cmd("%s %s" % [prefix, opt.get_item_text(opt.selected)])


func _cmd_silent(command: String) -> void:
	var me = Globals.get_player_by_id(Network.steam_id)
	if me != null and me.comms_center != null and me.comms_center.current_comms_device != null:
		Network.send(1, me.comms_center.current_comms_device, "RPC_parse_text", [command], Network.CHANNEL.COMMUNICATION)


func _on_setting_bool(pressed: bool, sec: String, key: String) -> void:
	if settings_loading:
		return
	_acmd("!set %s %s %s" % [sec, key, "true" if pressed else "false"])


func _on_setting_num(value: float, sec: String, key: String) -> void:
	if settings_loading:
		return
	_acmd("!set %s %s %d" % [sec, key, int(value)])


func _apply_settings(d: Dictionary) -> void:
	settings_loading = true
	for skey in settings_controls:
		if not d.has(skey):
			continue
		var c = settings_controls[skey]
		if not is_instance_valid(c):
			continue
		var raw := str(d[skey])
		if c is CheckBox:
			c.button_pressed = raw == "true"
		elif c is SpinBox:
			c.value = float(raw.to_int())
	settings_loading = false


# --- Structured data from the host (WJD channel) -----------------------------

func _handle_wjd(raw: String) -> void:
	var parts := raw.split("|", false)
	if parts.size() < 2:
		return
	var d := {}
	for i in range(2, parts.size()):
		var kv := str(parts[i]).split("=", true, 1)
		if kv.size() == 2:
			d[kv[0]] = kv[1]
	match str(parts[1]):
		"stats":
			my_stats = d
			my_is_admin = (str(d.get("role", "")) == "admin")
			if current_tab == "Level":
				_render_level(d)
			if d.has("coins") and str(d["coins"]).is_valid_int():
				_set_coins(int(d["coins"]))
			if d.has("owned"):
				owned_set = {}
				for nm in str(d["owned"]).split(",", false):
					owned_set[str(nm).strip_edges()] = true
				if current_tab == "Colours" and is_instance_valid(shop_action):
					_shop_select(shop_sel)
			if d.has("titles"):
				owned_titles_set = {}
				for nm in str(d["titles"]).split(",", false):
					owned_titles_set[str(nm).strip_edges()] = true
				if current_tab == "Titles" and is_instance_valid(title_action):
					_title_select(title_sel)
			if current_tab == "Inventory":
				_inv_refresh()
			_render_stats(d)
		"settings":
			_apply_settings(d)
		"queue":
			_handle_queue(d)


func _handle_queue(d: Dictionary) -> void:
	queue_last = 0.0
	if not is_instance_valid(queue_banner):
		return
	if str(d.get("in", "false")) == "true":
		queue_banner_label.text = "You're in! Pick a team."
		queue_banner_label.add_theme_color_override("font_color", Color(0.4, 1.0, 0.5))
		queue_banner.visible = true
		queue_hide_t = 4.0
	else:
		var pos := int(d.get("pos", 0))
		var ahead := int(d.get("ahead", 0))
		queue_banner_label.text = "In queue: #%d   (%d ahead)   VIPs skip the line" % [pos, ahead]
		queue_banner_label.add_theme_color_override("font_color", Color.WHITE)
		queue_banner.visible = true
		queue_hide_t = 0.0


# --- Inventory tab -----------------------------------------------------------
# One place to equip/unequip everything the player owns (colours + titles),
# instead of hunting through the shop carousels.

func _base_spec(s: String) -> String:
	# Strip the @speed and |outline modifiers so it matches a shop base spec.
	var out := s
	var at := out.find("@")
	if at != -1:
		out = out.substr(0, at)
	var pipe := out.find("|")
	if pipe != -1:
		out = out.substr(0, pipe)
	return out.strip_edges()


func _spec_swatch(spec: String) -> Color:
	var rx := RegEx.new()
	rx.compile("[0-9a-fA-F]{6}")
	var r := rx.search(spec)
	if r != null:
		return Color("#" + r.get_string())
	return Color(XP_TITLE)


func _inv_section_label(txt: String) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 15)
	l.add_theme_color_override("font_color", Color(GOLD))
	return l


func _inv_flow() -> HFlowContainer:
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", 6)
	f.add_theme_constant_override("v_separation", 6)
	return f


func _inv_note(txt: String) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", Color(XP_MUTED))
	return l


func _inv_chip(label: String, accent: Color, equipped: bool, cb: Callable) -> Button:
	var b := Button.new()
	b.text = ("\u2713 " + label) if equipped else label
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 34)
	b.add_theme_font_size_override("font_size", 13)
	var border: Color = Color(GOLD) if equipped else accent
	var bg := Color(accent.r, accent.g, accent.b, 0.18)
	b.add_theme_stylebox_override("normal", _sb(bg, 8, (2 if equipped else 1), border, 12, 7))
	b.add_theme_stylebox_override("hover", _sb(Color(accent.r, accent.g, accent.b, 0.32), 8, 2, border, 12, 7))
	b.add_theme_stylebox_override("pressed", _sb(bg, 8, 2, border, 12, 7))
	b.add_theme_color_override("font_color", Color(XP_TEXT))
	if equipped:
		b.disabled = true
	else:
		b.pressed.connect(cb)
	return b


func _build_inventory_tab() -> void:
	if not is_instance_valid(content):
		return
	var head := Label.new()
	head.text = "Inventory"
	head.add_theme_font_size_override("font_size", 22)
	head.add_theme_color_override("font_color", Color(XP_TITLE))
	content.add_child(head)
	var sub := Label.new()
	sub.text = "Equip or remove anything you own. Buy more in the Colours and Titles tabs."
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", Color(XP_MUTED))
	content.add_child(sub)

	content.add_child(_inv_section_label("Name colours"))
	var cflow := _inv_flow()
	cflow.add_child(_inv_chip("Default", Color(XP_MUTED), _inv_eq_color == "", _inv_clear_color))
	var any_col := false
	for c in _all_colors():
		var cname: String = str(c[0])
		if not owned_set.has(cname):
			continue
		any_col = true
		var spec: String = str(c[1])
		cflow.add_child(_inv_chip(cname, _spec_swatch(spec), _inv_eq_color == spec, _inv_equip_color.bind(cname, spec)))
	if not any_col:
		cflow.add_child(_inv_note("No colours yet - unlock them by levelling or buy them in Colours."))
	content.add_child(cflow)

	content.add_child(HSeparator.new())

	content.add_child(_inv_section_label("Titles"))
	var tflow := _inv_flow()
	tflow.add_child(_inv_chip("No title", Color(XP_MUTED), _inv_eq_title == "", _inv_clear_title))
	if owned_titles_set.is_empty():
		tflow.add_child(_inv_note("No titles yet - earn them from achievements and levels, or buy them in Titles."))
	else:
		for key in owned_titles_set.keys():
			var disp: String = _title_disp(str(key))
			tflow.add_child(_inv_chip(disp, Color(XP_TITLE), _inv_eq_title == disp, _inv_equip_title.bind(str(key))))
	content.add_child(tflow)


func _inv_refresh() -> void:
	if current_tab == "Inventory" and is_instance_valid(content):
		_clear_content()
		_build_inventory_tab()


func _inv_equip_color(cname: String, spec: String) -> void:
	_cmd_silent("!color %s" % cname)
	_inv_eq_color = spec
	_tip("Equipped %s." % cname)
	_inv_refresh()


func _inv_clear_color() -> void:
	_cmd_silent("!color clear")
	_inv_eq_color = ""
	_tip("Name colour removed.")
	_inv_refresh()


func _inv_equip_title(key: String) -> void:
	_cmd_silent("!title %s" % key)
	_inv_eq_title = _title_disp(key)
	_tip("Equipped [%s]." % _title_disp(key))
	_inv_refresh()


func _inv_clear_title() -> void:
	_cmd_silent("!title clear")
	_inv_eq_title = ""
	_tip("Title removed.")
	_inv_refresh()


func _reward_color(label: String) -> Color:
	# Battle-pass card swatch, tinted by what the reward is.
	var l := label.to_lower()
	if "coins" in l:
		return Color("f2c94c")
	if "animated" in l:
		return Color("c04cf2")
	if "title" in l:
		return Color("6fa8ff")
	if "lime" in l:
		return Color("8bff3f")
	if "cyan" in l:
		return Color("3fe0ff")
	if "crimson" in l:
		return Color("e23f5a")
	if "gold" in l:
		return Color("f2c94c")
	if "emerald" in l:
		return Color("2fd37a")
	return Color(XP_TITLE)


func _apply_level_scroll() -> void:
	# Centre the strip on the player's current progress once it has laid out.
	if is_instance_valid(level_track_scroll):
		level_track_scroll.scroll_horizontal = int(_level_scroll_to)


func _render_level(d: Dictionary) -> void:
	if not is_instance_valid(level_view):
		return
	for c in level_view.get_children():
		c.queue_free()
	var lvl: int = str(d.get("lvl", "1")).to_int()
	var xp: int = str(d.get("xp", "0")).to_int()

	var h := Label.new()
	h.text = "Level %d" % lvl
	h.add_theme_font_size_override("font_size", 30)
	h.add_theme_color_override("font_color", Color(XP_TITLE))
	level_view.add_child(h)

	var cur_base := _xp_total_for(lvl)
	var next_req := _xp_total_for(lvl + 1)
	var into := xp - cur_base
	var span: int = max(1, next_req - cur_base)
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = span
	bar.value = clampi(into, 0, span)
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 20)
	level_view.add_child(bar)
	var sub := Label.new()
	sub.text = "%d / %d XP  —  %d to level %d" % [into, span, max(0, span - into), lvl + 1]
	sub.add_theme_color_override("font_color", Color(XP_MUTED))
	level_view.add_child(sub)

	level_view.add_child(HSeparator.new())
	var th := Label.new()
	th.text = "Battle pass \u2014 level rewards"
	th.add_theme_font_size_override("font_size", 16)
	th.add_theme_color_override("font_color", Color(GOLD))
	level_view.add_child(th)
	var thint := Label.new()
	thint.text = "Scroll sideways to browse. Gold = unlocked."
	thint.add_theme_font_size_override("font_size", 11)
	thint.add_theme_color_override("font_color", Color(XP_MUTED))
	level_view.add_child(thint)

	var hscroll := ScrollContainer.new()
	hscroll.custom_minimum_size = Vector2(0, 168)
	hscroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	var strip := HBoxContainer.new()
	strip.add_theme_constant_override("separation", 8)
	var card_w := 124.0
	var gap := 8.0
	var cur_x := 0.0
	var idx := 0
	for u in LEVEL_TRACK:
		var ul: int = int(u[0])
		var unlocked := lvl >= ul
		var is_next := (not unlocked) and (idx == 0 or lvl >= int(LEVEL_TRACK[idx - 1][0]))
		var border: Color = Color(GOLD) if unlocked else (Color(XP_TITLE) if is_next else Color(XP_BORDER))
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(card_w, 0)
		card.add_theme_stylebox_override("panel", _sb(Color(XP_FIELD), 10, (2 if (unlocked or is_next) else 1), border, 12, 12))
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 6)
		var lvl_lbl := Label.new()
		lvl_lbl.text = "LV %d" % ul
		lvl_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lvl_lbl.add_theme_font_size_override("font_size", 15)
		lvl_lbl.add_theme_color_override("font_color", Color(GOLD) if unlocked else (Color(XP_TITLE) if is_next else Color(XP_MUTED)))
		cv.add_child(lvl_lbl)
		var swrap := CenterContainer.new()
		var sw := ColorRect.new()
		sw.color = _reward_color(str(u[1]))
		if not unlocked:
			sw.color.a = 0.5
		sw.custom_minimum_size = Vector2(30, 30)
		swrap.add_child(sw)
		cv.add_child(swrap)
		var rlbl := Label.new()
		rlbl.text = str(u[1])
		rlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rlbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rlbl.custom_minimum_size = Vector2(card_w - 20, 34)
		rlbl.add_theme_font_size_override("font_size", 12)
		rlbl.add_theme_color_override("font_color", Color(XP_TEXT) if unlocked else Color(XP_MUTED))
		cv.add_child(rlbl)
		var st := Label.new()
		st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		st.add_theme_font_size_override("font_size", 11)
		if unlocked:
			st.text = "\u2713 UNLOCKED"
			st.add_theme_color_override("font_color", Color(0.45, 0.9, 0.55))
		elif is_next:
			st.text = "NEXT"
			st.add_theme_color_override("font_color", Color(XP_TITLE))
		else:
			st.text = "LOCKED"
			st.add_theme_color_override("font_color", Color(XP_MUTED))
		cv.add_child(st)
		card.add_child(cv)
		strip.add_child(card)
		if unlocked or is_next:
			cur_x = (card_w + gap) * idx
		idx += 1
	hscroll.add_child(strip)
	level_view.add_child(hscroll)
	level_track_scroll = hscroll
	_level_scroll_to = maxf(0.0, cur_x - 70.0)
	_apply_level_scroll.call_deferred()


func _render_stats(d: Dictionary) -> void:
	if not is_instance_valid(stats_view):
		return
	for c in stats_view.get_children():
		c.queue_free()
	# Header: name, level, rank
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	var nm := Label.new()
	nm.text = str(d.get("name", "?"))
	nm.add_theme_font_size_override("font_size", 18)
	nm.add_theme_color_override("font_color", Color(XP_TITLE))
	hdr.add_child(nm)
	var rk := Label.new()
	rk.text = "Rank #" + str(d.get("rank", "?"))
	rk.add_theme_font_size_override("font_size", 12)
	rk.add_theme_color_override("font_color", Color(XP_MUTED))
	rk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(rk)
	stats_view.add_child(hdr)
	# Tile grid
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	for pair in [["Kills", "kills"], ["Deaths", "deaths"], ["Assists", "assists"], ["Arrests", "arrests"],
			["Score", "score"], ["Playtime", "time"], ["Fatal Damage", "fatal"],
			["Coins", "coins"], ["Rounds", "rounds"], ["Wins", "wins"], ["MVPs", "mvps"]]:
		grid.add_child(_stat_tile(pair[0], str(d.get(pair[1], "0"))))
	stats_view.add_child(grid)


func _stat_tile(label: String, value: String) -> Control:
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", _sb(Color(XP_FIELD), 3, 1, Color(XP_BORDER), 8, 7))
	box.custom_minimum_size = Vector2(122, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 1)
	var val := Label.new()
	val.text = value
	val.add_theme_font_size_override("font_size", 17)
	val.add_theme_color_override("font_color", Color(XP_TITLE))
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(val)
	var lab := Label.new()
	lab.text = label.to_upper()
	lab.add_theme_font_size_override("font_size", 10)
	lab.add_theme_color_override("font_color", Color(XP_MUTED))
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(lab)
	box.add_child(v)
	return box


func _cmd_give_pid(pid: int) -> void:
	var t := ""
	if is_instance_valid(pl_title):
		t = pl_title.text.strip_edges()
	if t == "":
		_show_output()
		output.text = "[color=#ff6666]Type a title in the box first.[/color]\n"
		return
	_cmd("!givetitle %d %s" % [pid, t])


func _cmd_timeout_pid(pid: int) -> void:
	var m := 5
	if is_instance_valid(pl_mins):
		m = int(pl_mins.value)
	var r := "timed out"
	if is_instance_valid(pl_reason) and pl_reason.text.strip_edges() != "":
		r = pl_reason.text.strip_edges()
	_cmd("!timeout %d %d %s" % [pid, m, r])


func _shop_section(heading: String, items: Array, kind: String) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	var h := Label.new()
	h.text = heading.to_upper()
	h.add_theme_font_size_override("font_size", 12)
	h.add_theme_color_override("font_color", Color(XP_TITLE))
	box.add_child(h)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 96 if items.size() <= 8 else 120)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	for item in items:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		if kind == "color":
			var sw := ColorRect.new()
			sw.custom_minimum_size = Vector2(22, 22)
			sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			if COLOR_HEX.has(item):
				sw.color = Color(str(COLOR_HEX[item]))
			else:
				# Animated entry - show a representative snapshot of its colour.
				sw.color = _anim_color(_anim_spec_for(item))
			row.add_child(sw)
		var nm := Label.new()
		nm.text = item
		nm.custom_minimum_size = Vector2(100, 0)
		nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var spec := ""
		if kind == "color":
			spec = str(COLOR_HEX[item]) if COLOR_HEX.has(item) else _anim_spec_for(item)
			_preview_label(nm, spec)
		row.add_child(nm)
		if kind == "color":
			row.add_child(_mk_btn("Preview", _preview_cos.bind("color", spec, item), 76))
		else:
			row.add_child(_mk_btn("Preview", _preview_cos.bind("title", _title_disp(item), item), 76))
		row.add_child(_mk_btn("Buy", _cmd.bind("!buy %s" % item), 56))
		row.add_child(_mk_btn("Equip", _cmd.bind("!%s %s" % [kind, item]), 60))
		list.add_child(row)
	scroll.add_child(list)
	box.add_child(scroll)
	return box


func _preview_label(lbl: Label, spec: String) -> void:
	if _has_spec(spec):
		lbl.add_theme_color_override("font_color", _anim_color(spec))
		if _is_anim(spec):
			lbl.set_meta("st_spec", spec)
			shop_anim.append(lbl)


func _animate_shop() -> void:
	var live: Array = []
	for node in shop_anim:
		if not is_instance_valid(node):
			continue
		live.append(node)
		var col := _anim_color(str(node.get_meta("st_spec", "")))
		if node is ColorRect:
			node.color = col
		else:
			node.add_theme_color_override("font_color", col)
	shop_anim = live


func _all_colors() -> Array:
	var out: Array = []
	for tier in COLOR_SHOP:
		for pair in tier[1]:
			out.append([str(pair[0]), str(pair[1]), str(tier[0])])
	return out


func _build_color_carousel() -> void:
	var me_name: String = Steam.getFriendPersonaName(Network.steam_id)

	# Big centre preview of the player's name.
	var stage := PanelContainer.new()
	stage.add_theme_stylebox_override("panel", _sb(Color(XP_FIELD), 8, 1, Color(XP_BORDER), 20, 18))
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 8)
	shop_big = Label.new()
	shop_big.text = me_name if me_name != "" else "You"
	var big_ls := LabelSettings.new()
	big_ls.font_size = 34
	shop_big.label_settings = big_ls
	shop_big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sv.add_child(shop_big)
	shop_info = Label.new()
	shop_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shop_info.add_theme_color_override("font_color", Color(XP_MUTED))
	sv.add_child(shop_info)
	var arow := HBoxContainer.new()
	arow.alignment = BoxContainer.ALIGNMENT_CENTER
	arow.add_theme_constant_override("separation", 10)
	arow.add_child(_mk_btn("<", _shop_step.bind(-1), 44))
	shop_action = _mk_btn("Equip", _shop_action_pressed, 150)
	arow.add_child(shop_action)
	arow.add_child(_mk_btn(">", _shop_step.bind(1), 44))
	sv.add_child(arow)
	stage.add_child(sv)
	content.add_child(stage)

	# Horizontal swatch strip.
	var strip_scroll := ScrollContainer.new()
	strip_scroll.custom_minimum_size = Vector2(0, 58)
	strip_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shop_strip = HBoxContainer.new()
	shop_strip.add_theme_constant_override("separation", 6)
	strip_scroll.add_child(shop_strip)
	content.add_child(strip_scroll)

	# Animation-speed control for the player's own name colour.
	my_color_speed = float(_spec_parts(_color_for(Network.steam_id)).get("speed", 1.0))
	var speed_row := HBoxContainer.new()
	speed_row.add_theme_constant_override("separation", 8)
	var slab := Label.new()
	slab.text = "Anim speed"
	slab.add_theme_color_override("font_color", Color(XP_MUTED))
	speed_row.add_child(slab)
	var slider := HSlider.new()
	slider.min_value = 0.25
	slider.max_value = 4.0
	slider.step = 0.25
	slider.value = clampf(my_color_speed, 0.25, 4.0)
	slider.custom_minimum_size = Vector2(170, 0)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(_on_shop_speed_preview)
	slider.drag_ended.connect(_on_shop_speed_commit)
	shop_speed_slider = slider
	speed_row.add_child(slider)
	shop_speed_label = Label.new()
	shop_speed_label.text = "%.2fx" % my_color_speed
	shop_speed_label.custom_minimum_size = Vector2(52, 0)
	speed_row.add_child(shop_speed_label)
	speed_row.add_child(_mk_btn("Reset", _on_shop_speed_reset, 62))
	content.add_child(speed_row)

	shop_swatches = []
	var all := _all_colors()
	for i in range(all.size()):
		var spec: String = all[i][1]
		var frame := PanelContainer.new()
		frame.add_theme_stylebox_override("panel", _sb(Color(0, 0, 0, 0), 5, 3, Color(0, 0, 0, 0), 2, 2))
		var sw := ColorRect.new()
		sw.custom_minimum_size = Vector2(42, 42)
		sw.color = _anim_color(spec)
		sw.mouse_filter = Control.MOUSE_FILTER_STOP
		var idx := i
		sw.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _shop_select(idx))
		if _is_anim(spec):
			sw.set_meta("st_spec", spec)
			shop_anim.append(sw)
		frame.add_child(sw)
		shop_strip.add_child(frame)
		shop_swatches.append(frame)

	shop_sel = clampi(shop_sel, 0, maxi(0, all.size() - 1))
	_shop_select(shop_sel)

	# Always shown; greyed out and disabled for players below VIP++.
	_build_custom_section()


func _my_vip_tier() -> int:
	if _am_admin():
		return 3
	return int(_entry_for(Network.steam_id).get("vt", 0))


func _build_custom_section() -> void:
	var locked := _my_vip_tier() < 3
	content.add_child(HSeparator.new())
	var hdr := Label.new()
	hdr.text = "VIP++ Custom" + ("  —  locked" if locked else "")
	hdr.add_theme_color_override("font_color", Color(XP_MUTED) if locked else Color(GOLD))
	hdr.add_theme_font_size_override("font_size", 16)
	content.add_child(hdr)
	if locked:
		var note := Label.new()
		note.text = "Unlock custom tags and fully custom colours, animations and outlines with VIP++."
		note.add_theme_color_override("font_color", Color(XP_MUTED))
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.custom_minimum_size = Vector2(520, 0)
		content.add_child(note)

	# Custom tag.
	var trow := HBoxContainer.new()
	trow.add_theme_constant_override("separation", 8)
	var tl := Label.new()
	tl.text = "Tag"
	tl.custom_minimum_size = Vector2(60, 0)
	trow.add_child(tl)
	custom_tag_field = _mk_field("your custom tag (max 20)", 210)
	trow.add_child(custom_tag_field)
	trow.add_child(_mk_btn("Set tag", _apply_custom_tag, 78))
	trow.add_child(_mk_btn("Clear", func(): _cmd_silent("!tag clear"); _tip("Tag cleared."), 58))
	content.add_child(trow)

	# Colour style.
	var tyrow := HBoxContainer.new()
	tyrow.add_theme_constant_override("separation", 8)
	var tyl := Label.new()
	tyl.text = "Style"
	tyl.custom_minimum_size = Vector2(60, 0)
	tyrow.add_child(tyl)
	custom_type_opt = OptionButton.new()
	custom_type_opt.add_item("Solid")
	custom_type_opt.add_item("Rainbow")
	custom_type_opt.add_item("Cycle")
	custom_type_opt.add_item("Strobe")
	custom_type_opt.custom_minimum_size = Vector2(150, 0)
	custom_type_opt.item_selected.connect(_on_custom_type)
	tyrow.add_child(custom_type_opt)
	custom_glow = CheckBox.new()
	custom_glow.text = "Glow"
	tyrow.add_child(custom_glow)
	custom_fast = CheckBox.new()
	custom_fast.text = "Fast"
	tyrow.add_child(custom_fast)
	content.add_child(tyrow)

	# Colour pickers.
	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 8)
	var cl := Label.new()
	cl.text = "Colours"
	cl.custom_minimum_size = Vector2(60, 0)
	crow.add_child(cl)
	custom_c1 = ColorPickerButton.new()
	custom_c1.color = Color(1, 0.5, 0.1)
	custom_c1.edit_alpha = false
	custom_c1.custom_minimum_size = Vector2(68, 28)
	crow.add_child(custom_c1)
	custom_c2 = ColorPickerButton.new()
	custom_c2.color = Color(0.2, 0.4, 1)
	custom_c2.edit_alpha = false
	custom_c2.custom_minimum_size = Vector2(68, 28)
	crow.add_child(custom_c2)
	custom_c3_on = CheckBox.new()
	custom_c3_on.text = "3rd"
	crow.add_child(custom_c3_on)
	custom_c3 = ColorPickerButton.new()
	custom_c3.color = Color(0.2, 1, 0.4)
	custom_c3.edit_alpha = false
	custom_c3.custom_minimum_size = Vector2(68, 28)
	crow.add_child(custom_c3)
	content.add_child(crow)

	# Outline.
	var orow := HBoxContainer.new()
	orow.add_theme_constant_override("separation", 8)
	custom_outline_on = CheckBox.new()
	custom_outline_on.text = "Outline"
	orow.add_child(custom_outline_on)
	custom_outline_size = SpinBox.new()
	custom_outline_size.min_value = 0
	custom_outline_size.max_value = 12
	custom_outline_size.value = 4
	custom_outline_size.custom_minimum_size = Vector2(68, 0)
	orow.add_child(custom_outline_size)
	custom_outline_col = ColorPickerButton.new()
	custom_outline_col.color = Color.BLACK
	custom_outline_col.edit_alpha = false
	custom_outline_col.custom_minimum_size = Vector2(68, 28)
	orow.add_child(custom_outline_col)
	content.add_child(orow)

	var arow := HBoxContainer.new()
	arow.add_theme_constant_override("separation", 8)
	arow.add_child(_mk_btn("Preview", _preview_custom_color, 88))
	arow.add_child(_mk_btn("Apply colour", _apply_custom_color, 118))
	arow.add_child(_mk_btn("Clear", func(): _cmd_silent("!customcolor clear"); _tip("Custom colour cleared."), 58))
	content.add_child(arow)

	if locked:
		for c in [custom_tag_field, custom_type_opt, custom_glow, custom_fast, custom_c1,
				custom_c2, custom_c3, custom_c3_on, custom_outline_on, custom_outline_size, custom_outline_col]:
			if is_instance_valid(c):
				if c is LineEdit or c is SpinBox:
					c.editable = false
				else:
					c.disabled = true
		for b in (trow.get_children() + arow.get_children()):
			if b is Button:
				b.disabled = true

	_on_custom_type(0)


func _on_custom_type(idx: int) -> void:
	var multi := idx == 2 or idx == 3
	if is_instance_valid(custom_c1):
		custom_c1.visible = idx != 1
	if is_instance_valid(custom_c2):
		custom_c2.visible = multi
	if is_instance_valid(custom_c3_on):
		custom_c3_on.visible = multi
	if is_instance_valid(custom_c3):
		custom_c3.visible = multi
	if is_instance_valid(custom_fast):
		custom_fast.disabled = (idx == 0)


func _build_custom_spec() -> String:
	var t: int = custom_type_opt.selected
	var base := ""
	if t == 0:
		base = custom_c1.color.to_html(false)
	elif t == 1:
		base = "rainbow"
	else:
		var kind := "cycle:" if t == 2 else "strobe:"
		var cols: Array = [custom_c1.color.to_html(false), custom_c2.color.to_html(false)]
		if custom_c3_on.button_pressed:
			cols.append(custom_c3.color.to_html(false))
		base = kind + ",".join(PackedStringArray(cols))
	var spec := base
	if t != 0 and custom_fast.button_pressed:
		spec += ":fast"
	if custom_glow.button_pressed:
		spec = "glow " + spec
	if custom_outline_on.button_pressed:
		spec += "|o%d,%s" % [int(custom_outline_size.value), custom_outline_col.color.to_html(false)]
	return spec


func _preview_custom_color() -> void:
	if not is_instance_valid(shop_big):
		return
	var spec := _with_speed(_build_custom_spec())
	shop_big.set_meta("st_spec", spec)
	_tint_label(shop_big, spec)


func _apply_custom_color() -> void:
	_cmd_silent("!customcolor %s" % _build_custom_spec())
	_preview_custom_color()
	_tip("Custom colour applied.")


func _apply_custom_tag() -> void:
	var t: String = custom_tag_field.text.strip_edges() if is_instance_valid(custom_tag_field) else ""
	if t == "":
		_tip("Type a tag first.")
		return
	_cmd_silent("!tag %s" % t)
	_tip("Tag set.")


func _shop_step(dir: int) -> void:
	var n := _all_colors().size()
	if n == 0:
		return
	_shop_select((shop_sel + dir + n) % n)


func _shop_select(idx: int) -> void:
	var all := _all_colors()
	if all.is_empty() or not is_instance_valid(shop_big):
		return
	shop_sel = clampi(idx, 0, all.size() - 1)
	var c: Array = all[shop_sel]
	var cname: String = c[0]
	var spec: String = c[1]
	# Live preview (full outline/glow via label_settings; animated in _process).
	# Carry the player's chosen speed into the preview so it matches their name.
	var pspec := _with_speed(spec)
	shop_big.set_meta("st_spec", pspec)
	_tint_label(shop_big, pspec)
	var owned: bool = owned_set.has(cname)
	var equipped: bool = _color_for(Network.steam_id) == spec
	var state := "equipped" if equipped else ("owned" if owned else "locked")
	shop_info.text = "%s  -  %s tier  (%s)" % [cname, str(c[2]).to_lower(), state]
	if equipped:
		shop_action.text = "Equipped"
		shop_action.disabled = true
	elif owned:
		shop_action.text = "Equip"
		shop_action.disabled = false
	else:
		shop_action.text = "Buy"
		shop_action.disabled = false
	# Highlight the selected swatch.
	for i in range(shop_swatches.size()):
		var fr = shop_swatches[i]
		if is_instance_valid(fr):
			var on := i == shop_sel
			fr.add_theme_stylebox_override("panel", _sb(Color(0, 0, 0, 0), 5, 3 if on else 0, Color(XP_TITLE) if on else Color(0, 0, 0, 0), 2, 2))
	# Keep the selected swatch in view.
	var strip_scroll = shop_strip.get_parent()
	if strip_scroll is ScrollContainer and shop_sel < shop_swatches.size():
		var fr = shop_swatches[shop_sel]
		if is_instance_valid(fr):
			strip_scroll.ensure_control_visible(fr)


func _with_speed(spec: String) -> String:
	if my_color_speed != 1.0 and _is_anim(spec):
		return spec + "@%.3f" % my_color_speed
	return spec


func _on_shop_speed_preview(v: float) -> void:
	my_color_speed = v
	if is_instance_valid(shop_speed_label):
		shop_speed_label.text = "%.2fx" % v
	# Re-apply the preview spec so the big name animates at the new rate at once.
	if is_instance_valid(shop_big):
		_shop_select(shop_sel)


func _on_shop_speed_commit(_changed: bool) -> void:
	_cmd_silent("!colorspeed %.2f" % my_color_speed)
	_tip("Name colour speed set to %.2fx." % my_color_speed)


func _on_shop_speed_reset() -> void:
	if is_instance_valid(shop_speed_slider):
		shop_speed_slider.value = 1.0  # fires value_changed -> preview update
	my_color_speed = 1.0
	_cmd_silent("!colorspeed 1")
	_tip("Name colour speed reset to normal.")


func _shop_action_pressed() -> void:
	var all := _all_colors()
	if all.is_empty():
		return
	var cname: String = all[shop_sel][0]
	if owned_set.has(cname):
		_cmd_silent("!color %s" % cname)
		_tip("Equipped %s." % cname)
	else:
		_cmd("!buy %s" % cname)
	# Refresh ownership shortly after (host applies, then we re-poll).
	if Network.lobby_id != 0:
		_cmd_silent("!wjdata stats")


func _title_clear() -> void:
	_cmd_silent("!title clear")
	_tip("Title cleared.")
	if Network.lobby_id != 0:
		_cmd_silent("!wjdata stats")


func _build_titles_carousel() -> void:
	var me_name: String = Steam.getFriendPersonaName(Network.steam_id)

	var stage := PanelContainer.new()
	stage.add_theme_stylebox_override("panel", _sb(Color(XP_FIELD), 8, 1, Color(XP_BORDER), 20, 18))
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 8)
	title_big = Label.new()
	var big_ls := LabelSettings.new()
	big_ls.font_size = 28
	big_ls.font_color = Color(XP_TITLE)
	title_big.label_settings = big_ls
	title_big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sv.add_child(title_big)
	title_info = Label.new()
	title_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_info.add_theme_color_override("font_color", Color(XP_MUTED))
	sv.add_child(title_info)
	var arow := HBoxContainer.new()
	arow.alignment = BoxContainer.ALIGNMENT_CENTER
	arow.add_theme_constant_override("separation", 10)
	arow.add_child(_mk_btn("<", _title_step.bind(-1), 44))
	title_action = _mk_btn("Equip", _title_action_pressed, 150)
	arow.add_child(title_action)
	arow.add_child(_mk_btn(">", _title_step.bind(1), 44))
	sv.add_child(arow)
	var clear_row := HBoxContainer.new()
	clear_row.alignment = BoxContainer.ALIGNMENT_CENTER
	clear_row.add_child(_mk_btn("Wear no title", _title_clear, 150))
	sv.add_child(clear_row)
	stage.add_child(sv)
	content.add_child(stage)

	var strip_scroll := ScrollContainer.new()
	strip_scroll.custom_minimum_size = Vector2(0, 50)
	strip_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	title_strip = HBoxContainer.new()
	title_strip.add_theme_constant_override("separation", 6)
	strip_scroll.add_child(title_strip)
	content.add_child(strip_scroll)

	var note := Label.new()
	note.text = "Earned titles (from achievements and levels) also appear here once unlocked."
	note.add_theme_color_override("font_color", Color(XP_MUTED))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(520, 0)
	content.add_child(note)

	title_chips = []
	for i in range(TITLE_SHOP.size()):
		var nm: String = str(TITLE_SHOP[i][0])
		var chip := Button.new()
		chip.text = _title_disp(nm)
		chip.custom_minimum_size = Vector2(0, 38)
		var idx := i
		chip.pressed.connect(func(): _title_select(idx))
		title_strip.add_child(chip)
		title_chips.append(chip)

	title_sel = clampi(title_sel, 0, maxi(0, TITLE_SHOP.size() - 1))
	_title_select(title_sel)


func _title_select(idx: int) -> void:
	if TITLE_SHOP.is_empty() or not is_instance_valid(title_big):
		return
	title_sel = clampi(idx, 0, TITLE_SHOP.size() - 1)
	var nm: String = str(TITLE_SHOP[title_sel][0])
	var kind: String = str(TITLE_SHOP[title_sel][1])
	var disp: String = _title_disp(nm)
	var me_name: String = Steam.getFriendPersonaName(Network.steam_id)
	title_big.text = "[%s] %s" % [disp, me_name if me_name != "" else "You"]
	var owned: bool = owned_titles_set.has(nm)
	var equipped: bool = _title_for(Network.steam_id) == disp
	if equipped:
		title_info.text = "%s  -  equipped" % disp
		title_action.text = "Equipped"
		title_action.disabled = true
	elif owned:
		title_info.text = "%s  -  owned" % disp
		title_action.text = "Equip"
		title_action.disabled = false
	elif kind == "vip":
		title_info.text = "%s  -  VIP exclusive" % disp
		title_action.text = "VIP only"
		title_action.disabled = true
	else:
		title_info.text = "%s  -  buy with coins" % disp
		title_action.text = "Buy"
		title_action.disabled = false
	for i in range(title_chips.size()):
		var ch = title_chips[i]
		if is_instance_valid(ch):
			if i == title_sel:
				ch.add_theme_stylebox_override("normal", tab_active_sb)
				ch.add_theme_color_override("font_color", Color.WHITE)
			else:
				ch.remove_theme_stylebox_override("normal")
				ch.remove_theme_color_override("font_color")
	var sp = title_strip.get_parent()
	if sp is ScrollContainer and title_sel < title_chips.size():
		var ch2 = title_chips[title_sel]
		if is_instance_valid(ch2):
			sp.ensure_control_visible(ch2)


func _title_step(dir: int) -> void:
	var n := TITLE_SHOP.size()
	if n == 0:
		return
	_title_select((title_sel + dir + n) % n)


func _title_action_pressed() -> void:
	var nm: String = str(TITLE_SHOP[title_sel][0])
	if owned_titles_set.has(nm):
		_cmd_silent("!title %s" % nm)
		_tip("Equipped [%s]." % _title_disp(nm))
	else:
		_cmd("!buy %s" % nm)
	if Network.lobby_id != 0:
		_cmd_silent("!wjdata stats")


func _anim_spec_for(name: String) -> String:
	# Mirror of the host's ANIM_COLORS (for the preview swatch only).
	match name:
		"rainbow": return "rainbow"
		"fire": return "cycle:f44336,ff9800,ffeb3b"
		"toxic": return "cycle:4caf50,cddc39,00e676"
		"police": return "cycle:2196f3,ffffff,f44336"
		"ice": return "cycle:00bcd4,ffffff,2196f3"
		"candy": return "cycle:ec407a,e040fb,ab47bc"
		"ghostly": return "cycle:9aa0aa,ffffff,5c6bc0"
	return ""


# --- Sending commands and capturing replies -----------------------------------

func _cmd(command: String) -> void:
	var me = Globals.get_player_by_id(Network.steam_id)
	if me == null or me.comms_center == null or me.comms_center.current_comms_device == null:
		_show_output()
		output.text = "[color=#ff6666]Can't send right now (no active comms device).[/color]\n"
		return
	if is_instance_valid(output):
		output.text = ""
	capturing = true
	capture_until = Time.get_ticks_msec() / 1000.0 + 2.5
	Network.send(1, me.comms_center.current_comms_device, "RPC_parse_text", [command], Network.CHANNEL.COMMUNICATION)


func _cmd_bet(command: String, suffix: String) -> void:
	var amt := "50"
	if is_instance_valid(amount_field) and amount_field.text.strip_edges().is_valid_int():
		amt = amount_field.text.strip_edges()
	_cmd(("%s %s %s" % [command, amt, suffix]).strip_edges())


func _cmd_field(prefix: String, getter: Callable) -> void:
	var field = getter.call()
	var v := ""
	if is_instance_valid(field):
		v = field.text.strip_edges()
	if v == "":
		_show_output()
		output.text = "[color=#ff6666]Enter a value first.[/color]\n"
		return
	_cmd("%s %s" % [prefix, v])


func _cmd_two(prefix: String, g1: Callable, g2: Callable) -> void:
	var f1 = g1.call()
	var f2 = g2.call()
	var a := ""
	var b := ""
	if is_instance_valid(f1):
		a = f1.text.strip_edges()
	if is_instance_valid(f2):
		b = f2.text.strip_edges()
	if a == "" or b == "":
		_show_output()
		output.text = "[color=#ff6666]Enter both a player and a title.[/color]\n"
		return
	_cmd("%s %s %s" % [prefix, a, b])


func _cmd_three(prefix: String, g1: Callable, g2: Callable, g3: Callable) -> void:
	var f1 = g1.call()
	var f2 = g2.call()
	var f3 = g3.call()
	var a: String = f1.text.strip_edges() if is_instance_valid(f1) else ""
	var b: String = f2.text.strip_edges() if is_instance_valid(f2) else ""
	var c: String = f3.text.strip_edges() if is_instance_valid(f3) else ""
	if a == "" or b == "" or c == "":
		_show_output()
		output.text = "[color=#ff6666]Fill in section, key and value.[/color]\n"
		return
	_cmd("%s %s %s %s" % [prefix, a, b, c])


func _show_output() -> void:
	if is_instance_valid(output_box):
		var was := output_box.visible
		output_box.visible = true
		if not was:
			output_box.modulate.a = 0.0
			var tw := output_box.create_tween()
			tw.tween_property(output_box, "modulate:a", 1.0, 0.15)


func _hide_output() -> void:
	if is_instance_valid(output_box):
		output_box.visible = false
	if is_instance_valid(output):
		output.text = ""


func _out_line(bb: String) -> void:
	if capture_to_admin and is_instance_valid(admin_out):
		admin_out.text += bb + "\n"
		return
	if is_instance_valid(output):
		_show_output()
		output.text += bb + "\n"


# --- Data from the host -------------------------------------------------------

func _pull_cosmetics() -> void:
	if Network.lobby_id == 0:
		cosmetics = {}
		return
	var raw: String = Steam.getLobbyData(Network.lobby_id, "st_cosmetics")
	if raw == "":
		cosmetics = {}
		return
	var parsed = JSON.parse_string(raw)
	cosmetics = parsed if parsed is Dictionary else {}


func _register_anim_line(rt, raw: String) -> void:
	# Only chat lines ("Name : message") carry a sender colour worth animating.
	var m := _rx_chat.search(raw)
	if m == null:
		return
	var id: int = name_to_id.get(m.get_string(1), 0)
	if id == 0:
		return
	if not _is_anim(_color_for(id)):
		return
	rt.set_meta("st_raw", raw)
	_anim_lines.append(rt)


func _tick_anim_lines() -> void:
	if _anim_lines.is_empty():
		return
	var keep: Array = []
	for rt in _anim_lines:
		if not is_instance_valid(rt):
			continue
		# Re-run the same formatter; _anim_color() reads the live clock, so the
		# name steps through its colours each frame until the line fades out.
		rt.text = _prettify(str(rt.get_meta("st_raw", "")))
		keep.append(rt)
	_anim_lines = keep


func _refresh_name_map() -> void:
	name_to_id.clear()
	var lobby: int = Network.lobby_id
	if lobby == 0:
		return
	for i in Steam.getNumLobbyMembers(lobby):
		var mid: int = Steam.getLobbyMemberByIndex(lobby, i)
		name_to_id[Steam.getFriendPersonaName(mid)] = mid


func _entry_for(id: int) -> Dictionary:
	var e = cosmetics.get(str(id), {})
	return e if e is Dictionary else {}


func _level_for(id: int) -> int:
	return int(_entry_for(id).get("lvl", 0))


func _xp_total_for(level: int) -> int:
	# Mirror of the host curve: cumulative XP to reach a level.
	if level <= 1:
		return 0
	return 50 * (level - 1) * level


func _color_for(id: int) -> String:
	if id == Network.steam_id and preview_color != "" and preview_until > 0.0:
		return preview_color
	return str(_entry_for(id).get("c", ""))


func _title_for(id: int) -> String:
	if id == Network.steam_id and preview_title != "" and preview_until > 0.0:
		return preview_title
	return str(_entry_for(id).get("t", ""))


func _role_for(id: int) -> String:
	return str(_entry_for(id).get("r", ""))


func _vip_for(id: int) -> bool:
	return int(_entry_for(id).get("v", 0)) == 1


func _am_admin() -> bool:
	# Trust the direct stats whisper first (reliable), fall back to the cosmetics
	# blob. Either being true means the host has confirmed us as an admin.
	return my_is_admin or _role_for(Network.steam_id) == "Admin"


func _update_admin_tab() -> void:
	# Admin is now a standalone F7 window; keep its player list fresh while open.
	if admin_open and admin_section == "Players":
		_admin_refresh_players()
	return
	if not tab_buttons.has("Admin") or not is_instance_valid(tab_buttons["Admin"]):
		return
	var adm := _am_admin()
	tab_buttons["Admin"].visible = adm
	if not adm and current_tab == "Admin":
		_show_tab("Stats")


# --- Lobby badges -------------------------------------------------------------

var _wj_joining := false
var _wj_join_btn: Button = null

func _on_node_added(n: Node) -> void:
	if n is PlayerBadge:
		badges.append(n)
	elif n is MainMenu:
		_inject_join_button.call_deferred(n)
	elif "target_human" in n and "all_securtiy_camera_badges" in n:
		_wj_wrap_spectator_row.call_deferred(n)
	elif "scenario_list" in n and "kit_list" in n:
		_wj_inject_vip_scenario.call_deferred(n)


# The base game's VIP mode has no briefing scenario, so the server borrows one. We
# add a proper VIP scenario to the local scenario list; the server points the bandit
# briefing at "wjvip_bandit" so Zelenomash get fitting text instead of hostage lines.
func _wj_inject_vip_scenario(gm) -> void:
	if not is_instance_valid(gm) or not ("scenario_list" in gm):
		return
	if gm.scenario_list.has("wjvip_bandit"):
		return
	var sc_script = load("res://levels/gamemodes/scenarios/scenario.gd")
	if sc_script == null:
		return
	var sc = sc_script.new()
	sc.name = "ZELENOMASH"
	sc.color = Color(0.85, 0.22, 0.22)
	sc.desc_lines = [
		"Get your VIP to the extraction in one piece.",
		"Answer the phones to call in reinforcements and push to the next point.",
		"If the VIP goes down, the job's over - keep him alive.",
	]
	gm.scenario_list["wjvip_bandit"] = sc


# --- Big-lobby spectator row (ported from UHM / MorePlayers) -------------------
# The spectator "pick a player" badge row is a bare HBox that runs off-screen in
# big lobbies. Wrap it in a full-width horizontal ScrollContainer (wheel scrolls
# it) with edge arrows when there are badges off-screen.
func _wj_wrap_spectator_row(nav) -> void:
	if not _is_wj_server():
		return
	if not is_instance_valid(nav) or not ("human_selection_hbox" in nav):
		return
	var hbox: Control = nav.human_selection_hbox
	if not is_instance_valid(hbox) or not hbox.is_inside_tree() or hbox.get_parent() is MarginContainer:
		return
	var parent := hbox.get_parent()
	var top_pad := 48.0
	var side_margin := 48.0

	var scroll := ScrollContainer.new()
	scroll.name = "wj_spectator_scroll"
	scroll.z_index = hbox.z_index
	scroll.theme = hbox.theme
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.anchor_left = 0.0
	scroll.anchor_right = 1.0
	scroll.anchor_top = hbox.anchor_top
	scroll.anchor_bottom = hbox.anchor_bottom
	scroll.offset_left = side_margin
	scroll.offset_right = -side_margin
	scroll.offset_top = hbox.offset_top - top_pad
	scroll.offset_bottom = hbox.offset_bottom
	scroll.grow_vertical = hbox.grow_vertical

	var margin := MarginContainer.new()
	margin.name = "wj_spectator_margin"
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.mouse_filter = Control.MOUSE_FILTER_PASS
	margin.add_theme_constant_override("margin_top", int(top_pad))

	var index := hbox.get_index()
	parent.remove_child(hbox)
	parent.add_child(scroll)
	parent.move_child(scroll, index)
	scroll.add_child(margin)
	margin.add_child(hbox)
	hbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hbox.size_flags_vertical = Control.SIZE_SHRINK_END

	var step := 120.0
	scroll.gui_input.connect(func(event: InputEvent) -> void:
		var mb := event as InputEventMouseButton
		if mb and mb.pressed:
			var d := 0.0
			if mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT]:
				d = -step
			elif mb.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT]:
				d = step
			if d != 0.0:
				scroll.scroll_horizontal += int(d)
				scroll.accept_event()
	)

	var arrows: Array = []
	for side in [-1, 1]:
		var arrow := Label.new()
		arrow.text = "\u25C0" if side < 0 else "\u25B6"
		arrow.theme = hbox.theme
		arrow.add_theme_font_size_override("font_size", 28)
		arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		arrow.z_index = hbox.z_index + 1
		arrow.anchor_left = 0.0 if side < 0 else 1.0
		arrow.anchor_right = arrow.anchor_left
		arrow.anchor_top = scroll.anchor_top
		arrow.anchor_bottom = scroll.anchor_bottom
		arrow.offset_left = 8.0 if side < 0 else -side_margin + 8.0
		arrow.offset_right = arrow.offset_left + side_margin - 16.0
		arrow.offset_top = hbox.offset_top
		arrow.offset_bottom = hbox.offset_bottom
		arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		arrow.visible = false
		parent.add_child(arrow)
		arrows.append(arrow)

	var update_arrows := func() -> void:
		var bar := scroll.get_h_scroll_bar()
		var overflow: bool = bar.max_value - bar.page > 1.0
		arrows[0].visible = overflow and scroll.scroll_horizontal > 0
		arrows[1].visible = overflow and scroll.scroll_horizontal < int(bar.max_value - bar.page) - 1
	scroll.get_h_scroll_bar().changed.connect(update_arrows)
	scroll.get_h_scroll_bar().value_changed.connect(func(_v: float) -> void: update_arrows.call())


# --- Easy-join menu button ----------------------------------------------------
# Overlays a "Join Wee Johns" button on the main menu. Clicking it asks Steam
# for lobbies tagged wjserver=1 (set by the host mod) and joins the first one.

func _inject_join_button(menu) -> void:
	if not is_instance_valid(menu):
		return
	if menu.has_meta("wj_join_btn"):
		return
	menu.set_meta("wj_join_btn", true)
	var btn := Button.new()
	btn.name = "WJJoinButton"
	btn.text = "  \u25B6  JOIN WEE JOHNS  "
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 17)
	btn.add_theme_color_override("font_color", Color("eaffea"))
	btn.add_theme_color_override("font_hover_color", Color("ffffff"))
	btn.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	btn.offset_left = -130
	btn.offset_right = 130
	btn.offset_top = -96
	btn.offset_bottom = -54
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("1f7a3f")
	sb.set_corner_radius_all(8)
	sb.set_border_width_all(2)
	sb.border_color = Color("3fd36b")
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	btn.add_theme_stylebox_override("normal", sb)
	var sbh: StyleBoxFlat = sb.duplicate()
	sbh.bg_color = Color("2a9a52")
	btn.add_theme_stylebox_override("hover", sbh)
	var sbp: StyleBoxFlat = sb.duplicate()
	sbp.bg_color = Color("18632f")
	btn.add_theme_stylebox_override("pressed", sbp)
	btn.pressed.connect(_wj_quick_join)
	menu.add_child(btn)
	_wj_join_btn = btn


func _wj_set_join_text(txt: String, reset_after: float) -> void:
	if not is_instance_valid(_wj_join_btn):
		return
	_wj_join_btn.text = txt
	if reset_after > 0.0:
		await get_tree().create_timer(reset_after).timeout
		if is_instance_valid(_wj_join_btn):
			_wj_join_btn.text = "  \u25B6  JOIN WEE JOHNS  "


func _wj_quick_join() -> void:
	if Network.lobby_id != 0:
		_wj_set_join_text("Already connected", 3.0)
		return
	if _wj_joining:
		return
	_wj_joining = true
	if not Steam.lobby_match_list.is_connected(_wj_on_lobby_list):
		Steam.lobby_match_list.connect(_wj_on_lobby_list)
	_wj_set_join_text("Searching\u2026", 0.0)
	Steam.addRequestLobbyListStringFilter("wjserver", "1", Steam.LOBBY_COMPARISON_EQUAL)
	Steam.addRequestLobbyListDistanceFilter(Steam.LOBBY_DISTANCE_FILTER_WORLDWIDE)
	Steam.requestLobbyList()
	await get_tree().create_timer(6.0).timeout
	if _wj_joining:
		_wj_joining = false
		if Steam.lobby_match_list.is_connected(_wj_on_lobby_list):
			Steam.lobby_match_list.disconnect(_wj_on_lobby_list)
		_wj_set_join_text("No server found \u2014 retry", 4.0)


func _wj_on_lobby_list(lobbies: Array) -> void:
	if not _wj_joining:
		return
	_wj_joining = false
	if Steam.lobby_match_list.is_connected(_wj_on_lobby_list):
		Steam.lobby_match_list.disconnect(_wj_on_lobby_list)
	var target := 0
	for l in lobbies:
		var lid := int(l)
		if Steam.getLobbyData(lid, "wjserver") == "1":
			target = lid
			break
	if target == 0:
		_wj_set_join_text("Server offline \u2014 try later", 4.0)
		return
	_wj_set_join_text("Joining\u2026", 0.0)
	Network.join_lobby(target)


func _style_badges() -> void:
	var live: Array = []
	for b in badges:
		if not is_instance_valid(b):
			continue
		live.append(b)
		var id: int = b.attached_player_id
		if id == 0 or b.displayname_label == null:
			continue
		var base: String = Steam.getFriendPersonaName(id)
		var title := _title_for(id)
		var named: String = ("[%s] %s" % [title, base]) if title != "" else base
		var lvl := _level_for(id)
		b.displayname_label.text = ("[%d] %s" % [lvl, named]) if lvl > 0 else named
		var spec := _color_for(id)
		if _has_spec(spec):
			b.displayname_label.add_theme_color_override("font_color", _anim_color(spec))
		else:
			b.displayname_label.remove_theme_color_override("font_color")
	badges = live


# --- In-world hover nametags --------------------------------------------------
# When you look at a player the game shows human.following_dynamic_label (a
# DynamicLabel). We tint its name Label to the player's colour and add a small
# subtitle Label under it for their title / role (e.g. Admin).

func _style_nametags() -> void:
	for h in Globals.get_all_humans():
		if not is_instance_valid(h):
			continue
		var id: int = h.id
		if id == 0:
			continue
		var dl = h.following_dynamic_label
		if dl == null:
			continue
		var lbl = dl.label
		if lbl == null:
			continue
		_tint_label(lbl, _color_for(id))
		_update_subtitle(dl, lbl, id)


func _tint_label(lbl, spec: String) -> void:
	if _has_spec(spec):
		var col := _anim_color(spec)
		var p := _spec_parts(spec)
		if lbl.label_settings != null:
			if not lbl.has_meta("st_ls"):
				var dup = lbl.label_settings.duplicate()
				lbl.set_meta("st_orig_color", dup.font_color)
				lbl.set_meta("st_orig_outline", dup.outline_size)
				lbl.set_meta("st_orig_ocolor", dup.outline_color)
				lbl.label_settings = dup
				lbl.set_meta("st_ls", true)
			var ls = lbl.label_settings
			ls.font_color = col
			# Explicit custom outline (VIP++) wins; otherwise outline by tier:
			# flat = none, animated = subtle, legendary/glow = pulsing glow.
			var osz: int = int(p.get("o_size", -1))
			if osz >= 0:
				ls.outline_size = osz
				var oc: Color = p.get("o_color", Color.BLACK)
				if bool(p["glow"]):
					var pulse := 0.55 + 0.45 * sin(Time.get_ticks_msec() / 1000.0 * 6.0)
					ls.outline_color = Color(oc.r, oc.g, oc.b, pulse)
				else:
					ls.outline_color = oc
			elif bool(p["glow"]):
				var pulse2 := 0.55 + 0.45 * sin(Time.get_ticks_msec() / 1000.0 * 6.0)
				ls.outline_size = 9
				ls.outline_color = Color(col.r, col.g, col.b, pulse2)
			elif _is_anim(spec):
				ls.outline_size = 5
				ls.outline_color = Color(0, 0, 0, 0.9)
			else:
				ls.outline_size = 0
		else:
			lbl.add_theme_color_override("font_color", col)
	else:
		if lbl.has_meta("st_ls") and lbl.label_settings != null:
			lbl.label_settings.font_color = lbl.get_meta("st_orig_color", Color.WHITE)
			lbl.label_settings.outline_size = int(lbl.get_meta("st_orig_outline", 0))
			lbl.label_settings.outline_color = lbl.get_meta("st_orig_ocolor", Color.BLACK)
		lbl.remove_theme_color_override("font_color")


func _update_subtitle(dl, name_lbl, id: int) -> void:
	var role := _role_for(id)
	var title := _title_for(id)
	var vip := _vip_for(id)
	var info = dl.info
	if info == null:
		return
	var sub = dl.get_meta("st_sub") if dl.has_meta("st_sub") else null
	if (role == "" and title == "" and not vip):
		if is_instance_valid(sub):
			sub.visible = false
		return
	if not is_instance_valid(sub):
		sub = Label.new()
		sub.name = "ST_Subtitle"
		var ls := LabelSettings.new()
		ls.outline_size = 6
		ls.outline_color = Color.BLACK
		if name_lbl.label_settings != null and name_lbl.label_settings.font_size > 0:
			ls.font_size = int(name_lbl.label_settings.font_size * 0.72)
		else:
			ls.font_size = 14
		sub.label_settings = ls
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(sub)
		dl.set_meta("st_sub", sub)
	# Role takes priority over a bought title. Admin strobes like a siren.
	# VIP shows a gold [VIP] tag, and sits alongside a title if they have one.
	if role != "":
		sub.text = ("[VIP] " + role) if vip else role
		sub.label_settings.font_color = _siren_color()
	elif vip:
		sub.text = ("[VIP] " + title) if title != "" else "[VIP]"
		sub.label_settings.font_color = Color(GOLD)
	else:
		sub.text = title
		sub.label_settings.font_color = Color(ACCENT)
	sub.visible = true
	# Sit it just under the name row, centred.
	var hbox = name_lbl.get_parent()
	if hbox != null:
		sub.size = Vector2(hbox.size.x, sub.size.y)
		sub.position = Vector2(hbox.position.x, hbox.position.y + hbox.size.y - 4.0)


# --- Chat prettifying / capture ----------------------------------------------

func _hook_chat() -> void:
	if is_instance_valid(hooked_vbox):
		return
	var me = Globals.get_player_by_id(Network.steam_id)
	if me == null or me.comms_center == null:
		return
	var vbox = me.comms_center.system_messages_vbox
	if vbox == null:
		return
	hooked_vbox = vbox
	vbox.child_entered_tree.connect(_on_chat_line)


func _on_chat_line(node: Node) -> void:
	if not (node is Label) or node.has_meta("spc"):
		return
	if not _is_wj_server():
		return
	var raw := str(node.text)
	node.set_meta("spc", true)

	# Structured data for the control panel - never shown in chat.
	if raw.begins_with("WJD|"):
		_handle_wjd(raw)
		node.visible = false
		return

	# Hide other players' typed "!" commands, which broadcast as "Name : !cmd".
	# Only player chat lines (those with the " : " name separator) are hidden -
	# host replies and help are system messages with no separator, so lines like
	# "!color <name> ..." in the help stay visible. Our own auto-commands no
	# longer broadcast at all (v1.24.0 sends them to the host only).
	var csep := raw.find(" : ")
	if csep != -1 and raw.substr(csep + 3).strip_edges().begins_with("!"):
		node.visible = false
		return

	# Private kill feed - route it to the overlay instead of chat.
	var km := _rx_kill.search(raw)
	if km:
		_add_kill_feed(km.get_string(1), km.get_string(2), km.get_string(3))
		node.visible = false
		return

	# Keep the title-bar balance live from any coin/gamble reply.
	var bm := _rx_balance.search(raw)
	if bm:
		_set_coins(int(bm.get_string(1)))

	# Route flip/slots replies into the Wallet's animated stage, not chat.
	if wallet_pending and _consume_wallet_reply(raw):
		node.visible = false
		return

	if capturing and Time.get_ticks_msec() / 1000.0 <= capture_until:
		_out_line(_prettify(raw))
		node.visible = false
		return

	node.visible = false
	var rt := RichTextLabel.new()
	rt.set_meta("spc", true)
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rt.text = _prettify(raw)
	node.add_sibling(rt)
	hooked_vbox.move_child(rt, node.get_index())
	_register_anim_line(rt, raw)
	var tw := rt.create_tween()
	tw.tween_property(rt, "modulate:a", 0.0, 2.0).set_delay(5.0)
	tw.tween_callback(rt.queue_free)


func _add_kill_feed(attacker: String, victim: String, tally: String) -> void:
	if not is_instance_valid(feed_box):
		return
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.autowrap_mode = TextServer.AUTOWRAP_OFF
	rt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rt.text = "%s  [color=#777777]>[/color]  %s  [color=#%s](%s)[/color]" % [_feed_name(attacker), _feed_name(victim), ACCENT, _esc(tally)]
	feed_box.add_child(rt)
	while feed_box.get_child_count() > 6:
		feed_box.get_child(0).free()
	var tw := rt.create_tween()
	tw.tween_property(rt, "modulate:a", 0.0, 1.2).set_delay(4.5)
	tw.tween_callback(rt.queue_free)


func _feed_name(n: String) -> String:
	if n == "you":
		return "[b]You[/b]"
	var id: int = name_to_id.get(n, 0)
	if id != 0:
		var spec := _color_for(id)
		if _has_spec(spec):
			return "[color=#%s]%s[/color]" % [_anim_color(spec).to_html(false), _esc(n)]
	return _esc(n)


func _prettify(raw: String) -> String:
	var m := _rx_rank.search(raw)
	if m:
		return "[b]%s.[/b] %s  [color=#%s]%s[/color]" % [m.get_string(1), _wrap_name(m.get_string(2), false), ACCENT, _esc(m.get_string(3))]
	m = _rx_chat.search(raw)
	if m:
		return "%s : %s" % [_wrap_name(m.get_string(1), true), _esc(m.get_string(2))]
	if raw.begins_with("JACKPOT"):
		return "[b][color=#%s]%s[/color][/b]" % [GOLD, _esc(raw)]
	if raw.ends_with(":"):
		return "[b][color=#%s]%s[/color][/b]" % [ACCENT, _esc(raw)]
	return _esc(raw)


func _wrap_name(pname: String, with_title: bool) -> String:
	var id: int = name_to_id.get(pname, 0)
	var text := _esc(pname)
	if id != 0 and with_title:
		var title := _title_for(id)
		if title != "":
			text = "[%s] %s" % [_esc(title), text]
	var out := text
	if id != 0:
		var spec := _color_for(id)
		if _has_spec(spec):
			out = "[color=#%s]%s[/color]" % [_anim_color(spec).to_html(false), text]
	# Level tag in chat only (with_title path), neutral colour, before the name.
	if with_title and id != 0:
		var lvl := _level_for(id)
		if lvl > 0:
			out = "[color=#8a8f98][%d][/color] %s" % [lvl, out]
	return out


func _esc(t: String) -> String:
	return t.replace("[", "[lb]")


func _tip(message: String) -> void:
	var overlay = get_node_or_null("/root/Overlay")
	if overlay and overlay.has_method("add_tip_to_queue"):
		overlay.add_tip_to_queue(message)
	print("[WeeJohnsServerPack] ", message)
