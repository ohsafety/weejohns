# Wee Johns Server Pack for Standard Procedures
# https://github.com/ohsafety/weejohns

extends Node

const VERSION := "2.11.3"
const ACCENT := "ffb347"
const GOLD := "ffd700"
const REFRESH := 1.0
const RAINBOW_SPEED := 0.25
const CYCLE_SPEED := 0.6
const REPO := "https://github.com/ohsafety/weejohns"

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

const LEVEL_TRACK := [
	[2, "300 coins"], [3, "Lime name colour"], [5, "500 coins"], [7, "Cyan name colour"],
	[10, "Title: ROOKIE"], [13, "800 coins"], [16, "Crimson name colour"], [20, "1,200 coins"],
	[25, "Gold name colour"], [30, "Ember (animated)"], [35, "2,000 coins"], [40, "Title: VETERAN"],
	[45, "Emerald name colour"], [50, "Rainbow (animated)"], [60, "3,500 coins"], [70, "Galaxy (animated)"],
	[80, "Title: LEGEND"], [90, "6,000 coins"], [100, "Cosmic (animated)"],
]

var cosmetics := {}
var name_to_id := {}
var _anim_lines: Array = []
var badges: Array = []
var hooked_vbox = null
var since_refresh := 0.0
var flagged_lobby := 0

var _rx_rank := RegEx.new()
var _rx_chat := RegEx.new()
var _rx_kill := RegEx.new()

var preview_color := ""
var preview_title := ""
var preview_until := 0.0
var my_color_speed := 1.0

var data := {}
var hello_lobby := 0
var hello_wait := 0.0
var hello_tries := 0
var old_server := false
var me_wait := 0.0
var capturing := 0.0
var balance := -1
var hold_balance := false

var layer: CanvasLayer = null
var win: Win = null
var pop: Popups = null
var cursor: Cursor = null
var joiner: JoinButton = null
var voices: Voices = null
var field: Field = null
var feed_box: VBoxContainer = null
var queue_box: PanelContainer = null
var queue_text: Label = null
var queue_age := 999.0
var tools: Tools = null
var host: Host = null
var wild: Wild
var updates: Updates = null
var _players_audio: Array = []
var _hum: AudioStreamPlayer = null
var prefs := ConfigFile.new()
var challenge := {}
var sent := {}
var rps := {}
var history: Array = []

func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	if Engine.has_meta("wjsp_loaded"):
		queue_free()
		return
	Engine.set_meta("wjsp_loaded", true)
	_rx_rank.compile("^(\\d+)\\. (.+) - (.+)$")
	_rx_chat.compile("^(.+?) : (.+)$")
	_rx_kill.compile("^KILL  (.+?) > (.+?)  \\((\\d+-\\d+)\\)$")
	prefs.load("user://wjsp_prefs.cfg")
	Ui.P = DARK if bool(pref("dark_mode", false)) else LIGHT
	get_tree().node_added.connect(_on_node_added)
	tools = Tools.new()
	tools.m = self
	add_child(tools)
	host = Host.new()
	host.m = self
	add_child(host)
	wild = Wild.new()
	add_child(wild)
	updates = Updates.new()
	updates.key = "pack"
	updates.folder = "WeeJohnsServerPack"
	updates.title = "Wee Johns Server Pack"
	updates.version = VERSION
	updates.get_opt = func(k): return pref(k, k == "updates")
	updates.set_opt = set_pref
	add_child(updates)
	print("[WeeJohnsServerPack] v%s Ready" % VERSION)

func pref(key: String, fallback):
	return prefs.get_value("ui", key, fallback)

func set_pref(key: String, value) -> void:
	prefs.set_value("ui", key, value)
	prefs.save("user://wjsp_prefs.cfg")

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_ESCAPE and menu_open():
		if win.ask_box != null:
			win.end_ask()
		else:
			close_menu()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_F6:
		toggle_menu("player")
	elif event.keycode == KEY_F7:
		if on_wj() and am_admin() or hosting():
			toggle_menu("admin" if on_wj() else "host")
		elif on_wj():
			popup("shield", "Admins only", "F6 is your menu.")

func _process(delta: float) -> void:
	if Globals.main == null:
		return
	if layer == null:
		_build_layer()
	if joiner == null and is_instance_valid(Globals.main.main_menu) and Globals.main.main_menu.is_node_ready():
		joiner = JoinButton.new()
		joiner.m = self
		joiner.theme = Ui.make_theme()
		Globals.main.main_menu.add_child(joiner)
	if capturing > 0.0:
		capturing -= delta
	if preview_until > 0.0:
		preview_until -= delta
		if preview_until <= 0.0:
			preview_color = ""
			preview_title = ""
	if not on_wj():
		if hello_lobby != 0 or old_server or not data.is_empty():
			hello_lobby = 0
			old_server = false
			hello_tries = 0
			data = {}
			balance = -1
			challenge = {}
			sent = {}
			rps = {}
			cosmetics = {}
			if win != null:
				win.reset()
		queue_box.visible = false
		return
	for k in ["sent", "rps", "challenge"]:
		if not get(k).is_empty() and secs(get(k)) <= 0.0:
			set(k, {})
	_hook_chat()
	if is_instance_valid(hooked_vbox):
		_say_hello(delta)
	queue_age += delta
	if queue_box.visible and queue_age > 5.0:
		queue_box.visible = false
	since_refresh -= delta
	if since_refresh <= 0.0:
		since_refresh = REFRESH
		if flagged_lobby != Network.lobby_id and Steam.has_method("setLobbyMemberData"):
			Steam.setLobbyMemberData(Network.lobby_id, "wjsp", "1")
			flagged_lobby = Network.lobby_id
		_pull_cosmetics()
		_refresh_name_map()
	_style_badges()
	_style_nametags()
	_tick_anim_lines()

func on_wj() -> bool:
	return Network.lobby_id != 0 and Steam.getLobbyData(Network.lobby_id, "wjserver") == "1"

func hosting() -> bool:
	return Network.lobby_id != 0 and Network.is_host and not on_wj()

func am_admin() -> bool:
	return bool(data.get("me", {}).get("admin", false)) or _role_for(Network.steam_id) == "Admin"

func _say_hello(delta: float) -> void:
	if hello_lobby == Network.lobby_id:
		me_wait -= delta
		if me_wait <= 0.0:
			me_wait = 20.0 if win != null and win.visible else 90.0
			wj("me")
		return
	hello_wait -= delta
	if hello_wait > 0.0:
		return
	hello_wait = 4.0
	if hello_tries >= 5:
		old_server = true
		return
	if wj("hello 2 " + VERSION):
		hello_tries += 1

func send(command: String) -> bool:
	var me = Globals.get_player_by_id(Network.steam_id)
	if me == null or me.comms_center == null or me.comms_center.current_comms_device == null:
		return false
	Network.send(1, me.comms_center.current_comms_device, "RPC_parse_text", [command], Network.CHANNEL.COMMUNICATION)
	return true

func wj(what: String) -> bool:
	return send("!wj " + what)

func run(command: String) -> void:
	capturing = 2.0
	if win != null:
		win.console("> " + command, "sel")
	if not send(command):
		reply("Couldn't send that. Try again in a moment.")

func reply(line: String) -> void:
	if win != null and win.visible:
		win.console(line)
		win.toast(line)

static func secs(x: Dictionary) -> float:
	return maxf((float(x.get("ends", 0.0)) - Time.get_ticks_msec()) / 1000.0, 0.0)

func stamp(d: Dictionary, was: Dictionary) -> void:
	var now := float(Time.get_ticks_msec())
	d["ends"] = now + float(d.get("left", 0.0)) * 1000.0
	if d.get("s", "") == "running" and d.has("m"):
		d["from"] = was["from"] if was.get("s", "") == "running" and was.has("from") else now - log(maxf(float(d.m), 1.0)) / log(1.12) * 1000.0

static func climbed(c: Dictionary) -> float:
	return maxf((Time.get_ticks_msec() - float(c.get("from", Time.get_ticks_msec()))) / 1000.0, 0.0)

func bets() -> Array:
	var out: Array = []
	var g: Dictionary = data.get("games", {})
	var c: Dictionary = g.get("crash", {})
	var r: Dictionary = g.get("race", {})
	var see := func(page: String, tab := ""):
		if win == null or not win.visible:
			return
		win.go(page)
		if tab != "":
			win.body.open(tab)
	if c.get("s", "") == "betting" and Time.get_ticks_msec() < float(c.ends) + 4000.0:
		out.append(["crash", ("Crash: you're in, off in %d" if bool(c.get("in", false)) else "Crash takes off in %d") % ceili(secs(c)), bool(c.get("in", false)), see.bind("games", "crash")])
	elif c.get("s", "") == "running" and bool(c.get("in", false)) and float(c.get("out", 0.0)) == 0.0:
		out.append(["cash", "Cash out x%.2f" % pow(1.12, climbed(c)), true, func(): wj("play cashout")])
	if r.get("s", "") == "betting" and Time.get_ticks_msec() < float(r.ends) + 4000.0:
		out.append(["race", ("Horse %d is off in %d" % [int(r.mine), ceili(secs(r))]) if int(r.get("mine", 0)) > 0 else "Race is off in %d" % ceili(secs(r)), int(r.get("mine", 0)) > 0, see.bind("games", "race")])
	elif r.get("s", "") == "running" and int(r.get("mine", 0)) > 0:
		out.append(["race", "Horse %d is running" % int(r.mine), true, see.bind("games", "race")])
	if not challenge.is_empty() and not challenge.has("rps"):
		out.append(["duel", "%s challenges you: %d" % [str(challenge["from"]).left(14), ceili(secs(challenge))], true, func(): win.show_challenge()])
	if not sent.is_empty():
		out.append(["duel", "Waiting for %s: %d" % [str(sent.foe).left(14), ceili(secs(sent))], true, see.bind("duel")])
	if not rps.is_empty():
		out.append(["duel", ("Rock, paper, scissors: %d" if str(rps.get("chosen", "")) == "" else "Waiting for their throw: %d") % ceili(secs(rps)), true, see.bind("duel")])
	if int(g.get("mine", 0)) > 0 and secs({"ends": g.get("draws", 0.0)}) > 0.0:
		var left := int(secs({"ends": g.draws}))
		out.append(["ticket", "Lottery draw in %d:%02d" % [left / 60, left % 60], false, see.bind("games", "ticket")])
	return out

func _crash_away(was: Dictionary, d: Dictionary) -> void:
	if not bool(d.get("in", false)):
		return
	var bet := int(d.get("bet", 0))
	for b in d.get("bets", []):
		if not d.has("bet") and b[0] == data.get("me", {}).get("name", ""):
			bet = int(b[1])
	var out := float(d.get("out", 0.0))
	if out > 0.0 and float(was.get("out", 0.0)) == 0.0:
		var net := int(bet * out) - bet
		sound("win")
		popup("games", "Cashed out at x%.2f" % out, "You won %s coins!" % Ui.commas(net) if net > 0 else "Bet returned.")
		history.push_front(["Crash x%.2f" % out, net])
		wj("me")
	elif d.s == "bust" and out == 0.0:
		sound("lose")
		popup("games", "Crash blew up at x%.2f" % float(d.m), "You lost %s coins." % Ui.commas(bet) if bet > 0 else "Your bet is gone.")
		history.push_front(["Crash x%.2f" % float(d.m), -bet])

func _on_data(topic: String, d: Dictionary) -> void:
	if topic == "games":
		var old: Dictionary = data.get("games", {})
		for k in ["crash", "race"]:
			if d.has(k):
				stamp(d[k], old.get(k, {}))
		d["draws"] = Time.get_ticks_msec() + float(d.get("draw", 0)) * 1000.0
	if topic == "shop":
		d["at"] = Time.get_ticks_msec()
	match topic:
		"me":
			if hello_lobby != Network.lobby_id:
				hello_lobby = Network.lobby_id
				old_server = false
				popup("logo", "Wee Johns pack is on", "F6 for your menu%s" % (", F7 for admin tools." if bool(d.get("admin", false)) else "."))
			data["me"] = d
			my_color_speed = float(d.get("speed", 1.0))
			set_balance(int(d.get("coins", 0)))
		"bal":
			set_balance(int(d.bal))
		"play":
			if win != null and win.game != null and win.game.takes(d):
				win.game.answer(d)
			elif d.has("bal"):
				set_balance(int(d.bal))
			return
		"crash", "race", "racedone":
			var g: Dictionary = data.get("games", {})
			var was: Dictionary = g.get(topic, {})
			if topic != "racedone":
				stamp(d, was)
				g[topic] = d
			else:
				g["race"] = {"s": "idle", "pos": [0, 0, 0, 0, 0], "bets": []}
			data["games"] = g
			if win != null and win.game != null and win.game.news(topic, d):
				return
			if topic == "crash":
				_crash_away(was, d)
			if topic == "racedone" and int(d.get("mine", 0)) > 0:
				popup("games", "Horse %d won" % int(d.win), ("You won %s coins!" % Ui.commas(int(d.net))) if int(d.net) > 0 else "You had horse %d and lost %s." % [int(d.mine), Ui.commas(-int(d.net))])
				history.push_front(["Horse %d won" % int(d.win), int(d.net)])
			if d.has("bal"):
				set_balance(int(d.bal))
			return
		"duelin":
			challenge = d
			challenge["ends"] = Time.get_ticks_msec() + float(d.get("left", 60)) * 1000.0 - 1000.0
			sound("balloon")
			if win != null and win.visible:
				win.show_challenge()
			else:
				popup("duel", "%s challenges you" % d["from"], "%s for %s coins. Press F6 to answer." % [DUELS.get(d.kind, ["A game"])[0], Ui.commas(int(d.bet))], 12.0)
			return
		"duel", "rps", "duelmsg":
			var op := str(d.get("op", ""))
			if topic == "duel" or op in ["over", "declined", "gone"]:
				if op != "gone":
					sent = {}
					rps = {}
				if op == "gone":
					challenge = {}
					return
			elif topic == "rps":
				sent = {}
				rps = {"opp": d.opp, "bet": d.bet, "ends": Time.get_ticks_msec() + float(d.get("left", 45)) * 1000.0}
			elif op == "new" and str(d.t).begins_with("Challenge sent") and has_meta("asked"):
				sent = get_meta("asked")
				sent["ends"] = Time.get_ticks_msec() + 60000.0
			if win != null and win.visible and win.duel_news(topic, d):
				return
			if topic == "duel":
				set_balance(int(d.bal))
				popup("duel", "You beat %s" % d.opp if int(d.net) > 0 else ("%s beat you" % d.opp if int(d.net) < 0 else "A draw with %s" % d.opp), "%s%s coins" % ["+" if int(d.net) > 0 else "", Ui.commas(int(d.net))])
			elif topic == "rps":
				popup("duel", "Rock, paper or scissors?", "Press F6 to choose against %s." % d.opp, 12.0)
				challenge = {"rps": true, "opp": d.opp, "bet": d.bet, "ends": rps.ends}
			elif str(d.get("t", "")) != "":
				popup("duel", "Challenge", str(d.t))
			return
		"earned":
			if bool(pref("popups", true)):
				popup("coin", "Round over", "+%s coins   +%s XP" % [Ui.commas(int(d.coins)), Ui.commas(int(d.xp))])
			set_balance(int(d.bal))
			wj("me")
			return
		"levelup":
			sound("win")
			popup("level", "Level %d!" % int(d.lvl), "See what it unlocked under Level in F6.", 7.0)
			wj("me")
			return
		"ach":
			sound("win")
			popup("top", "Achievement: %s" % d.name, "You can wear the title %s." % d.title, 7.0)
			return
		"cards":
			field.deal(d.get("t", []).size())
			return
		"ping":
			field.got_ping(d)
			return
		"loadout":
			if bool(pref("popups", true)):
				popup("shield", str(d.n).capitalize(), RARITY[int(d.t)][0], 5.0, Color(RARITY[int(d.t)][1]))
			return
		"filled":
			sound("coin")
			popup("stocks", "Stocks", "You " + str(d.t), 7.0)
			set_balance(int(d.bal))
			return
		"reward":
			sound("big")
			popup("coin", "+%s coins" % Ui.commas(int(d.coins)), "For installing the mod. You also earn extra XP now.", 9.0)
			wj("me")
			return
		_:
			data[topic] = d
	if win != null:
		win.refresh(topic)

func set_balance(n: int) -> void:
	if not on_wj():
		return
	data["coins"] = n
	if not hold_balance and n != balance:
		balance = n
		if win != null:
			win.show_balance()

func _build_layer() -> void:
	layer = CanvasLayer.new()
	layer.layer = 1060
	add_child(layer)
	feed_box = VBoxContainer.new()
	feed_box.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	feed_box.offset_left = -330
	feed_box.offset_right = -14
	feed_box.offset_top = 56
	feed_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	feed_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(feed_box)
	queue_box = PanelContainer.new()
	queue_box.theme = Ui.make_theme()
	queue_box.add_theme_stylebox_override("panel", Ui.box(Ui.P["title"], Color("0847b5"), 6, 14, 7))
	queue_text = Ui.text("", 14, Color.WHITE, true)
	queue_box.add_child(queue_text)
	queue_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	queue_box.offset_top = 12
	queue_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	queue_box.visible = false
	layer.add_child(queue_box)
	cursor = Cursor.new()
	cursor.shut = close_menu
	add_child(cursor)
	field = Field.new()
	field.m = self
	layer.add_child(field)
	voices = Voices.new()
	voices.m = self
	layer.add_child(voices)
	pop = Popups.new()
	pop.m = self
	layer.add_child(pop)

func menu_open() -> bool:
	return win != null and win.visible and not win.get_meta("closing", false)

func toggle_menu(mode: String) -> void:
	if menu_open() and win.mode == mode:
		close_menu()
		return
	open_menu(mode)

func open_menu(mode: String, page := "") -> void:
	if win == null or win.mode != mode:
		if win != null:
			win.queue_free()
		win = Win.new()
		win.m = self
		win.mode = mode
		layer.add_child(win)
		layer.move_child(win, 0)
	win.appear(page)
	cursor.opening(win)
	sound("open")
	me_wait = minf(me_wait, 0.5)

func close_menu() -> void:
	if not menu_open():
		return
	win.vanish()
	hum(0.0)
	hold_balance = false
	set_balance(int(data.get("coins", balance)))
	sound("close")
	get_viewport().gui_release_focus()

func restyle() -> void:
	Ui.P = DARK if bool(pref("dark_mode", false)) else LIGHT
	queue_box.theme = Ui.make_theme()
	if win != null:
		var mode := win.mode
		var page := win.page
		win.queue_free()
		win = null
		open_menu(mode, page)

func popup(pic_id: String, head: String, body: String, stay := 5.0, tint := Color.TRANSPARENT) -> void:
	if pop != null:
		pop.show_one(pic_id, head, body, stay, tint)

func sound(id: String, pitch := 1.0, loud := 1.0) -> void:
	var level := float(pref("volume", 0.7)) * loud
	if bool(pref("mute", false)) or level <= 0.01:
		return
	var player: AudioStreamPlayer = null
	for p in _players_audio:
		if not p.playing:
			player = p
			break
	if player == null:
		if _players_audio.size() >= 14:
			return
		player = AudioStreamPlayer.new()
		add_child(player)
		_players_audio.append(player)
	player.stream = Ui.wave(id)
	player.pitch_scale = pitch
	player.volume_db = linear_to_db(level)
	player.play()

func hum(pitch: float) -> void:
	if pitch <= 0.0 or bool(pref("mute", false)):
		if _hum != null:
			_hum.stop()
		return
	if _hum == null:
		_hum = AudioStreamPlayer.new()
		_hum.stream = Ui.wave("hum")
		add_child(_hum)
	_hum.pitch_scale = clampf(pitch, 0.3, 6.0)
	_hum.volume_db = linear_to_db(float(pref("volume", 0.7)) * 0.6)
	if not _hum.playing:
		_hum.play()

func _tip(message: String) -> void:
	popup("info", "Wee Johns", message)

func _on_chat_line(node: Node) -> void:
	if not (node is Label) or node.has_meta("spc") or not on_wj():
		return
	var raw := str(node.text)
	node.set_meta("spc", true)
	var typed := _from_player(raw)
	if not typed and (raw.begins_with("WJX|") or raw.begins_with("WJD|")):
		node.visible = false
		var bits := raw.split("|", true, 2)
		if bits.size() == 3 and bits[0] == "WJX":
			var d = JSON.parse_string(bits[2])
			if d is Dictionary:
				_on_data(bits[1], d)
		elif bits.size() == 3 and bits[1] == "queue":
			_handle_queue(bits[2])
		return
	var at := raw.find(" : ")
	if at != -1 and raw.substr(at + 3).strip_edges().begins_with("!") and bool(pref("hide_commands", true)):
		node.visible = false
		return
	var km: RegExMatch = null if typed else _rx_kill.search(raw)
	if km:
		if bool(pref("killfeed", true)):
			_add_kill_feed(km.get_string(1), km.get_string(2), km.get_string(3))
		node.visible = false
		return
	if capturing > 0.0 and at == -1 and not typed:
		reply(raw)
		node.visible = win == null or not win.visible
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

func _from_player(raw: String) -> bool:
	for id in Network.lobby_members + Network.lobby_verified_members:
		if raw.begins_with("%s : " % Globals.get_displayname_by_id(id)) or raw.begins_with("%s : " % Steam.getFriendPersonaName(id)):
			return true
	return false

func open_discord(link: String) -> void:
	if RegEx.create_from_string("^https://(discord\\.gg|(www\\.)?discord\\.com)/[A-Za-z0-9/_-]+$").search(link) != null:
		OS.shell_open(link)

func _handle_queue(rest: String) -> void:
	var d := {}
	for bit in rest.split("|", false):
		var kv := bit.split("=", true, 1)
		if kv.size() == 2:
			d[kv[0]] = kv[1]
	queue_age = 0.0
	queue_box.visible = true
	queue_text.text = "You're in! Pick a team." if str(d.get("in", "")) == "true" else "In line: %d ahead of you. VIPs skip it." % int(d.get("ahead", 0))

func _spec_parts(spec: String) -> Dictionary:
	var s := spec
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
	if int(Time.get_ticks_msec() / 450) % 2 == 0:
		return Color(0.95, 0.11, 0.11)
	return Color(0.11, 0.33, 1.0)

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

func _base_spec(s: String) -> String:
	var out := s
	var at := out.find("@")
	if at != -1:
		out = out.substr(0, at)
	var pipe := out.find("|")
	if pipe != -1:
		out = out.substr(0, pipe)
	return out.strip_edges()

func _with_speed(spec: String) -> String:
	if my_color_speed != 1.0 and _is_anim(spec):
		return spec + "@%.3f" % my_color_speed
	return spec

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

func _on_node_added(n: Node) -> void:
	if n is PlayerBadge:
		badges.append(n)
	elif "target_human" in n and "all_securtiy_camera_badges" in n:
		_wj_wrap_spectator_row.call_deferred(n)
	elif "scenario_list" in n and "kit_list" in n:
		_wj_inject_vip_scenario.call_deferred(n)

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

func _wj_wrap_spectator_row(nav) -> void:
	if not on_wj():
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
	if role != "":
		sub.text = ("[VIP] " + role) if vip else role
		sub.label_settings.font_color = _siren_color() if role == "Admin" else Color(str(_entry_for(id).get("rc", "c0c0c0")))
	elif vip:
		sub.text = ("[VIP] " + title) if title != "" else "[VIP]"
		sub.label_settings.font_color = Color(GOLD)
	else:
		sub.text = title
		sub.label_settings.font_color = Color(ACCENT)
	sub.visible = true
	var hbox = name_lbl.get_parent()
	if hbox != null:
		sub.size = Vector2(hbox.size.x, sub.size.y)
		sub.position = Vector2(hbox.position.x, hbox.position.y + hbox.size.y - 4.0)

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
	if with_title and id != 0:
		var lvl := _level_for(id)
		if lvl > 0:
			out = "[color=#8a8f98][%d][/color] %s" % [lvl, out]
	return out

func _esc(t: String) -> String:
	return t.replace("[", "[lb]")

const LIGHT := {
	"desk": "c9d6ee", "body": "ece9d8", "field": "ffffff", "line": "c9c5b2", "fline": "7f9db9", "text": "1a1a1a", "muted": "5b5b50",
	"titletxt": "ffffff", "grptxt": "1f4fb0", "grpbody": "d6dff7", "navtxt": "1f4fb0", "navhov": "ffffff", "sel": "2f6bd8",
	"btnline": "6b8199", "good": "1c7a2c", "bad": "b32020", "hover": "f8f6ec", "gold": "b97800", "track": "dcd8c8",
	"title": ["3f8cf3", 0.0, "0a5bdc", 0.09, "0a54cc", 0.55, "0b5fe4", 0.88, "0847b5", 1.0],
	"side": ["7ba2e7", 0.0, "6375d6", 1.0], "grp": ["ffffff", 0.0, "c6d3f7", 1.0],
	"btn": ["ffffff", 0.0, "f3f1e6", 0.85, "dcd8c8", 1.0], "btnhov": ["ffffff", 0.0, "fdf3d8", 0.85, "f2d491", 1.0], "btnpress": ["d3cfbe", 0.0, "e4e1d3", 1.0],
	"main": ["5b9bf5", 0.0, "2f6bd8", 0.5, "1f55b8", 1.0], "mainhov": ["7ab0ff", 0.0, "3f7bea", 0.5, "2a63cc", 1.0],
	"go": ["7fd06a", 0.0, "3f9e2d", 0.5, "2f8420", 1.0], "gohov": ["99e485", 0.0, "4fb43c", 0.5, "3a962a", 1.0],
	"red": ["f0917c", 0.0, "d8482c", 0.5, "b8321a", 1.0], "redhov": ["ffad9b", 0.0, "ea5a3d", 0.5, "c93d23", 1.0]}
const DARK := {
	"desk": "14161c", "body": "20232b", "field": "2b2f3a", "line": "343a47", "fline": "4a5265", "text": "e6e8ee", "muted": "a3a9b7",
	"titletxt": "ffffff", "grptxt": "cfdcf5", "grpbody": "1e222c", "navtxt": "c3cee4", "navhov": "2c3342", "sel": "2f6bd8",
	"btnline": "596174", "good": "6fdc8c", "bad": "ff8c8c", "hover": "272b35", "gold": "ffc94d", "track": "15171d",
	"title": ["2a5488", 0.0, "1b3b63", 1.0], "side": ["1a1d25", 0.0, "171921", 1.0], "grp": ["2b3140", 0.0, "232836", 1.0],
	"btn": ["383e4b", 0.0, "2d323d", 1.0], "btnhov": ["464e60", 0.0, "3a4150", 1.0], "btnpress": ["22262f", 0.0, "2a2f3a", 1.0],
	"main": ["4f8cea", 0.0, "2a62c8", 1.0], "mainhov": ["669ff5", 0.0, "3571dd", 1.0],
	"go": ["55a944", 0.0, "357f27", 1.0], "gohov": ["66bf54", 0.0, "3f9230", 1.0],
	"red": ["c9503a", 0.0, "9c3222", 1.0], "redhov": ["dd614a", 0.0, "b03c2a", 1.0]}

class Box extends StyleBox:
	var fill: Texture2D = null
	var tint := Color.WHITE
	var edge := Color.TRANSPARENT
	var radii := [3, 3, 3, 3]
	var shadow: StyleBoxFlat = null

	func _draw(ci: RID, rect: Rect2) -> void:
		if rect.size.x < 1.0 or rect.size.y < 1.0:
			return
		if shadow != null:
			shadow.draw(ci, rect)
		var pts := Ui.round_rect(rect, radii)
		if tint.a > 0.0:
			var uv := PackedVector2Array()
			for p in pts:
				uv.append((p - rect.position) / rect.size)
			if fill != null:
				RenderingServer.canvas_item_add_polygon(ci, pts, PackedColorArray([tint]), uv, fill.get_rid())
			else:
				RenderingServer.canvas_item_add_polygon(ci, pts, PackedColorArray([tint]))
		if edge.a > 0.0:
			var line := Ui.round_rect(rect.grow(-0.5), radii)
			line.append(line[0])
			RenderingServer.canvas_item_add_polyline(ci, line, PackedColorArray([edge]), 1.0, true)

const ICONS := {
	"home": "<path d='M3 11.5 12 4l9 7.5M5.5 10v10h13V10M10 20v-6h4v6'/>",
	"games": "<rect x='3.5' y='3.5' width='17' height='17' rx='3'/><g fill='C' stroke='none'><circle cx='8.2' cy='8.2' r='1.7'/><circle cx='15.8' cy='15.8' r='1.7'/><circle cx='12' cy='12' r='1.7'/><circle cx='15.8' cy='8.2' r='1.7'/><circle cx='8.2' cy='15.8' r='1.7'/></g>",
	"stocks": "<path d='M4 4v16h16M7.5 15.5l4-4.5 3 2.500 5-7M15.500 6.500h4v4'/>",
	"duel": "<path d='M4 4l12 12M20 4 8 16M14 18l4-4M10 18l-4-4M17 17l3 3M7 17l-3 3'/>",
	"level": "<path d='m12 3.5 2.6 5.5 6 .8-4.4 4.2 1.1 6L12 17.1 6.700 20l1.100-6L3.400 9.800l6-.8z'/>",
	"colours": "<path d='M12 3.500a8.500 8.500 0 1 0 0 17c1.600 0 2-1 1.600-2.200-.5-1.500.3-2.800 2-2.800h2.200c1.700 0 2.700-1.200 2.700-3.200 0-5-3.800-8.800-8.500-8.800z'/><g fill='C' stroke='none'><circle cx='8' cy='9' r='1.400'/><circle cx='12.500' cy='7.300' r='1.400'/><circle cx='7.300' cy='13.500' r='1.400'/><circle cx='16.500' cy='10' r='1.400'/></g>",
	"titles": "<path d='M3.500 4.500h8l9 9-7 7-9-9v-7z'/><circle cx='8' cy='9' r='1.500'/>",
	"top": "<path d='M7 4h10v6a5 5 0 0 1-10 0zM7 6H3.500c0 3.500 1.500 5 4 5M17 6h3.500c0 3.500-1.500 5-4 5M12 15v4M8 20.500h8'/>",
	"people": "<circle cx='9' cy='8' r='3.500'/><path d='M2.500 20c0-4 2.600-6.500 6.500-6.500s6.500 2.500 6.500 6.500M15.500 4.800a3.500 3.500 0 0 1 0 6.400M17.500 14c2.500.8 4 3 4 6'/>",
	"info": "<circle cx='12' cy='12' r='8.500'/><path d='M12 11v5.500M12 7.500v.3'/>",
	"screen": "<rect x='3' y='4.500' width='18' height='12' rx='1.500'/><path d='M8.500 20h7M12 16.500V20'/>",
	"speed": "<path d='M4.500 18a9 9 0 1 1 15 0M12 14l4-5'/><circle cx='12' cy='14' r='1.500'/>",
	"gear": "<circle cx='12' cy='12' r='3'/><path d='M12 3v3M12 18v3M3 12h3M18 12h3M5.600 5.600l2.200 2.200M16.200 16.200l2.200 2.200M5.600 18.400l2.200-2.200M16.200 7.800l2.200-2.200'/>",
	"shield": "<path d='M12 3.500 4.500 6v6c0 4.500 3 7.300 7.500 9 4.500-1.700 7.500-4.500 7.500-9V6z'/>",
	"map": "<path d='M3.500 6.500 9 4l6 2.500 5.500-2.500v13.500L15 20l-6-2.500L3.500 20zM9 4v13.500M15 6.500V20'/>",
	"log": "<path d='M6 3.500h9l3.500 3.500v13.500H6zM9 9.500h6M9 13h6M9 16.500h4'/>",
	"mega": "<path d='M4 10v4h3l9 4.500v-13L7 10zM19 9.500c1.500 1.500 1.500 3.500 0 5M7.500 14l1.500 5.500h2.500'/>",
	"term": "<rect x='3' y='4.500' width='18' height='15' rx='1.500'/><path d='m7 9 3 3-3 3M12.500 15.500H17'/>",
	"wild": "<path d='M6 11a6 6 0 0 1 12 0v4l-3 4H9l-3-4z'/><path d='M9.500 11.500v.5M14.500 11.500v.5M10 16h4M7 6 5 3M17 6l2-3'/>",
	"fun": "<circle cx='12' cy='12' r='8.500'/><path d='M8 14c1 2 2.300 3 4 3s3-1 4-3M9 9v.5M15 9v.5'/>",
	"sound": "<path d='M4 9.500v5h3.500L12 18.500v-13L7.500 9.500zM15.500 9a4 4 0 0 1 0 6M18 6.500a8 8 0 0 1 0 11'/>",
	"mute": "<path d='M4 9.500v5h3.500L12 18.500v-13L7.500 9.500zM16 9.500l5 5M21 9.500l-5 5'/>",
	"close": "<path d='M6 6l12 12M18 6 6 18' stroke-width='3'/>",
	"check": "<path d='m5 12.500 4.500 4.500L19 7' stroke-width='3'/>",
	"down": "<path d='m6 9.500 6 6 6-6' stroke-width='2.500'/>",
	"lock": "<rect x='5.500' y='10.500' width='13' height='9.500' rx='1.500'/><path d='M8.500 10.500V8a3.500 3.500 0 0 1 7 0v2.500'/>",
	"dot": "<circle cx='12' cy='12' r='9' fill='C' stroke='none'/>",
}

const PICS := {
	"coin": "<circle cx='12' cy='12' r='10.500' fill='#c98a00'/><circle cx='12' cy='11.300' r='10' fill='#ffd447'/><circle cx='12' cy='11.300' r='7.400' fill='#f5b81a'/><path d='M7.300 8.500l1.800 6 2.900-4.600 2.900 4.600 1.800-6' fill='none' stroke='#fff3b0' stroke-width='1.900' stroke-linejoin='round' stroke-linecap='round'/>",
	"7": "<path d='M4.500 4h15v4.200L13 21H7.600l6-12.500H8.300L7.800 11H4.500z' fill='#e2231a' stroke='#7a0c07' stroke-width='1' stroke-linejoin='round'/><path d='M6 5.500h12' stroke='#ff9a8f' stroke-width='1.200'/>",
	"BAR": "<rect x='1.500' y='6.500' width='21' height='11' rx='2' fill='#23262e' stroke='#e9b949' stroke-width='1.400'/><path d='M5 14.800V9.200h1.700a1.400 1.400 0 0 1 0 2.800H5h2a1.400 1.400 0 0 1 0 2.800zM10.200 14.800l2-5.600 2 5.600M10.900 13h2.600M16.400 14.800V9.200h1.800a1.600 1.600 0 0 1 0 3.200h-1.800l2.700 2.400' fill='none' stroke='#ffe08a' stroke-width='1.300'/>",
	"BELL": "<path d='M12 2.500c-4 0-6 3-6 7 0 4.500-1.500 6-3 7.500h18c-1.500-1.500-3-3-3-7.500 0-4-2-7-6-7z' fill='#ffc42e' stroke='#a86b00' stroke-width='1'/><path d='M8.500 6.500c-.7 1-1 2.300-1 4' stroke='#fff2bf' stroke-width='1.500' fill='none' stroke-linecap='round'/><circle cx='12' cy='19' r='2.300' fill='#b97800'/>",
	"CHRY": "<path d='M8 15C9 9 12 5 18 3c-3 4-3.500 7-2.500 12' fill='none' stroke='#3d7d22' stroke-width='1.600'/><path d='M12.500 5.500c2-2.500 5.500-3 8-2-1.500 2.500-5 3.500-8 2z' fill='#57b033'/><circle cx='7.300' cy='17' r='4.800' fill='#d9182b' stroke='#7c0713' stroke-width='.8'/><circle cx='16.200' cy='17.200' r='4.800' fill='#ef2b3e' stroke='#7c0713' stroke-width='.8'/><circle cx='5.800' cy='15.300' r='1.200' fill='#ff9fa9'/><circle cx='14.700' cy='15.500' r='1.200' fill='#ffb3bb'/>",
	"LMN": "<path d='M2.500 14c1-6 6-9.500 11.500-8.500 2-.8 4.500-1 6-.2.300 1.500-.3 3.200-1.500 4.700.3 5.500-4 9.500-9 9.500-2 1-4.500.8-6-.2-.3-1.500-.6-3.300-1-5.300z' fill='#ffe23b' stroke='#b79300' stroke-width='1'/><path d='M7 11c1.200-1.800 3-2.800 5-3' stroke='#fffbd0' stroke-width='1.600' fill='none' stroke-linecap='round'/>",
	"logo": "<rect x='2' y='2' width='20' height='20' rx='5' fill='#ffffff'/><path d='M5.500 7.500l2.800 9.500L12 10l3.700 7 2.800-9.500' fill='none' stroke='#0a54cc' stroke-width='2.700' stroke-linejoin='round' stroke-linecap='round'/>",
	"rock": "<path d='M4 14c-.5-4 2-8.500 7-9 5-.5 9 3 9 8 0 4.500-3 7-8 7s-7.500-2-8-6z' fill='#9aa3b2' stroke='#525b6b' stroke-width='1.200'/><path d='M8 9.500c1-1.300 2.300-2 4-2' stroke='#dfe4ec' stroke-width='1.600' fill='none' stroke-linecap='round'/>",
	"paper": "<path d='M5.500 3h9l4.500 4.500V21h-13.500z' fill='#fbfbf4' stroke='#7c8794' stroke-width='1.200'/><path d='M14.500 3v4.500H19' fill='#d8dee6' stroke='#7c8794' stroke-width='1.200'/><path d='M8 11h8M8 14h8M8 17h5' stroke='#8fb0dd' stroke-width='1.200'/>",
	"scissors": "<path d='M8.500 15.500 19 3.500M15.500 15.500 5 3.500' stroke='#8c96a5' stroke-width='2.400' stroke-linecap='round'/><circle cx='7' cy='18' r='3' fill='none' stroke='#d8482c' stroke-width='2.200'/><circle cx='17' cy='18' r='3' fill='none' stroke='#d8482c' stroke-width='2.200'/>",
}

const TONES := {
	"click": [[1500, 0.0, 0.03, 0.22, 0, 900], [0, 0.0, 0.008, 0.12, 3, 0]],
	"nav": [[1100, 0.0, 0.045, 0.16, 0, 1500]],
	"open": [[523, 0.0, 0.5, 0.16, 1, 523], [784, 0.07, 0.5, 0.15, 1, 784], [1175, 0.14, 0.7, 0.13, 1, 1175]],
	"close": [[1175, 0.0, 0.3, 0.12, 1, 1175], [784, 0.07, 0.4, 0.13, 1, 784]],
	"error": [[233, 0.0, 0.32, 0.26, 1, 230], [311, 0.0, 0.32, 0.2, 1, 308]],
	"balloon": [[1047, 0.0, 0.25, 0.16, 1, 1047], [1397, 0.1, 0.4, 0.16, 1, 1397]],
	"coin": [[1760, 0.0, 0.07, 0.12, 1, 1760], [2349, 0.05, 0.22, 0.13, 1, 2349]],
	"tick": [[0, 0.0, 0.006, 0.2, 3, 0], [2200, 0.0, 0.012, 0.13, 0, 1800]],
	"peg": [[1650, 0.0, 0.05, 0.14, 1, 1600]],
	"thunk": [[150, 0.0, 0.12, 0.5, 4, 70], [0, 0.0, 0.015, 0.2, 3, 0]],
	"flip": [[900, 0.0, 0.12, 0.13, 0, 2100], [3100, 0.02, 0.2, 0.07, 1, 3100]],
	"roll": [[0, 0.0, 0.02, 0.22, 3, 0], [210, 0.0, 0.04, 0.28, 4, 150], [0, 0.07, 0.02, 0.18, 3, 0], [240, 0.07, 0.04, 0.24, 4, 160], [0, 0.16, 0.02, 0.14, 3, 0], [220, 0.16, 0.04, 0.2, 4, 150]],
	"win": [[659, 0.0, 0.2, 0.16, 1, 659], [831, 0.08, 0.2, 0.16, 1, 831], [988, 0.16, 0.25, 0.16, 1, 988], [1319, 0.24, 0.6, 0.18, 1, 1319]],
	"big": [[523, 0.0, 0.2, 0.15, 1, 523], [659, 0.09, 0.2, 0.15, 1, 659], [784, 0.18, 0.2, 0.15, 1, 784], [1047, 0.27, 0.3, 0.16, 1, 1047], [784, 0.42, 0.2, 0.13, 1, 784], [1047, 0.51, 0.9, 0.17, 1, 1047], [1319, 0.51, 0.9, 0.14, 1, 1319], [1568, 0.51, 1.1, 0.13, 1, 1568], [2093, 0.62, 1.1, 0.09, 1, 2093], [2637, 0.7, 1.0, 0.06, 1, 2637]],
	"lose": [[392, 0.0, 0.2, 0.15, 2, 380], [311, 0.13, 0.4, 0.15, 2, 290]],
	"boom": [[0, 0.0, 0.8, 0.5, 3, 0], [90, 0.0, 0.7, 0.6, 4, 28]],
	"hoof": [[180, 0.0, 0.05, 0.3, 4, 90], [170, 0.09, 0.05, 0.22, 4, 90], [190, 0.2, 0.05, 0.3, 4, 95]],
	"hum": [[110, 0.0, 0.5, 0.16, 5, 110], [220, 0.0, 0.5, 0.07, 5, 220]],
}

class Ui:
	static var P: Dictionary = LIGHT
	static var _tex := {}
	static var _font: Font = null
	static var _bold: Font = null
	static var _digits: Font = null
	static var _waves := {}

	static func col(key: String) -> Color:
		return Color(P[key])

	static func grad(stops: Array, across := false) -> Texture2D:
		var id := str(stops) + str(across)
		if _tex.has(id):
			return _tex[id]
		var img := Image.create(64 if across else 1, 1 if across else 64, false, Image.FORMAT_RGBA8)
		for i in 64:
			var at := i / 63.0
			var c := Color(str(stops[0]))
			for s in range(0, stops.size() - 2, 2):
				if at >= float(stops[s + 1]):
					c = Color(str(stops[s])).lerp(Color(str(stops[s + 2])), clampf((at - float(stops[s + 1])) / maxf(float(stops[s + 3]) - float(stops[s + 1]), 0.001), 0.0, 1.0))
			img.set_pixel(i if across else 0, 0 if across else i, c)
		_tex[id] = ImageTexture.create_from_image(img)
		return _tex[id]

	static func round_rect(r: Rect2, radii: Array) -> PackedVector2Array:
		var out := PackedVector2Array()
		var corners := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
		var dirs := [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]
		for i in 4:
			var rad: float = minf(radii[i], minf(r.size.x, r.size.y) / 2.0)
			if rad <= 0.5:
				out.append(corners[i])
				continue
			var centre: Vector2 = corners[i] + dirs[i] * rad
			for s in 6:
				out.append(centre + Vector2.from_angle(PI + i * PI / 2.0 + s / 5.0 * PI / 2.0) * rad)
		return out

	static func box(fill, edge := Color.TRANSPARENT, radius = 3, ph := 8.0, pv := 4.0, across := false) -> Box:
		var b := Box.new()
		if fill is Array:
			b.fill = grad(fill, across)
		elif fill is Color:
			b.tint = fill
		else:
			b.tint = Color.TRANSPARENT
		b.edge = edge
		b.radii = radius if radius is Array else [radius, radius, radius, radius]
		b.content_margin_left = ph
		b.content_margin_right = ph
		b.content_margin_top = pv
		b.content_margin_bottom = pv
		return b

	static func glyph(id: String, size := 16, c := Color.WHITE) -> Texture2D:
		var key := "i%s%d%s" % [id, size, c.to_html()]
		if not _tex.has(key):
			var hex := "#" + c.to_html(false)
			var body: String = PICS[id] if PICS.has(id) and not ICONS.has(id) else ICONS.get(id, "").replace("'C'", "'%s'" % hex)
			var img := Image.new()
			img.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='%s' stroke-width='%s' stroke-linecap='round' stroke-linejoin='round'>%s</svg>" % ["none" if PICS.has(id) and not ICONS.has(id) else hex, "2", body], size / 24.0)
			_tex[key] = ImageTexture.create_from_image(img)
		return _tex[key]

	static func font(bold := false) -> Font:
		if _font == null:
			_font = SystemFont.new()
			_font.font_names = PackedStringArray(["Tahoma", "Verdana", "Segoe UI", "DejaVu Sans", "sans-serif"])
			_bold = SystemFont.new()
			_bold.font_names = _font.font_names
			_bold.font_weight = 700
			_digits = SystemFont.new()
			_digits.font_names = PackedStringArray(["Consolas", "Lucida Console", "DejaVu Sans Mono", "monospace"])
			_digits.font_weight = 700
		return _bold if bold else _font

	static func make_theme() -> Theme:
		var t := Theme.new()
		t.default_font = font()
		t.default_font_size = 13
		for kind in ["Label", "Button", "OptionButton", "CheckBox", "LineEdit", "TextEdit", "RichTextLabel", "ProgressBar", "PopupMenu", "TooltipLabel"]:
			t.set_constant("outline_size", kind, 0)
			t.set_color("font_shadow_color", kind, Color.TRANSPARENT)
		var line := col("btnline")
		for kind in ["Button", "OptionButton"]:
			t.set_stylebox("normal", kind, box(P["btn"], line, 3, 11, 4))
			t.set_stylebox("hover", kind, box(P["btnhov"], line, 3, 11, 4))
			t.set_stylebox("pressed", kind, box(P["btnpress"], line, 3, 11, 4))
			t.set_stylebox("hover_pressed", kind, box(P["btnpress"], line, 3, 11, 4))
			t.set_stylebox("disabled", kind, box(col("track"), Color(line, 0.35), 3, 11, 4))
			t.set_stylebox("focus", kind, StyleBoxEmpty.new())
			for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
				t.set_color(c, kind, col("text"))
			t.set_color("font_disabled_color", kind, Color(col("muted"), 0.65))
		t.set_icon("arrow", "OptionButton", glyph("down", 13, col("grptxt")))
		t.set_constant("arrow_margin", "OptionButton", 7)
		t.set_stylebox("normal", "LineEdit", box(col("field"), col("fline"), 2, 7, 4))
		t.set_stylebox("read_only", "LineEdit", box(col("body"), col("line"), 2, 7, 4))
		t.set_stylebox("focus", "LineEdit", box(null, col("sel"), 2, 7, 4))
		t.set_color("font_color", "LineEdit", col("text"))
		t.set_color("font_placeholder_color", "LineEdit", Color(col("muted"), 0.75))
		t.set_color("caret_color", "LineEdit", col("text"))
		t.set_color("selection_color", "LineEdit", Color(col("sel"), 0.35))
		t.set_stylebox("normal", "TextEdit", box(col("field"), col("fline"), 2, 7, 5))
		t.set_stylebox("focus", "TextEdit", box(null, col("sel"), 2, 7, 5))
		t.set_color("font_color", "TextEdit", col("text"))
		t.set_color("font_placeholder_color", "TextEdit", Color(col("muted"), 0.75))
		t.set_color("caret_color", "TextEdit", col("text"))
		t.set_color("font_color", "Label", col("text"))
		t.set_color("default_color", "RichTextLabel", col("text"))
		t.set_font("bold_font", "RichTextLabel", font(true))
		for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
			t.set_color(c, "CheckBox", col("text"))
		for s in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
			t.set_stylebox(s, "CheckBox", box(null, Color.TRANSPARENT, 0, 2, 2))
		t.set_constant("h_separation", "CheckBox", 7)
		t.set_icon("checked", "CheckBox", tick_box(true))
		t.set_icon("unchecked", "CheckBox", tick_box(false))
		for k in ["grabber_offset", "center_grabber"]:
			t.set_constant(k, "HSlider", 0)
		t.set_stylebox("slider", "HSlider", box(col("track"), col("fline"), 3, 0, 3))
		t.set_stylebox("grabber_area", "HSlider", box(col("sel"), col("sel"), 3, 0, 3))
		t.set_stylebox("grabber_area_highlight", "HSlider", box(col("sel"), col("sel"), 3, 0, 3))
		for g in ["grabber", "grabber_highlight"]:
			t.set_icon(g, "HSlider", glyph("dot", 18, col("sel") if g == "grabber" else col("sel").lightened(0.2)))
		t.set_stylebox("background", "ProgressBar", box(col("field"), col("fline"), 3, 0, 0))
		t.set_stylebox("fill", "ProgressBar", box(P["go"], Color.TRANSPARENT, 3, 0, 0))
		t.set_color("font_color", "ProgressBar", col("text"))
		t.set_stylebox("panel", "PopupMenu", box(col("field"), col("fline"), 2, 5, 5))
		t.set_stylebox("hover", "PopupMenu", box(col("sel"), Color.TRANSPARENT, 0, 5, 3))
		t.set_color("font_color", "PopupMenu", col("text"))
		t.set_color("font_hover_color", "PopupMenu", Color.WHITE)
		for i in ["radio_checked", "checked"]:
			t.set_icon(i, "PopupMenu", glyph("check", 12, col("sel")))
		for i in ["radio_unchecked", "unchecked"]:
			t.set_icon(i, "PopupMenu", glyph("dot", 12, Color(0, 0, 0, 0)))
		t.set_constant("v_separation", "PopupMenu", 5)
		t.set_stylebox("panel", "TooltipPanel", box(Color("ffffe1"), Color("1a1a1a"), 2, 7, 4))
		t.set_color("font_color", "TooltipLabel", Color("1a1a1a"))
		t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
		for bar in ["VScrollBar", "HScrollBar"]:
			t.set_stylebox("scroll", bar, box(Color(col("track"), 0.6), Color.TRANSPARENT, 5, 5, 5))
			t.set_stylebox("grabber", bar, box(col("fline"), Color.TRANSPARENT, 5, 0, 0))
			t.set_stylebox("grabber_highlight", bar, box(col("sel"), Color.TRANSPARENT, 5, 0, 0))
			t.set_stylebox("grabber_pressed", bar, box(col("sel"), Color.TRANSPARENT, 5, 0, 0))
		t.set_stylebox("separator", "HSeparator", hline())
		t.set_constant("separation", "HSeparator", 7)
		t.set_constant("separation", "HBoxContainer", 8)
		t.set_constant("separation", "VBoxContainer", 7)
		t.set_constant("h_separation", "GridContainer", 8)
		t.set_constant("v_separation", "GridContainer", 8)
		t.set_constant("h_separation", "HFlowContainer", 6)
		t.set_constant("v_separation", "HFlowContainer", 6)
		return t

	static func hline() -> StyleBoxLine:
		var l := StyleBoxLine.new()
		l.color = col("line")
		return l

	static func tick_box(on: bool) -> Texture2D:
		var key := "tick%s%s" % [on, P["field"]]
		if not _tex.has(key):
			var img := Image.new()
			img.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='16' height='16'><rect x='1' y='1' width='14' height='14' rx='2' fill='#%s' stroke='#%s'/>%s</svg>" % [P["field"], P["fline"], "<path d='m4 8.200 2.800 2.800L12 5' fill='none' stroke='#1c9a2c' stroke-width='2.400' stroke-linecap='round' stroke-linejoin='round'/>" if on else ""], 1.0)
			_tex[key] = ImageTexture.create_from_image(img)
		return _tex[key]

	static func text(words: String, size := 13, c = null, bold := false) -> Label:
		var l := Label.new()
		l.text = words
		if size != 13:
			l.add_theme_font_size_override("font_size", size)
		if c != null:
			l.add_theme_color_override("font_color", c if c is Color else col(c))
		if bold:
			l.add_theme_font_override("font", font(true))
		return l

	static func para(words: String, c = "muted") -> Label:
		var l := text(words, 13, c)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.custom_minimum_size.x = 60
		return l

	static func dress(b: Button, kind: String) -> Button:
		if kind == "":
			return b
		var line := Color(str(P[kind][-2])).darkened(0.25)
		b.add_theme_stylebox_override("normal", box(P[kind], line, 3, 12, 4))
		b.add_theme_stylebox_override("hover", box(P[kind + "hov"], line, 3, 12, 4))
		b.add_theme_stylebox_override("pressed", box([str(P[kind][-2]), 0.0, str(P[kind][0]), 1.0], line, 3, 12, 4))
		for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			b.add_theme_color_override(c, Color.WHITE)
		b.add_theme_font_override("font", font(true))
		return b

	static func row(children: Array, sep := 8) -> HBoxContainer:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", sep)
		for c in children:
			h.add_child(c)
		return h

	static func stack(children: Array, sep := 7) -> VBoxContainer:
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", sep)
		for c in children:
			v.add_child(c)
		return v

	static func wide(c: Control, weight := 1.0) -> Control:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.size_flags_stretch_ratio = weight
		return c

	static func tall(c: Control) -> Control:
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
		return c

	static func gap(px := 0) -> Control:
		var c := Control.new()
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if px == 0:
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			c.custom_minimum_size = Vector2(px, px)
		return c

	static func pic(id: String, size := 16, c := Color.WHITE) -> TextureRect:
		var t := TextureRect.new()
		t.texture = glyph(id, size, c)
		t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return t

	static func scroll(inside: Control) -> ScrollContainer:
		var s := ScrollContainer.new()
		s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.size_flags_vertical = Control.SIZE_EXPAND_FILL
		inside.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pad := MarginContainer.new()
		pad.add_theme_constant_override("margin_right", 6)
		pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pad.add_child(inside)
		s.add_child(pad)
		return s

	static func commas(n: int) -> String:
		var s := str(absi(n))
		var out := ""
		while s.length() > 3:
			out = "," + s.right(3) + out
			s = s.left(-3)
		return ("-" if n < 0 else "") + s + out

	static func span_short(seconds: float) -> String:
		return "%d:%02d" % [int(seconds / 60.0), int(seconds) % 60]

	static func span(seconds: int) -> String:
		if seconds < 3600:
			return "%dm" % (seconds / 60)
		return "%dh %02dm" % [seconds / 3600, seconds / 60 % 60]

	static func wave(id: String) -> AudioStreamWAV:
		if _waves.has(id):
			return _waves[id]
		const RATE := 22050
		var long := 0.0
		for t in TONES[id]:
			long = maxf(long, t[1] + t[2])
		var n := int(long * RATE)
		var mix := PackedFloat32Array()
		mix.resize(n)
		for t in TONES[id]:
			var first := int(t[1] * RATE)
			var count := mini(int(t[2] * RATE), n - first)
			var phase := 0.0
			var low := 0.0
			for i in count:
				var at := float(i) / count
				var v := 0.0
				phase += lerpf(t[0], t[5], at) / RATE
				match int(t[4]):
					0: v = sin(phase * TAU) * (1.0 - at)
					1: v = (sin(phase * TAU) + 0.35 * sin(phase * TAU * 2.0) * (1.0 - at) + 0.15 * sin(phase * TAU * 3.0) * (1.0 - at)) * exp(-5.0 * at)
					2: v = (sin(phase * TAU) + 0.33 * sin(phase * TAU * 3.0) + 0.2 * sin(phase * TAU * 5.0)) * (1.0 - at)
					3:
						low = lerpf(low, randf_range(-1.0, 1.0), 0.45 if t[2] > 0.1 else 1.0)
						v = low * exp(-4.0 * at)
					4: v = sin(phase * TAU) * exp(-4.0 * at)
					5: v = absf(fposmod(phase, 1.0) * 4.0 - 2.0) - 1.0
				if int(t[4]) != 5:
					v *= minf(i / 40.0, 1.0)
				mix[first + i] += v * float(t[3])
		var bytes := PackedByteArray()
		bytes.resize(n * 2)
		for i in n:
			bytes.encode_s16(i * 2, int(clampf(mix[i], -1.0, 1.0) * 32000.0))
		var w := AudioStreamWAV.new()
		w.format = AudioStreamWAV.FORMAT_16_BITS
		w.mix_rate = RATE
		w.data = bytes
		if id == "hum":
			w.loop_mode = AudioStreamWAV.LOOP_FORWARD
			w.loop_end = n
		_waves[id] = w
		return w

	static func panel(title: String, into: Control, stretch := false, extra: Control = null) -> VBoxContainer:
		var outer := VBoxContainer.new()
		outer.add_theme_constant_override("separation", 0)
		outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if stretch:
			outer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var head := PanelContainer.new()
		head.add_theme_stylebox_override("panel", box(P["title"], Color.TRANSPARENT, [5, 5, 0, 0], 10, 4))
		var bar := row([text(title, 13, Color.WHITE, true), gap()])
		if extra != null:
			bar.add_child(extra)
		head.add_child(bar)
		outer.add_child(head)
		var shell := PanelContainer.new()
		shell.add_theme_stylebox_override("panel", box(col("body"), col("sel").lerp(col("line"), 0.45), [0, 0, 3, 3], 11, 9))
		shell.size_flags_vertical = Control.SIZE_EXPAND_FILL
		outer.add_child(shell)
		var body := VBoxContainer.new()
		shell.add_child(body)
		into.add_child(outer)
		return body

	static func tile(label: String, value: String, pic_id := "") -> PanelContainer:
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", box(col("field"), col("line"), 3, 10, 6))
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var v := text(value, 18, null, true)
		v.name = "v"
		var top := row([v], 6)
		if pic_id != "":
			top.add_child(pic(pic_id, 18))
			top.move_child(top.get_child(1), 0)
		p.add_child(stack([top, text(label, 11, "muted")], 0))
		return p

	static func make_stage(id: String) -> Stage:
		match id:
			"slots": return SlotStage.new()
			"dice": return DiceStage.new()
			"roulette": return RouletteStage.new()
			"plinko": return PlinkoStage.new()
			"crash": return CrashStage.new()
			"race": return RaceStage.new()
			"ticket": return LotteryStage.new()
			"spin": return WheelStage.new()
		return CoinStage.new()

	static func night(inside: Control, tall_px := 0) -> PanelContainer:
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", box(["2b2f3a", 0.0, "14161c", 1.0], Color("4a5265"), 4, 14, 10))
		p.custom_minimum_size.y = tall_px
		p.add_child(inside)
		return p

class Cursor extends Node:
	const GROUP := "wj_menus"
	var shut: Callable
	var _held := false
	var _left := 0.0

	func _init() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		process_physics_priority = -1000

	func _physics_process(_d: float) -> void:
		if _held and open_window() != null:
			var p = player()
			if p != null:
				p.admin_menu_active = true

	func player():
		var p = Globals.get_player_by_id(Network.steam_id) if Globals.main != null else null
		return p if is_instance_valid(p) else null

	func open_window():
		for w in get_tree().get_nodes_in_group(GROUP):
			if is_instance_valid(w) and not w.is_queued_for_deletion() and w.visible and not w.get_meta("closing", false):
				return w
		return null

	func buy_menu():
		var level = Globals.get_level() if Globals.main != null else null
		if level == null or not is_instance_valid(level.gamemode):
			return null
		return level.gamemode.get_node_or_null("interface/buy_menu")

	func opening(window: Control) -> void:
		window.add_to_group(GROUP)
		window.set_meta("closing", false)
		for other in get_tree().get_nodes_in_group(GROUP):
			if other != window and not other.is_queued_for_deletion() and other.visible and not other.get_meta("closing", false) and other.has_method("shut"):
				other.shut()
		close_game_menus()
		_process(0.0)

	func close_game_menus() -> void:
		var p = player()
		if p == null:
			return
		p.pause_menu.visible = false
		var buy = buy_menu()
		if buy != null and p.buy_menu_active:
			buy.toggle(false, true)

	func _process(delta: float) -> void:
		var p = player()
		if p == null:
			_held = false
			return
		var w = open_window()
		if w != null and _held and (p.pause_menu.visible or p.buy_menu_active):
			w.shut()
			w = open_window()
		if w != null:
			_held = true
			_left = 0.1
			p.admin_menu_active = true
		elif _held:
			_left -= delta
			if _left <= 0.0:
				_held = false
				p.admin_menu_active = false

	func _input(e: InputEvent) -> void:
		if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F9:
			lock()

	func lock() -> void:
		if shut.is_valid():
			shut.call()
		get_viewport().gui_release_focus()
		close_game_menus()
		_held = false
		var p = player()
		if p == null:
			return
		p.admin_menu_active = false
		p.buy_menu_active = false
		p.is_typing = false
		Input.action_release("show_inventory")
		if get_window().has_focus():
			Globals.app_focused = true
		if p.avatar is Human:
			p.avatar.free_mouse_override = false
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

class Pop extends Button:
	var over: Control = null
	var sheet: PanelContainer = null

	func _init() -> void:
		focus_mode = Control.FOCUS_NONE
		pressed.connect(func(): shut_pop() if over != null else open_pop())

	func fill(_into: PanelContainer) -> void:
		pass

	func open_pop() -> void:
		var layer := get_canvas_layer_node()
		if layer == null:
			return
		over = Control.new()
		over.theme = Ui.make_theme()
		over.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		over.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
				shut_pop())
		sheet = PanelContainer.new()
		sheet.add_theme_stylebox_override("panel", Ui.box(Ui.col("field"), Ui.col("fline"), 3, 4, 4))
		over.add_child(sheet)
		fill(sheet)
		layer.add_child(over)
		_place()

	func shut_pop() -> void:
		if over != null:
			over.queue_free()
			over = null

	func is_open() -> bool:
		return over != null

	func _place() -> void:
		var at := get_global_rect()
		var room := over.get_viewport_rect().size
		sheet.reset_size()
		var big := sheet.size
		var y := at.end.y + 2.0
		if y + big.y > room.y - 6.0:
			y = at.position.y - big.y - 2.0
		sheet.position = Vector2(clampf(at.position.x, 6.0, maxf(room.x - big.x - 6.0, 6.0)), clampf(y, 6.0, maxf(room.y - big.y - 6.0, 6.0)))

	func _process(_d: float) -> void:
		if over == null:
			return
		if not is_visible_in_tree():
			shut_pop()
		else:
			_place()

	func _exit_tree() -> void:
		shut_pop()

class Drop extends Pop:
	signal item_selected(index: int)
	var items: Array = []
	var selected := -1
	var item_count: int:
		get: return items.size()

	func _ready() -> void:
		alignment = HORIZONTAL_ALIGNMENT_LEFT
		icon = Ui.glyph("down", 12, Ui.col("grptxt"))
		icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		clip_text = true

	func add_item(t: String) -> void:
		items.append([t, null])
		if selected < 0:
			select(0)

	func clear() -> void:
		items.clear()
		select(-1)

	func select(i: int) -> void:
		selected = i
		text = str(items[i][0]) if i >= 0 and i < items.size() else ""

	func get_item_text(i: int) -> String:
		return str(items[i][0]) if i >= 0 and i < items.size() else ""

	func set_item_metadata(i: int, v) -> void:
		items[i][1] = v

	func get_item_metadata(i: int):
		return items[i][1]

	func fill(into: PanelContainer) -> void:
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 0)
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for i in items.size():
			var b := Button.new()
			b.text = str(items[i][0])
			b.focus_mode = Control.FOCUS_NONE
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.custom_minimum_size.y = 26
			var on := i == selected
			for s in ["normal", "hover", "pressed"]:
				b.add_theme_stylebox_override(s, Ui.box(Ui.col("sel") if on or s != "normal" else Color.TRANSPARENT, Color.TRANSPARENT, 2, 8, 2))
			b.add_theme_color_override("font_color", Color.WHITE if on else Ui.col("text"))
			b.add_theme_color_override("font_hover_color", Color.WHITE)
			b.add_theme_color_override("font_pressed_color", Color.WHITE)
			b.pressed.connect(func():
				select(i)
				shut_pop()
				item_selected.emit(i))
			list.add_child(b)
		var sc := ScrollContainer.new()
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sc.custom_minimum_size = Vector2(maxf(size.x - 8.0, list.get_combined_minimum_size().x + 14.0), minf(items.size() * 26.0, 312.0))
		sc.add_child(list)
		into.add_child(sc)

class Swatch extends Pop:
	signal color_changed(c: Color)
	var color := Color.WHITE:
		set(v):
			color = v
			queue_redraw()
	var edit_alpha := true

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size).grow(-5.0)
		draw_rect(r, Color("9a9a9a"))
		for x in ceili(r.size.x / 6.0):
			for y in ceili(r.size.y / 6.0):
				if (x + y) % 2 == 0:
					draw_rect(Rect2(r.position + Vector2(x, y) * 6.0, Vector2(6, 6)).intersection(r), Color("d8d8d8"))
		draw_rect(r, color)
		draw_rect(r, Color(0, 0, 0, 0.6), false, 1.0)

	func fill(into: PanelContainer) -> void:
		var p := ColorPicker.new()
		p.picker_shape = ColorPicker.SHAPE_HSV_RECTANGLE
		p.edit_alpha = edit_alpha
		p.sampler_visible = false
		p.color_modes_visible = false
		p.presets_visible = false
		p.can_add_swatches = false
		p.color = color
		p.color_changed.connect(func(c):
			color = c
			color_changed.emit(c))
		into.add_child(p)

class Updates extends Node:
	signal changed
	const RAW := "https://raw.githubusercontent.com/ohsafety/weejohns/main/"
	const PAGE := "https://github.com/ohsafety/weejohns#install"
	const GROUP := "wj_update_cards"
	var base := RAW
	var key := ""
	var folder := ""
	var title := ""
	var version := ""
	var get_opt: Callable
	var set_opt: Callable
	var state := "idle"
	var latest := {}
	var problem := ""
	var later := false
	var card: PanelContainer = null
	var root := OS.get_executable_path().get_base_dir()

	func _ready() -> void:
		if bool(get_opt.call("updates")):
			await get_tree().create_timer(2.0, true, false, true).timeout
			check()

	static func newer(a: String, b: String) -> bool:
		var x := a.split(".")
		var y := b.split(".")
		for i in maxi(x.size(), y.size()):
			var p := int(x[i]) if i < x.size() else 0
			var q := int(y[i]) if i < y.size() else 0
			if p != q:
				return p > q
		return false

	func _set_state(to: String, why := "") -> void:
		state = to
		problem = why
		_card()
		changed.emit()

	func _fetch(path: String, most: int, back: Callable) -> void:
		var http := HTTPRequest.new()
		http.timeout = 30.0
		http.body_size_limit = most
		add_child(http)
		http.request_completed.connect(func(result: int, code: int, _h, body: PackedByteArray):
			http.queue_free()
			back.call(body if result == HTTPRequest.RESULT_SUCCESS and code == 200 else null))
		if http.request(base + path) != OK:
			http.queue_free()
			back.call(null)

	func check() -> void:
		if state in ["checking", "working", "done"]:
			return
		_set_state("checking")
		_fetch("version.json", 65536, func(body):
			var all = JSON.parse_string(body.get_string_from_utf8()) if body != null else null
			var mine = all.get(key) if all is Dictionary else null
			if not (mine is Dictionary and str(mine.get("version", "")).replace(".", "").is_valid_int() and str(mine.get("sha256", "")).length() == 64):
				_set_state("failed", "Couldn't reach GitHub to check.")
				return
			latest = mine
			if not newer(str(mine.version), version):
				_set_state("current")
				return
			_set_state("available")
			if bool(get_opt.call("auto_update")):
				install())

	func install() -> void:
		if state in ["working", "done"] or latest.is_empty():
			return
		if RegEx.create_from_string("^([a-z]+/)?main\\.gd$").search(str(latest.get("file", ""))) == null:
			_set_state("failed", "The update list doesn't look right, so nothing was downloaded.")
			return
		_set_state("working")
		_fetch(str(latest.get("file", "")), 8388608, func(body):
			if body == null:
				_set_state("failed", "The download didn't work. Try again in a moment.")
				return
			var text_of: String = body.get_string_from_utf8()
			var ctx := HashingContext.new()
			ctx.start(HashingContext.HASH_SHA256)
			ctx.update(body)
			if ctx.finish().hex_encode() != str(latest.sha256):
				_set_state("failed", "The download doesn't match what was published, so it wasn't used. If it's brand new, try again in ten minutes.")
				return
			if not text_of.contains('VERSION := "%s"' % latest.version):
				_set_state("failed", "The download isn't version %s, so it wasn't used." % latest.version)
				return
			var trial := GDScript.new()
			trial.source_code = text_of
			if trial.reload() != OK:
				_set_state("failed", "Version %s doesn't work with this version of the game, so you're keeping yours." % latest.version)
				return
			var done := _put(body)
			if done == 0:
				_set_state("failed", "Couldn't replace the mod's files. Get it from the download page instead.")
			else:
				print("[%s] Updated to %s, %d copies" % [folder, latest.version, done])
				_set_state("done"))

	func _put(body: PackedByteArray) -> int:
		var done := 0
		for dir in [root.path_join(folder), root.path_join("mods").path_join(folder)]:
			if FileAccess.file_exists(dir.path_join("main.gd")):
				var ok := _write(dir.path_join("main.gd"), body)
				if ok:
					_write(dir.path_join("mod.json"), _about(FileAccess.get_file_as_string(dir.path_join("mod.json")) if FileAccess.file_exists(dir.path_join("mod.json")) else ""))
				else:
					return 0
				done += 1
		var mods := root.path_join("mods")
		if DirAccess.dir_exists_absolute(mods):
			for f in DirAccess.get_files_at(mods):
				if f.get_extension().to_lower() == "zip" and _in_zip(mods.path_join(f), body):
					done += 1
		return done

	func _about(now: String) -> PackedByteArray:
		var d = JSON.parse_string(now) if now != "" else null
		if not d is Dictionary:
			d = {"name": title, "enabled": true}
		d["version"] = str(latest.version)
		return JSON.stringify(d).to_utf8_buffer()

	func _write(path: String, body: PackedByteArray) -> bool:
		var f := FileAccess.open(path + ".new", FileAccess.WRITE)
		if f == null:
			return false
		f.store_buffer(body)
		f.close()
		if FileAccess.get_file_as_bytes(path + ".new") != body:
			DirAccess.remove_absolute(path + ".new")
			return false
		if DirAccess.rename_absolute(path + ".new", path) != OK:
			DirAccess.remove_absolute(path + ".new")
			return false
		return true

	func _in_zip(path: String, body: PackedByteArray) -> bool:
		var zip := ZIPReader.new()
		if zip.open(path) != OK:
			return false
		var names := zip.get_files()
		if not names.has(folder + "/main.gd"):
			zip.close()
			return false
		var fresh := ZIPPacker.new()
		var temp := OS.get_user_data_dir().path_join("wj_update_%s.zip" % key)
		if fresh.open(temp) != OK:
			zip.close()
			return false
		for n in names:
			if n.ends_with("/"):
				continue
			var data := zip.read_file(n)
			if n == folder + "/main.gd":
				data = body
			elif n == folder + "/mod.json":
				data = _about(data.get_string_from_utf8())
			fresh.start_file(n)
			fresh.write_file(data)
			fresh.close_file()
		fresh.close()
		zip.close()
		var whole := FileAccess.get_file_as_bytes(temp)
		DirAccess.remove_absolute(temp)
		return not whole.is_empty() and _write(path, whole)

	func _process(_d: float) -> void:
		if card == null:
			return
		var menu = Globals.main.main_menu if Globals.main != null else null
		card.visible = Network.lobby_id == 0 and menu != null and is_instance_valid(menu) and menu.is_visible_in_tree() \
				and not get_tree().get_nodes_in_group("wj_menus").any(func(o): return is_instance_valid(o) and o.visible)
		var y := 14.0
		for c in get_tree().get_nodes_in_group(GROUP):
			if c == card:
				break
			if c.visible:
				y += c.size.y + 8.0
		card.position = Vector2(card.get_viewport_rect().size.x - card.size.x - 14.0, y)

	func _card() -> void:
		if card != null:
			card.get_parent().queue_free()
			card = null
		var silent := state == "failed" and latest.is_empty()
		if later or silent or not state in ["available", "working", "done", "failed"]:
			return
		var layer := CanvasLayer.new()
		layer.layer = 1062
		add_child(layer)
		card = PanelContainer.new()
		card.theme = Ui.make_theme()
		card.add_theme_stylebox_override("panel", Ui.box(["ffffff", 0.0, "ffffe1", 0.4, "f7f3c8", 1.0], Color("7a7a66"), 7, 14, 10))
		card.custom_minimum_size.x = 380
		card.add_to_group(GROUP)
		layer.add_child(card)
		var all := Ui.stack([], 7)
		card.add_child(all)
		var dark := Color("1a1a1a")
		var line := func(t: String) -> void:
			var l := Ui.para(t, "text")
			l.add_theme_color_override("font_color", dark)
			if l.label_settings != null:
				l.label_settings = l.label_settings.duplicate()
				l.label_settings.font_color = dark
			all.add_child(l)
		var heads := {"available": "%s %s is out" % [title, latest.get("version", "")], "working": "Updating %s..." % title, "done": "%s is updated" % title, "failed": "%s didn't update" % title}
		all.add_child(Ui.row([Ui.pic("logo", 24), Ui.text(heads[state], 15, Color("0a3a96"), true)], 9))
		match state:
			"available":
				line.call("You have %s." % version)
				for n in (latest.get("notes", []) as Array).slice(0, 4):
					line.call("- " + str(n).left(140))
				all.add_child(Ui.row([_push("Update now", install, "go"), _push("Later", func():
					later = true
					_card()), Ui.gap()]))
				var keep := CheckBox.new()
				keep.text = "Always update by itself from now on"
				keep.focus_mode = Control.FOCUS_NONE
				for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
					keep.add_theme_color_override(c, dark)
				keep.button_pressed = bool(get_opt.call("auto_update"))
				keep.toggled.connect(func(v): set_opt.call("auto_update", v))
				all.add_child(keep)
			"done":
				line.call("Version %s is in place. Restart the game to start using it." % latest.version)
				all.add_child(Ui.row([_push("Got it", func():
					later = true
					_card(), "main"), Ui.gap()]))
			"failed":
				line.call(problem)
				all.add_child(Ui.row([_push("Try again", func():
					state = "available"
					install(), "main"), _push("Download page", func(): OS.shell_open(PAGE)), _push("Later", func():
					later = true
					_card()), Ui.gap()]))

	func _push(t: String, what: Callable, kind := "") -> Button:
		var b := Button.new()
		b.text = t
		b.focus_mode = Control.FOCUS_NONE
		Ui.dress(b, kind)
		b.pressed.connect(func(): what.call())
		return b

	func rows(p: Page, into: Control) -> void:
		var line := Ui.row([])
		into.add_child(line)
		var draw_it := func() -> void:
			if not is_instance_valid(line):
				return
			for c in line.get_children():
				c.queue_free()
			var words: String = {"idle": "Version %s." % version, "checking": "Version %s. Checking..." % version, "current": "Version %s, the newest there is." % version,
				"available": "Version %s. %s is out." % [version, latest.get("version", "")], "working": "Downloading %s..." % latest.get("version", ""),
				"done": "%s is in place. Restart the game to start using it." % latest.get("version", ""), "failed": "Version %s. %s" % [version, problem]}[state]
			line.add_child(Ui.wide(Ui.para(words, "text")))
			if state in ["available", "failed"] and not latest.is_empty():
				line.add_child(p.button("Update now", func():
					state = "available"
					install(), "go"))
			elif state in ["idle", "current", "failed"]:
				line.add_child(p.button("Check now", check))
		draw_it.call()
		changed.connect(draw_it)
		line.tree_exiting.connect(func():
			if changed.is_connected(draw_it):
				changed.disconnect(draw_it))
		into.add_child(p.check("Look for updates when the game starts", bool(get_opt.call("updates")), func(v): set_opt.call("updates", v), "Asks GitHub which version is the newest. Nothing about you is sent."))
		into.add_child(p.check("Install them by itself", bool(get_opt.call("auto_update")), func(v): set_opt.call("auto_update", v), "Downloads and swaps in the new version. It starts the next time you open the game."))

class JoinButton extends Button:
	const HOST := "76561199046443969"
	const LOOK_EVERY := 30.0
	var m
	var lobby := 0
	var full := false
	var waiting := false
	var _asked := false
	var _join_after := false
	var _next := 0.0
	var _give_up := 0.0
	var _shown := false
	var _head: Label
	var _line: Label

	func _ready() -> void:
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		anchor_left = 0.5
		anchor_right = 0.5
		anchor_top = 1.0
		anchor_bottom = 1.0
		offset_left = -165
		offset_right = 165
		offset_top = -78
		offset_bottom = -22
		for s in [["normal", "4aa93f", "2c7d25"], ["hover", "5cc14f", "359330"], ["pressed", "2c7d25", "236a1d"]]:
			add_theme_stylebox_override(s[0], Ui.box([s[1], 0.0, s[2], 1.0], Color(1, 1, 1, 0.55), 7, 10, 6))
		_head = Ui.text("Join Wee Johns", 18, Color.WHITE, true)
		_line = Ui.text("Looking for the server...", 12, Color(1, 1, 1, 0.92))
		var both := Ui.stack([_head, _line], 0)
		both.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var inside := Ui.row([Ui.pic("logo", 34), both], 12)
		inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
		inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for c in inside.find_children("*", "Control", true, false):
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(inside)
		pressed.connect(go)
		Steam.lobby_match_list.connect(_on_list)
		Steam.lobby_data_update.connect(func(_ok, id, _who): _on_data(int(id)))

	func on_main_page() -> bool:
		var menu = Globals.main.main_menu
		return Network.lobby_id == 0 and menu.is_visible_in_tree() and menu.MenuTabContainer.current_tab == 0

	func _process(delta: float) -> void:
		var here := on_main_page()
		visible = here
		if Network.lobby_id != 0:
			waiting = false
			_join_after = false
			_shown = false
			return
		if here and not _shown:
			_next = 0.0
		_shown = here
		_next -= delta
		if _next <= 0.0 and here:
			look()
		if _asked:
			_give_up -= delta
			if _give_up <= 0.0:
				_asked = false
				_missing()

	func look() -> void:
		_next = 6.0 if waiting else LOOK_EVERY
		if not Steam.loggedOn():
			say("Steam is offline")
			return
		_asked = true
		_give_up = 8.0
		Steam.addRequestLobbyListStringFilter("wjserver", "1", 0)
		Steam.addRequestLobbyListDistanceFilter(Steam.LOBBY_DISTANCE_FILTER_WORLDWIDE)
		Steam.requestLobbyList()

	func is_ours(id: int) -> bool:
		return Steam.getLobbyData(id, "wjserver") == "1" and Steam.getLobbyData(id, "wj_host") in ["", HOST]

	func _on_list(lobbies: Array) -> void:
		var best := 0
		for l in lobbies:
			var id := int(l)
			if is_ours(id) and (best == 0 or Steam.getLobbyData(id, "wj_host") == HOST):
				best = id
		if best != 0:
			_found(best)
		elif _asked:
			var last := int(m.pref("server_lobby", 0))
			if last != 0:
				_give_up = 4.0
				Steam.requestLobbyData(last)
			else:
				_asked = false
				_missing()

	func _on_data(id: int) -> void:
		if _asked and id == int(m.pref("server_lobby", 0)) and is_ours(id):
			_found(id)

	func _found(id: int) -> void:
		_asked = false
		lobby = id
		if int(m.pref("server_lobby", 0)) != id:
			m.set_pref("server_lobby", id)
		var on: int = Steam.getNumLobbyMembers(id)
		var most: int = Steam.getLobbyMemberLimit(id)
		full = most > 0 and on >= most
		if full:
			say("Full, %d of %d. You'll join when there's room" % [on, most] if waiting else "Full, %d of %d. Click to wait for a slot" % [on, most])
			if _join_after:
				_join_after = false
				waiting = true
				_next = 6.0
				say("Full, %d of %d. You'll join when there's room" % [on, most])
			return
		var mode := _named(id, "mode_name", Globals.gamemode_references).capitalize().replace("Vip", "VIP")
		var map := _named(id, "level_name", Globals.level_references)
		say("%d of %d playing%s" % [on, most, "  ·  %s on %s" % [mode, map] if mode != "" and not "_" in map and map != "" else ""])
		if waiting or _join_after:
			waiting = false
			_join_after = false
			_join()

	func _named(id: int, key: String, from: Array) -> String:
		var v := str(Steam.getLobbyData(id, key))
		if not v.is_valid_int():
			return v
		var i := int(v)
		return str(from[i].name) if i > 0 and i < from.size() and from[i] != null else ""

	func _missing() -> void:
		lobby = 0
		full = false
		_join_after = false
		say("Still looking. Click to stop" if waiting else "Can't find it right now. Click to look again")

	func say(t: String) -> void:
		_line.text = t
		_head.text = "Waiting for a slot" if waiting else "Join Wee Johns"

	func _join() -> void:
		say("Joining...")
		_next = 5.0
		Network.join_lobby(lobby)

	func go() -> void:
		if Network.lobby_id != 0:
			return
		if waiting:
			waiting = false
			_next = 0.0
			say("Stopped waiting")
		elif lobby != 0 and not full:
			_join()
		else:
			_join_after = true
			say("Looking for the server...")
			look()

const RARITY := [["Junk", "8a8f98"], ["Common", "8b97a8"], ["Uncommon", "35a344"], ["Rare", "2f7df0"], ["Epic", "a040e6"], ["Legendary", "f09a00"]]
const DUELS := {"flip": ["Coinflip", "Fifty-fifty. Winner takes both stakes."], "dice": ["Dice duel", "Both roll 1 to 100. High roll wins."], "cards": ["High card", "One card each. The higher card wins."], "rps": ["Rock paper scissors", "Pick your throw. Draws cost nothing."]}

class Page extends VBoxContainer:
	var m
	var w

	func build() -> void:
		pass

	func refresh(_topic: String) -> void:
		pass

	func clear(node: Node) -> void:
		for c in node.get_children():
			node.remove_child(c)
			c.queue_free()

	func button(label: String, action: Callable, kind := "", hint := "", pic_id := "") -> Button:
		var b := Button.new()
		b.text = label
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if pic_id != "":
			b.icon = Ui.glyph(pic_id, 15, Color.WHITE if kind != "" else Ui.col("grptxt"))
		Ui.dress(b, kind)
		b.pressed.connect(func():
			m.sound("click")
			action.call())
		b.mouse_entered.connect(func(): w.hint(hint))
		b.mouse_exited.connect(func(): w.hint(""))
		return b

	func hinted(c: Control, t: String) -> void:
		if not c.has_meta("hint"):
			c.mouse_entered.connect(func(): w.hint(str(c.get_meta("hint"))))
			c.mouse_exited.connect(func(): w.hint(""))
		c.set_meta("hint", t)

	func field(placeholder: String, width := 0, value := "") -> LineEdit:
		var f := LineEdit.new()
		f.placeholder_text = placeholder
		f.text = value
		if width > 0:
			f.custom_minimum_size.x = width
		else:
			f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		return f

	func choice(options: Array, picked: int, changed: Callable, width := 0) -> Drop:
		var o := Drop.new()
		for x in options:
			o.add_item(str(x))
		if picked >= 0 and picked < options.size():
			o.select(picked)
		o.item_selected.connect(func(i):
			m.sound("click")
			changed.call(i))
		o.custom_minimum_size.x = width
		return o

	func check(label: String, on: bool, changed: Callable, hint := "") -> CheckBox:
		var c := CheckBox.new()
		c.text = label
		c.button_pressed = on
		c.focus_mode = Control.FOCUS_NONE
		c.toggled.connect(func(v):
			m.sound("click")
			changed.call(v))
		c.mouse_entered.connect(func(): w.hint(hint))
		c.mouse_exited.connect(func(): w.hint(""))
		return c

	func slider(label: String, from: float, to: float, step: float, value: float, show_it: Callable, changed: Callable, hint := "") -> HBoxContainer:
		var s := HSlider.new()
		s.min_value = from
		s.max_value = to
		s.step = step
		s.value = value
		s.focus_mode = Control.FOCUS_NONE
		s.custom_minimum_size = Vector2(170, 22)
		var out := Ui.text(show_it.call(value), 13, null, true)
		out.custom_minimum_size.x = 74
		out.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var name_label := Ui.text(label)
		name_label.custom_minimum_size.x = 150
		s.value_changed.connect(func(v):
			out.text = show_it.call(v)
			changed.call(v))
		s.mouse_entered.connect(func(): w.hint(hint))
		s.mouse_exited.connect(func(): w.hint(""))
		return Ui.row([name_label, Ui.wide(s), out])

class NavButton extends Button:
	var m
	var on := false

	var _tag: Control = null

	func mark(show_it: bool) -> void:
		if show_it and _tag == null:
			_tag = Shop.tag("%", 11)
			_tag.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
			_tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			_tag.grow_vertical = Control.GROW_DIRECTION_BOTH
			_tag.position.x -= 6
			add_child(_tag)
		elif not show_it and _tag != null:
			_tag.queue_free()
			_tag = null

	func paint() -> void:
		var c: Color = Color.WHITE if on else Ui.col("navtxt")
		for s in ["normal", "hover", "pressed", "hover_pressed"]:
			var fill = Ui.P["main"] if on else (Ui.col("navhov") if s != "normal" else null)
			add_theme_stylebox_override(s, Ui.box(fill, Color.TRANSPARENT, 3, 9, 4))
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
			add_theme_color_override(k, c)
		add_theme_font_override("font", Ui.font(on))
		icon = icon_for(c)

	func icon_for(c: Color) -> Texture2D:
		return Ui.glyph(get_meta("pic"), 17, c)

class Win extends Control:
	var m
	var _fade: Tween = null
	var mode := "player"
	var page := ""
	var body: Page = null
	var frame: PanelContainer
	var holder: MarginContainer
	var side: VBoxContainer
	var nav := {}
	var status: Label
	var status_right: Label
	var coin_label: Label
	var level_label: Label
	var mute_button: Button
	var ask_box: Control = null
	var ask_note: Label = null
	var open_bets: BetChips
	var game: Stage = null
	var lines: Array = []
	var shown_coins := -1.0
	var bubble: PanelContainer
	var bubble_text: Label
	var bubble_tween: Tween = null
	var grab := Vector2.INF
	var usual := ""

	const PAGES := {
		"home": ["Home", "home"], "games": ["Games", "games"], "stocks": ["Stocks", "stocks"], "duel": ["Challenge", "duel"], "level": ["Level and rewards", "level"],
		"colours": ["Name colours", "colours"], "titles": ["Titles", "titles"], "top": ["Leaderboard", "top"], "people": ["Players", "people"],
		"info": ["Rules and info", "info"], "gear": ["Menu settings", "gear"],
		"dash": ["Overview", "home"], "staff": ["Players", "people"], "match": ["Maps and modes", "map"], "log": ["Game log", "log"],
		"fun": ["Fun", "fun"], "roles": ["Roles", "shield"], "vips": ["VIP members", "level"], "looks": ["Titles and colours", "colours"], "wild": ["Monsters and guards", "wild"], "mega": ["Announce", "mega"], "term": ["Console", "term"],
		"lobby": ["Your lobby", "home"], "mine": ["Players", "people"], "rounds": ["Maps and rounds", "map"], "run": ["Runs itself", "speed"],
		"give": ["Give items", "level"], "bans": ["Bans", "shield"], "hlog": ["Game log", "log"]}

	func allowed(all: Array) -> Array:
		const NEEDS := {"match": "match", "roles": "roles", "vips": "vip", "looks": "looks", "log": "log", "fun": "fun", "wild": "fun", "mega": "announce"}
		var me: Dictionary = m.data.get("me", {})
		var out: Array = []
		for g in all:
			var pages: Array = g[1].filter(func(p): return not NEEDS.has(p) or (me.perms.has(NEEDS[p]) if me.has("perms") else not p in ["roles", "vips", "looks"]))
			if not pages.is_empty():
				out.append([g[0], pages])
		return out

	func groups() -> Array:
		match mode:
			"admin":
				return allowed([["Right now", ["dash", "staff", "match"]], ["People", ["roles", "vips", "looks"]], ["Records", ["log"]], ["Tools", ["fun", "wild", "mega", "term"]]])
			"host":
				return [["Your lobby", ["lobby", "mine", "rounds", "run"]], ["Records", ["hlog", "bans"]], ["Tools", ["give", "fun", "wild", "mega"]], ["This PC", ["gear"]]]
		if m.on_wj():
			return [["Start", ["home"]], ["Play", ["games", "duel"] + (["stocks"] if m.data.get("me", {}).get("stocks", false) else [])], ["You", ["level", "colours", "titles"]], ["Server", ["top", "people", "info"]], ["This PC", ["gear"]]]
		return [["Start", ["home"]], ["This PC", ["gear"]]]

	func _ready() -> void:
		theme = Ui.make_theme()
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP
		visible = false
		var dim := ColorRect.new()
		dim.color = Color(0.02, 0.05, 0.14, 0.45)
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dim)
		frame = PanelContainer.new()
		var shell := Ui.box(Color("0a54cc") if Ui.P == LIGHT else Color("1b3b63"), Color("0a3a96") if Ui.P == LIGHT else Color("0e2240"), [9, 9, 4, 4], 3, 0)
		shell.content_margin_bottom = 3
		shell.shadow = StyleBoxFlat.new()
		shell.shadow.bg_color = Color(0, 0, 0, 0.25)
		shell.shadow.shadow_color = Color(0, 0, 0, 0.4)
		shell.shadow.shadow_size = 18
		shell.shadow.set_corner_radius_all(9)
		frame.add_theme_stylebox_override("panel", shell)
		frame.custom_minimum_size = Vector2(1160, 664)
		frame.size = frame.custom_minimum_size
		add_child(frame)
		var all := VBoxContainer.new()
		all.add_theme_constant_override("separation", 0)
		frame.add_child(all)
		all.add_child(_title_bar())
		var mid := HBoxContainer.new()
		mid.add_theme_constant_override("separation", 0)
		mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		all.add_child(mid)
		var left := PanelContainer.new()
		left.add_theme_stylebox_override("panel", Ui.box(Ui.P["side"], Color.TRANSPARENT, 0, 9, 9))
		left.custom_minimum_size.x = 192
		side = VBoxContainer.new()
		side.add_theme_constant_override("separation", 9)
		left.add_child(side)
		mid.add_child(left)
		var right := PanelContainer.new()
		right.add_theme_stylebox_override("panel", Ui.box(Ui.col("desk"), Color.TRANSPARENT, 0, 0, 0))
		right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		right.clip_contents = true
		mid.add_child(right)
		holder = MarginContainer.new()
		for s in ["left", "right", "top", "bottom"]:
			holder.add_theme_constant_override("margin_" + s, 12)
		right.add_child(holder)
		var foot := PanelContainer.new()
		foot.add_theme_stylebox_override("panel", Ui.box(Ui.col("body"), Ui.col("line"), [0, 0, 2, 2], 10, 3))
		status = Ui.text("", 12, "muted")
		status.clip_text = true
		status_right = Ui.text("", 12, "muted")
		foot.add_child(Ui.row([Ui.wide(status), status_right]))
		all.add_child(foot)
		bubble = PanelContainer.new()
		bubble.add_theme_stylebox_override("panel", Ui.box(Color("ffffe1"), Color("6b6b5a"), 5, 14, 8))
		bubble_text = Ui.text("", 13, Color("1a1a1a"))
		bubble_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bubble_text.custom_minimum_size.x = 360
		bubble_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bubble.add_child(bubble_text)
		bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bubble.modulate.a = 0.0
		add_child(bubble)
		build_side()

	func _title_bar() -> Control:
		var bar := PanelContainer.new()
		bar.add_theme_stylebox_override("panel", Ui.box(Ui.P["title"], Color.TRANSPARENT, [8, 8, 0, 0], 10, 0))
		bar.custom_minimum_size.y = 36
		var name_text := Ui.text({"player": "Wee Johns", "admin": "Wee Johns admin", "host": "Lobby tools"}[mode], 15, Color.WHITE, true)
		name_text.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.4))
		level_label = Ui.text("", 13, Color.WHITE, true)
		coin_label = Ui.text("", 14, Color.WHITE, true)
		var chip := PanelContainer.new()
		chip.name = "chip"
		chip.add_theme_stylebox_override("panel", Ui.box(Color(0, 0, 0, 0.22), Color(1, 1, 1, 0.25), 10, 10, 1))
		chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		chip.add_child(Ui.row([level_label, Ui.pic("coin", 17), coin_label], 7))
		mute_button = _corner("sound", "main", func():
			m.set_pref("mute", not bool(m.pref("mute", false)))
			m.hum(0.0)
			_mute_icon()
			m.sound("click"))
		_mute_icon()
		open_bets = BetChips.new()
		open_bets.m = m
		open_bets.w = self
		bar.add_child(Ui.row([Ui.pic("logo", 20), name_text, Ui.gap(), open_bets, chip, mute_button, _corner("close", "red", m.close_menu)], 7))
		bar.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
				grab = frame.position - get_global_mouse_position() if e.pressed else Vector2.INF
			elif e is InputEventMouseMotion and grab != Vector2.INF:
				frame.position = (get_global_mouse_position() + grab).clamp(Vector2(-900, 0), size - Vector2(160, 40)))
		return bar

	func _corner(id: String, kind: String, action: Callable) -> Button:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(25, 23)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.icon = Ui.glyph(id, 13, Color.WHITE)
		for s in [["normal", kind], ["hover", kind + "hov"], ["pressed", kind]]:
			b.add_theme_stylebox_override(s[0], Ui.box(Ui.P[s[1]], Color(1, 1, 1, 0.75), 4, 4, 2))
		b.pressed.connect(action)
		return b

	func _mute_icon() -> void:
		mute_button.icon = Ui.glyph("mute" if bool(m.pref("mute", false)) else "sound", 15, Color.WHITE)

	func build_side() -> void:
		for c in side.get_children():
			c.queue_free()
		nav.clear()
		for g in groups():
			var head := PanelContainer.new()
			head.add_theme_stylebox_override("panel", Ui.box(Ui.P["grp"], Color.TRANSPARENT, [5, 5, 0, 0], 10, 3, true))
			head.add_child(Ui.text(g[0], 12, "grptxt", true))
			var items := VBoxContainer.new()
			items.add_theme_constant_override("separation", 1)
			var shell := PanelContainer.new()
			shell.add_theme_stylebox_override("panel", Ui.box(Ui.col("grpbody"), Color.TRANSPARENT, 0, 5, 4))
			shell.add_child(items)
			side.add_child(Ui.stack([head, shell], 0))
			for id in g[1]:
				var b := NavButton.new()
				b.m = m
				b.text = PAGES[id][0]
				b.set_meta("pic", PAGES[id][1])
				b.alignment = HORIZONTAL_ALIGNMENT_LEFT
				b.focus_mode = Control.FOCUS_NONE
				b.add_theme_constant_override("h_separation", 8)
				b.paint()
				b.pressed.connect(func():
					m.sound("nav")
					go(id))
				nav[id] = b
				items.add_child(b)

	func sale_marks() -> void:
		for x in [["colours", "color:"], ["titles", "title:"]]:
			if nav.has(x[0]):
				nav[x[0]].mark(Shop.any(m, x[1]))

	func go(id: String) -> void:
		if not nav.has(id):
			id = nav.keys()[0]
		page = id
		m.set_pref("page_" + mode, id)
		sale_marks()
		for k in nav:
			nav[k].on = k == id
			nav[k].paint()
		if body != null:
			body.queue_free()
		game = null
		m.hold_balance = false
		m.hum(0.0)
		m.set_balance(int(m.data.get("coins", m.balance)))
		body = Pages.make(id)
		body.m = m
		body.w = self
		body.size_flags_vertical = Control.SIZE_EXPAND_FILL
		body.add_theme_constant_override("separation", 10)
		holder.add_child(body)
		body.build()
		body.modulate.a = 0.0
		body.create_tween().tween_property(body, "modulate:a", 1.0, 0.12)
		usual = ""
		hint("")

	func shut() -> void:
		m.close_menu()

	func appear(want: String) -> void:
		if _fade != null:
			_fade.kill()
		set_meta("closing", false)
		visible = true
		if nav.keys() != _wanted():
			build_side()
			page = ""
		show_balance()
		frame.position = ((size if size.x > 0.0 else Vector2(1280, 720)) - frame.custom_minimum_size) / 2.0
		frame.pivot_offset = frame.custom_minimum_size / 2.0
		go(want if want != "" else (page if page != "" else str(m.pref("page_" + mode, groups()[0][1][0]))))
		frame.scale = Vector2.ONE * 0.96
		modulate.a = 0.0
		var tw := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(frame, "scale", Vector2.ONE, 0.16)
		tw.tween_property(self, "modulate:a", 1.0, 0.12)
		if mode == "player" and m.on_wj():
			m.wj("games")
		if not m.challenge.is_empty():
			show_challenge()

	func _wanted() -> Array:
		var out := []
		for g in groups():
			out.append_array(g[1])
		return out

	func vanish() -> void:
		end_ask()
		set_meta("closing", true)
		if _fade != null:
			_fade.kill()
		_fade = create_tween()
		_fade.tween_property(self, "modulate:a", 0.0, 0.1)
		_fade.tween_callback(func(): visible = false)
		if body != null:
			body.queue_free()
			body = null
		game = null

	func reset() -> void:
		build_side()
		if visible:
			go("home" if nav.has("home") else "")
		show_balance()

	func refresh(topic: String) -> void:
		if not visible:
			return
		if topic == "me":
			show_balance()
			if nav.keys() != _wanted():
				build_side()
				go(page)
				return
		if topic == "shop":
			sale_marks()
		if body != null:
			body.refresh(topic)

	func hint(t: String) -> void:
		if t != "":
			status.text = t
		else:
			status.text = usual if usual != "" else ("F6" if mode == "player" else "F7") + " opens and closes this. Esc closes any window."

	func _process(delta: float) -> void:
		if not visible:
			return
		if is_instance_valid(ask_note):
			if m.challenge.is_empty():
				end_ask()
			else:
				ask_note.text = "%d seconds left to answer" % ceili(m.secs(m.challenge))
		var goal := float(m.balance)
		if shown_coins != goal:
			if shown_coins < 0.0:
				shown_coins = goal
			else:
				shown_coins = move_toward(shown_coins, goal, maxf(absf(goal - shown_coins) * delta * 7.0, delta * 40.0))
			coin_label.text = Ui.commas(roundi(shown_coins))
		status_right.text = "%d fps" % roundi(Engine.get_frames_per_second())

	func show_balance() -> void:
		var chip: Control = coin_label.get_parent().get_parent()
		chip.visible = m.on_wj() and m.balance >= 0 and mode == "player"
		level_label.text = "Level %d" % int(m.data.get("me", {}).get("lvl", 1))

	func console(line: String, colour := "text") -> void:
		lines.append([line, colour])
		if lines.size() > 200:
			lines = lines.slice(-150)
		if body != null and body is ConsolePage:
			body.refresh("line")

	func toast(line: String) -> void:
		if bubble_tween != null:
			bubble_tween.kill()
		bubble_text.text = line
		bubble.reset_size()
		bubble.position = Vector2(frame.position.x + 192 + (frame.size.x - 192 - 390) / 2.0, frame.position.y + frame.size.y - 92)
		bubble_tween = create_tween()
		bubble_tween.tween_property(bubble, "modulate:a", 1.0, 0.1)
		bubble_tween.tween_interval(clampf(line.length() * 0.06, 2.0, 6.0))
		bubble_tween.tween_property(bubble, "modulate:a", 0.0, 0.4)

	func ask(title: String, inside: Control, ok: String, done: Callable, kind := "main", cancel := "Cancel", undone := Callable()) -> void:
		end_ask()
		ask_box = Control.new()
		ask_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ask_box.mouse_filter = Control.MOUSE_FILTER_STOP
		var dim := ColorRect.new()
		dim.color = Color(0, 0, 0, 0.35)
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ask_box.add_child(dim)
		var mid := CenterContainer.new()
		mid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ask_box.add_child(mid)
		var card := VBoxContainer.new()
		card.custom_minimum_size.x = 400
		mid.add_child(card)
		var inner := Ui.panel(title, card)
		inner.add_theme_constant_override("separation", 12)
		inner.add_child(inside)
		var p := Page.new()
		p.m = m
		p.w = self
		p.visible = false
		ask_box.add_child(p)
		inner.add_child(Ui.row([Ui.gap(), p.button(ok, func():
			end_ask()
			done.call(), kind), p.button(cancel, func():
			end_ask()
			if undone.is_valid():
				undone.call())]))
		add_child(ask_box)

	func end_ask() -> void:
		if ask_box != null:
			ask_box.queue_free()
			ask_box = null
		ask_note = null

	func show_challenge() -> void:
		var d: Dictionary = m.challenge
		if d.is_empty():
			return
		if d.has("rps"):
			go("duel")
			duel_news("rps", {"opp": d.opp, "bet": d.bet})
			m.challenge = {}
			return
		ask_note = null
		var left := Ui.text("", 13, "muted")
		var words := Ui.stack([Ui.para("%s for %s coins. %s" % [DUELS.get(d.kind, ["A game", ""])[0], Ui.commas(int(d.bet)), DUELS.get(d.kind, ["", ""])[1]], "text"), left], 6)
		ask("%s challenges you" % d["from"], words, "Accept", func():
			m.challenge = {}
			go("duel")
			body.waiting(d)
			m.wj("duel yes"), "go", "Decline", func():
			m.challenge = {}
			m.wj("duel no"))
		ask_note = left

	func duel_news(topic: String, d: Dictionary) -> bool:
		if not body is DuelPage:
			if topic == "duelmsg":
				toast(str(d.get("t", "")))
				return true
			go("duel")
		body.news(topic, d)
		return true

class BetChips extends HBoxContainer:
	var m
	var w
	var spots: Array = []

	func _ready() -> void:
		add_theme_constant_override("separation", 5)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		for i in 4:
			var b := Button.new()
			b.focus_mode = Control.FOCUS_NONE
			b.visible = false
			b.add_theme_font_size_override("font_size", 12)
			b.add_theme_font_override("font", Ui.font(true))
			b.pressed.connect(func():
				if b.has_meta("go"):
					m.sound("nav")
					b.get_meta("go").call())
			add_child(b)
			spots.append(b)

	func _process(_d: float) -> void:
		var list: Array = m.bets() if w.mode == "player" and m.on_wj() else []
		list = list.filter(func(x): return not (w.game != null and w.game.id == ("crash" if x[0] == "cash" else x[0])) and not (x[0] == "duel" and (w.page == "duel" or w.ask_note != null)))
		for i in spots.size():
			var b: Button = spots[i]
			b.visible = i < list.size()
			if not b.visible:
				continue
			b.text = list[i][1]
			b.set_meta("go", list[i][3])
			var kind := "go" if list[i][0] == "cash" else ("main" if list[i][2] else "")
			if b.get_meta("kind", "-") != kind:
				b.set_meta("kind", kind)
				for s in ["normal", "hover", "pressed", "hover_pressed"]:
					b.add_theme_stylebox_override(s, Ui.box(Ui.P[kind + ("hov" if s == "hover" else "")] if kind != "" else Color(0, 0, 0, 0.4 if s == "hover" else 0.25), Color(1, 1, 1, 0.6 if kind != "" else 0.25), 10, 10, 2))
				for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
					b.add_theme_color_override(c, Color.WHITE)

class Popups extends VBoxContainer:
	var m
	var bets: PanelContainer
	var bets_text: Label

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		offset_left = -336
		offset_right = -16
		offset_bottom = -120
		offset_top = -400
		alignment = BoxContainer.ALIGNMENT_END
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		bets = PanelContainer.new()
		bets.theme = Ui.make_theme()
		bets.add_theme_stylebox_override("panel", Ui.box(Ui.P["title"], Color("0847b5"), 6, 12, 6))
		bets.size_flags_horizontal = Control.SIZE_SHRINK_END
		bets.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bets_text = Ui.text("", 13, Color.WHITE, true)
		bets_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bets.add_child(bets_text)
		bets.visible = false
		add_child(bets)

	func show_bets() -> void:
		var mine: Array = [] if m.win != null and m.win.visible or not m.on_wj() else m.bets().filter(func(x): return x[2])
		bets.visible = not mine.is_empty()
		if not mine.is_empty():
			bets_text.text = "\n".join(mine.map(func(x): return x[1].replace("Cash out", "Crash is at") + ". F6 to cash out" if x[0] == "cash" else x[1]))

	func _process(_d: float) -> void:
		show_bets()
		var at := Rect2(-336, -400, 320, 280)
		var results := on_results()
		if m.win != null and m.win.visible:
			at = Rect2(66.0 - size_of().x, -338, 320, 280)
		elif results:
			var under: float = m.feed_box.get_combined_minimum_size().y if is_instance_valid(m.feed_box) else 0.0
			at = Rect2(-254, 84.0 + under - size_of().y, 240, 280)
		alignment = BoxContainer.ALIGNMENT_BEGIN if results and at.size.x == 240.0 else BoxContainer.ALIGNMENT_END
		if offset_left != at.position.x or offset_top != at.position.y:
			offset_left = at.position.x
			offset_top = at.position.y
			offset_right = at.end.x
			offset_bottom = at.end.y

	func on_results() -> bool:
		var level = Globals.get_level() if Globals.main != null else null
		if level == null or not is_instance_valid(level.gamemode):
			return false
		for screen in ["interface/win_screen", "interface/finalwin_screen"]:
			var s = level.gamemode.get_node_or_null(screen)
			if s != null and s.is_visible_in_tree():
				return true
		return false

	func size_of() -> Vector2:
		return get_viewport_rect().size

	func show_one(pic_id: String, head: String, body: String, stay: float, tint: Color) -> void:
		while get_child_count() >= 5:
			(get_child(1) if get_child(0) == bets else get_child(0)).free()
		var p := PanelContainer.new()
		p.theme = Ui.make_theme()
		var back := Ui.box(["ffffff", 0.0, "ffffe1", 0.4, "f7f3c8", 1.0], Color("7a7a66"), 7, 12, 9)
		back.shadow = StyleBoxFlat.new()
		back.shadow.bg_color = Color(0, 0, 0, 0.1)
		back.shadow.shadow_color = Color(0, 0, 0, 0.3)
		back.shadow.shadow_size = 6
		back.shadow.set_corner_radius_all(7)
		p.add_theme_stylebox_override("panel", back)
		var pic_c := tint if tint.a > 0.0 else Color("0a54cc")
		var title := Ui.text(head, 13, tint.darkened(0.25) if tint.a > 0.0 else Color("0a3a96"), true)
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var words := Ui.para(body, Color("1a1a1a"))
		p.add_child(Ui.row([Ui.pic(pic_id, 26, pic_c), Ui.wide(Ui.stack([title, words], 1))], 10))
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(p)
		move_child(bets, -1)
		p.modulate.a = 0.0
		var tw := p.create_tween()
		tw.tween_property(p, "modulate:a", 1.0, 0.18)
		tw.tween_interval(stay)
		tw.tween_property(p, "modulate:a", 0.0, 0.5)
		tw.tween_callback(p.queue_free)

class Voices extends VBoxContainer:
	const SHOW := 5
	const HOLD := 0.45
	var m
	var total := {}
	var _now := {}
	var _seen := {}
	var _most := {}
	var _rows := {}
	var _wait := 0.0
	var _lobby := 0

	func _ready() -> void:
		position = Vector2(14, 372)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_theme_constant_override("separation", 3)
		theme = Ui.make_theme()

	func talking(id: int) -> bool:
		return _now.has(id)

	func muted(id: int) -> bool:
		return is_zero_approx(float(SaveSystem.settings_user_volumes.get(id, 1.0)))

	func mute(id: int, on: bool) -> void:
		SaveSystem.settings_user_volumes[id] = 0.0 if on else 1.0
		SaveSystem.save_settings()

	func _process(delta: float) -> void:
		if Network.lobby_id != _lobby:
			_lobby = Network.lobby_id
			total.clear()
			_now.clear()
			_most.clear()
		if Network.lobby_id != 0:
			_listen()
		_wait -= delta
		if _wait > 0.0:
			return
		_wait = 0.1
		var t := Time.get_ticks_msec() / 1000.0
		for id in _now.keys():
			if t - float(_now[id].last) > HOLD:
				_now.erase(id)
		_draw_rows(t)

	func _listen() -> void:
		var main = Globals.main
		var cam := get_viewport().get_camera_3d()
		var ear: Vector3 = cam.global_position if cam != null else Vector3.INF
		var fresh := {}
		for d in [[main.lobby_comms_device, ""], [main.team_select_comms_device, ""], [main.camera_comms_device, "Spectators"]]:
			for p in Globals.get_all_players():
				if p.comms_center != null and _moving(d[0], p.comms_center.network, fresh):
					_heard(p.id, d[1])
		var radio = main.radio_comms_device
		for h in Globals.get_all_humans():
			if _moving(radio, h.radio_audio_player, fresh) and radio.transmitting_human_id != 0 and _near(h.radio_audio_player, ear):
				_heard(radio.transmitting_human_id, "Radio")
			if _moving(radio, h.radio_speech_audio_player, fresh) and _near(h.radio_speech_audio_player, ear):
				_heard(h.id, "Nearby")
			for d in [main.speech_comms_device, main.pager_comms_device]:
				if _moving(d, h.speech_audio_player, fresh) and _near(h.speech_audio_player, ear):
					_heard(h.id, "Nearby")
		_seen = fresh

	func _moving(device, stream, fresh: Dictionary) -> bool:
		if not is_instance_valid(stream) or not device.audio_data_pairs.has(stream):
			return false
		var playback = device.audio_data_pairs[stream].playback
		if playback == null:
			return false
		var key := [device, stream]
		var room: int = playback.get_frames_available()
		fresh[key] = room
		_most[key] = maxi(int(_most.get(key, 0)), room)
		return room < int(_most[key]) - 32 or _seen.has(key) and _seen[key] != room

	func _near(stream, ear: Vector3) -> bool:
		return ear != Vector3.INF and (stream.max_distance <= 0.0 or stream.global_position.distance_to(ear) < stream.max_distance)

	func _heard(id: int, how: String) -> void:
		if id <= 0 or id == Network.steam_id or muted(id):
			return
		var t := Time.get_ticks_msec() / 1000.0
		if not _now.has(id):
			_now[id] = {"from": t, "last": t, "how": how}
		total[id] = float(total.get(id, 0.0)) + minf(t - float(_now[id].last), 0.3)
		_now[id].last = t
		if how == "Radio" or _now[id].how == "":
			_now[id].how = how

	func _draw_rows(t: float) -> void:
		visible = bool(m.pref("voices", true)) and not _now.is_empty()
		var order := _now.keys()
		order.sort_custom(func(a, b): return _now[a].from < _now[b].from)
		order = order.slice(0, SHOW)
		for id in _rows.keys():
			if not order.has(id):
				_rows[id].queue_free()
				_rows.erase(id)
		for id in order:
			if not _rows.has(id):
				_rows[id] = _make(id)
				add_child(_rows[id])
			var long := int(t - float(_now[id].from))
			var note := str(_now[id].how)
			if long >= 10:
				note += ("  " if note != "" else "") + "%d:%02d" % [int(long / 60.0), long % 60]
			_rows[id].get_meta("note").text = note

	func _make(id: int) -> Control:
		var p := PanelContainer.new()
		p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_theme_stylebox_override("panel", Ui.box(Color(0, 0, 0, 0.55), Color("5cc14f"), 5, 8, 3))
		var who := Ui.text(Steam.getFriendPersonaName(id).left(24), 14, Color.WHITE, true)
		var note := Ui.text("", 12, Color(1, 1, 1, 0.75))
		p.add_child(Ui.row([Ui.pic("sound", 16, Color("7be36c")), who, note], 7))
		p.set_meta("note", note)
		return p

class Field extends Control:
	const LIFE := 7.0
	const HELMET := "res://human/cosmetic_layers/police/accessories/p_stsh_REF.tres"
	var m
	var pings := {}
	var waiting_key := false
	var on_key: Callable
	var ready_box: PanelContainer = null
	var ready_note: Label = null
	var ready_btn: Button = null
	var _last_tap := -9999
	var _last_at := Vector3.ZERO
	var _slow := 0.0

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		theme = Ui.make_theme()
		ready_box = PanelContainer.new()
		ready_box.add_theme_stylebox_override("panel", Ui.box(Color(0, 0, 0, 0.7), Color("5cc14f"), 7, 10, 6))
		ready_note = Ui.text("", 15, Color.WHITE, true)
		ready_btn = Button.new()
		ready_btn.focus_mode = Control.FOCUS_NONE
		Ui.dress(ready_btn, "go")
		ready_btn.pressed.connect(be_ready)
		ready_box.add_child(Ui.row([ready_btn, ready_note], 10))
		ready_box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		ready_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
		ready_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
		ready_box.offset_bottom = -104
		ready_box.offset_top = -104
		ready_box.visible = false
		add_child(ready_box)

	func gm():
		var level = Globals.get_level() if Globals.main != null else null
		return level.gamemode if level != null and is_instance_valid(level.gamemode) else null

	func _process(delta: float) -> void:
		var now := Time.get_ticks_msec() / 1000.0
		for id in pings.keys():
			if now - float(pings[id].t) > LIFE:
				pings.erase(id)
		queue_redraw()
		_slow -= delta
		if _slow > 0.0:
			return
		_slow = 0.25
		_ready_state()
		if m.on_wj():
			_helmets()
			_briefing()

	func _unhandled_input(e: InputEvent) -> void:
		if waiting_key:
			return
		if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F5 and ready_box.visible:
			be_ready()
			get_viewport().set_input_as_handled()
		elif e is InputEventKey and e.pressed and not e.echo and e.keycode == int(m.pref("ping_key", KEY_N)):
			ping()
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_XBUTTON1:
			ping()

	func _input(e: InputEvent) -> void:
		if not waiting_key or not (e is InputEventKey and e.pressed):
			return
		waiting_key = false
		get_viewport().set_input_as_handled()
		if not e.keycode in [KEY_ESCAPE, KEY_F5, KEY_F6, KEY_F7, KEY_F8, KEY_F9, KEY_F10]:
			m.set_pref("ping_key", e.keycode)
		if on_key.is_valid():
			on_key.call()

	func ping() -> void:
		if not m.on_wj() or not bool(m.pref("pings", true)) or m.menu_open():
			return
		var me = Globals.get_human_by_id(Network.steam_id)
		var g = gm()
		if me == null or not me.alive or me.is_arrested or g == null or not int(g.current_phase) in [2, 3]:
			return
		var now := Time.get_ticks_msec()
		var danger := now - _last_tap < 400
		var at: Vector3 = _last_at if danger else _aim(me)
		_last_tap = -9999 if danger else now
		_last_at = at
		if at != Vector3.INF:
			m.wj("ping %.2f %.2f %.2f %d" % [at.x, at.y, at.z, 1 if danger else 0])

	func _aim(me) -> Vector3:
		var cam := get_viewport().get_camera_3d()
		if cam == null:
			return Vector3.INF
		var from := cam.global_position
		var to := from - cam.global_basis.z * 180.0
		var q := PhysicsRayQueryParameters3D.create(from, to)
		q.collision_mask = 727
		var skip: Array[RID] = []
		for i in 24:
			q.exclude = skip
			var hit: Dictionary = me.get_world_3d().direct_space_state.intersect_ray(q)
			if hit.is_empty():
				return Vector3.INF
			if hit.collider is HumanBone or hit.collider is Item:
				skip.append(hit.rid)
				continue
			return hit.position + hit.normal * 0.05
		return Vector3.INF

	func got_ping(d: Dictionary) -> void:
		var id := int(str(d.get("id", "0")))
		if not bool(m.pref("pings", true)) or m.voices.muted(id):
			return
		var known: bool = pings.has(id) and pings[id].at.distance_to(Vector3(float(d.x), float(d.y), float(d.z))) < 0.1
		pings[id] = {"at": Vector3(float(d.x), float(d.y), float(d.z)), "k": int(d.get("k", 0)), "t": Time.get_ticks_msec() / 1000.0, "name": Steam.getFriendPersonaName(id).left(18)}
		m.sound("balloon" if int(d.get("k", 0)) == 1 else "click", 1.3 if known else 1.0, 0.8)

	func _draw() -> void:
		var cam := get_viewport().get_camera_3d()
		if cam == null or pings.is_empty() or m.menu_open():
			return
		var now := Time.get_ticks_msec() / 1000.0
		var room := size
		var font := get_theme_default_font()
		for id in pings:
			var p: Dictionary = pings[id]
			var age := now - float(p.t)
			var see := clampf(LIFE - age, 0.0, 1.0)
			var c := Color("ff5a4d") if int(p.k) == 1 else Color("ffc24d")
			var at := cam.unproject_position(p.at) * room / get_viewport().get_visible_rect().size
			var area := Rect2(Vector2(46, 60), room - Vector2(92, 200))
			var off := cam.is_position_behind(p.at)
			if off:
				at = room - at
			if off or not area.has_point(at):
				var way := (at - room / 2.0).normalized() if at != room / 2.0 else Vector2.DOWN
				var reach := minf(area.size.x / 2.0 / maxf(absf(way.x), 0.001), area.size.y / 2.0 / maxf(absf(way.y), 0.001))
				at = room / 2.0 + way * reach
				var side := way.orthogonal() * 8.0
				draw_colored_polygon(PackedVector2Array([at + way * 24.0, at + way * 13.0 + side, at + way * 13.0 - side]), Color(c, see))
			if age < 0.6:
				draw_arc(at, 10.0 + age * 45.0, 0.0, TAU, 32, Color(c, 1.0 - age / 0.6), 2.0, true)
			var half := 8.0
			var gem := PackedVector2Array([at + Vector2(0, -half), at + Vector2(half, 0), at + Vector2(0, half), at + Vector2(-half, 0)])
			draw_colored_polygon(PackedVector2Array([at + Vector2(0, -half - 3), at + Vector2(half + 3, 0), at + Vector2(0, half + 3), at + Vector2(-half - 3, 0)]), Color(0, 0, 0, 0.65 * see))
			draw_colored_polygon(gem, Color(c, see))
			var line := "%s  %dm" % [p.name, roundi(cam.global_position.distance_to(p.at))]
			if int(p.k) == 1:
				line = "DANGER  " + line
			var wide := font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
			var spot := Vector2(clampf(at.x - wide / 2.0, 8.0, room.x - wide - 8.0), at.y + 26.0)
			draw_string_outline(font, spot, line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 5, Color(0, 0, 0, 0.8 * see))
			draw_string(font, spot, line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 1, 1, see))

	func deal(n: int) -> void:
		var g = gm()
		if g == null:
			return
		for i in 4:
			var card = g.get("kit_listing_%d" % (i + 1))
			if is_instance_valid(card):
				card.visible = i < n

	func _helmets() -> void:
		for h in Globals.get_all_humans():
			if not is_instance_valid(h) or not h.is_vip or not h.alive or h.has_meta("wj_helmet"):
				continue
			var v = h.visual_layer_manager
			if not is_instance_valid(v) or not v.get_layers().any(func(l): return l.cosmetic_reference == v.HEAD_VIP):
				continue
			h.set_meta("wj_helmet", true)
			if h.head.armor <= 0.0 or not ResourceLoader.exists(HELMET):
				continue
			v.add_visual_layer({"id": "accessory", "team": 2, "type": 0, "ref": load(HELMET), "skin_color": v.skin_color, "eye_color": v.eye_color,
				"pattern1_index": 0, "pattern2_index": 0, "pattern3_index": 0, "pattern4_index": 0})
			h.has_helmet = true

	func _briefing() -> void:
		var g = gm()
		if g == null or not "saved_vip_id" in g or g.scenario_list.has("wjvip_police"):
			return
		var s = load("res://levels/gamemodes/scenarios/scenario.gd").new()
		s.name = "SMOG"
		s.color = Color(0.45, 0.65, 1.0)
		s.desc_lines = ["Stop the VIP before all the calls are made.", "Arresting them pays more than killing them.", "They're armoured. Watch for the helmet and the shield."] as Array[String]
		g.scenario_list["wjvip_police"] = s

	func _ready_state() -> void:
		var d: Dictionary = m.data.get("ready", {})
		var g = gm()
		var show_it: bool = m.on_wj() and bool(d.get("on", false)) and g != null and int(g.current_phase) == 0 and not m.menu_open()
		ready_box.visible = show_it
		if not show_it:
			return
		var mine := bool(d.get("me", false))
		ready_btn.visible = bool(d.get("in", true))
		var label := "Not ready (F5)" if mine else "Ready (F5)"
		if ready_btn.text != label:
			ready_btn.text = label
			Ui.dress(ready_btn, "main" if mine else "go")
		var left := int(d.get("need", 0)) - int(d.get("n", 0))
		ready_note.text = "%d ready. %s" % [int(d.get("n", 0)), "%d more to start sooner" % left if left > 0 else "Starting!"]

	func be_ready() -> void:
		m.send("!unready" if bool(m.data.get("ready", {}).get("me", false)) else "!ready")
		m.sound("click")

class Stage extends Control:
	var m
	var w
	var home
	var id := ""
	var picks: Array = []
	var several := false
	var asking := 0
	var waited := 0.0
	var t := 0.0
	var word := "PLAY"

	func _ready() -> void:
		custom_minimum_size = Vector2(610, 316)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		size_flags_vertical = Control.SIZE_EXPAND_FILL
		clip_contents = true
		set_up()

	func set_up() -> void:
		pass

	func rules() -> Array:
		return []

	func busy() -> bool:
		return asking > 0

	func start(_bet: int, _pick: String) -> void:
		pass

	func takes(d: Dictionary) -> bool:
		return str(d.get("g", "")) == id and asking > 0

	func answer(d: Dictionary) -> void:
		asking = maxi(asking - 1, 0)
		waited = 0.0
		if d.has("err"):
			cancel()
			home.refused(str(d.err))
		else:
			play_out(d)

	func play_out(_d: Dictionary) -> void:
		pass

	func cancel() -> void:
		pass

	func news(_topic: String, _d: Dictionary) -> bool:
		return false

	func step(_delta: float) -> void:
		pass

	func _process(delta: float) -> void:
		t += delta
		if asking > 0:
			waited += delta
			if waited > 6.0:
				waited = 0.0
				asking = 0
				cancel()
				home.refused("The server didn't answer. Your coins are safe.")
		step(minf(delta, 0.2))
		queue_redraw()

	func felt(a := Color("0f7a3d"), b := Color("07441f")) -> void:
		draw_texture_rect(Ui.grad([a.to_html(false), 0.0, b.to_html(false), 1.0]), Rect2(Vector2.ZERO, size), false)

	func say(at: Vector2, s: String, px := 14, c := Color.WHITE, heavy := true, shadow := true) -> void:
		var f := Ui.font(heavy)
		var wide_px := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var p := Vector2(at.x - wide_px / 2.0, at.y + px * 0.36)
		if shadow:
			draw_string(f, p + Vector2(1, 1.5), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(0, 0, 0, 0.45))
		draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, c)

	func plate(r: Rect2, fill, edge := Color.TRANSPARENT, radius = 6) -> void:
		draw_style_box(Ui.box(fill, edge, radius, 0, 0), r)

	func oval(at: Vector2, rx: float, ry: float, c: Color) -> void:
		var pts := PackedVector2Array()
		for i in 28:
			pts.append(at + Vector2(cos(i / 28.0 * TAU) * rx, sin(i / 28.0 * TAU) * ry))
		draw_colored_polygon(pts, c)

class Sparkle extends Control:
	var bits: Array = []
	var words: Array = []
	var glow := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func shower(n: int) -> void:
		for i in n:
			bits.append({"p": Vector2(size.x / 2.0 + randf_range(-60, 60), size.y * 0.62), "v": Vector2(randf_range(-330, 330), randf_range(-560, -260)), "a": randf() * TAU, "s": randf_range(5.0, 11.0), "w": randf_range(0.0, 0.25)})

	func say(s: String, c: Color, big := false) -> void:
		words.append({"s": s, "c": c, "t": 0.0, "px": 44 if big else 30})

	func _process(delta: float) -> void:
		glow = maxf(glow - delta * 0.7, 0.0)
		for b in bits:
			b.w -= delta
			if b.w <= 0.0:
				b.v.y += 1150.0 * delta
				b.p += b.v * delta
				b.a += delta * 11.0
		bits = bits.filter(func(b): return b.p.y < size.y + 30.0)
		for x in words:
			x.t += delta
		words = words.filter(func(x): return x.t < 1.7)
		if not bits.is_empty() or not words.is_empty() or glow > 0.0:
			queue_redraw()
		elif glow == 0.0 and has_meta("drawn"):
			remove_meta("drawn")
			queue_redraw()

	func _draw() -> void:
		if not bits.is_empty() or not words.is_empty() or glow > 0.0:
			set_meta("drawn", true)
		if glow > 0.0:
			var mid := size / 2.0
			for i in 14:
				var a := i / 14.0 * TAU + Time.get_ticks_msec() / 2200.0
				draw_colored_polygon(PackedVector2Array([mid, mid + Vector2.from_angle(a) * 700.0, mid + Vector2.from_angle(a + 0.2) * 700.0]), Color(1.0, 0.9, 0.4, 0.2 * glow))
		for b in bits:
			if b.w > 0.0:
				continue
			draw_set_transform(b.p, 0.0, Vector2(maxf(absf(cos(b.a)), 0.12), 1.0))
			draw_circle(Vector2.ZERO, b.s, Color("a86f00"))
			draw_circle(Vector2(0, -0.8), b.s * 0.92, Color("ffd447"))
			draw_circle(Vector2(0, -0.8), b.s * 0.58, Color("f2b012"))
		draw_set_transform(Vector2.ZERO)
		for x in words:
			var grow := minf(x.t / 0.16, 1.0)
			var px := int(x.px * (0.6 + 0.4 * grow + 0.12 * sin(grow * PI)))
			var f := Ui.font(true)
			var p := Vector2(size.x / 2.0 - f.get_string_size(x.s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2.0, size.y * 0.5 - x.t * 36.0)
			var c: Color = x.c
			c.a = clampf((1.7 - x.t) / 0.5, 0.0, 1.0)
			draw_string_outline(f, p, x.s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 9, Color(0.05, 0.05, 0.1, c.a * 0.85))
			draw_string(f, p, x.s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, c)

class CoinStage extends Stage:
	var spin := 0.0
	var up := 0.0
	var state := 0
	var from := 0.0
	var to := 0.0
	var fall := 0.0
	var d := {}
	var mine := "heads"

	func set_up() -> void:
		id = "flip"
		word = "FLIP"
		picks = [["heads", "Heads", "main"], ["tails", "Tails", "main"]]

	func rules() -> Array:
		return [["Call it right", "x2"]]

	func busy() -> bool:
		return state != 0

	func start(_bet: int, pick: String) -> void:
		mine = pick
		state = 1
		fall = 0.0
		m.sound("flip")

	func play_out(r: Dictionary) -> void:
		d = r

	func cancel() -> void:
		state = 0
		spin = 0.0

	func step(delta: float) -> void:
		if state == 1:
			fall += delta
			spin += delta * 19.0
			up = minf(up + delta * 3.6, 1.0)
			if not d.is_empty() and fall > 0.55:
				state = 2
				fall = 0.0
				from = spin
				to = ceilf((spin + TAU * 2.0) / TAU) * TAU + (0.0 if d.r == "heads" else PI)
		elif state == 2:
			fall += delta / 0.8
			var p := minf(fall, 1.0)
			spin = lerpf(from, to, 1.0 - pow(1.0 - p, 1.7))
			up = 1.0 - p * p
			if fall >= 1.0:
				m.sound("thunk", 1.7, 0.7)
				state = 0
				spin = 0.0 if d.r == "heads" else PI
				var r := d
				d = {}
				home.finished(r)

	func _draw() -> void:
		felt()
		var ground := Vector2(size.x / 2.0, size.y * 0.72)
		oval(ground + Vector2(0, 44), 92.0 - up * 40.0, 17.0 - up * 7.0, Color(0, 0, 0, 0.38 - up * 0.2))
		var at := ground - Vector2(0, up * 145.0 + (sin(t * 2.0) * 2.0 if state == 0 else 0.0))
		var squash := cos(spin) if state != 0 else cos(spin) * 0.82
		var r := 66.0
		for i in 9:
			draw_set_transform(at + Vector2(0, (9 - i) * absf(sin(spin)) * 1.5 + (9 - i) * 0.6), 0.0, Vector2(1.0, maxf(absf(squash), 0.05)))
			draw_circle(Vector2.ZERO, r, Color("9b6800") if i % 2 else Color("b87d00"))
		draw_set_transform(at, 0.0, Vector2(1.0, maxf(absf(squash), 0.05)))
		draw_circle(Vector2.ZERO, r, Color("ffd447"))
		draw_circle(Vector2.ZERO, r - 8.0, Color("eeb01a"))
		draw_arc(Vector2.ZERO, r - 8.0, 0.0, TAU, 48, Color("fff0a8"), 2.0, true)
		for i in 28:
			draw_circle(Vector2.from_angle(i / 28.0 * TAU) * (r - 4.0), 1.3, Color("b87d00"))
		say(Vector2(0, -2), "H" if squash > 0.0 else "T", 62, Color("fff6cc"))
		draw_set_transform(Vector2.ZERO)
		for side in [["HEADS", 0.13, "heads"], ["TAILS", 0.87, "tails"]]:
			var lit: bool = home.pick == side[2]
			plate(Rect2(size.x * side[1] - 48.0, size.y * 0.5 - 16.0, 96, 32), Color(0, 0, 0, 0.42 if lit else 0.18), Color("ffd447") if lit else Color.TRANSPARENT, 16)
			say(Vector2(size.x * side[1], size.y * 0.5), side[0], 15, Color("ffe38a") if lit else Color(1, 1, 1, 0.6))

class SlotStage extends Stage:
	const FACES := ["7", "BAR", "BELL", "CHRY", "LMN"]
	var strips: Array = []
	var at := [0.0, 0.0, 0.0]
	var mode := [0, 0, 0]
	var from := [0.0, 0.0, 0.0]
	var to := [0.0, 0.0, 0.0]
	var when := [0.0, 0.0, 0.0]
	var long := [0.6, 0.6, 0.6]
	var clock := 0.0
	var d := {}
	var flash := 0.0
	var lever := 0.0

	func set_up() -> void:
		id = "slots"
		word = "SPIN"
		for r in 3:
			var s := []
			for i in 3:
				var f := FACES.duplicate()
				f.shuffle()
				s.append_array(f)
			strips.append(s)

	func rules() -> Array:
		return [["Three sevens", "x20 + jackpot"], ["Any other three", "x5"], ["Two cherries", "x2"], ["One cherry", "bet back"]]

	func busy() -> bool:
		return mode != [0, 0, 0]

	func start(_bet: int, _pick: String) -> void:
		mode = [1, 1, 1]
		clock = 0.0
		lever = 1.0
		flash = 0.0
		m.sound("thunk")

	func play_out(r: Dictionary) -> void:
		d = r

	func cancel() -> void:
		mode = [0, 0, 0]
		for i in 3:
			at[i] = roundf(at[i])

	func step(delta: float) -> void:
		lever = maxf(lever - delta * 2.5, 0.0)
		flash = maxf(flash - delta, 0.0)
		if not busy():
			return
		clock += delta
		for i in 3:
			if mode[i] == 1:
				var before := floorf(at[i])
				at[i] += delta * 21.0
				if floorf(at[i]) != before and i == 0:
					m.sound("tick", 0.8, 0.3)
				if not d.is_empty() and clock > 0.6 + i * 0.38 and (i == 0 or mode[i - 1] == 0):
					var target := int(at[i]) + 5
					while strips[i][posmod(target, 15)] != d.reels[i]:
						target += 1
					var tease: bool = i == 2 and d.reels[0] == d.reels[1]
					from[i] = at[i]
					if tease:
						target += 15
					to[i] = float(target)
					long[i] = 1.9 if tease else 0.42
					when[i] = 0.0
					mode[i] = 2
			elif mode[i] == 2:
				when[i] += delta / long[i]
				var p := minf(when[i], 1.0)
				var before := floorf(at[i])
				at[i] = lerpf(from[i], to[i], 1.0 - pow(1.0 - p, 2.4)) + sin(p * PI) * 0.25 * p
				if long[i] > 1.0 and floorf(at[i]) != before:
					m.sound("tick", 1.0 + p * 0.5, 0.8)
				if when[i] >= 1.0:
					at[i] = to[i]
					mode[i] = 0
					m.sound("thunk", 1.0 + i * 0.12)
		if not busy():
			var r := d
			d = {}
			flash = 2.2 if int(r.net) > 0 else 0.0
			home.finished(r)

	func _draw() -> void:
		felt(Color("7a1420"), Color("360810"))
		var cab := Rect2(size.x / 2.0 - 176.0, 14, 352, size.y - 28)
		plate(cab.grow(5), Color("5b0d15"), Color("ffcf5a"), 16)
		plate(cab, ["e8394b", 0.0, "a8182a", 0.5, "7d0f1e", 1.0], Color.TRANSPARENT, 13)
		var frame := Rect2(cab.position.x + 26, cab.position.y + 42, 300, cab.size.y - 66)
		var cell := frame.size.y / 3.0
		var mid := frame.get_center().y
		for i in 3:
			var x := frame.position.x + i * 100.0
			var window := Rect2(x + 2, frame.position.y, 96, frame.size.y)
			draw_texture_rect(Ui.grad(["a9a698", 0.0, "fffef6", 0.3, "ffffff", 0.7, "a9a698", 1.0]), window, false)
			var base := floorf(at[i])
			for k in range(-2, 3):
				var y: float = mid + (base + k - at[i]) * -cell
				var fade := 1.0 if mode[i] != 1 else 0.75
				if absf(y - mid) < frame.size.y / 2.0 + 40.0:
					var px := 72.0
					var r := Rect2(x + 50 - px / 2.0, y - px / 2.0, px, px)
					if mode[i] == 1:
						draw_texture_rect(Ui.glyph(strips[i][posmod(int(base) + k, 15)], 72), r.grow_individual(0, 16, 0, 16), false, Color(1, 1, 1, 0.35))
					draw_texture_rect(Ui.glyph(strips[i][posmod(int(base) + k, 15)], 72), r, false, Color(1, 1, 1, fade))
		plate(Rect2(cab.position, Vector2(cab.size.x, 42)), ["e8394b", 0.0, "c42a3b", 1.0], Color.TRANSPARENT, [13, 13, 0, 0])
		plate(Rect2(cab.position.x, frame.end.y, cab.size.x, cab.end.y - frame.end.y), ["8a1322", 0.0, "7d0f1e", 1.0], Color.TRANSPARENT, [0, 0, 13, 13])
		draw_rect(Rect2(0, 0, size.x, cab.position.y - 5), Color("7a1420"))
		draw_rect(Rect2(0, cab.end.y + 5, size.x, 9), Color("360810"))
		say(Vector2(size.x / 2.0, cab.position.y + 22), "LUCKY SEVENS", 17, Color("ffe38a"))
		for i in 4:
			draw_rect(Rect2(frame.position.x + i * 100.0 - 2, frame.position.y, 4, frame.size.y), Color("c9962e"))
		draw_rect(frame.grow(2), Color("ffcf5a"), false, 5.0)
		for edge in [[frame.position.y, 1.0], [frame.end.y, -1.0]]:
			for s in 12:
				draw_rect(Rect2(frame.position.x, edge[0] + (s if edge[1] > 0 else -s - 1), frame.size.x, 1), Color(0, 0, 0, 0.5 * (1.0 - s / 12.0)))
		for i in 40:
			var p := i / 40.0 * 4.0
			var side := int(p)
			var q := p - side
			var spot: Vector2 = [Vector2(q, 0), Vector2(1, q), Vector2(1.0 - q, 1), Vector2(0, 1.0 - q)][side]
			var lit := (i + int(t * (12.0 if flash > 0.0 or busy() else 3.0))) % 4 == 0 or flash > 0.0 and int(t * 8.0) % 2 == 0
			draw_circle(cab.position + spot * cab.size, 3.4, Color("fff2b0") if lit else Color("8c5a1a"))
		var on := flash > 0.0 and int(t * 8.0) % 2 == 0
		draw_line(Vector2(frame.position.x - 8, mid), Vector2(frame.end.x + 8, mid), Color("ffef8a") if on else Color(0.85, 0.1, 0.15, 0.55), 4.0 if on else 2.0)
		if on:
			draw_rect(Rect2(frame.position.x, mid - cell / 2.0, frame.size.x, cell), Color(1, 0.9, 0.3, 0.25))
		var pivot := Vector2(cab.end.x + 14, size.y * 0.58)
		var knob := pivot + Vector2(16, lerpf(-96.0, 66.0, sin(minf(lever, 1.0) * PI)))
		plate(Rect2(cab.end.x + 3, pivot.y - 20, 18, 40), Color("c9a24a"), Color("6d5216"), 4)
		draw_line(pivot, knob, Color("dfe3ea"), 7.0, true)
		draw_circle(knob, 14, Color("7d0f1e"))
		draw_circle(knob - Vector2(1, 1), 13, Color("e8394b"))
		draw_circle(knob - Vector2(4, 5), 4, Color("ffb3bb"))

class DiceStage extends Stage:
	var state := 0
	var clock := 0.0
	var d := {}
	var face := [3, 4]
	var turn := [0.0, 0.0]
	var hop := 0.0
	var sum := ""

	func set_up() -> void:
		id = "dice"
		word = "ROLL"

	func rules() -> Array:
		return [["Doubles", "x3"], ["Total of 7 or 11", "x2"]]

	func busy() -> bool:
		return state != 0

	func start(_bet: int, _pick: String) -> void:
		state = 1
		clock = 0.0
		sum = ""
		m.sound("roll")

	func play_out(r: Dictionary) -> void:
		d = r

	func cancel() -> void:
		state = 0
		hop = 0.0

	func step(delta: float) -> void:
		if state == 0:
			return
		clock += delta
		if state == 1:
			hop = absf(sin(clock * 9.0)) * 60.0
			for i in 2:
				turn[i] += delta * (15.0 if i == 0 else -13.0)
				if int(clock * 15.0) != int((clock - delta) * 15.0):
					face[i] = randi() % 6 + 1
			if int(clock * 2.8) != int((clock - delta) * 2.8):
				m.sound("roll", randf_range(0.9, 1.2), 0.8)
			if not d.is_empty() and clock > 0.75:
				state = 2
				clock = 0.0
				face = [int(d.a), int(d.b)]
				for i in 2:
					turn[i] = fposmod(turn[i], TAU) - (TAU if i == 0 else 0.0)
				m.sound("roll", 0.85)
		else:
			var p := minf(clock / 0.62, 1.0)
			hop = 46.0 * absf(sin(p * PI * 2.0)) * (1.0 - p)
			turn[0] = lerpf(turn[0], 0.14, p * 0.3)
			turn[1] = lerpf(turn[1], -0.1, p * 0.3)
			if clock > 0.7:
				state = 0
				turn = [0.14, -0.1]
				hop = 0.0
				sum = "%d + %d = %d" % [face[0], face[1], face[0] + face[1]]
				var r := d
				d = {}
				home.finished(r)

	func _draw() -> void:
		felt()
		draw_arc(size / 2.0 + Vector2(0, 26), 190, PI * 0.15, PI * 0.85, 40, Color(1, 1, 1, 0.1), 3.0, true)
		for i in 2:
			var at := Vector2(size.x / 2.0 + (-82.0 if i == 0 else 82.0), size.y * 0.5)
			oval(at + Vector2(0, 66), 52.0 - hop * 0.25, 11.0, Color(0, 0, 0, 0.36))
			at.y -= hop
			draw_set_transform(at, turn[i])
			plate(Rect2(-49, -45, 98, 98), Color("b9b4a4"), Color.TRANSPARENT, 17)
			plate(Rect2(-49, -49, 98, 98), ["ffffff", 0.0, "f3efe2", 0.7, "ddd7c4", 1.0], Color("c9c2ae"), 17)
			for p in {1: [[0, 0]], 2: [[-1, -1], [1, 1]], 3: [[-1, -1], [0, 0], [1, 1]], 4: [[-1, -1], [1, -1], [-1, 1], [1, 1]], 5: [[-1, -1], [1, -1], [0, 0], [-1, 1], [1, 1]], 6: [[-1, -1], [1, -1], [-1, 0], [1, 0], [-1, 1], [1, 1]]}[face[i]]:
				draw_circle(Vector2(p[0], p[1]) * 26.0, 10.0 if face[i] > 1 else 14.0, Color("c2182b") if face[i] == 1 else Color("23262e"))
				draw_circle(Vector2(p[0], p[1]) * 26.0 + Vector2(1.5, 2), 7.0 if face[i] > 1 else 10.0, Color("e23a4c") if face[i] == 1 else Color("3b404c"))
			draw_set_transform(Vector2.ZERO)
		if sum != "":
			say(Vector2(size.x / 2.0, size.y - 34), sum, 20, Color("ffe38a"))

class RouletteStage extends Stage:
	const ORDER := [0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26]
	const RED := [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
	var wheel := 0.0
	var ball := 0.0
	var out := 1.0
	var state := 0
	var clock := 0.0
	var swing := 0.0
	var d := {}
	var spots := {}
	var last := -1
	var past: Array = []

	func set_up() -> void:
		id = "roulette"
		word = "SPIN"
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func rules() -> Array:
		return [["Red or black", "x2"], ["Any number", "x36"], ["Green zero", "x36"]]

	func busy() -> bool:
		return state != 0

	func start(_bet: int, _pick: String) -> void:
		state = 1
		clock = 0.0
		last = -1

	func play_out(r: Dictionary) -> void:
		d = r

	func cancel() -> void:
		state = 0

	func pocket(n: int) -> float:
		return ORDER.find(n) / 37.0 * TAU

	func step(delta: float) -> void:
		wheel = fposmod(wheel + delta * (1.1 if state else 0.25), TAU)
		if state == 0:
			if last >= 0:
				ball = wheel + pocket(last)
			return
		clock += delta
		if state == 1:
			ball -= delta * 9.5
			out = minf(out + delta * 4.0, 1.0)
			if int(clock * 9.0) != int((clock - delta) * 9.0):
				m.sound("tick", 0.7, 0.25)
			if not d.is_empty() and clock > 0.7:
				state = 2
				clock = 0.0
				var end := pocket(int(d.n))
				swing = fposmod(ball - wheel - end, TAU) + TAU * 5.0
		else:
			var p := minf(clock / 3.1, 1.0)
			var before := ball - wheel
			ball = wheel + pocket(int(d.n)) + swing * pow(1.0 - p, 2.2)
			out = 1.0 if p < 0.62 else maxf(1.0 - (p - 0.62) / 0.3, 0.0) + absf(sin((p - 0.62) * 34.0)) * 0.22 * maxf(1.0 - p, 0.0) * 2.6
			if p > 0.5 and int(before / TAU * 37.0) != int((ball - wheel) / TAU * 37.0):
				m.sound("tick", 1.2, 0.7)
			if clock > 3.3:
				state = 0
				out = 0.0
				last = int(d.n)
				past.push_front(last)
				if past.size() > 9:
					past.resize(9)
				var r := d
				d = {}
				home.finished(r)

	func tint(n: int) -> Color:
		return Color("1d9145") if n == 0 else (Color("c8202f") if RED.has(n) else Color("20232b"))

	func _draw() -> void:
		felt()
		var r := minf(size.y / 2.0 - 34.0, 142.0)
		var c := Vector2(r + 20, size.y / 2.0)
		draw_circle(c + Vector2(3, 6), r + 12, Color(0, 0, 0, 0.3))
		draw_circle(c, r + 12, Color("5a3413"))
		draw_arc(c, r + 9, 0, TAU, 64, Color("a8713a"), 4.0, true)
		draw_circle(c, r, Color("2b1808"))
		for i in 37:
			var a := wheel + (i - 0.5) / 37.0 * TAU
			var pts := PackedVector2Array()
			for k in 4:
				pts.append(c + Vector2.from_angle(a + k / 3.0 * TAU / 37.0) * (r - 10))
			for k in 4:
				pts.append(c + Vector2.from_angle(a + (3 - k) / 3.0 * TAU / 37.0) * (r - 52))
			draw_colored_polygon(pts, tint(ORDER[i]))
			draw_line(pts[0], pts[7], Color("d9b25a"), 1.0, true)
			var mid := wheel + i / 37.0 * TAU
			draw_set_transform(c + Vector2.from_angle(mid) * (r - 21), mid + PI / 2.0)
			say(Vector2.ZERO, str(ORDER[i]), 9, Color.WHITE, true, false)
			draw_set_transform(Vector2.ZERO)
		draw_circle(c, r - 52, Color("6b3f19"))
		draw_circle(c, r - 58, Color("8a5526"))
		for i in 4:
			var v := Vector2.from_angle(wheel + i * PI / 2.0)
			draw_line(c, c + v * 48.0, Color("e6c46a"), 5.0, true)
			draw_circle(c + v * 48.0, 5, Color("f4dc8e"))
		draw_circle(c, 15, Color("e6c46a"))
		draw_circle(c - Vector2(3, 3), 7, Color("fff0b8"))
		if state != 0 or last >= 0:
			var bp := c + Vector2.from_angle(ball) * lerpf(r - 42, r - 3, clampf(out, 0.0, 1.0))
			draw_circle(bp + Vector2(1, 2), 6, Color(0, 0, 0, 0.4))
			draw_circle(bp, 6, Color("f2f4f8"))
			draw_circle(bp - Vector2(1.5, 1.5), 2.2, Color.WHITE)
		var x := c.x + r + 30.0
		var cw := minf((size.x - x - 14.0) / 12.0, 34.0)
		var ch := 46.0
		var y := size.y / 2.0 - 128.0
		spots.clear()
		spots["0"] = Rect2(x, y, cw * 12.0, 26)
		for n in range(1, 37):
			spots[str(n)] = Rect2(x + ((n - 1) / 3) * cw, y + 28 + (2 - (n - 1) % 3) * ch, cw - 2, ch - 2)
		var half := cw * 6.0
		spots["red"] = Rect2(x, y + 32 + ch * 3.0, half - 2, 42)
		spots["black"] = Rect2(x + half, y + 32 + ch * 3.0, half - 2, 42)
		for key in spots:
			var q: Rect2 = spots[key]
			var chosen: bool = home.pick == key or key == "0" and home.pick == "green"
			var fill := tint(int(key)) if key.is_valid_int() else (Color("c8202f") if key == "red" else Color("20232b"))
			var over := q.has_point(get_local_mouse_position())
			var won: bool = state == 0 and last >= 0 and (key == str(last) or key == ("red" if RED.has(last) else "black") and last > 0)
			plate(q, fill.lightened(0.18) if over or won and int(t * 5.0) % 2 == 0 else fill, Color("ffe38a") if chosen else Color(1, 1, 1, 0.35), 3)
			say(q.get_center(), key.to_upper(), 13 if key.is_valid_int() else 15)
			if chosen:
				var chip := q.get_center() + (Vector2(q.size.x * 0.34, 0) if q.size.x > 60 else Vector2(0, 4))
				draw_circle(chip + Vector2(0, 2), 11, Color(0, 0, 0, 0.35))
				draw_circle(chip, 11, Color("2f6bd8"))
				for i in 6:
					draw_arc(chip, 9.5, i / 6.0 * TAU, i / 6.0 * TAU + 0.45, 4, Color.WHITE, 3.0)
				draw_circle(chip, 6, Color("ffd447"))
		say(Vector2(x + cw * 6.0, y - 18), "Click where to put your chip", 12, Color(1, 1, 1, 0.8), false)
		for i in past.size():
			var q := Rect2(x + i * 27.0, y + 90 + ch * 3.0, 24, 22)
			plate(q, tint(past[i]), Color(1, 1, 1, 0.8 if i == 0 else 0.25), 3)
			say(q.get_center(), str(past[i]), 11)

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and state == 0:
			for key in spots:
				if spots[key].has_point(e.position):
					home.set_pick("green" if key == "0" else key)
					m.sound("tick", 0.6)

class PlinkoStage extends Stage:
	const PAYS := [22.0, 5.0, 2.0, 1.1, 0.7, 0.4, 0.7, 1.1, 2.0, 5.0, 22.0]
	var balls: Array = []
	var hits := {}
	var lit := {}

	func set_up() -> void:
		id = "plinko"
		word = "DROP"
		several = true

	func rules() -> Array:
		return [["Outer edges", "x22"], ["Next in", "x5"], ["Middle", "x0.4"]]

	func busy() -> bool:
		return asking + balls.size() >= 6

	func play_out(r: Dictionary) -> void:
		balls.append({"d": r, "t": 0.0, "j": randf_range(-2.5, 2.5)})

	func floor_y() -> float:
		return 36.0 + 9.7 * drop_y()

	func gap_x() -> float:
		return minf(size.x / 12.0, 56.0)

	func drop_y() -> float:
		return (size.y - 100.0) / 10.0

	func pin(row_n: int, k: float) -> Vector2:
		return Vector2(size.x / 2.0 + (k - row_n / 2.0) * gap_x(), 36.0 + row_n * drop_y())

	func step(delta: float) -> void:
		for b in balls:
			var before := int(b.t)
			b.t += delta / 0.155
			if int(b.t) != before and int(b.t) >= 1 and int(b.t) <= 10:
				var k := 0
				for i in int(b.t) - 1:
					k += int(b.d.path[i])
				hits["%d,%d" % [int(b.t) - 1, k]] = t
				m.sound("peg", 0.8 + int(b.t) * 0.07 + randf_range(-0.03, 0.03), 0.7)
		var landed := balls.filter(func(b): return b.t >= 11.3)
		balls = balls.filter(func(b): return b.t < 11.3)
		for b in landed:
			lit[int(b.d.slot)] = t
			m.sound("thunk", 1.4, 0.5)
			home.finished(b.d)

	func _draw() -> void:
		felt(Color("26317a"), Color("0e1236"))
		for r in 10:
			for k in r + 1:
				var p := pin(r, k)
				var age := t - float(hits.get("%d,%d" % [r, k], -9.0))
				if age < 0.4:
					draw_circle(p, 5.0 + age * 24.0, Color(1, 0.9, 0.5, 0.5 * (1.0 - age / 0.4)))
				draw_circle(p + Vector2(1, 2), 5.5, Color(0, 0, 0, 0.35))
				draw_circle(p, 5.5, Color("dfe6ff"))
		var g := gap_x()
		for i in 11:
			var x := size.x / 2.0 + (i - 5) * g
			var drop := 5.0 * maxf(1.0 - (t - float(lit.get(i, -9.0))) / 0.35, 0.0)
			var edge := absf(i - 5) / 5.0
			var c := Color("f2c230").lerp(Color("e0263a"), edge)
			var q := Rect2(x - g / 2.0 + 2, floor_y() + drop, g - 4, 34)
			plate(q.grow_individual(0, 0, 0, 3), c.darkened(0.45), Color.TRANSPARENT, 5)
			plate(q, c.lightened(0.35 if drop > 0.0 else 0.0), Color.TRANSPARENT, 5)
			say(q.get_center(), ("%.1f" % PAYS[i]).trim_suffix(".0") + "x", 12, Color("241a00") if edge < 0.5 else Color.WHITE, true, false)
		for b in balls:
			var at := floori(b.t)
			var f: float = b.t - at
			var k := 0
			for i in mini(at - 1, 10):
				k += int(b.d.path[i])
			var a := pin(maxi(at - 1, 0), k) - Vector2(0, 10) if at > 0 else Vector2(size.x / 2.0, -14)
			var z: Vector2
			if at < 10:
				z = pin(at, k + (int(b.d.path[at - 1]) if at > 0 else 0)) - Vector2(0, 10)
			else:
				a = pin(9, k - (int(b.d.path[9]) if at > 10 else 0)) - Vector2(0, 10) if at == 10 else Vector2(size.x / 2.0 + (int(b.d.slot) - 5) * g, floor_y() - 10)
				z = Vector2(size.x / 2.0 + (int(b.d.slot) - 5) * g, floor_y() + (-10 if at == 10 else 10))
			var p := a.lerp(z, f) - Vector2(-b.j * sin(f * PI), sin(f * PI) * (8.0 if at > 0 and at < 11 else 0.0))
			draw_circle(p + Vector2(1, 3), 8, Color(0, 0, 0, 0.35))
			draw_circle(p, 8, Color("ff8a2a"))
			draw_circle(p - Vector2(2.5, 2.5), 3, Color("ffd9b0"))

class CrashStage extends Stage:
	var c := {"s": "idle", "bets": [], "past": []}
	var since := 0.0
	var stars: Array = []
	var smoke: Array = []

	func set_up() -> void:
		id = "crash"
		for i in 60:
			stars.append([Vector2(randf(), randf()), randf_range(0.4, 1.7)])
		var now = m.data.get("games", {}).get("crash", {})
		if now is Dictionary and not now.is_empty():
			c = now
			if c.s == "bust":
				c = now.duplicate()
				c.s = "idle"

	func rules() -> Array:
		return [["Cash out before it blows", "x what it shows"], ["Growth", "12% a second"], ["Blows up at once", "1 in 25"]]

	func mult() -> float:
		return pow(1.12, since) if c.s == "running" else float(c.get("m", 1.0))

	func busy() -> bool:
		return c.s == "running" and not can_cash() or c.s == "betting" and bool(c.get("in", false))

	func can_cash() -> bool:
		return c.s == "running" and bool(c.get("in", false)) and float(c.get("out", 0.0)) == 0.0

	func label() -> String:
		if can_cash():
			return "CASH OUT  x%.2f" % mult()
		if c.s == "running":
			return "OUT AT x%.2f" % float(c.out) if float(c.get("out", 0.0)) > 0.0 else "ROUND RUNNING"
		if c.s == "betting" and bool(c.get("in", false)):
			return "YOU'RE IN"
		return "JOIN" if c.s == "betting" else "START A ROUND"

	func play_out(_d: Dictionary) -> void:
		m.hold_balance = false
		m.set_balance(int(_d.bal))
		m.sound("coin")

	func news(topic: String, d: Dictionary) -> bool:
		if topic != "crash":
			return false
		var was: String = c.s
		var had_out := float(c.get("out", 0.0))
		c = d
		if c.s == "running" and was != "running":
			since = 0.0
			smoke.clear()
			m.sound("flip", 0.6)
		elif c.s == "bust":
			since = 0.0
			m.hum(0.0)
			m.sound("boom")
			var bet := 0
			for b in c.bets:
				if b[0] == m.data.get("me", {}).get("name", ""):
					bet = int(b[1])
			if bool(c.get("in", false)):
				home.note("Crash x%.2f" % float(c.m), int(bet * float(c.out)) - bet if float(c.out) > 0.0 else -bet)
				if float(c.out) == 0.0:
					m.sound("lose")
		if float(c.get("out", 0.0)) > 0.0 and had_out == 0.0 and c.s == "running":
			m.sound("win")
			home.sparkle.shower(26)
			home.sparkle.say("x%.2f" % float(c.out), Color("9dff8a"))
		return true

	func step(delta: float) -> void:
		since += delta
		if c.s == "betting":
			c.left = m.secs(c)
		if c.s == "running":
			since = m.climbed(c)
			m.hum(0.6 + log(mult()) * 0.9)
			if randf() < delta * 40.0:
				smoke.append([tip(), t])
		smoke = smoke.filter(func(s): return t - s[1] < 1.1)
		home.crash_button(self)

	func tip() -> Vector2:
		var p := minf(since / 9.0, 1.0) if c.s == "running" else 1.0
		return Vector2(lerpf(70, size.x - 120, p), lerpf(size.y - 52, 74, pow(p, 1.8)))

	func _draw() -> void:
		var hot: bool = c.s == "bust" and since < 0.25
		felt(Color("5a1220") if hot else Color("131a4a"), Color("070a1f"))
		var drift := since * 0.06 * mult() if c.s == "running" else t * 0.004
		for s in stars:
			var p := Vector2(fposmod(s[0].x - drift * s[1], 1.0), fposmod(s[0].y + drift * 0.5 * s[1], 1.0)) * size
			draw_circle(p, s[1], Color(1, 1, 1, 0.35 + 0.3 * sin(t * s[1] * 2.0 + p.x)))
		for i in 5:
			draw_line(Vector2(46, size.y - 40 - i * 52), Vector2(size.x - 14, size.y - 40 - i * 52), Color(1, 1, 1, 0.07), 1.0)
		var end := tip()
		if c.s == "running" or c.s == "bust":
			var pts := PackedVector2Array()
			for i in 41:
				var q := i / 40.0
				pts.append(Vector2(lerpf(46, end.x, q), lerpf(size.y - 40, end.y, pow(q, 1.8))))
			var under := pts.duplicate()
			under.append(Vector2(end.x, size.y - 40))
			var line := Color("ff5a5a") if c.s == "bust" else Color("7dff8c")
			if end.x > 60:
				draw_colored_polygon(under, Color(line, 0.14))
			draw_polyline(pts, line, 4.0, true)
		for s in smoke:
			var age: float = t - s[1]
			draw_circle(s[0] + Vector2(-age * 34.0, age * 22.0), 4.0 + age * 13.0, Color(1, 0.8, 0.5, 0.28 * (1.0 - age / 1.1)))
		if c.s == "bust":
			for i in 16:
				var v := Vector2.from_angle(i / 16.0 * TAU + 0.2) * minf(since * 260.0, 120.0 + i % 3 * 26.0)
				draw_circle(end + v, maxf(9.0 - since * 7.0, 0.0), Color("ffb03a") if i % 2 else Color("ff5a3a"))
		else:
			rocket(end if c.s == "running" else Vector2(74, size.y - 58), -0.55 if c.s == "running" else 0.0, c.s == "running")
		var mid := Vector2(size.x / 2.0, size.y * 0.42)
		match str(c.s):
			"running", "bust":
				say(mid, "x%.2f" % mult(), 58 + int(4.0 * sin(t * 6.0)) if c.s == "running" else 58, Color("ff7a7a") if c.s == "bust" else Color.WHITE)
				if c.s == "bust":
					say(mid + Vector2(0, 42), "CRASHED", 20, Color("ffb0b0"))
			"betting":
				say(mid, "Taking off in %d" % ceili(float(c.left)), 30)
			_:
				say(mid, "Start a round. Everyone here can join.", 18, Color(1, 1, 1, 0.85))
		var past: Array = c.get("past", [])
		for i in mini(past.size(), 10):
			var v := float(past[i])
			var q := Rect2(14 + i * 56.0, 10, 52, 21)
			plate(q, Color(0, 0, 0, 0.35), Color.TRANSPARENT, 10)
			say(q.get_center(), "x%.2f" % v, 11, Color("ff9b9b") if v < 1.5 else (Color("9dc4ff") if v < 5.0 else Color("ffd447")), true, false)
		var bets: Array = c.get("bets", [])
		for i in mini(bets.size(), 7):
			var b = bets[i]
			var done := float(b[2]) > 0.0
			var line := "%s  %s%s" % [str(b[0]).left(14), Ui.commas(int(b[1])), "  x%.2f" % float(b[2]) if done else ""]
			draw_string(Ui.font(), Vector2(size.x - 172, 26 + i * 18), line, HORIZONTAL_ALIGNMENT_RIGHT, 160, 12, Color("9dff8a") if done else Color(1, 1, 1, 0.8))

	func rocket(at: Vector2, lean: float, burning: bool) -> void:
		draw_set_transform(at, lean + PI / 2.0 + 0.1 if burning else 0.0)
		if burning:
			var f := 20.0 + randf() * 14.0
			draw_colored_polygon(PackedVector2Array([Vector2(-7, 17), Vector2(7, 17), Vector2(0, 17 + f)]), Color("ff8a2a"))
			draw_colored_polygon(PackedVector2Array([Vector2(-4, 17), Vector2(4, 17), Vector2(0, 17 + f * 0.6)]), Color("ffe98a"))
		draw_colored_polygon(PackedVector2Array([Vector2(-9, 6), Vector2(-18, 20), Vector2(-8, 17)]), Color("d8482c"))
		draw_colored_polygon(PackedVector2Array([Vector2(9, 6), Vector2(18, 20), Vector2(8, 17)]), Color("d8482c"))
		draw_colored_polygon(PackedVector2Array([Vector2(0, -27), Vector2(7, -14), Vector2(10, 2), Vector2(8, 17), Vector2(-8, 17), Vector2(-10, 2), Vector2(-7, -14)]), Color("eef2fa"))
		draw_colored_polygon(PackedVector2Array([Vector2(0, -27), Vector2(7, -14), Vector2(-7, -14)]), Color("d8482c"))
		draw_circle(Vector2(0, -3), 5.5, Color("0a54cc"))
		draw_circle(Vector2(-1.5, -4.5), 2, Color("a9ccff"))
		draw_set_transform(Vector2.ZERO)

class RaceStage extends Stage:
	const SILKS := ["e23a4c", "2f7df0", "f2b012", "35a344", "a040e6"]
	var r := {"s": "idle", "pos": [0, 0, 0, 0, 0], "bets": []}
	var x := [0.0, 0.0, 0.0, 0.0, 0.0]
	var goal := [0.0, 0.0, 0.0, 0.0, 0.0]
	var win := 0
	var hoof := 0.0
	var ended := 0.0
	var result := {}

	func set_up() -> void:
		id = "race"
		for i in 5:
			picks.append([str(i + 1), "Horse %d" % (i + 1), "main"])
		var now = m.data.get("games", {}).get("race", {})
		if now is Dictionary and not now.is_empty():
			news("race", now)

	func rules() -> Array:
		return [["Your horse wins", "x4"], ["Runners", "5, all equal"]]

	func busy() -> bool:
		return r.s == "running" or win > 0 or r.s == "betting" and int(r.get("mine", 0)) > 0

	func label() -> String:
		if r.s == "running" or win > 0:
			return "THEY'RE OFF"
		if int(r.get("mine", 0)) > 0:
			return "BACKING %d" % int(r.mine)
		return "PLACE BET"

	func play_out(d: Dictionary) -> void:
		m.hold_balance = false
		m.set_balance(int(d.bal))
		m.sound("coin")

	func news(topic: String, d: Dictionary) -> bool:
		if topic == "race":
			if d.s == "betting" and r.s != "betting":
				x = [0.0, 0.0, 0.0, 0.0, 0.0]
				goal = x.duplicate()
				win = 0
			r = d
			if d.s == "running":
				for i in 5:
					goal[i] = minf(float(d.pos[i]) / 20.0, 0.97)
			return true
		if topic == "racedone":
			result = d
			for i in 5:
				goal[i] = minf(float(d.pos[i]) / 20.0, 0.97) if i + 1 != int(d.win) else 1.0
			win = int(d.win)
			ended = 0.0
			return true
		return false

	func step(delta: float) -> void:
		if r.s == "betting":
			r.left = m.secs(r)
		var moving := false
		for i in 5:
			if x[i] < goal[i] - 0.002:
				moving = true
				x[i] = move_toward(x[i], goal[i], delta * maxf((goal[i] - x[i]) * 1.5, 0.05))
		if moving:
			hoof -= delta
			if hoof <= 0.0:
				hoof = 0.3
				m.sound("hoof", randf_range(0.95, 1.1), 0.8)
		if win > 0:
			ended += delta
			if ended > 1.2 and not result.is_empty():
				var d := result
				result = {}
				r = {"s": "idle", "pos": [0, 0, 0, 0, 0], "bets": []}
				m.data.get("games", {})["race"] = r
				m.set_balance(int(d.bal))
				if int(d.mine) > 0:
					home.show_result("Horse %d won" % int(d.win), int(d.net))
			if ended > 4.0:
				win = 0
		home.crash_button(self)

	func _draw() -> void:
		felt(Color("8fd0f5"), Color("4c9e3a"))
		for i in 26:
			var px := fposmod(i * 47.0, size.x)
			draw_circle(Vector2(px, 30 + (i * 13) % 9), 9, Color(["c94f4f", "4f74c9", "e0b84a", "f3f3f3", "8a5ec9"][i % 5], 0.85))
			draw_circle(Vector2(px, 20 + (i * 13) % 9), 6, Color("f0c9a0"))
		draw_rect(Rect2(0, 40, size.x, 6), Color("f7f7f2"))
		var top := 48.0
		var lane := (size.y - top - 8.0) / 5.0
		var far := size.x - 96.0
		for i in 5:
			var y := top + i * lane
			draw_rect(Rect2(0, y, size.x, lane - 2), Color("c49a5c") if i % 2 else Color("b98d50"))
			plate(Rect2(8, y + lane / 2.0 - 12, 24, 24), Color(SILKS[i]), Color.WHITE if home.pick == str(i + 1) else Color.TRANSPARENT, 4)
			say(Vector2(20, y + lane / 2.0), str(i + 1), 14)
		for k in 12:
			draw_rect(Rect2(far + 44 + (k % 2) * 6.0, top + k * (size.y - top - 8.0) / 12.0, 6, (size.y - top - 8.0) / 12.0), Color.WHITE)
			draw_rect(Rect2(far + 44 + ((k + 1) % 2) * 6.0, top + k * (size.y - top - 8.0) / 12.0, 6, (size.y - top - 8.0) / 12.0), Color("20232b"))
		for i in 5:
			horse(Vector2(lerpf(58.0, far + 30.0, x[i]), top + i * lane + lane * 0.5), i, x[i] < goal[i] - 0.002)
		var cap := ""
		if r.s == "betting":
			cap = "Off in %d. Pick a horse." % ceili(float(r.left))
		elif win > 0 and ended > 0.8:
			cap = "HORSE %d WINS!" % win
		elif r.s == "idle":
			cap = "Pick a horse and place a bet to start a race."
		if cap != "":
			var wpx := Ui.font(true).get_string_size(cap, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 40.0
			plate(Rect2(size.x / 2.0 - wpx / 2.0, size.y / 2.0 - 18, wpx, 38), Color(0, 0, 0, 0.62), Color("ffd447"), 19)
			say(Vector2(size.x / 2.0, size.y / 2.0), cap, 18)

	func horse(p: Vector2, i: int, run: bool) -> void:
		var beat := t * 13.0 + i * 1.3
		p.y += sin(beat) * 2.5 if run else 0.0
		var coat: Color = [Color("6b3d1c"), Color("3a2a22"), Color("8c5426"), Color("a8a29a"), Color("4a2f1f")][i]
		oval(p + Vector2(2, 20), 25, 4, Color(0, 0, 0, 0.25))
		for leg in 4:
			var hip := p + Vector2([-15, -11, 12, 16][leg], 5)
			var a := sin(beat + [0.0, 0.7, 2.6, 3.3][leg]) * 0.85 if run else 0.0
			var knee := hip + Vector2(sin(a) * 8.0, cos(a) * 8.0)
			draw_line(hip, knee, coat.darkened(0.15), 4.5, true)
			draw_line(knee, knee + Vector2(sin(a * 0.4 - (0.5 if run else 0.0)) * 8.0, 7.5), coat.darkened(0.25), 3.2, true)
		oval(p, 21, 9.5, coat)
		draw_colored_polygon(PackedVector2Array([p + Vector2(10, -6), p + Vector2(20, 2), p + Vector2(31, -14), p + Vector2(24, -20)]), coat)
		oval(p + Vector2(32, -16), 8.5, 4.8, coat)
		draw_colored_polygon(PackedVector2Array([p + Vector2(25, -20), p + Vector2(27, -26), p + Vector2(30, -19)]), coat)
		draw_line(p + Vector2(11, -8), p + Vector2(24, -21), coat.darkened(0.45), 3.5, true)
		draw_circle(p + Vector2(33, -17.5), 1.2, Color.WHITE)
		var flick := sin(beat * 0.7) * 4.0 if run else 0.0
		draw_line(p + Vector2(-20, -4), p + Vector2(-31, 2 + flick), coat.darkened(0.45), 4.0, true)
		draw_colored_polygon(PackedVector2Array([p + Vector2(-8, -9), p + Vector2(6, -9), p + Vector2(8, 3), p + Vector2(-9, 3)]), Color(SILKS[i]))
		draw_circle(p + Vector2(2, -23), 4.5, Color("f0c9a0"))
		draw_arc(p + Vector2(2, -24), 5, PI, TAU, 10, Color(SILKS[i]).darkened(0.2), 3.0)
		draw_line(p + Vector2(0, -18), p + Vector2(-2, -9), Color(SILKS[i]), 7.0, true)
		say(p + Vector2(-1, -3), str(i + 1), 10)

class LotteryStage extends Stage:
	var g := {}
	var again := 2.0
	var bits: Array = []

	func set_up() -> void:
		id = "ticket"
		word = "BUY"
		g = m.data.get("games", {})
		for i in 18:
			bits.append({"p": Vector2.from_angle(randf() * TAU) * randf() * 60.0, "v": Vector2.from_angle(randf() * TAU) * 180.0, "n": randi() % 49 + 1})

	func rules() -> Array:
		return [["A ticket costs", "%s coins" % Ui.commas(int(g.get("price", 100)))], ["Winners", ["One takes it all", "Two, 70/30", "Three, 60/25/15"][clampi(int(g.get("winners", 1)), 1, 3) - 1]]] + ([["Most tickets each", Ui.commas(int(g.max))]] if int(g.get("max", 0)) > 0 else [])

	func play_out(d: Dictionary) -> void:
		m.hold_balance = false
		m.set_balance(int(d.bal))
		m.sound("coin")
		home.sparkle.say("Good luck!", Color("ffe38a"))

	func news(topic: String, _d: Dictionary) -> bool:
		if topic == "games":
			g = m.data.get("games", {})
		return false

	func step(delta: float) -> void:
		g = m.data.get("games", g)
		if g.has("draws"):
			g.draw = m.secs({"ends": g.draws})
			again -= delta
			if g.draw <= 0.0 and int(g.get("pot", 0)) > 0 and again <= 0.0:
				again = 3.0
				m.wj("games")
		for b in bits:
			b.v.y += 420.0 * delta
			b.p += b.v * delta
			if b.p.length() > 74.0:
				var n: Vector2 = b.p.normalized()
				b.p = n * 74.0
				b.v = b.v.bounce(n) * 0.9 + Vector2(randf_range(-50, 50), -randf_range(20, 190))

	func _draw() -> void:
		felt(Color("5b2a8c"), Color("240c42"))
		var c := Vector2(size.x * 0.24, size.y * 0.46)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-54, 128), c + Vector2(54, 128), c + Vector2(26, 80), c + Vector2(-26, 80)]), Color("c9a24a"))
		draw_circle(c, 92, Color("e6c46a"))
		draw_circle(c, 86, Color("dff0ff", 0.92))
		for b in bits:
			var bc := Color.from_hsv(b.n / 49.0, 0.7, 0.92)
			draw_circle(c + b.p, 11, bc.darkened(0.3))
			draw_circle(c + b.p - Vector2(1, 1), 10, bc)
			draw_circle(c + b.p, 6.5, Color.WHITE)
			say(c + b.p, str(b.n), 9, Color("20232b"), true, false)
		draw_arc(c, 78, PI * 1.1, PI * 1.45, 16, Color(1, 1, 1, 0.8), 6.0, true)
		var x := size.x * 0.68
		draw_set_transform(Vector2(0, (size.y - 290.0) / 2.0))
		say(Vector2(x, 54), "IN THE POT", 14, Color("e0c8ff"))
		say(Vector2(x, 100), Ui.commas(int(g.get("pot", 0))), 50 + int(sin(t * 3.0) * 2.0), Color("ffd447"))
		var left := int(g.get("draw", 0))
		say(Vector2(x, 154), "Next draw in %d:%02d" % [left / 60, left % 60] if left > 0 else "The first ticket starts the clock", 17)
		var mine := int(g.get("mine", 0))
		var all := int(g.get("tickets", 0))
		say(Vector2(x, 192), "You have %d of %d tickets%s" % [mine, all, "  (%d%% chance)" % roundi(100.0 * mine / all) if mine > 0 and all > 0 else ""], 14, Color(1, 1, 1, 0.9), false)
		for i in mini(mine, 12):
			var q := Rect2(x - minf(mine, 12) * 12.0 + i * 24.0, 218 + (i % 2) * 4.0, 34, 50)
			plate(q, ["fff3c4", 0.0, "f2d06a", 1.0], Color("a86f00"), 3)
			draw_texture_rect(Ui.glyph("coin", 18), Rect2(q.position + Vector2(8, 16), Vector2(18, 18)), false)
		draw_set_transform(Vector2.ZERO)

class Spins:
	static func left(m) -> int:
		var me: Dictionary = m.data.get("me", {})
		if me.has("spins"):
			return int(me.spins)
		return 1 if bool(m.data.get("games", {}).get("spin", me.get("spin", false))) else 0

	static func each(m, tier: int) -> int:
		for p in m.data.get("server", {}).get("perks", []):
			if p[0] == "spins" and tier > 0:
				return maxi(int(p[1 + tier]), 1)
		return 1

	static func most(m) -> int:
		return maxi(each(m, int(m.data.get("me", {}).get("tier", 0))), left(m))

	static func used(m) -> void:
		var n := maxi(left(m) - 1, 0)
		m.data.get("me", {})["spins"] = n
		m.data.get("me", {})["spin"] = n > 0
		if m.data.has("games"):
			m.data.games["spin"] = n > 0

	static func more(m) -> String:
		var bits: PackedStringArray = []
		var tier := int(m.data.get("me", {}).get("tier", 0))
		for t in range(tier + 1, 4):
			if each(m, t) > each(m, tier):
				bits.append("%s gets %d" % [["", "VIP", "VIP+", "VIP++"][t], each(m, t)])
		return ", ".join(bits)

class WheelStage extends Stage:
	var turn := 0.0
	var speed := 0.0
	var state := 0
	var clock := 0.0
	var from := 0.0
	var to := 0.0
	var d := {}
	var kick := 0.0

	func set_up() -> void:
		id = "spin"
		word = "SPIN FOR FREE"

	func prizes() -> Array:
		return m.data.get("server", {}).get("spin", [50, 100, 200, 300, 500, 800, 1500, 5000])

	func order() -> Array:
		return [7, 0, 4, 2, 6, 1, 5, 3]

	func rules() -> Array:
		return [["Smallest prize", Ui.commas(int(prizes().min()))], ["Biggest prize", "%s" % Ui.commas(int(prizes().max()))]]

	func ready_now() -> bool:
		return Spins.left(m) > 0

	func busy() -> bool:
		return state != 0 or not ready_now()

	func label() -> String:
		if state != 0:
			return word
		if not ready_now():
			return "COME BACK TOMORROW"
		return word if Spins.left(m) >= Spins.most(m) else "SPIN AGAIN, %d LEFT" % Spins.left(m)

	func start(_bet: int, _pick: String) -> void:
		state = 1
		clock = 0.0

	func play_out(r: Dictionary) -> void:
		d = r
		Spins.used(m)

	func cancel() -> void:
		state = 0

	func step(delta: float) -> void:
		kick = maxf(kick - delta * 6.0, 0.0)
		var before := floori(turn / TAU * 8.0)
		if state == 0:
			turn += delta * 0.12
		elif state == 1:
			clock += delta
			turn += delta * minf(clock * 14.0, 11.0)
			if not d.is_empty() and clock > 0.8:
				state = 2
				clock = 0.0
				from = turn
				var seg := order().find(int(d.i))
				var want := -(seg + 0.5) / 8.0 * TAU + randf_range(-0.3, 0.3)
				to = want + ceilf((turn + TAU * 4.0 - want) / TAU) * TAU
		else:
			clock += delta / 4.2
			turn = lerpf(from, to, 1.0 - pow(1.0 - minf(clock, 1.0), 2.8))
			if clock >= 1.06:
				state = 0
				var r := d
				d = {}
				home.finished(r)
		if state != 0 and floori(turn / TAU * 8.0) != before:
			kick = 1.0
			m.sound("tick", 0.9)

	func _draw() -> void:
		felt(Color("0a54cc"), Color("062a6b"))
		var c := Vector2(size.x / 2.0, size.y / 2.0 + 4)
		var r := size.y / 2.0 - 24.0
		draw_circle(c + Vector2(3, 6), r + 12, Color(0, 0, 0, 0.3))
		draw_circle(c, r + 12, Color("c98a00"))
		draw_circle(c, r + 8, Color("ffd447"))
		var shades := ["e23a4c", "f7f3e6", "2f7df0", "f7f3e6", "35a344", "f7f3e6", "a040e6", "f7f3e6"]
		var o := order()
		for i in 8:
			var a := turn - PI / 2.0 + i / 8.0 * TAU
			var pts := PackedVector2Array([c])
			for k in 11:
				pts.append(c + Vector2.from_angle(a + k / 10.0 * TAU / 8.0) * r)
			draw_colored_polygon(pts, Color("ffb020") if o[i] == 7 else Color(shades[i]))
			var mid := a + TAU / 16.0
			draw_set_transform(c + Vector2.from_angle(mid) * r * 0.68, mid)
			say(Vector2.ZERO, Ui.commas(int(prizes()[o[i]])), 17, Color.WHITE if i % 2 == 0 and o[i] != 7 else Color("20232b"), true, i % 2 == 0 and o[i] != 7)
			draw_set_transform(Vector2.ZERO)
		for i in 16:
			draw_circle(c + Vector2.from_angle(turn + i / 16.0 * TAU) * (r + 9), 3, Color.WHITE if (i + int(t * 5.0)) % 2 else Color("b87d00"))
		draw_circle(c, 26, Color("c98a00"))
		draw_texture_rect(Ui.glyph("coin", 46), Rect2(c - Vector2(23, 23), Vector2(46, 46)), false)
		draw_set_transform(c - Vector2(0, r + 16), kick * -0.35)
		draw_colored_polygon(PackedVector2Array([Vector2(-13, -8), Vector2(13, -8), Vector2(0, 24)]), Color("7d0f1e"))
		draw_colored_polygon(PackedVector2Array([Vector2(-10, -8), Vector2(10, -8), Vector2(0, 19)]), Color("e8394b"))
		draw_set_transform(Vector2.ZERO)

const GAMES := [["flip", "Coinflip"], ["slots", "Slots"], ["dice", "Dice"], ["roulette", "Roulette"], ["plinko", "Plinko"], ["crash", "Crash"], ["race", "Horses"], ["ticket", "Lottery"], ["spin", "Daily spin"]]

class GamesPage extends Page:
	var stage: Stage = null
	var sparkle: Sparkle = null
	var pick := ""
	var tabs := {}
	var middle: VBoxContainer
	var aside: VBoxContainer
	var amount: LineEdit
	var go_button: Button
	var pick_buttons := {}
	var recent: VBoxContainer
	var pot_label: Label = null
	var spin_label: Label = null
	var spin_more: Label = null
	var flying := 0

	func build() -> void:
		var strip := HBoxContainer.new()
		strip.add_theme_constant_override("separation", 3)
		for g in GAMES:
			var b := Button.new()
			b.text = g[1]
			b.focus_mode = Control.FOCUS_NONE
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.pressed.connect(func():
				if flying > 0 or stage != null and stage.asking > 0:
					return
				m.sound("nav")
				open(g[0]))
			tabs[g[0]] = b
			strip.add_child(b)
		add_child(strip)
		middle = VBoxContainer.new()
		middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		middle.add_theme_constant_override("separation", 10)
		aside = VBoxContainer.new()
		aside.custom_minimum_size.x = 226
		aside.add_theme_constant_override("separation", 10)
		add_child(Ui.tall(Ui.row([middle, aside], 10)))
		m.wj("games")
		var last := str(m.pref("game", "slots"))
		open("spin" if bool(m.data.get("me", {}).get("spin", false)) and not w.has_meta("spun") else last)
		w.set_meta("spun", true)

	func open(id: String) -> void:
		if id != "spin":
			m.set_pref("game", id)
		for k in tabs:
			var on: bool = k == id
			var b: Button = tabs[k]
			for s in ["normal", "hover", "pressed", "hover_pressed"]:
				b.add_theme_stylebox_override(s, Ui.box(Ui.P["main"] if on else (Ui.P["btnhov"] if s == "hover" else Ui.P["btn"]), Ui.col("btnline"), [6, 6, 2, 2], 6, 6))
			for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
				b.add_theme_color_override(c, Color.WHITE if on else Ui.col("text"))
			b.add_theme_font_override("font", Ui.font(on))
		clear(middle)
		clear(aside)
		pick_buttons.clear()
		pick = ""
		flying = 0
		m.hum(0.0)
		m.hold_balance = false
		stage = Ui.make_stage(id)
		stage.m = m
		stage.w = w
		stage.home = self
		w.game = stage
		var shell := PanelContainer.new()
		shell.size_flags_vertical = Control.SIZE_EXPAND_FILL
		shell.add_theme_stylebox_override("panel", Ui.box(Color("20232b"), Ui.col("sel"), 4, 3, 3))
		shell.add_child(stage)
		sparkle = Sparkle.new()
		stage.add_child(sparkle)
		middle.add_child(shell)
		var bar := PanelContainer.new()
		bar.add_theme_stylebox_override("panel", Ui.box(Ui.col("body"), Ui.col("line"), 4, 11, 9))
		middle.add_child(bar)
		var rows := VBoxContainer.new()
		bar.add_child(rows)
		if not stage.picks.is_empty():
			var picker := HBoxContainer.new()
			for p in stage.picks:
				var b := button(p[1], set_pick.bind(p[0]))
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				pick_buttons[p[0]] = b
				picker.add_child(b)
			rows.add_child(picker)
			set_pick(stage.picks[0][0])
		if id == "roulette":
			set_pick("red")
		go_button = button(stage.word, play, "go")
		go_button.custom_minimum_size = Vector2(196, 40)
		go_button.add_theme_font_size_override("font_size", 16)
		if id == "spin":
			rows.add_child(Ui.row([Ui.gap(), go_button, Ui.gap()]))
		else:
			amount = field("", 104, str(m.pref("bet", 100)) if id != "ticket" else "1")
			amount.add_theme_font_size_override("font_size", 16)
			amount.alignment = HORIZONTAL_ALIGNMENT_RIGHT
			amount.text_submitted.connect(func(_x):
				amount.release_focus()
				play())
			var bits: Array = [Ui.text("Tickets" if id == "ticket" else "Bet"), amount]
			if id == "ticket":
				for n in [1, 5, 10, 50]:
					bits.append(button(str(n), set_bet.bind(n)))
			else:
				for n in [["1/2", func(): set_bet(bet() / 2)], ["x2", func(): set_bet(bet() * 2)], ["10", set_bet.bind(10)], ["100", set_bet.bind(100)], ["1k", set_bet.bind(1000)], ["Max", func(): set_bet(limit())]]:
					bits.append(button(n[0], n[1]))
			bits.append(Ui.gap())
			bits.append(go_button)
			rows.add_child(Ui.row(bits, 5))
		if id == "slots":
			var j := Ui.panel("Jackpot", aside)
			pot_label = Ui.text(Ui.commas(int(m.data.get("games", {}).get("jackpot", 0))), 30, "gold", true)
			pot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			j.add_child(pot_label)
			j.add_child(Ui.para("Three sevens with a bet of 25 or more wins all of it."))
		spin_label = null
		if id == "spin":
			m.wj("me")
			var sp := Ui.panel("Your spins today", aside)
			spin_label = Ui.text("", 26, "gold", true)
			spin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sp.add_child(spin_label)
			spin_more = Ui.para("")
			sp.add_child(spin_more)
		var pays := Ui.panel("What it pays", aside)
		for r in stage.rules():
			pays.add_child(Ui.row([Ui.wide(Ui.para(r[0], "text")), Ui.text(r[1], 13, "good", true)]))
		var past := Ui.panel("Your last results", aside, true)
		recent = VBoxContainer.new()
		recent.add_theme_constant_override("separation", 3)
		past.add_child(Ui.scroll(recent))
		fill_recent()
		w.usual = "Coins can only be earned by playing. They can't be bought, and they have no cash value."
		w.hint("")
		buttons()

	func set_pick(p: String) -> void:
		pick = p
		for k in pick_buttons:
			Ui.dress(pick_buttons[k], "main" if k == p else "")
			if k != p:
				for s in ["normal", "hover", "pressed"]:
					pick_buttons[k].remove_theme_stylebox_override(s)
				for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
					pick_buttons[k].remove_theme_color_override(c)
				pick_buttons[k].remove_theme_font_override("font")

	func bet() -> int:
		return int(amount.text) if is_instance_valid(amount) and amount.text.is_valid_int() else 0

	func limit() -> int:
		var s: Dictionary = m.data.get("server", {})
		var cap := int(s.get("max_bet", 100000)) * (int(s.get("bet_mult", 1)) if int(m.data.get("me", {}).get("tier", 0)) > 0 else 1)
		var have := int(m.data.get("coins", 0))
		return mini(have, cap) if cap > 0 else have

	func set_bet(n: int) -> void:
		n = maxi(n, 1)
		amount.text = str(n if stage.id == "ticket" else mini(n, maxi(limit(), 1)))
		if stage.id != "ticket":
			m.set_pref("bet", int(amount.text))

	func play() -> void:
		if stage is CrashStage and stage.can_cash():
			m.wj("play cashout")
			return
		if stage.busy() or stage.asking > 0 and not stage.several:
			return
		if stage.id == "spin":
			stage.asking += 1
			stage.start(0, "")
			flying += 1
			m.hold_balance = true
			m.wj("play spin")
			buttons()
			return
		var n := bet()
		if n < 1:
			refused("Type how much to bet.")
			return
		if stage.id != "ticket":
			if n > int(m.data.get("coins", 0)):
				refused("You have %s coins." % Ui.commas(int(m.data.get("coins", 0))))
				return
			m.set_pref("bet", n)
		stage.asking += 1
		if not stage.id in ["crash", "race", "ticket"]:
			flying += 1
			m.hold_balance = true
			m.balance -= n
			m.data["coins"] = int(m.data.get("coins", 0)) - n
			m.sound("coin", 0.8, 0.5)
		stage.start(n, pick)
		if not m.wj("play %s %d %s" % [stage.id, n, pick]):
			stage.waited = 99.0
		buttons()

	func refused(why: String) -> void:
		m.sound("error")
		w.toast(why)
		flying = maxi(flying - 1, 0)
		if flying == 0:
			m.hold_balance = false
			m.wj("me")
		buttons()

	func finished(d: Dictionary) -> void:
		flying = maxi(flying - 1, 0)
		m.data["coins"] = int(d.bal)
		if flying == 0:
			m.hold_balance = false
			m.set_balance(int(d.bal))
		var title: String = GAMES.filter(func(g): return g[0] == stage.id)[0][1]
		if d.has("pot"):
			if m.data.has("games"):
				m.data.games["jackpot"] = d.pot
			if is_instance_valid(pot_label):
				pot_label.text = Ui.commas(int(d.pot))
		if int(d.get("jackpot", 0)) > 0:
			sparkle.glow = 3.0
			sparkle.shower(120)
			sparkle.say("JACKPOT!", Color("ffd447"), true)
			m.sound("big")
			note("JACKPOT", int(d.net) + int(d.jackpot))
			return
		show_result(title, int(d.net), int(d.get("bet", 0)))

	func show_result(title: String, net: int, stake := 0) -> void:
		if net > 0:
			var great := stake > 0 and net >= stake * 5 or stake == 0 and net >= 800
			sparkle.say("+" + Ui.commas(net), Color("ffe38a"), great)
			sparkle.shower(80 if great else 24)
			sparkle.glow = 2.0 if great else 0.5
			m.sound("big" if great else "win")
		elif net < 0:
			m.sound("lose", 1.0, 0.6)
			sparkle.say(Ui.commas(net), Color("ffb0b0"))
		else:
			sparkle.say("Bet returned", Color.WHITE)
			m.sound("coin")
		note(title, net)

	func note(title: String, net: int) -> void:
		m.history.push_front([title, net])
		if m.history.size() > 40:
			m.history.resize(40)
		fill_recent()
		buttons()

	func fill_recent() -> void:
		clear(recent)
		if m.history.is_empty():
			recent.add_child(Ui.para("Nothing yet."))
			return
		var sum := 0
		for h in m.history:
			sum += h[1]
		recent.add_child(Ui.row([Ui.wide(Ui.text("This session", 13, null, true)), Ui.text(("+" if sum > 0 else "") + Ui.commas(sum), 13, "good" if sum >= 0 else "bad", true)]))
		for h in m.history.slice(0, 30):
			recent.add_child(Ui.row([Ui.wide(Ui.text(h[0])), Ui.text(("+" if h[1] > 0 else "") + Ui.commas(h[1]), 13, "good" if h[1] > 0 else ("bad" if h[1] < 0 else "muted"))]))

	func buttons() -> void:
		if is_instance_valid(spin_label):
			spin_label.text = "%d of %d left" % [Spins.left(m), Spins.most(m)]
			var up := Spins.more(m)
			spin_more.text = "They come back at midnight, server time.%s" % (" " + up + " a day." if up != "" else "")
		if stage == null or not is_instance_valid(go_button):
			return
		go_button.text = stage.label() if stage.has_method("label") else stage.word
		go_button.disabled = stage.busy()

	func crash_button(s: Stage) -> void:
		go_button.text = s.label()
		go_button.disabled = s.busy()

	func _process(_d: float) -> void:
		if stage != null and not stage.has_method("label") and is_instance_valid(go_button):
			go_button.disabled = stage.busy() or stage.asking > 0 and not stage.several

	func _unhandled_key_input(e: InputEvent) -> void:
		if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_SPACE and w.ask_box == null and not go_button.disabled:
			go_button.pressed.emit()
			get_viewport().set_input_as_handled()

	func refresh(topic: String) -> void:
		if topic == "games":
			for k in ["crash", "race"]:
				if m.data.games.has(k):
					stage.news(k, m.data.games[k])
			if is_instance_valid(pot_label):
				pot_label.text = Ui.commas(int(m.data.games.jackpot))
			buttons()
		elif topic == "me" and stage != null and stage.id == "spin":
			buttons()

class NameLabel extends Label:
	var m
	var spec := ""

	static func make(mod, words: String, look: String, px := 13) -> NameLabel:
		var l := NameLabel.new()
		l.m = mod
		l.spec = look
		l.text = words
		var s := LabelSettings.new()
		s.font = Ui.font(true)
		s.font_size = px
		s.font_color = Ui.col("text")
		l.label_settings = s
		return l

	func _process(_d: float) -> void:
		if is_visible_in_tree() and spec != "" and m._has_spec(spec):
			m._tint_label(self, spec)

class Pages:
	static func make(id: String) -> Page:
		match id:
			"games": return GamesPage.new()
			"duel": return DuelPage.new()
			"stocks": return StocksPage.new()
			"level": return LevelPage.new()
			"colours": return ColoursPage.new()
			"titles": return TitlesPage.new()
			"top": return TopPage.new()
			"people": return PeoplePage.new()
			"info": return InfoPage.new()
			"gear": return GearPage.new()
			"dash": return DashPage.new()
			"staff": return StaffPage.new()
			"match": return MatchPage.new()
			"log": return LogPage.new()
			"fun": return FunPage.new()
			"wild": return WildPage.new()
			"roles": return RolesPage.new()
			"vips": return VipsPage.new()
			"looks": return LooksPage.new()
			"mega": return MegaPage.new()
			"term": return ConsolePage.new()
			"lobby": return LobbyPage.new()
			"mine": return MinePage.new()
			"rounds": return RoundsPage.new()
			"run": return RunPage.new()
			"give": return GivePage.new()
			"bans": return BansPage.new()
			"hlog": return HostLogPage.new()
		return HomePage.new()

class HomePage extends Page:
	func build() -> void:
		clear(self)
		var me: Dictionary = m.data.get("me", {})
		if not m.on_wj():
			away()
			return
		if me.is_empty():
			var p := Ui.panel("Wee Johns", self)
			p.add_child(Ui.para("This server's mod is too old for this menu. Names, titles and chat still work." if m.old_server else "Asking the server for your stats...", "text"))
			return
		var lvl := int(me.lvl)
		var base: int = m._xp_total_for(lvl)
		var span_xp: int = m._xp_total_for(lvl + 1) - base
		var bar := ProgressBar.new()
		bar.max_value = span_xp
		bar.value = int(me.xp) - base
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 14)
		var who := NameLabel.make(m, str(me.name), m._color_for(Network.steam_id), 26)
		who.label_settings.font_color = Color.WHITE
		var title: String = m._title_for(Network.steam_id)
		var top := Ui.row([who, Ui.text("[%s]" % title if title != "" else "", 15, Color(ACCENT)), Ui.gap(), Ui.text("Level %d" % lvl, 20, Color.WHITE, true)])
		var bonus := roundi(float(m.data.get("server", {}).get("xp_bonus", 0.25)) * 100.0)
		add_child(Ui.night(Ui.stack([top, bar, Ui.row([Ui.text("%s of %s XP to level %d" % [Ui.commas(int(me.xp) - base), Ui.commas(span_xp), lvl + 1], 12, Color("a3a9b7")), Ui.gap(), Ui.text("+%d%% XP for playing with the mod" % bonus, 12, Color("6fdc8c"))])], 8)))
		if not Shop.sales(m).is_empty():
			var bar_ := SaleBar.make(m)
			bar_.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			bar_.gui_input.connect(func(e):
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					w.go("colours" if not str(Shop.sales(m)[0].w).contains("titles") else "titles"))
			for c in bar_.find_children("*", "Control", true, false):
				c.mouse_filter = Control.MOUSE_FILTER_PASS
			add_child(bar_)
		var kd := float(me.kills) / maxf(float(me.deaths), 1.0)
		add_child(Ui.row([Ui.tile("Coins", Ui.commas(int(me.coins)), "coin"), Ui.tile("Rank of %s" % Ui.commas(int(me.of)), "#%s" % Ui.commas(int(me.rank))), Ui.tile("Score", Ui.commas(int(me.score))), Ui.tile("Kills per death", "%.2f" % kd), Ui.tile("Wins", Ui.commas(int(me.wins))), Ui.tile("MVPs", Ui.commas(int(me.mvps))), Ui.tile("Played", Ui.span(int(me.playtime)))]))
		var two := HBoxContainer.new()
		two.add_theme_constant_override("separation", 10)
		add_child(Ui.tall(two))
		var left := Ui.wide(VBoxContainer.new())
		var right := Ui.wide(VBoxContainer.new())
		left.add_theme_constant_override("separation", 10)
		right.add_theme_constant_override("separation", 10)
		two.add_child(left)
		two.add_child(right)
		var today := Ui.panel("Today", left)
		var dd: Dictionary = me.daily
		var goal := ProgressBar.new()
		goal.max_value = maxi(int(dd.need), 1)
		goal.value = int(dd.need) if dd.done else int(dd.have)
		goal.show_percentage = false
		goal.custom_minimum_size.y = 13
		today.add_child(Ui.row([Ui.wide(Ui.text("Bounty: " + str(dd.label), 13, null, true)), Ui.text("Paid" if dd.done else "%s coins" % Ui.commas(int(dd.pay)), 13, "good", true)]))
		today.add_child(Ui.row([Ui.wide(goal), Ui.text("Done" if dd.done else "%d of %d" % [int(dd.have), int(dd.need)], 12, "muted")]))
		today.add_child(HSeparator.new())
		var free := bool(me.get("spin", false))
		var most := Spins.most(m)
		var spins_left := Spins.left(m)
		free = spins_left > 0
		today.add_child(Ui.row([Ui.wide(Ui.text("Free daily spin" if most < 2 else "Free spins: %d of %d left" % [spins_left, most], 13, null, true)), button("Spin the wheel" if free else ("Used today" if most < 2 else "All used today"), func(): play_page("spin"), "go" if free else "")]))
		var fight := Ui.panel("Rivals", left, true)
		fight.add_child(Ui.para(str(me.get("rivals", "No rivalries yet.")), "text"))
		var play := Ui.panel("Play", right)
		play.add_child(Ui.para("Bet coins you've earned while you wait for the next round."))
		var g := HFlowContainer.new()
		for x in GAMES:
			if x[0] != "spin":
				g.add_child(button(x[1], play_page.bind(x[0])))
		play.add_child(g)
		play.add_child(Ui.row([button("Challenge a player", func(): w.go("duel"), "main")]))
		var act := Ui.panel("This server", right, true)
		act.add_child(Ui.row([Ui.wide(Ui.para("Bored of this map?", "text")), button("Vote to change map", func(): m.run("!rtv"), "", "Once enough players ask, everyone votes on the next map.")]))
		act.add_child(Ui.row([Ui.wide(Ui.para("Someone ruining it?", "text")), button("Report a player", func(): w.go("people"))]))
		if str(m.data.get("server", {}).get("discord", "")).begins_with("https://discord.gg/"):
			act.add_child(Ui.row([Ui.wide(Ui.para("Events, updates and appeals", "text")), button("Open Discord", func(): m.open_discord(str(m.data.server.discord)), "", "Opens the invite in your browser.")]))
		if bool(me.get("linking", false)):
			if str(me.get("discord", "")) != "":
				act.add_child(Ui.row([Ui.wide(Ui.para("Linked to Discord as %s" % me.discord, "text")), Ui.text("Linked", 13, "good", true)]))
			else:
				link_row = VBoxContainer.new()
				act.add_child(link_row)
				var pay := int(me.get("link_pay", 0))
				link_row.add_child(Ui.row([Ui.wide(Ui.para("Link your Discord to get your roles there%s" % (", and %s coins" % Ui.commas(pay) if pay > 0 else ""), "text")), button("Get a code", func(): m.wj("link"), "main")]))

	var link_row: VBoxContainer = null

	func show_code(code: String) -> void:
		if link_row == null or not is_instance_valid(link_row) or code == "":
			return
		clear(link_row)
		var words := "/link " + code
		link_row.add_child(Ui.para("In our Discord, type this within 10 minutes. Don't show it to anyone.", "text"))
		link_row.add_child(Ui.row([Ui.wide(Ui.text(words, 15, "sel", true)), button("Copy", func():
			DisplayServer.clipboard_set(words)
			w.hint("Copied. Paste it into any channel in our Discord."), "go")]))

	func play_page(id: String) -> void:
		if id != "spin":
			m.set_pref("game", id)
		w.set_meta("spun", id != "spin")
		w.go("games")
		if id == "spin":
			w.body.open("spin")

	func away() -> void:
		var p := Ui.panel("Join Wee Johns", self)
		p.add_child(Ui.text("A 24/7 server with levels, coins and custom rounds", 18, null, true))
		p.add_child(Ui.para("On Wee Johns this menu also has your level and rewards, name colours and titles, nine games to play between rounds, challenges against other players, the leaderboard and one-click reports. Playing with this mod earns extra XP and a coin bonus.", "text"))
		p.add_child(Ui.row([button("Join now", func():
			m.close_menu()
			if m.joiner != null:
				m.joiner.go(), "go", "The same as the button on the main menu.") if Network.lobby_id == 0 else Ui.para("Leave this lobby first, then join from the main menu.")]))
		var t := Ui.panel("Works everywhere", self)
		for x in [["gear", "Menu settings", "Sound, theme and pop-ups."]]:
			t.add_child(Ui.row([Ui.wide(Ui.stack([Ui.text(x[1], 13, null, true), Ui.para(x[2])], 0)), button("Open", func(): w.go(x[0]))]))
		if m.hosting():
			t.add_child(Ui.row([Ui.wide(Ui.stack([Ui.text("Lobby tools", 13, null, true), Ui.para("You're hosting. F7 opens tools for your lobby: move, launch or freeze players, slow motion and more.")], 0)), button("Open", func(): m.open_menu("host"))]))

	func refresh(topic: String) -> void:
		if topic in ["me", "server", "shop"]:
			build()
		elif topic == "link":
			show_code(str(m.data.get("link", {}).get("code", "")))

class DuelPage extends Page:
	var kind := "flip"
	var foe := ""
	var foes: VBoxContainer
	var kinds: VBoxContainer
	var ring: Ring
	var stake: LineEdit
	var send_it: Button
	var side: VBoxContainer
	var throws: HBoxContainer

	func build() -> void:
		var two := HBoxContainer.new()
		two.add_theme_constant_override("separation", 10)
		add_child(Ui.tall(two))
		var left := VBoxContainer.new()
		left.custom_minimum_size.x = 300
		left.add_theme_constant_override("separation", 10)
		two.add_child(left)
		var a := Ui.panel("1. Pick a player", left, true)
		foes = VBoxContainer.new()
		foes.add_theme_constant_override("separation", 2)
		a.add_child(Ui.scroll(foes))
		var b := Ui.panel("2. Pick a game", left)
		kinds = VBoxContainer.new()
		kinds.add_theme_constant_override("separation", 3)
		b.add_child(kinds)
		side = Ui.wide(VBoxContainer.new())
		side.add_theme_constant_override("separation", 10)
		two.add_child(side)
		var shell := PanelContainer.new()
		shell.size_flags_vertical = Control.SIZE_EXPAND_FILL
		shell.add_theme_stylebox_override("panel", Ui.box(Color("20232b"), Ui.col("sel"), 4, 3, 3))
		ring = Ring.new()
		ring.m = m
		shell.add_child(ring)
		side.add_child(shell)
		throws = HBoxContainer.new()
		throws.visible = false
		for t in ["rock", "paper", "scissors"]:
			var tb := button(t.capitalize(), func():
				m.wj("duel throw " + t)
				ring.chosen = t
				if not m.rps.is_empty():
					m.rps["chosen"] = t
				throws.visible = false, "main", "", "")
			tb.icon = Ui.glyph(t, 26)
			tb.custom_minimum_size.y = 40
			throws.add_child(Ui.wide(tb))
		side.add_child(throws)
		var c := Ui.panel("3. Set the stake", side)
		stake = field("", 110, str(m.pref("stake", 100)))
		stake.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		send_it = button("Send challenge", go_on, "go")
		send_it.custom_minimum_size = Vector2(170, 36)
		c.add_child(Ui.row([Ui.text("Coins each"), stake, button("50", func(): stake.text = "50"), button("250", func(): stake.text = "250"), button("1k", func(): stake.text = "1000"), Ui.gap(), send_it]))
		c.add_child(Ui.para("You both put in the same. The winner takes it all, and the server takes nothing. Players without the mod can answer in chat."))
		paint_kinds()
		m.wj("players")
		if not m.rps.is_empty():
			ring.begin("rps", str(m.rps.opp), int(m.rps.bet))
			ring.state = "choose"
			ring.chosen = str(m.rps.get("chosen", ""))
			throws.visible = ring.chosen == ""
		elif not m.sent.is_empty():
			ring.begin(str(m.sent.kind), str(m.sent.foe), int(m.sent.bet))
			ring.state = "sent"
		fill()

	func _process(_d: float) -> void:
		if ring.state == "sent" and m.sent.is_empty() or ring.state == "choose" and m.rps.is_empty():
			ring.state = "ready"
			throws.visible = false

	func go_on() -> void:
		if foe == "":
			m.sound("error")
			w.toast("Pick a player first.")
			return
		if not stake.text.is_valid_int() or int(stake.text) < 1:
			m.sound("error")
			w.toast("Type how many coins.")
			return
		m.set_pref("stake", int(stake.text))
		m.set_meta("asked", {"kind": kind, "foe": ring.foe, "bet": int(stake.text)})
		m.wj("duel new %s %s %s" % [kind, foe, stake.text])

	func paint_kinds() -> void:
		clear(kinds)
		for k in DUELS:
			var b := button(DUELS[k][0], func():
				kind = k
				paint_kinds(), "main" if k == kind else "")
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			kinds.add_child(b)
		kinds.add_child(Ui.para(DUELS[kind][1]))

	func fill() -> void:
		clear(foes)
		var list: Array = m.data.get("players", {}).get("list", []).filter(func(p): return p.id != str(Network.steam_id))
		if list.is_empty():
			foes.add_child(Ui.para("Nobody else is here yet."))
		for p in list:
			var b := button("%s   %s coins" % [str(p.n), Ui.commas(int(p.coins))], func():
				foe = p.id
				ring.foe = str(p.n)
				ring.state = "ready"
				fill(), "main" if p.id == foe else "")
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.clip_text = true
			foes.add_child(b)

	func refresh(topic: String) -> void:
		if topic == "players":
			fill()

	func waiting(d: Dictionary) -> void:
		ring.begin(str(d.kind), str(d["from"]), int(d.bet))

	func news(topic: String, d: Dictionary) -> void:
		match topic:
			"duelmsg":
				if str(d.get("t", "")) != "":
					w.toast(str(d.t))
				if str(d.op) == "new" and str(d.t).begins_with("Challenge sent"):
					m.sound("nav")
					ring.begin(kind, ring.foe, int(stake.text))
					ring.state = "sent"
				elif str(d.op) in ["declined", "yes", "new"] and str(d.t) != "":
					ring.state = "ready"
			"rps":
				m.sound("balloon")
				ring.begin("rps", str(d.opp), int(d.bet))
				ring.state = "choose"
				throws.visible = true
			"duel":
				throws.visible = false
				if ring.foe != str(d.opp) or ring.kind != str(d.kind):
					ring.begin(str(d.kind), str(d.opp), absi(int(d.net)))
				m.hold_balance = true
				ring.reveal(d, func():
					m.data["coins"] = int(d.bal)
					m.hold_balance = false
					m.set_balance(int(d.bal))
					m.history.push_front([DUELS[d.kind][0] + " v " + str(d.opp), int(d.net)]))

class Ring extends Stage:
	var kind := "flip"
	var foe := ""
	var bet := 0
	var state := "idle"
	var clock := 0.0
	var chosen := ""
	var d := {}
	var then := Callable()
	var sparkle: Sparkle
	var beat := 0

	func set_up() -> void:
		id = "ring"
		sparkle = Sparkle.new()
		add_child(sparkle)

	func begin(what: String, who: String, coins: int) -> void:
		kind = what
		foe = who
		bet = coins
		state = "wait"
		chosen = ""
		d = {}

	func reveal(r: Dictionary, after: Callable) -> void:
		d = r
		then = after
		state = "roll"
		clock = 0.0
		beat = 0

	func step(delta: float) -> void:
		clock += delta
		if state == "roll":
			if int(clock * 14.0) != beat and clock < 1.7:
				beat = int(clock * 14.0)
				m.sound("tick", 0.8 + clock * 0.3, 0.5)
			if clock > 1.9:
				state = "done"
				m.sound("thunk")
				then.call()
				var net := int(d.net)
				if net > 0:
					m.sound("big" if net >= 1000 else "win")
					sparkle.shower(50)
					sparkle.glow = 1.2
					sparkle.say("+" + Ui.commas(net), Color("ffe38a"), true)
				elif net < 0:
					m.sound("lose")

	func _process(delta: float) -> void:
		t += delta
		step(minf(delta, 0.2))
		queue_redraw()

	func face(at: Vector2, mine: bool) -> void:
		var v = d.get("me" if mine else "them")
		var rolling := state == "roll"
		var won := state == "done" and (int(d.net) > 0) == mine and int(d.net) != 0
		var r := Rect2(at - Vector2(62, 72), Vector2(124, 144))
		plate(r.grow_individual(0, 0, 0, 5), Color(0, 0, 0, 0.3), Color.TRANSPARENT, 10)
		plate(r, ["ffffff", 0.0, "e9ecf5", 1.0], Color("ffd447") if won else Color("8a93a8"), 10)
		if won:
			plate(r.grow(4), Color.TRANSPARENT, Color("ffd447"), 13)
		var ink := Color("20232b")
		match kind:
			"rps":
				var seen: String = str(v) if state == "done" else (["rock", "paper", "scissors"][int(t * 11.0) % 3] if rolling else (chosen if mine and chosen != "" else ""))
				if seen != "":
					draw_texture_rect(Ui.glyph(seen, 84), Rect2(at - Vector2(42, 42 + (absf(sin(clock * 9.0)) * 14.0 if rolling else 0.0)), Vector2(84, 84)), false)
				else:
					say(at, "?", 54, Color("8a93a8"), true, false)
			"cards":
				var n := int(v) if state == "done" else (randi() % 13 + 2 if rolling else 0)
				var red := (n + (1 if mine else 0)) % 2 == 0
				say(at, {0: "?", 11: "J", 12: "Q", 13: "K", 14: "A"}.get(n, str(n)), 60, Color("c8202f") if red and n > 0 else ink, true, false)
			"dice":
				var n2 := int(v) if state == "done" else (randi() % 100 + 1 if rolling else 0)
				say(at, str(n2) if n2 > 0 else "?", 50, ink, true, false)
			_:
				var up := int(v) == 1 if state == "done" else int(t * 9.0 + (0 if mine else 1)) % 2 == 0
				if state in ["roll", "done"]:
					draw_set_transform(at, 0.0, Vector2(absf(cos(t * 14.0)) if rolling else 1.0, 1.0))
					draw_circle(Vector2.ZERO, 44, Color("c98a00") if up else Color("8a93a8"))
					draw_circle(Vector2(0, -2), 41, Color("ffd447") if up else Color("cfd5e1"))
					draw_set_transform(Vector2.ZERO)
					if state == "done":
						say(at, "WIN" if up else "LOSE", 19, Color("6b4400") if up else Color("4a5265"), true, false)
				else:
					say(at, "?", 54, Color("8a93a8"), true, false)

	func _draw() -> void:
		felt(Color("1f4fb0"), Color("0b1f52"))
		if state == "idle":
			say(size / 2.0, "Pick a player to challenge", 20, Color(1, 1, 1, 0.85))
			return
		draw_colored_polygon(PackedVector2Array([Vector2(size.x * 0.53, 0), Vector2(size.x, 0), Vector2(size.x, size.y), Vector2(size.x * 0.47, size.y)]), Color(0.75, 0.1, 0.15, 0.5))
		var y := size.y * 0.52
		face(Vector2(size.x * 0.25, y), true)
		face(Vector2(size.x * 0.75, y), false)
		say(Vector2(size.x * 0.25, 40), "You", 20)
		say(Vector2(size.x * 0.75, 40), foe.left(22), 20)
		draw_circle(Vector2(size.x / 2.0, y), 35 + sin(t * 5.0) * 2.0, Color("ffd447"))
		draw_circle(Vector2(size.x / 2.0, y), 30, Color("0b1f52"))
		say(Vector2(size.x / 2.0, y), "VS", 24, Color("ffd447"))
		var cap: String = {"ready": DUELS[kind][0], "sent": "Waiting for an answer... %d" % ceili(m.secs(m.sent)), "wait": "Get ready", "choose": ("Choose your throw: %d" if chosen == "" else "Waiting for the other throw... %d") % ceili(m.secs(m.rps)), "roll": "", "done": ""}.get(state, "")
		if state == "done":
			cap = "Draw. Nobody loses anything." if int(d.net) == 0 else ("You win!" if int(d.net) > 0 else "%s wins" % foe)
		say(Vector2(size.x / 2.0, size.y - 26), cap, 18, Color("ffe38a"))
		if bet > 0 and state in ["sent", "wait", "choose", "roll"]:
			say(Vector2(size.x / 2.0, 70), "%s in the pot" % Ui.commas(bet * 2), 14)

class LevelPage extends Page:
	func build() -> void:
		clear(self)
		var me: Dictionary = m.data.get("me", {})
		if me.is_empty():
			Ui.panel("Level and rewards", self).add_child(Ui.para("Asking the server..."))
			return
		var lvl := int(me.lvl)
		var base: int = m._xp_total_for(lvl)
		var goal: int = m._xp_total_for(lvl + 1) - base
		var p := Ui.panel("Level %d" % lvl, self)
		var bar := ProgressBar.new()
		bar.max_value = goal
		bar.value = int(me.xp) - base
		bar.show_percentage = false
		bar.custom_minimum_size.y = 18
		p.add_child(bar)
		p.add_child(Ui.row([Ui.text("%s of %s XP" % [Ui.commas(int(me.xp) - base), Ui.commas(goal)]), Ui.gap(), Ui.text("%s more for level %d" % [Ui.commas(goal - int(me.xp) + base), lvl + 1], 13, "muted")]))
		var track := HBoxContainer.new()
		track.add_theme_constant_override("separation", 7)
		var next_at := 0
		var here := 0
		for i in LEVEL_TRACK.size():
			var need := int(LEVEL_TRACK[i][0])
			var got := lvl >= need
			var next := not got and next_at == 0
			if next:
				next_at = need
			if got:
				here = i
			track.add_child(reward(need, str(LEVEL_TRACK[i][1]), got, next))
		var lane := ScrollContainer.new()
		lane.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		lane.custom_minimum_size.y = 146
		lane.add_child(track)
		lane.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				lane.scroll_horizontal += -130 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 130
				lane.accept_event())
		Ui.panel("Rewards. Scroll to see them all", self).add_child(lane)
		(func(): lane.scroll_horizontal = maxi(here * 125 - 240, 0)).call_deferred()
		var list := GridContainer.new()
		list.columns = 3
		var have: Array = me.get("ach", [])
		var all: Array = m.data.get("server", {}).get("ach", [])
		for a in all:
			var done := have.has(a[0])
			var now := int(me.get({"fatal_damage": "fatal", "level": "lvl"}.get(a[2], a[2]), 0))
			var c := PanelContainer.new()
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			c.add_theme_stylebox_override("panel", Ui.box(Ui.col("field"), Ui.col("good") if done else Ui.col("line"), 3, 9, 5))
			var b := ProgressBar.new()
			b.max_value = int(a[3])
			b.value = int(a[3]) if done else mini(now, int(a[3]))
			b.show_percentage = false
			b.custom_minimum_size.y = 7
			c.add_child(Ui.stack([Ui.row([Ui.wide(Ui.text(str(a[1]), 12, null, done)), Ui.text(str(a[4]), 11, "good" if done else "muted")]), b], 4))
			list.add_child(c)
		Ui.panel("Achievements: %d of %d. Each unlocks a title" % [have.size(), all.size()], self, true).add_child(Ui.scroll(list))

	func reward(need: int, what: String, got: bool, next: bool) -> PanelContainer:
		var p := PanelContainer.new()
		p.custom_minimum_size = Vector2(118, 124)
		p.add_theme_stylebox_override("panel", Ui.box(["fffdf0", 0.0, "ffe9a8", 1.0] if got and Ui.P == LIGHT else (["4a3d16", 0.0, "2f2811", 1.0] if got else Ui.col("field")), Color("d9a400") if got else (Ui.col("sel") if next else Ui.col("line")), 5, 8, 8))
		var art: Control
		if "coins" in what:
			art = Ui.pic("coin", 38)
		elif what.begins_with("Title"):
			art = Ui.pic("titles", 34, Ui.col("gold") if got else Ui.col("fline"))
		else:
			art = NameLabel.make(m, "Name", spec_named(what), 20)
		var hold := CenterContainer.new()
		hold.custom_minimum_size.y = 44
		hold.add_child(art)
		if not got:
			art.modulate.a = 0.55 if not next else 0.9
		var l := Ui.text(what, 11)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.custom_minimum_size = Vector2(98, 30)
		var head := Ui.text("Level %d" % need, 12, "gold" if got else ("sel" if next else "muted"), true)
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		p.add_child(Ui.stack([head, hold, l], 3))
		return p

	func spec_named(what: String) -> String:
		var first := what.split(" ")[0].to_lower()
		for tier in COLOR_SHOP:
			for c in tier[1]:
				if c[0] == first:
					return c[1]
		return ""

	func refresh(topic: String) -> void:
		if topic == "server":
			build()

class ColoursPage extends Page:
	var chosen := ["", ""]
	var big: NameLabel
	var about: Label
	var act: Button
	var cells := {}
	var price := 0
	var was := 0

	func build() -> void:
		big = NameLabel.make(m, Steam.getPersonaName(), m._color_for(Network.steam_id), 32)
		big.label_settings.font_color = Color.WHITE
		about = Ui.text("Pick a colour below to see it on your name.", 13, Color("a3a9b7"))
		act = button("Buy", use, "go")
		act.custom_minimum_size = Vector2(150, 36)
		act.visible = false
		var strip := Ui.row([Ui.wide(Ui.stack([big, about], 2)), act, button("Remove colour", func():
			m.run("!color clear")
			big.spec = ""
			big.label_settings.font_color = Color.WHITE)])
		add_child(Ui.night(strip, 84))
		var all := VBoxContainer.new()
		all.add_theme_constant_override("separation", 10)
		if not Shop.sales(m).is_empty():
			all.add_child(SaleBar.make(m))
		var i := 0
		for tier in COLOR_SHOP:
			var usual := Shop.price(m, "", i)
			var less := Shop.off(usual)
			var extra_bit: Control = Ui.row([WasPrice.make(usual[1], 13, Color("c9d6ee")), Shop.tag("%d%% off" % less, 12)]) if less > 0 else null
			var p := Ui.panel("%s%s" % [tier[0], "   %s coins each" % Ui.commas(usual[0]) if usual[0] > 0 else ""], all, false, extra_bit)
			var grid := GridContainer.new()
			grid.columns = 7
			grid.add_theme_constant_override("h_separation", 5)
			grid.add_theme_constant_override("v_separation", 5)
			for c in tier[1]:
				var pay := Shop.price(m, "color:" + str(c[0]), i)
				if pay[0] > 0 or has_it(c[0]):
					grid.add_child(cell(c, pay, pay != usual))
			p.add_child(grid)
			i += 1
		var extra: Array = m.data.get("server", {}).get("mycolours", []).filter(func(x): return int(x[2]) > 0 or int(x[3]) > 0 or owned().has(str(x[0])))
		if not extra.is_empty():
			var grid := GridContainer.new()
			grid.columns = 7
			grid.add_theme_constant_override("h_separation", 5)
			grid.add_theme_constant_override("v_separation", 5)
			var p := Ui.panel("Only on Wee Johns", all)
			for x in extra:
				var pay: Array = Shop.price(m, "color:" + str(x[0]), 0) if not Shop.card(m).is_empty() else [int(x[2]), int(x[2])]
				var b := cell([str(x[0]), str(x[1]), str(x[4])], pay, true)
				hinted(b, "%s%s" % [Ui.commas(int(x[2])) + " coins" if int(x[2]) > 0 else "Not for sale", ". Free for %s" % ["", "VIP and up", "VIP+ and up", "VIP++"][int(x[3])] if int(x[3]) > 0 else ""])
				grid.add_child(b)
			p.add_child(grid)
			all.move_child(p.get_parent().get_parent(), 0 if Shop.sales(m).is_empty() else 1)
		all.add_child(maker())
		add_child(Ui.scroll(all))
		add_child(Ui.row([slider("Animation speed", 0.25, 4.0, 0.05, m.my_color_speed, func(v): return "%.2fx" % v, func(v):
			m.my_color_speed = v
			big.spec = m._with_speed(m._base_spec(big.spec))
			m.set_meta("speed_at", Time.get_ticks_msec()), "For animated colours."), button("Save speed", func(): m.run("!colorspeed %.2f" % m.my_color_speed))]))
		mark()

	func owned() -> Array:
		return Array(str(m.data.get("me", {}).get("owned", "")).split(",", false))

	func has_it(id: String) -> bool:
		return owned().has(id) or int(m.data.get("me", {}).get("tier", 0)) >= 2 and not m.data.get("server", {}).get("mycolours", []).any(func(x): return str(x[0]) == id)

	func cell(c: Array, pay: Array, odd := false) -> Button:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 40)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_contents = true
		var l := NameLabel.make(m, str(c[2] if c.size() > 2 else c[0]).capitalize(), c[1], 14)
		l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(l)
		if not owned().has(c[0]) and pay[0] > 0 and odd:
			l.offset_bottom = -13
			var cost := Ui.text(Ui.commas(pay[0]), 11, Color("ffd447"), true)
			var bits := Ui.row([cost], 4)
			if pay[0] < pay[1]:
				bits.add_child(WasPrice.make(pay[1], 10, Color("a3a9b7")))
			bits.alignment = BoxContainer.ALIGNMENT_CENTER
			bits.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
			bits.offset_top = -17
			bits.offset_bottom = -2
			for k in [bits] + bits.get_children():
				k.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(bits)
		cells[c[0]] = [b, c[1]]
		b.pressed.connect(func():
			m.sound("nav")
			chosen = c
			price = pay[0]
			was = pay[1]
			show_pick())
		return b

	func show_pick() -> void:
		big.spec = m._with_speed(chosen[1])
		act.visible = true
		var mine := has_it(chosen[0])
		var on: bool = m._base_spec(m._color_for(Network.steam_id)) == m._base_spec(chosen[1])
		act.text = "Wearing it" if on else ("Wear it" if mine else ("Buy for %s" % Ui.commas(price) if price > 0 else "Not for sale"))
		act.disabled = on or not mine and (int(m.data.get("coins", 0)) < price or price <= 0)
		about.text = "%s. %s" % [str(chosen[0]).capitalize(), "Yours." if mine else ("You need %s more coins." % Ui.commas(price - int(m.data.get("coins", 0))) if int(m.data.get("coins", 0)) < price else ("It was %s. Yours to keep once bought." % Ui.commas(was) if price < was else "Yours to keep once bought."))]
		mark()

	func use() -> void:
		if has_it(chosen[0]):
			m.run("!color " + chosen[0])
		else:
			m.run("!buy color:%s %d" % [chosen[0], price] if not Shop.card(m).is_empty() else "!buy " + chosen[0])
			m.sound("coin")
			var what: String = chosen[0]
			get_tree().create_timer(1.7).timeout.connect(func(): m.send("!color " + what))
		get_tree().create_timer(2.6).timeout.connect(func(): m.wj("me"))

	func mark() -> void:
		var wearing: String = m._base_spec(m._color_for(Network.steam_id))
		for id in cells:
			var b: Button = cells[id][0]
			var on: bool = wearing != "" and m._base_spec(cells[id][1]) == wearing
			var edge := Color("ffd447") if on else (Color("7ab0ff") if id == chosen[0] else (Color("6fdc8c") if has_it(id) else Color("4a5265")))
			for s in ["normal", "hover", "pressed"]:
				b.add_theme_stylebox_override(s, Ui.box(Color("2b2f3a") if s != "normal" or id == chosen[0] else Color("1c1f27"), edge, 4, 6, 4))
			hinted(b, "Wearing" if on else ("Yours" if has_it(id) else ""))

	func refresh(topic: String) -> void:
		if topic == "shop":
			var at := 0
			for sc in find_children("*", "ScrollContainer", true, false):
				at = sc.scroll_vertical
			clear(self)
			cells.clear()
			chosen = ["", ""]
			build()
			(func():
				for sc in find_children("*", "ScrollContainer", true, false):
					sc.scroll_vertical = at).call_deferred()
		if topic == "me":
			if chosen[0] != "":
				show_pick()
			else:
				mark()

	func maker() -> Control:
		var hold := VBoxContainer.new()
		var tier := int(m.data.get("me", {}).get("tier", 0))
		var open := tier >= 3 or is_admin(m.data.get("me", {}))
		var p := Ui.panel("Make your own", hold, false, badge("VIP++ only"))
		p.add_child(note_for(tier, open, "a colour of your own"))
		var kind := 0
		var opts := {"kind": 0, "glow": false, "fast": false, "out": 0}
		var a := picker(Color("ff8019"))
		var b := picker(Color("3366ff"))
		var c := picker(Color("33ff66"))
		var line := picker(Color.BLACK)
		var spec := func() -> String:
			var s: String = [a.color.to_html(false), "rainbow", "cycle:%s,%s,%s" % [a.color.to_html(false), b.color.to_html(false), c.color.to_html(false)], "strobe:%s,%s,%s" % [a.color.to_html(false), b.color.to_html(false), c.color.to_html(false)]][opts.kind]
			if opts.kind > 0 and opts.fast:
				s += ":fast"
			if opts.glow:
				s = "glow " + s
			if opts.out > 0:
				s += "|o%d,%s" % [opts.out, line.color.to_html(false)]
			return s
		var show_it := func(_x = null):
			b.visible = opts.kind >= 2
			c.visible = opts.kind >= 2
			a.visible = opts.kind != 1
			big.spec = spec.call()
		for x in [a, b, c, line]:
			x.color_changed.connect(show_it)
		var outline := field("0", 44)
		outline.text = "0"
		outline.text_changed.connect(func(v):
			opts.out = clampi(int(v), 0, 12)
			show_it.call())
		p.add_child(Ui.row([choice(["One colour", "Rainbow", "Fade between", "Flash between"], kind, func(i):
			opts.kind = i
			show_it.call(), 130), a, b, c, check("Glow", false, func(v):
			opts.glow = v
			show_it.call()), check("Fast", false, func(v):
			opts.fast = v
			show_it.call()), Ui.text("Outline 0-12"), outline, line, Ui.gap(), button("Wear this" if open else "VIP++ only", func(): m.run("!customcolor " + spec.call()), "go" if open else "")]))
		b.visible = false
		c.visible = false
		if not open:
			for x in p.find_children("*", "Button", true, false):
				if x.text == "VIP++ only":
					x.disabled = true
		return hold

	func picker(c: Color) -> Swatch:
		var k := Swatch.new()
		k.color = c
		k.edit_alpha = false
		k.custom_minimum_size = Vector2(52, 26)
		return k

	static func is_admin(me: Dictionary) -> bool:
		return bool(me.get("boss", false)) or (me.perms.has("looks") if me.has("perms") else bool(me.get("admin", false)))

	static func badge(words: String) -> Control:
		var b := PanelContainer.new()
		b.add_theme_stylebox_override("panel", Ui.box(Color("ffd447"), Color("a87b00"), 4, 7, 1))
		b.add_child(Ui.text(words, 12, Color("2a1d00"), true))
		return b

	static func note_for(tier: int, open: bool, what: String) -> Control:
		if tier >= 3:
			return Ui.para("Included with your VIP++.")
		return Ui.para("You can use this because you're an admin. Players need VIP++." if open else "You need VIP++ for %s. You can still try it out here to see how it looks." % what if what.begins_with("a colour") else "You need VIP++ for %s." % what, "text")

	static func block(node: Node) -> void:
		for c in node.get_children():
			if c is BaseButton:
				c.disabled = true
			elif c is LineEdit:
				c.editable = false
			block(c)

class TitlesPage extends Page:
	func build() -> void:
		clear(self)
		var me: Dictionary = m.data.get("me", {})
		var now := str(me.get("title", ""))
		var who := NameLabel.make(m, ("[%s] " % m._title_for(Network.steam_id) if m._title_for(Network.steam_id) != "" else "") + Steam.getPersonaName(), m._color_for(Network.steam_id), 26)
		who.label_settings.font_color = Color.WHITE
		add_child(Ui.night(Ui.row([Ui.wide(who), button("Remove title", func(): wear("clear"))]), 66))
		var mine := Array(str(me.get("titles", "")).split(",", false))
		var usual := Shop.price(m, "", -1)
		var all := VBoxContainer.new()
		all.add_theme_constant_override("separation", 10)
		if not Shop.sales(m).is_empty():
			all.add_child(SaleBar.make(m))
		var less := Shop.off(usual)
		var extra_bit: Control = Ui.row([WasPrice.make(usual[1], 13, Color("c9d6ee")), Shop.tag("%d%% off" % less, 12)]) if less > 0 else null
		var shop := HFlowContainer.new()
		Ui.panel("Shop%s" % ("   %s coins each" % Ui.commas(usual[0]) if usual[0] > 0 else ""), all, false, extra_bit).add_child(shop)
		for id in ["rookie", "veteran", "legend", "boss", "clown", "ghost", "king", "sweat", "og", "menace"]:
			var pay := Shop.price(m, "title:" + id, -1)
			if pay[0] > 0 or mine.has(id):
				shop.add_child(chip(id, TITLE_DISPLAY[id], mine.has(id), now, pay[0], pay[1], pay != usual))
		var own: Array = m.data.get("server", {}).get("mytitles", []).filter(func(x): return int(x[2]) > 0 or int(x[3]) > 0 or mine.has(str(x[0])))
		if not own.is_empty():
			var g := group("Only on Wee Johns", all)
			for x in own:
				var pay: Array = Shop.price(m, "title:" + str(x[0]), -1) if not Shop.card(m).is_empty() else [int(x[2]), int(x[2])]
				var c := chip(str(x[0]), str(x[1]), mine.has(str(x[0])), now, pay[0], pay[1], true)
				hinted(c, "%s%s" % [Ui.commas(int(x[2])) + " coins" if int(x[2]) > 0 else "Not for sale", ". Free for %s" % ["", "VIP and up", "VIP+ and up", "VIP++"][int(x[3])] if int(x[3]) > 0 else ""])
				g.add_child(c)
		var vip := group("VIP members", all)
		for id in ["vip", "elite", "patron", "icon"]:
			vip.add_child(chip(id, id.to_upper(), mine.has(id), now, 0))
		var won := group("From achievements", all)
		var have: Array = me.get("ach", [])
		for a in m.data.get("server", {}).get("ach", []):
			if str(a[4]) != "":
				var c := chip(a[0], str(a[4]), have.has(a[0]), now, 0)
				hinted(c, str(a[1]))
				won.add_child(c)
		add_child(Ui.scroll(all))
		var open := int(me.get("tier", 0)) >= 3 or ColoursPage.is_admin(me)
		var words := field("Your own tag, up to 20 letters", 260)
		words.max_length = 20
		var strip := Ui.row([Ui.text("Your own tag"), ColoursPage.badge("VIP++ only"), words, button("Wear it", func(): m.run("!tag " + words.text.strip_edges()), "go" if open else ""), button("Remove", func(): m.run("!tag clear"))])
		add_child(strip)
		if not open:
			ColoursPage.block(strip)

	func group(title: String, into: Control) -> HFlowContainer:
		var f := HFlowContainer.new()
		Ui.panel(title, into).add_child(f)
		return f

	func chip(id: String, label: String, mine: bool, now: String, cost: int, was := 0, odd := false) -> Button:
		var on := now != "" and (now == label or now == id)
		var b := button(label, func():
			if mine:
				wear(id)
			elif cost > 0:
				m.run("!buy title:%s %d" % [id, cost] if not Shop.card(m).is_empty() else "!buy " + id)
				get_tree().create_timer(1.7).timeout.connect(func(): m.send("!title " + id))
				get_tree().create_timer(2.6).timeout.connect(func(): m.wj("me"))
			else:
				w.toast("You haven't unlocked that one yet."), "main" if on else "")
		b.custom_minimum_size = Vector2(112, 32)
		if not mine:
			b.icon = Ui.glyph("coin" if cost > 0 else "lock", 14, Ui.col("muted"))
			if cost > 0 and odd:
				b.text = "%s   %s" % [label, Ui.commas(cost)]
			if cost > 0 and cost < was:
				var t := Shop.tag("-%d%%" % Shop.off([cost, was]), 10)
				b.text += " ".repeat(11)
				t.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
				t.grow_horizontal = Control.GROW_DIRECTION_BEGIN
				t.grow_vertical = Control.GROW_DIRECTION_BOTH
				t.position.x -= 6
				b.add_child(t)
				hinted(b, "On sale. It was %s coins." % Ui.commas(was))
			if cost > 0 and int(m.data.get("coins", 0)) < cost or cost == 0:
				b.modulate.a = 0.6
		return b

	func wear(id: String) -> void:
		m.run("!title " + id)
		get_tree().create_timer(1.8).timeout.connect(func(): m.wj("me"))

	func refresh(topic: String) -> void:
		if topic in ["me", "server", "shop"]:
			build()

class TopPage extends Page:
	const KINDS := [["score", "Score"], ["kills", "Kills"], ["wins", "Wins"], ["mvps", "MVPs"], ["arrests", "Arrests"], ["headshots", "Headshots"], ["coins", "Coins"], ["karma", "Karma"], ["playtime", "Time played"]]
	const FUNNY := [["won", "Won gambling"], ["lost", "Lost gambling"], ["bigwin", "Biggest win"], ["bigloss", "Biggest loss"], ["coldest", "Losing streak"], ["teamkills", "Team kills"], ["suicides", "Suicides"], ["deaths", "Deaths"], ["beers", "Beers"], ["loots", "Looting"], ["chats", "Talking"]]
	var kind := "score"
	var list: VBoxContainer
	var strip: HFlowContainer
	var fun: HFlowContainer
	var mine: Label

	func build() -> void:
		strip = HFlowContainer.new()
		add_child(strip)
		fun = HFlowContainer.new()
		add_child(fun)
		mine = Ui.text("", 13, Color.WHITE, true)
		var p := Ui.panel("Top 50", self, true, mine)
		list = VBoxContainer.new()
		list.add_theme_constant_override("separation", 2)
		p.add_child(Ui.scroll(list))
		pick(kind)

	func pick(k: String) -> void:
		kind = k
		clear(strip)
		for x in KINDS:
			strip.add_child(button(x[1], pick.bind(x[0]), "main" if x[0] == k else ""))
		clear(fun)
		for x in FUNNY:
			fun.add_child(button(x[1], pick.bind(x[0]), "main" if x[0] == k else ""))
		clear(list)
		list.add_child(Ui.para("Loading..."))
		m.wj("top " + k)

	func refresh(topic: String) -> void:
		if topic != "top" or str(m.data.top.kind) != kind:
			return
		clear(list)
		var d: Dictionary = m.data.top
		mine.text = "You: #%d with %s" % [int(d.me), d.mine] if int(d.me) > 0 else "You're not on this one"
		if d.rows.is_empty():
			list.add_child(Ui.para("Nobody yet."))
		var n := 0
		for r in d.rows:
			n += 1
			var me: bool = r[2] == str(Network.steam_id)
			var line := PanelContainer.new()
			line.add_theme_stylebox_override("panel", Ui.box(Color(Ui.col("sel"), 0.22) if me else (Ui.col("field") if n % 2 else Ui.col("hover")), Ui.col("sel") if me else Color.TRANSPARENT, 3, 9, 4 if n > 3 else 7))
			var place := Ui.text(str(n), 13 if n > 3 else 18, null if n > 3 else Color(["d9a400", "8a93a8", "b0703a"][n - 1]), true)
			place.custom_minimum_size.x = 34
			line.add_child(Ui.row([place, Ui.wide(Ui.text(str(r[0]), 13 if n > 3 else 16, null, n <= 3 or me)), Ui.text("Level %d" % int(r[3]), 12, "muted"), Ui.text(Ui.commas(int(r[1])) if str(r[1]).is_valid_int() else str(r[1]), 13 if n > 3 else 16, null, true)]))
			line.get_child(0).get_child(3).custom_minimum_size.x = 110
			line.get_child(0).get_child(3).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			list.add_child(line)

class PeoplePage extends Page:
	var list: VBoxContainer
	var ask_in := 0.0
	var redraw := 1.0
	var heard: Array = []

	func build() -> void:
		var p := Ui.panel("Players here", self, true)
		list = VBoxContainer.new()
		list.add_theme_constant_override("separation", 3)
		p.add_child(Ui.scroll(list))
		var b := Ui.panel("Found a bug?", self)
		var words := field("What went wrong, and what were you doing?")
		b.add_child(Ui.row([words, button("Send", func():
			if words.text.strip_edges().length() < 5:
				w.toast("Write a few words about it first.")
				return
			m.capturing = 2.0
			m.wj("report bug " + words.text.strip_edges())
			words.text = "", "main")]))
		fill()

	func _process(d: float) -> void:
		ask_in -= d
		if ask_in <= 0.0:
			ask_in = 12.0
			m.wj("players")
		redraw -= d
		if redraw <= 0.0:
			redraw = 1.0
			var now: Array = m.voices.total.keys().filter(func(i): return m.voices.talking(i))
			if now != heard:
				heard = now
				fill()

	func fill() -> void:
		clear(list)
		var all: Array = m.data.get("players", {}).get("list", [])
		if all.is_empty():
			list.add_child(Ui.para("Loading..."))
		for p in all:
			var me: bool = p.id == str(Network.steam_id)
			var line := PanelContainer.new()
			line.add_theme_stylebox_override("panel", Ui.box(Ui.col("field"), Ui.col("line"), 3, 9, 5))
			var bits: Array = [NameLabel.make(m, str(p.n), "", 14), Ui.text("Level %d" % int(p.lvl), 12, "muted")]
			if int(p.vip) > 0:
				bits.append(Ui.text("VIP" + "+".repeat(int(p.vip) - 1), 12, "gold", true))
			if p.admin:
				bits.append(Ui.text(str(p.get("role", "")) if str(p.get("role", "")) != "" else "Admin", 12, "bad", true))
			if p.mod:
				bits.append(Ui.text("Has the mod", 12, "good"))
			var pid := int(p.id)
			if m.voices.talking(pid):
				bits.append(Ui.text("Speaking", 12, "good", true))
			elif float(m.voices.total.get(pid, 0.0)) >= 1.0:
				bits.append(Ui.text("Spoke for %s" % Ui.span_short(m.voices.total[pid]), 12, "muted"))
			bits.append(Ui.gap())
			if me:
				bits.append(Ui.text("You", 12, "muted"))
			else:
				bits.append(button("Challenge", func():
					w.go("duel")
					w.body.foe = p.id
					w.body.ring.foe = str(p.n)
					w.body.ring.state = "ready"
					w.body.fill()))
				bits.append(button("Unmute" if m.voices.muted(pid) else "Mute", func():
					m.voices.mute(pid, not m.voices.muted(pid))
					fill(), "", "Only for you. Hides their voice and typed messages."))
				bits.append(button("Commend", func(): m.run("!commend " + p.id), "", "Thank a good player. It raises their karma."))
				bits.append(button("Vote to kick", func(): w.ask("Start a vote to kick %s?" % p.n, Ui.para("Everyone here gets to vote.", "text"), "Start the vote", func(): m.run("!votekick " + p.id), "red")))
				bits.append(button("Report", report.bind(p), "red"))
			line.add_child(Ui.row(bits))
			list.add_child(line)

	func report(p: Dictionary) -> void:
		var words := field("Anything that helps (optional)")
		var why := choice(["Cheating", "Team killing", "Abusive chat or voice", "Griefing", "Something else"], 0, func(_i): pass)
		w.ask("Report %s" % p.n, Ui.stack([why, words]), "Send report", func():
			m.capturing = 2.0
			m.wj("report %s %s%s" % [p.id, why.get_item_text(why.selected), ". " + words.text if words.text != "" else ""]), "red")

	func refresh(topic: String) -> void:
		if topic == "players":
			fill()

class InfoPage extends Page:
	func build() -> void:
		clear(self)
		var all := VBoxContainer.new()
		all.add_theme_constant_override("separation", 10)
		add_child(Ui.scroll(all))
		var s: Dictionary = m.data.get("server", {})
		var p := Ui.panel("Rules", all)
		var n := 0
		for r in str(s.get("rules", "")).split("||", false):
			n += 1
			p.add_child(Ui.row([Ui.text("%d." % n, 13, "sel", true), Ui.para(str(r).strip_edges(), "text")]))
		if n == 0:
			p.add_child(Ui.para("No rules have been set."))
		var v := Ui.panel("VIP", all)
		var me: Dictionary = m.data.get("me", {})
		if int(me.get("tier", 0)) > 0:
			var left := (float(me.get("vip_until", 0)) - Time.get_unix_time_from_system()) / 86400.0
			v.add_child(Ui.para("You're VIP%s%s. Thank you for supporting the server." % ["+".repeat(int(me.tier) - 1), " for another %d days" % ceili(left) if left > 0.0 and left < 4000.0 else ""], "text"))
		else:
			v.add_child(Ui.para("Every tier gets a gold tag, VIP colours and titles, and a faster place in line. VIP+ adds every shop colour. VIP++ adds your own colour, tag and join message. Reaching level 10 earns a free month.", "text"))
		if s.has("perks"):
			var g := GridContainer.new()
			g.columns = 4
			g.add_theme_constant_override("h_separation", 26)
			for h in ["", "VIP", "VIP+", "VIP++"]:
				g.add_child(Ui.text(h, 13, null, true))
			for x in s.perks:
				if x[0] == "hello":
					continue
				g.add_child(Ui.text(str(x[1])))
				for i in 3:
					g.add_child(Ui.text("-" if int(x[2 + i]) == 0 else Ui.commas(int(x[2 + i])) + ("%" if x[5] == "%" else " " + str(x[5])), 13, "gold" if int(me.get("tier", 0)) == i + 1 else null))
			v.add_child(g)
		if int(me.get("gift", 0)) > 0:
			v.add_child(Ui.row([Ui.wide(Ui.para("Once a month you can give a friend %d days of VIP." % int(me.gift), "text")), button("Give it to someone", func(): m.run("!giftvip"), "", "Then type the player's number in chat.")]))
		if int(me.get("tier", 0)) >= 3:
			var hi := field("Your own words, after your name", 0, str(me.get("joinmsg", "")))
			hi.max_length = 60
			v.add_child(Ui.row([Ui.text("When you join, everyone sees"), hi, button("Save", func(): m.run("!joinmsg " + (hi.text.strip_edges() if hi.text.strip_edges() != "" else "clear")))]))
		v.add_child(Ui.row([button("How to get it", func(): m.run("!vip"))]))
		var c := Ui.panel("Chat commands", all)
		c.add_child(Ui.para("Everything here works from chat too: !stats, !shop, !slots, !report and the rest. Type !help for the list. Commands that need more ask you for it.", "text"))
		var a := Ui.panel("About this mod", all)
		a.add_child(Ui.para("Wee Johns Server Pack %s. It's free, it only changes what you see, and players without it aren't affected." % VERSION, "text"))
		m.updates.rows(self, a)
		a.add_child(Ui.row([button("Open its page on GitHub", func(): OS.shell_open(REPO))]))

	func refresh(topic: String) -> void:
		if topic == "server":
			build()

class GearPage extends Page:
	func build() -> void:
		var inside := VBoxContainer.new()
		inside.add_theme_constant_override("separation", 10)
		inside.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add_child(Ui.tall(Ui.scroll(inside)))
		var s := Ui.panel("Sound", inside)
		s.add_child(slider("Volume", 0.0, 1.0, 0.05, float(m.pref("volume", 0.7)), func(v): return "%d%%" % roundi(v * 100), func(v):
			m.set_pref("volume", v)
			m.sound("coin")))
		s.add_child(check("Mute menu and game sounds", bool(m.pref("mute", false)), func(v):
			m.set_pref("mute", v)
			w._mute_icon()))
		var l := Ui.panel("Look", inside)
		l.add_child(Ui.row([button("XP theme", func(): theme_to(false), "main" if Ui.P == LIGHT else ""), button("Dark theme", func(): theme_to(true), "main" if Ui.P == DARK else "")]))
		var c := Ui.panel("While playing", inside)
		c.add_child(check("Pop-ups for coins, XP and loadouts", bool(m.pref("popups", true)), func(v): m.set_pref("popups", v)))
		c.add_child(check("Show who's speaking", bool(m.pref("voices", true)), func(v): m.set_pref("voices", v), "On the left, on any server. Only voices you can hear. The timer shows after 10 seconds."))
		c.add_child(check("Pings from teammates", bool(m.pref("pings", true)), func(v): m.set_pref("pings", v), "Marks a spot for teammates who have the mod. Press the key again quickly to mark danger. Muted players' pings are hidden."))
		var pk := button("", func(): pass, "", "Click, then press the key you want. The first thumb button on a mouse always works too.")
		var say := func(): pk.text = "Ping key: %s" % OS.get_keycode_string(int(m.pref("ping_key", KEY_N)))
		say.call()
		pk.pressed.connect(func():
			pk.text = "Press a key..."
			m.field.on_key = func():
				if is_instance_valid(pk):
					say.call()
			m.field.waiting_key = true)
		c.add_child(Ui.row([pk]))
		c.add_child(check("Kill feed in the top corner", bool(m.pref("killfeed", true)), func(v): m.set_pref("killfeed", v), "Who killed you, and your own kills once you're out or the round is over. Only on Wee Johns."))
		c.add_child(check("Hide other players' ! commands", bool(m.pref("hide_commands", true)), func(v): m.set_pref("hide_commands", v), "Keeps chat for actual talking."))
		var u := Ui.panel("Updates", inside)
		m.updates.rows(self, u)
		var k := Ui.panel("Keys", inside)
		k.add_child(Ui.para("N or mouse thumb button: ping.   F5: ready, between rounds.   F6: this menu.   F7: admin tools, or lobby tools when you host.   Esc: close.   F9: close every menu and hide a stuck cursor.   Space: play again in the games.", "text"))

	func theme_to(dark: bool) -> void:
		m.set_pref("dark_mode", dark)
		m.restyle.call_deferred()

class Tools extends Node:
	var m

	func body_of(id: int):
		var h = Globals.get_human_by_id(id)
		return h if h != null and h.alive else null

	func act(kind: String, id: int) -> String:
		if not Network.is_host:
			return "Only the host can do that."
		var who: String = Steam.getFriendPersonaName(id)
		match kind:
			"kick":
				if id == Network.steam_id:
					return "That's you."
				Network.send(0, Network, "RPC_kick", [id])
				return "Kicked %s." % who
			"slowmo":
				Network.send(0, Globals, "RPC_change_simulation_speed", [0.35])
				get_tree().create_timer(5.0, true, false, true).timeout.connect(func(): Network.send(0, Globals, "RPC_change_simulation_speed", [1.0]))
				return "Slow motion for 5 seconds."
		var h = body_of(id)
		if h == null:
			return "%s isn't alive right now." % who
		var at: Vector3 = h.midsection.global_position
		match kind:
			"slay":
				Network.send(0, h, "RPC_kill")
			"fling":
				Network.send(0, h, "RPC_toggle_ragdoll", [true])
				Network.send(id, h, "RPC_apply_velocity", [Vector3(randf_range(-6.0, 6.0), 14.0, randf_range(-6.0, 6.0))])
				_get_up(h, 4.0)
			"ragdoll":
				Network.send(0, h, "RPC_toggle_ragdoll", [true])
				_get_up(h, 5.0)
			"freeze", "unfreeze":
				Network.send(0, h, "RPC_toggle_frozen", [kind == "freeze"])
			"disarm":
				Network.send(id, h, "RPC_disarm")
			"drunk":
				Network.send(0, h, "RPC_shake_screen", [12.0, 0.25])
				Network.send(0, h, "RPC_stun", [6.0])
			"suit":
				Network.send(0, h, "RPC_set_vip", [randi()])
			"beer":
				for i in 6:
					Globals.spawn_object("beer", id, at + Vector3(randf_range(-0.7, 0.7), 1.2 + i * 0.25, randf_range(-0.7, 0.7)))
			"ball":
				Globals.spawn_object("district_basketball", id, at + Vector3(0, 1.4, 0))
			"party":
				for i in 5:
					Globals.spawn_effect("paper_explosion", at + Vector3(randf_range(-1.5, 1.5), randf_range(0.0, 1.0), randf_range(-1.5, 1.5)), Vector3.UP)
			"bring", "goto":
				var mine = body_of(Network.steam_id)
				if mine == null:
					return "You need to be alive for that."
				var mover = h if kind == "bring" else mine
				var spot = mine if kind == "bring" else h
				Network.send(0, mover, "RPC_teleport_to", [spot.midsection.global_position + spot.midsection.global_transform.basis.z * 1.2, spot.rotation_core.global_rotation])
			_:
				return ""
		return "%s: %s." % [kind.capitalize(), who]

	func _get_up(h, after: float) -> void:
		get_tree().create_timer(after).timeout.connect(func():
			if is_instance_valid(h) and h.alive:
				Network.send(0, h, "RPC_toggle_ragdoll", [false]))

const TRICKS := [
	["fling", "Fling", "Throws them into the air."], ["ragdoll", "Knock over", "They fall down for 5 seconds."], ["freeze", "Freeze", "Stops them on the spot until you unfreeze them."], ["unfreeze", "Unfreeze", ""],
	["drunk", "Make drunk", "Wobbly screen and a stun."], ["disarm", "Disarm", "Drops what they're holding."], ["suit", "VIP suit", "Dresses them as the VIP."], ["beer", "Rain beer", "Six beers from above."],
	["ball", "Drop a ball", "A basketball to the head."], ["party", "Confetti", ""], ["bring", "Bring to me", "You need to be alive."], ["goto", "Go to them", "You need to be alive."]]

class AdminPage extends Page:
	var who := ""
	var who_name := ""
	var who_mod := ""
	var picker: VBoxContainer
	var wait := 0.0

	func people() -> Array:
		if m.on_wj():
			return m.data.get("admin", {}).get("list", [])
		return m._lobby_players().map(func(p): return {"id": str(p[0]), "n": p[1], "alive": m.host.quiet() or m.tools.body_of(p[0]) != null, "team": m.host.gm().player_stats.get(p[0], {}).get("team", 0) if m.host.gm() != null else -1})

	func list_into(into: Control) -> void:
		picker = VBoxContainer.new()
		picker.add_theme_constant_override("separation", 2)
		into.add_child(Ui.scroll(picker))
		fill()

	func fill() -> void:
		if not is_instance_valid(picker):
			return
		clear(picker)
		var all := people()
		if all.is_empty():
			picker.add_child(Ui.para("Nobody is here."))
		all.sort_custom(func(a, b): return int(a.team) < int(b.team) if a.team != b.team else str(a.n).naturalnocasecmp_to(str(b.n)) < 0)
		for p in all:
			var side: String = {1: "Zelenomash", 2: "SMOG", 0: "Watching"}.get(int(p.team), "")
			var b := button("%s%s%s" % [p.n, "   " + side if side != "" else "", "" if p.alive or side == "" or side == "Watching" else ", dead"], func():
				who = p.id
				who_name = p.n
				who_mod = str(p.get("ver", ""))
				fill()
				picked(), "main" if p.id == who else "")
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.clip_text = true
			if str(p.get("ver", "")) != "":
				b.icon = Ui.glyph("logo", 15)
				b.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				hinted(b, "Has the client mod (%s)" % p.ver)
			picker.add_child(b)

	func picked() -> void:
		pass

	func _process(d: float) -> void:
		wait -= d
		if wait <= 0.0:
			wait = 6.0
			if m.on_wj():
				m.wj("admin")
			else:
				fill()

	func refresh(topic: String) -> void:
		if topic == "admin":
			fill()

	func need() -> bool:
		if who == "":
			m.sound("error")
			w.toast("Pick a player on the left first.")
		return who != ""

	func cmd(command: String) -> void:
		if need():
			m.run(command.replace("%", who))

	func trick(kind: String) -> void:
		if not need():
			return
		if m.on_wj():
			m.run("!%s %s" % [kind, who])
		else:
			var up: Array = m._lobby_players().map(func(p): return int(p[0])).filter(func(i): return m.tools.body_of(i) != null)
			if who in ["all", "random"] and kind in ["bring", "goto"]:
				w.toast("Pick one player for that.")
			elif who in ["all", "random"] and up.is_empty():
				w.toast("Nobody is alive right now.")
			elif who == "all":
				for i in up:
					m.tools.act(kind, i)
				w.toast("Done to %d players." % up.size())
			else:
				w.toast(m.tools.act(kind, up.pick_random() if who == "random" else int(who)))

class DashPage extends AdminPage:
	var tiles: HBoxContainer
	var state: Label
	var auto: CheckBox
	var plan: Drop

	func build() -> void:
		tiles = HBoxContainer.new()
		add_child(tiles)
		var a := Ui.panel("Autopilot", self)
		state = Ui.para("Asking the server...", "text")
		auto = check("Runs matches by itself", false, func(v): m.run("!autopilot " + ("on" if v else "off")))
		plan = choice([], -1, func(i): m.run("!rotation " + str(plan.get_item_metadata(i))), 230)
		a.add_child(Ui.row([auto, Ui.gap(), Ui.text("What gets played"), plan]))
		a.add_child(state)
		var b := Ui.panel("This match", self)
		b.add_child(Ui.row([button("End the round", func(): w.ask("End this round?", Ui.para("Everyone goes back to the waiting room.", "text"), "End it", func(): m.run("!endround"), "red"), "red"), button("Start a map vote", func(): m.run("!forcevote")), button("Mix the teams", func(): m.run("!rebalance now"), "", "Random, but evened out by how people play. During a round it waits until it's over."), button("Slow motion", func(): m.run("!slowmo 6")), button("Draw the lottery", func(): m.run("!lottery draw"))]))
		var c := Ui.panel("Latest", self, true)
		picker = VBoxContainer.new()
		picker.add_theme_constant_override("separation", 1)
		c.add_child(Ui.scroll(picker))
		m.wj("log all")
		fill()

	func fill() -> void:
		var d: Dictionary = m.data.get("admin", {})
		if d.is_empty():
			return
		clear(tiles)
		tiles.add_child(Ui.tile("Players", str(d.list.size())))
		tiles.add_child(Ui.tile("Alive", str(d.list.filter(func(p): return p.alive).size())))
		if d.has("modders"):
			tiles.add_child(Ui.tile("With the mod", "%d of %d" % [d.list.filter(func(p): return str(p.get("ver", "")) != "").size(), d.list.size()]))
		tiles.add_child(Ui.tile("Playing", "%s, %s" % [str(d.mode).capitalize(), d.map] if d.map != "" else "Between maps"))
		tiles.add_child(Ui.tile("Jackpot", Ui.commas(int(d.jackpot)), "coin"))
		tiles.add_child(Ui.tile("Server speed", "%d fps" % int(d.fps)))
		state.text = str(d.status)
		auto.set_pressed_no_signal(bool(d.auto))
		var all := [["Keep the current mode", "locked"], ["Shuffle every mode", "random"]]
		for x in d.modes:
			all.append(["Only %s" % str(x).capitalize(), str(x).to_lower()])
		for x in d.presets:
			all.append(["Playlist: %s" % x, "preset " + str(x)])
		if plan.item_count != all.size() and not plan.is_open():
			plan.clear()
			for x in all:
				plan.add_item(x[0])
				plan.set_item_metadata(plan.item_count - 1, x[1])
		for i in plan.item_count:
			if str(plan.get_item_metadata(i)).replace("preset ", "preset:") == str(d.rotation):
				plan.select(i)

	func refresh(topic: String) -> void:
		if topic == "admin":
			fill()
		elif topic == "log":
			clear(picker)
			for e in m.data.log.list.slice(0, 40):
				picker.add_child(LogPage.line(m, e))

class StaffPage extends AdminPage:
	var head: Label
	var mod_line: Label
	var count: Label

	func build() -> void:
		var two := HBoxContainer.new()
		two.add_theme_constant_override("separation", 10)
		add_child(Ui.tall(two))
		var left := VBoxContainer.new()
		left.custom_minimum_size.x = 290
		two.add_child(left)
		var here := Ui.panel("Players", left, true)
		count = Ui.para("")
		here.add_child(count)
		list_into(here)
		var right := VBoxContainer.new()
		right.add_theme_constant_override("separation", 10)
		two.add_child(Ui.scroll(right))
		head = Ui.text("Pick a player", 18, null, true)
		mod_line = Ui.para("")
		right.add_child(Ui.stack([head, mod_line], 0))
		var a := Ui.panel("Discipline", right)
		var why := field("Reason (optional)")
		var mins := field("", 60, "10")
		var days := field("", 60, "7")
		a.add_child(Ui.row([Ui.text("Reason"), why]))
		a.add_child(Ui.row([button("Warn", func(): cmd("!warn % " + why.text)), button("Slay", func(): cmd("!slay %")), button("Time out for", func(): cmd("!timeout % " + mins.text + " " + why.text)), mins, Ui.text("min"), button("Undo", func(): cmd("!untimeout %")), Ui.gap()]))
		a.add_child(Ui.row([button("Kick", func():
			if need():
				w.ask("Kick %s?" % who_name, Ui.para("They can rejoin.", "text"), "Kick", func(): cmd("!kick %"), "red"), "red"), button("Ban for", func():
			if need():
				w.ask("Ban %s for %s days?" % [who_name, days.text], Ui.para(why.text if why.text != "" else "No reason given.", "text"), "Ban", func(): cmd("!ban % " + days.text), "red"), "red"), days, Ui.text("days"), Ui.gap()]))
		var t := Ui.panel("Team", right)
		t.add_child(Ui.row([button("Move to Zelenomash", func(): cmd("!moveteam % 1")), button("Move to SMOG", func(): cmd("!moveteam % 2")), button("Bring to me", func(): trick("bring")), button("Go to them", func(): trick("goto"))]))
		var g := Ui.panel("Give", right)
		var coins := field("", 90, "500")
		var look := field("Title or colour", 118)
		var vip := field("", 60, "30")
		var gift := choice(["Beer case", "Megaphone", "Medkit", "Stimulants", "Smoke grenade", "Frag grenade", "Molotov", "Shield bzt", "Rpg", "Kuvalda"], 0, func(_i): pass, 118)
		g.add_child(Ui.row([coins, button("Add coins", func(): cmd("!addcoins % " + coins.text)), button("Set coins", func(): cmd("!setcoins % " + coins.text)), Ui.gap(), gift, button("Hand it over", func(): cmd("!gift % " + gift.get_item_text(gift.selected)))]))
		g.add_child(Ui.row([look, button("Give title", func(): cmd("!givetitle % " + look.text)), button("Give colour", func(): cmd("!givecolor % " + look.text)), Ui.gap(), Ui.text("VIP for"), vip, Ui.text("days"), button("VIP", func(): cmd("!vipgrant % VIP " + vip.text)), button("VIP+", func(): cmd("!vipgrant % VIP+ " + vip.text)), button("VIP++", func(): cmd("!vipgrant % VIP++ " + vip.text))]))

	func picked() -> void:
		head.text = who_name
		mod_line.text = "Client mod %s" % who_mod if who_mod != "" else "Doesn't have the client mod"

	func fill() -> void:
		super()
		var d: Dictionary = m.data.get("admin", {})
		if d.has("modders"):
			count.text = "%d of %d here have the client mod (marked W). Players who have ever used it: %d." % [d.list.filter(func(p): return str(p.get("ver", "")) != "").size(), d.list.size(), int(d.modders)]

class MatchPage extends AdminPage:
	var opts: VBoxContainer
	var built := false
	var theme_pick: Drop
	var most: LineEdit
	var maps: Drop
	var modes: Drop

	func build() -> void:
		var a := Ui.panel("Play this now", self)
		modes = choice([], -1, func(_i): pass, 200)
		maps = choice([], -1, func(_i): pass, 200)
		a.add_child(Ui.row([Ui.text("Mode"), modes, Ui.text("Map"), maps, button("Load it", func():
			if modes.selected >= 0 and maps.selected >= 0:
				m.run("!load %s|%s" % [maps.get_item_text(maps.selected), modes.get_item_text(modes.selected)]), "go")]))
		a.add_child(Ui.para("Plays once. Autopilot then goes back to its own list."))
		var t := Ui.panel("Round length", self)
		var bits: Array = []
		for x in [["Mode's own", 0], ["3 min", 180], ["5 min", 300], ["7 min", 420], ["10 min", 600], ["15 min", 900]]:
			bits.append(button(x[0], func(): m.run("!roundtime %d" % x[1])))
		t.add_child(Ui.row(bits))
		var v := Ui.panel("Next VIP round, and the lobby", self)
		theme_pick = choice([], -1, func(i): m.run("!theme " + str(theme_pick.get_item_metadata(i))), 200)
		most = field("", 60)
		v.add_child(Ui.row([Ui.text("Theme"), theme_pick, Ui.gap(), Ui.text("Most players"), most, button("Save", func():
			if most.text.is_valid_int():
				m.run("!maxplayers " + most.text))]))
		opts = Ui.panel("Match options", self, true)
		fill()

	func fill() -> void:
		var d: Dictionary = m.data.get("admin", {})
		if d.is_empty() or built:
			return
		built = true
		for x in d.modes:
			modes.add_item(str(x))
			if x == d.mode:
				modes.select(modes.item_count - 1)
		for x in d.maps:
			maps.add_item(str(x))
			if x == d.map:
				maps.select(maps.item_count - 1)
		most.text = str(int(d.limit)) if d.has("limit") else ""
		for x in [["Leave it to chance", "chance"], ["A random theme", "random"], ["No theme", "off"]] + d.get("themes", []).map(func(t): return [t[1], t[0]]):
			theme_pick.add_item(str(x[0]))
			theme_pick.set_item_metadata(theme_pick.item_count - 1, x[1])
			if str(x[1]) == str(d.get("theme", "")):
				theme_pick.select(theme_pick.item_count - 1)
		clear(opts)
		for o in d.opts:
			var state := ["default", "on", "off"].find(str(o[1]))
			opts.add_child(Ui.row([Ui.wide(Ui.text(str(o[0]))), choice(["Mode decides", "Always on", "Always off"], state, func(i): m.run("!option %s %s" % [o[0], ["clear", "on", "off"][i]]), 150)]))

class LogPage extends Page:
	var kind := "all"
	var list: VBoxContainer
	var strip: HFlowContainer
	var find: LineEdit
	var wait := 0.0

	const KINDS := [["all", "Everything"], ["kill", "Kills"], ["tk", "Team kills"], ["chat", "Chat"], ["voice", "Voice"], ["join", "Joins"], ["buy", "Loadouts"], ["report", "Reports"], ["admin", "Admin"]]

	static func line(m, e: Dictionary) -> Control:
		var at := Time.get_time_string_from_unix_time(int(e.t) + int(Time.get_time_zone_from_system()["bias"]) * 60).left(5)
		var clock := Ui.text(at, 12, "muted")
		clock.custom_minimum_size.x = 42
		var a := NameLabel.make(m, str(e.an), "", 13)
		var bits: Array = [clock]
		match str(e.k):
			"kill", "tk":
				if str(e.an) == "":
					bits.append_array([NameLabel.make(m, str(e.bn), ""), Ui.text("died")])
				else:
					bits.append_array([a, Ui.text("team killed" if e.k == "tk" else "killed", 13, "bad" if e.k == "tk" else "text", e.k == "tk"), NameLabel.make(m, str(e.bn), ""), Ui.text(str(e.x), 12, "muted")])
			_:
				bits.append_array([a, Ui.wide(Ui.para((": " if e.k == "chat" else "") + str(e.x), "text" if e.k == "chat" else "muted"))])
		return Ui.row(bits, 6)

	func build() -> void:
		strip = HFlowContainer.new()
		add_child(strip)
		find = field("Search for a player", 220)
		find.text_submitted.connect(func(_t): ask_for(kind))
		var p := Ui.panel("Newest first", self, true, find)
		list = VBoxContainer.new()
		list.add_theme_constant_override("separation", 1)
		p.add_child(Ui.scroll(list))
		w.usual = "Voice is only logged as who spoke and for how long. Nothing anyone says out loud is recorded."
		ask_for("all")

	func ask_for(k: String) -> void:
		kind = k
		clear(strip)
		for x in KINDS:
			strip.add_child(button(x[1], ask_for.bind(x[0]), "main" if x[0] == k else ""))
		wait = 5.0
		m.wj("log %s %s" % [k, find.text.strip_edges()])

	func _process(d: float) -> void:
		wait -= d
		if wait <= 0.0:
			wait = 5.0
			m.wj("log %s %s" % [kind, find.text.strip_edges()])

	func refresh(topic: String) -> void:
		if topic != "log":
			return
		clear(list)
		if m.data.log.list.is_empty():
			list.add_child(Ui.para("Nothing logged yet."))
		for e in m.data.log.list:
			list.add_child(line(m, e))

class FunPage extends AdminPage:
	func build() -> void:
		var two := HBoxContainer.new()
		two.add_theme_constant_override("separation", 10)
		add_child(Ui.tall(two))
		var left := VBoxContainer.new()
		left.custom_minimum_size.x = 290
		two.add_child(left)
		var p := Ui.panel("Who", left, true)
		p.add_child(Ui.row([Ui.wide(button("Everyone", func():
			who = "all"
			who_name = "Everyone"
			fill())), Ui.wide(button("Someone at random", func():
			who = "random"
			who_name = "Someone"
			fill()))]))
		list_into(p)
		var right := Ui.wide(VBoxContainer.new())
		right.add_theme_constant_override("separation", 10)
		two.add_child(right)
		var g := GridContainer.new()
		g.columns = 3
		var t := Ui.panel("Do something silly", right)
		for x in TRICKS:
			var b := button(x[1], trick.bind(x[0]), "", x[2])
			b.custom_minimum_size.y = 46
			g.add_child(Ui.wide(b))
		t.add_child(g)
		var s := Ui.panel("Everyone feels this", right)
		s.add_child(Ui.row([button("Slow motion", func():
			if m.on_wj():
				m.run("!slowmo 6")
			else:
				w.toast(m.tools.act("slowmo", 0)), "main"), button("End the round", func(): w.ask("End this round?", Ui.para("Everyone goes back to the waiting room.", "text"), "End it", func():
			if m.on_wj():
				m.run("!endround")
			elif Globals.get_level() != null:
				Globals.get_level().gamemode.return_to_lobby(), "red"), "red")]))
		right.add_child(Ui.para("Players see these happen to them without any mod. Tricks only work on someone who is alive."))

class MegaPage extends Page:
	func build() -> void:
		var p := Ui.panel("Banner across the top of the screen", self)
		var words := field("Your message")
		words.max_length = 160
		var to := choice(["Everyone", "Zelenomash", "SMOG"], 0, func(_i): pass, 130)
		var go := func():
			var t := words.text.strip_edges()
			if t == "":
				return
			if m.on_wj():
				m.run("!announce %s %s" % [["all", "1", "2"][to.selected], t])
			else:
				var level = Globals.get_level()
				if level == null or level.gamemode == null or level.gamemode.context_menu == null:
					w.toast("Load a map first.")
					return
				level.gamemode.context_menu.add_announcement_to_queue(t.to_upper(), to.selected)
				w.toast("Sent.")
			words.text = ""
		words.text_submitted.connect(func(_t): go.call())
		p.add_child(Ui.row([to, words, button("Send", go, "go")]))
		p.add_child(Ui.para("Everyone sees it, with or without the mod."))
		var q := Ui.panel("Ready-made", self)
		var f := HFlowContainer.new()
		for t in ["Last round before the map changes", "Be nice, it's only a game", "No team killing please", "Admin is watching", "Back in five minutes"] + (["Type !mod for free coins and extra XP", "Type !discord to join the community"] if m.on_wj() else []):
			f.add_child(button(t, func(): words.text = t))
		q.add_child(f)

class ConsolePage extends Page:
	var out: RichTextLabel
	var typed: LineEdit
	var old: Array = []
	var at := 0

	func build() -> void:
		var p := Ui.panel("Console", self, true)
		out = RichTextLabel.new()
		out.bbcode_enabled = true
		out.scroll_following = true
		out.selection_enabled = true
		out.size_flags_vertical = Control.SIZE_EXPAND_FILL
		out.add_theme_stylebox_override("normal", Ui.box(Ui.col("field"), Ui.col("fline"), 2, 9, 7))
		p.add_child(out)
		typed = field("!command")
		typed.text_submitted.connect(func(_t): go())
		p.add_child(Ui.row([typed, button("Run", go, "main")]))
		var f := HFlowContainer.new()
		for t in ["!players", "!reports", "!bans", "!timeouts", "!vips", "!rotation", "!options", "!jackpot"]:
			f.add_child(button(t, func(): m.run(t)))
		p.add_child(f)
		refresh("line")
		typed.grab_focus.call_deferred()

	func go() -> void:
		var t := typed.text.strip_edges()
		if t == "":
			return
		if not t.begins_with("!"):
			t = "!" + t
		old.append(t)
		at = old.size()
		typed.text = ""
		m.run(t)
		typed.grab_focus()

	func _input(e: InputEvent) -> void:
		if e is InputEventKey and e.pressed and typed != null and typed.has_focus() and e.keycode in [KEY_UP, KEY_DOWN] and not old.is_empty():
			at = clampi(at + (-1 if e.keycode == KEY_UP else 1), 0, old.size())
			typed.text = old[at] if at < old.size() else ""
			typed.caret_column = typed.text.length()
			get_viewport().set_input_as_handled()

	func refresh(topic: String) -> void:
		if topic != "line" or not is_instance_valid(out):
			return
		var t := PackedStringArray()
		for l in w.lines:
			t.append("[color=#%s]%s[/color]" % [Ui.col(l[1]).to_html(false), str(l[0]).replace("[", "[lb]")])
		out.text = "\n".join(t) if not t.is_empty() else "[color=#%s]Type a command, or press one below. Up and down bring back earlier ones.[/color]" % Ui.col("muted").to_html(false)

class WildPage extends AdminPage:
	var state: Label

	func build() -> void:
		var two := HBoxContainer.new()
		two.add_theme_constant_override("separation", 10)
		add_child(Ui.tall(two))
		var left := VBoxContainer.new()
		left.custom_minimum_size.x = 290
		two.add_child(left)
		var p := Ui.panel("Who", left, true)
		p.add_child(button("Me", func():
			who = str(Network.steam_id)
			who_name = "You"
			fill()))
		list_into(p)
		var right := Ui.wide(VBoxContainer.new())
		right.add_theme_constant_override("separation", 10)
		two.add_child(right)

		var a := Ui.panel("Monster", right)
		a.add_child(Ui.para("Very hard to kill, faster, and one kick sends people across the room. They can also grab people, bodies and furniture and throw them: hold left click with empty hands, look where it should go, let go. Everyone else sees a gas mask.", "text"))
		a.add_child(Ui.row([button("Turn into a monster", func():
			if need():
				run("!monster %s" % who, func(): return m.wild.monster(int(who))), "main"), button("Turn back", func():
			if need():
				run("!monster %s off" % who, func(): return m.wild.monster(int(who), false)))]))

		var b := Ui.panel("Your bodyguards", right)
		b.add_child(Ui.para("Up to 8 armoured guards with pistols, on your team. They leave when the round ends, or when nobody on your team is left.", "text"))
		b.add_child(Ui.row([button("Add 1", hire.bind(1), "main"), button("Add 4", hire.bind(4), "main"), button("Send them home", func(): run("!guards off", func(): return m.wild.send_away(Network.steam_id)), "red")]))
		var o: Array = []
		for x in [["Follow me", "follow"], ["Hunt the other team", "hunt"], ["Stay here", "stay"]]:
			o.append(button(x[0], func(): run("!guards %s" % x[1], func(): return m.wild.order(Network.steam_id, x[1]))))
		b.add_child(Ui.row(o))
		state = Ui.text("", 13, "muted")
		b.add_child(state)

		var c := Ui.panel("Rocket launcher", right)
		c.add_child(Ui.row([button("One in front of me", func(): run("!rocket", func(): return m.wild.rocket(Network.steam_id)), "main"), button("One for the player on the left", func():
			if need():
				run("!rocket %s" % who, func(): return m.wild.rocket(int(who))))]))
		c.add_child(Ui.para("The game's own launcher: one rocket, then it's empty."))
		right.add_child(Ui.para("Nobody else needs a mod for any of this. Using it turns achievements off for everyone until the next map."))
		count()

	func hire(n: int) -> void:
		run("!guards %d" % n, func(): return m.wild.hire(Network.steam_id, n))

	func run(command: String, here: Callable) -> void:
		if m.on_wj():
			m.run(command)
		else:
			w.toast(str(here.call()))
			count()

	func count() -> void:
		if not is_instance_valid(state):
			return
		var n: int = m.wild.guards_of(Network.steam_id).size()
		state.text = "You have %d right now." % n if not m.on_wj() else ""
		state.visible = state.text != ""

	func _process(d: float) -> void:
		super(d)
		if Engine.get_process_frames() % 30 == 0:
			count()

class FindPage extends AdminPage:
	var find: LineEdit
	var asked := ""
	var hits: Array = []
	var typing := 0.0

	func left_side(into: Control) -> void:
		var left := VBoxContainer.new()
		left.custom_minimum_size.x = 270
		into.add_child(left)
		var p := Ui.panel("Player", left, true)
		find = field("Search everyone, or a Steam ID")
		find.text_changed.connect(func(_t): typing = 0.4)
		p.add_child(find)
		list_into(p)

	func people() -> Array:
		if find == null or find.text.strip_edges() == "":
			return super()
		return hits.map(func(h): return {"id": h.id, "n": h.n, "alive": true, "team": -1, "ver": ""})

	func _process(d: float) -> void:
		super(d)
		if typing > 0.0:
			typing -= d
			if typing <= 0.0:
				asked = find.text.strip_edges()
				if asked == "":
					hits = []
					fill()
				else:
					m.wj("find " + asked)

	func refresh(topic: String) -> void:
		super(topic)
		if topic == "find" and str(m.data.find.get("q", "")) == asked:
			hits = m.data.find.list
			fill()

	func later(topic: String) -> void:
		get_tree().create_timer(0.7).timeout.connect(func():
			if is_inside_tree():
				m.wj(topic))

	static func day(t: int) -> String:
		return Time.get_date_string_from_unix_time(t)

class RolesPage extends FindPage:
	var top: VBoxContainer
	var staff: VBoxContainer
	var what: VBoxContainer
	var days: LineEdit
	var at := 0

	func build() -> void:
		var two := HBoxContainer.new()
		two.add_theme_constant_override("separation", 10)
		add_child(Ui.tall(two))
		left_side(two)
		var right := VBoxContainer.new()
		right.add_theme_constant_override("separation", 10)
		two.add_child(Ui.scroll(right))
		top = Ui.panel("Give a role", right)
		staff = Ui.panel("Who has a role", right)
		what = Ui.panel("What each role can do", right)
		days = field("0", 54, "0")
		m.wj("roles")
		draw_all()

	func card() -> Dictionary:
		return m.data.get("roles", {})

	func boss() -> bool:
		return bool(m.data.get("me", {}).get("boss", false))

	func role_of(id: String) -> Dictionary:
		for x in card().get("who", []):
			if str(x.id) == id:
				return x
		return {}

	func role(rid: String) -> Dictionary:
		for r in card().get("roles", []):
			if str(r.id) == rid:
				return r
		return {}

	func picked() -> void:
		draw_top()

	func tell(command: String) -> void:
		m.run(command)
		later("roles")

	func draw_all() -> void:
		draw_top()
		draw_staff()
		draw_what()

	func draw_top() -> void:
		if days != null and days.get_parent() != null:
			days.get_parent().remove_child(days)
		clear(top)
		if card().is_empty():
			top.add_child(Ui.para("Asking the server..."))
			return
		if who == "":
			top.add_child(Ui.para("Pick somebody on the left. Search to find people who aren't here right now.", "text"))
			return
		var has := role_of(who)
		var now: String = "Owner" if card().owners.any(func(o): return str(o.id) == who) else (str(role(str(has.role)).get("name", "")) if not has.is_empty() else "")
		top.add_child(Ui.row([Ui.text(who_name, 18, null, true), Ui.text(now if now != "" else "No role", 13, "muted")]))
		if now == "Owner":
			top.add_child(Ui.para("The owner's role can't change."))
			return
		var f := HFlowContainer.new()
		for r in card().roles:
			var b := button(str(r.name), func():
				w.ask("Make %s %s?" % [who_name, r.name], Ui.para("They can: %s." % words(r), "text"), "Give the role", func(): tell("!role %s %s %d" % [who, r.name, int(days.text)])), "main" if str(has.get("role", "")) == str(r.id) else "")
			b.disabled = int(r.rank) >= int(card().get("power", 0))
			f.add_child(b)
		top.add_child(f)
		var rest: Array = [Ui.text("Ends after"), days, Ui.text("days. 0 = never"), Ui.gap()]
		if not has.is_empty():
			rest.append(button("Take the role away", func(): w.ask("Take %s's role away?" % who_name, Ui.para("They go back to being a normal player.", "text"), "Take it away", func(): tell("!role %s none" % who), "red"), "red"))
		top.add_child(Ui.row(rest))

	func words(r: Dictionary) -> String:
		var out: Array = []
		for p in card().perms:
			if r.perms.has(p[0]):
				out.append(str(p[1]).to_lower())
		return ", ".join(out) if not out.is_empty() else "nothing yet"

	func draw_staff() -> void:
		clear(staff)
		var all: Array = card().get("who", []).duplicate()
		all.sort_custom(func(a, b): return int(role(str(a.role)).get("rank", 0)) > int(role(str(b.role)).get("rank", 0)))
		for o in card().get("owners", []):
			staff.add_child(Ui.row([Ui.wide(Ui.text(str(o.n), 13, null, true)), Ui.text("Owner", 13, "gold", true)]))
		for x in all:
			var r := role(str(x.role))
			var tag := Ui.text(str(r.get("name", x.role)), 13, null, true)
			tag.custom_minimum_size.x = 100
			staff.add_child(Ui.row([Ui.wide(button(str(x.n) + ("   here now" if x.on else ""), func():
				who = str(x.id)
				who_name = str(x.n)
				fill()
				draw_top())), dot(str(r.get("color", "c0c0c0"))), tag, Ui.text("until " + day(int(x.until)) if int(x.until) > 0 else "since " + day(int(x.at)), 12, "muted"), Ui.text("by %s" % x.by, 12, "muted")]))
		if all.is_empty() and not card().is_empty():
			staff.add_child(Ui.para("Nobody else yet."))

	func dot(c: String) -> Control:
		var k := ColorRect.new()
		k.color = Color(c)
		k.custom_minimum_size = Vector2(10, 10)
		k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		return k

	func draw_what() -> void:
		clear(what)
		var roles: Array = card().get("roles", [])
		if roles.is_empty():
			return
		at = clampi(at, 0, roles.size() - 1)
		var r: Dictionary = roles[at]
		var strip: Array = [choice(roles.map(func(x): return str(x.name)), at, func(i):
			at = i
			draw_what(), 170), Ui.gap()]
		if boss():
			var fresh := field("New role's name", 150)
			strip.append_array([fresh, button("Make it", func():
				if fresh.text.strip_edges() != "":
					at = roles.size()
					tell("!rolenew " + fresh.text.strip_edges()), "go")])
		what.add_child(Ui.row(strip))
		var g := GridContainer.new()
		g.columns = 2
		g.add_theme_constant_override("h_separation", 18)
		for p in card().perms:
			var c := check(str(p[1]), r.perms.has(p[0]), func(v): tell("!roleedit %s %s%s" % [r.id, "+" if v else "-", p[0]]), str(p[2]))
			c.disabled = not boss()
			g.add_child(Ui.wide(c))
		what.add_child(g)
		if not boss():
			what.add_child(Ui.para("Only the owner can change what a role does."))
			return
		var called := field("", 130, str(r.name))
		var rank := field("", 46, str(int(r.rank)))
		var tint := Swatch.new()
		tint.color = Color(str(r.color))
		tint.edit_alpha = false
		tint.custom_minimum_size = Vector2(46, 26)
		hinted(rank, "1 to 99. People can only act on, and give roles to, those with a lower rank. 80 and up counts as a full admin.")
		what.add_child(Ui.row([Ui.text("Name"), called, Ui.text("Rank"), rank, Ui.text("Colour"), tint, button("Save", func():
			if called.text != str(r.name):
				m.send("!roleedit %s name %s" % [r.id, called.text])
			await get_tree().create_timer(0.25).timeout
			if rank.text != str(int(r.rank)):
				m.send("!roleedit %s rank %s" % [r.id, rank.text])
			await get_tree().create_timer(0.25).timeout
			tell("!roleedit %s color %s" % [r.id, tint.color.to_html(false)]), "main"), Ui.gap(), button("Delete role", func(): w.ask("Delete the %s role?" % r.name, Ui.para("Everyone who has it goes back to being a normal player.", "text"), "Delete it", func(): tell("!roledel " + str(r.id)), "red"), "red")]))

	func refresh(topic: String) -> void:
		super(topic)
		if topic == "roles":
			draw_all()

class VipsPage extends FindPage:
	const TIERS := ["VIP", "VIP+", "VIP++"]
	var top: VBoxContainer
	var list: VBoxContainer
	var perks: VBoxContainer
	var log: VBoxContainer
	var days: LineEdit
	var tier := 0

	func build() -> void:
		var two := HBoxContainer.new()
		two.add_theme_constant_override("separation", 10)
		add_child(Ui.tall(two))
		left_side(two)
		var right := VBoxContainer.new()
		right.add_theme_constant_override("separation", 10)
		two.add_child(Ui.scroll(right))
		days = field("Days", 60, "30")
		top = Ui.panel("Give VIP", right)
		list = Ui.panel("VIP members", right)
		perks = Ui.panel("What each tier gets", right)
		log = Ui.panel("What was given", right)
		m.wj("vips")
		draw_top()
		draw_rest()

	func picked() -> void:
		draw_top()

	func tell(command: String) -> void:
		m.run(command)
		later("vips")

	func draw_top() -> void:
		if days.get_parent() != null:
			days.get_parent().remove_child(days)
		clear(top)
		if who == "":
			top.add_child(Ui.para("Pick somebody on the left. Search to find people who aren't here right now.", "text"))
			return
		var has: Array = m.data.get("vips", {}).get("list", []).filter(func(v): return str(v.id) == who)
		var now := "No VIP"
		if not has.is_empty():
			var bits: Array = []
			for t in 3:
				if int(has[0].ends[t]) > Time.get_unix_time_from_system():
					bits.append("%s until %s" % [TIERS[t], day(int(has[0].ends[t]))])
			now = ", then ".join(bits.duplicate()) if bits.size() < 2 else ", ".join(bits)
		top.add_child(Ui.row([Ui.text(who_name, 18, null, true), Ui.text(now, 13, "muted")]))
		var t: Array = []
		for i in 3:
			t.append(button(TIERS[i], func():
				tier = i
				draw_top(), "main" if tier == i else ""))
		t.append(Ui.text("for"))
		t.append(days)
		t.append(Ui.text("days"))
		for n in [7, 30, 90, 365]:
			t.append(button(str(n), func(): days.text = str(n)))
		top.add_child(Ui.row(t))
		top.add_child(Ui.row([button("Add these days", func(): give("!vipgrant"), "go", "On top of what they have already."), button("Replace what I gave", func(): give("!vipset"), "", "Forgets what was given before and starts from today. Ko-fi isn't touched."), Ui.gap(), button("Remove VIP", func(): w.ask("Remove VIP from %s?" % who_name, Ui.para("VIP they paid for on Ko-fi stays. The web panel can end that.", "text"), "Remove it", func(): tell("!vipremove " + who), "red"), "red")]))

	func give(command: String) -> void:
		if not days.text.is_valid_int() or int(days.text) < 1 or int(days.text) > 3650:
			w.toast("Type a number of days, from 1 to 3650.")
			return
		tell("%s %s %s %s" % [command, who, TIERS[tier], days.text])

	func draw_rest() -> void:
		var d: Dictionary = m.data.get("vips", {})
		clear(list)
		if d.is_empty():
			list.add_child(Ui.para("Asking the server..."))
			return
		for v in d.list:
			var left := ceili((int(v.until) - Time.get_unix_time_from_system()) / 86400.0)
			var from: String = "Ko-fi" + (" and given" if v.given else "") if v.kofi else "given"
			var tag := Ui.text(TIERS[int(v.tier) - 1], 13, "gold", true)
			tag.custom_minimum_size.x = 52
			list.add_child(Ui.row([Ui.wide(button(str(v.n) + ("   here now" if v.on else ""), func():
				who = str(v.id)
				who_name = str(v.n)
				fill()
				draw_top())), tag, Ui.text("%d days left" % left, 13, "bad" if left <= 3 else "text"), Ui.text(from, 12, "muted")]))
		if d.list.is_empty():
			list.add_child(Ui.para("Nobody has VIP right now."))
		clear(perks)
		var g := GridContainer.new()
		g.columns = 4
		g.add_theme_constant_override("h_separation", 26)
		for h in ["", "VIP", "VIP+", "VIP++"]:
			g.add_child(Ui.text(h, 13, null, true))
		for p in d.perks:
			var name_it := Ui.text(str(p[1]))
			hinted(name_it, str(p[6]))
			name_it.mouse_filter = Control.MOUSE_FILTER_PASS
			g.add_child(name_it)
			for i in 3:
				g.add_child(Ui.text("-" if int(p[2 + i]) == 0 else ["", "Yes", "In their own words"][mini(int(p[2 + i]), 2)] if p[0] == "hello" else "%s%s" % [Ui.commas(int(p[2 + i])), "%" if p[5] == "%" else (" " + str(p[5]) if str(p[5]) != "" else "")]))
		perks.add_child(g)
		perks.add_child(Ui.para("The owner can change these in the web panel, under VIP members."))
		clear(log)
		var past: Array = d.log.duplicate()
		past.reverse()
		for e in past:
			log.add_child(Ui.row([Ui.text(day(int(e.t)), 12, "muted"), Ui.text(str(e.n), 13, null, true), Ui.wide(Ui.text(str(e.x))), Ui.text("by %s" % e.by, 12, "muted")]))
		if past.is_empty():
			log.add_child(Ui.para("Nothing yet."))

	func refresh(topic: String) -> void:
		super(topic)
		if topic == "vips":
			draw_top()
			draw_rest()

class LooksPage extends FindPage:
	const FROM := {"yours": "Yours", "shop": "Shop", "vip": "VIP", "given": "By hand", "earned": "Earned"}
	var colours := false
	var only := 0
	var list: VBoxContainer
	var edit: VBoxContainer
	var open := {}
	var strip: HBoxContainer

	func build() -> void:
		var two := HBoxContainer.new()
		two.add_theme_constant_override("separation", 10)
		add_child(Ui.tall(two))
		left_side(two)
		var right := Ui.wide(VBoxContainer.new())
		right.add_theme_constant_override("separation", 10)
		two.add_child(right)
		edit = Ui.panel("Make a new one", right)
		var p := Ui.panel("All of them", right, true)
		strip = Ui.row([])
		p.add_child(strip)
		list = VBoxContainer.new()
		list.add_theme_constant_override("separation", 2)
		p.add_child(Ui.scroll(list))
		m.wj("looks")
		draw_all()

	func picked() -> void:
		draw_edit()

	func tell(command: String) -> void:
		m.run(command)
		later("looks")

	func draw_all() -> void:
		draw_edit()
		draw_list()

	func draw_list() -> void:
		clear(strip)
		for x in [["Titles", false], ["Colours", true]]:
			strip.add_child(button(x[0], func():
				colours = x[1]
				open = {}
				draw_all(), "main" if colours == x[1] else ""))
		strip.add_child(Ui.gap())
		strip.add_child(choice(["Show all", "Only yours", "Only worn"], only, func(i):
			only = i
			draw_list(), 130))
		clear(list)
		var all: Array = m.data.get("looks", {}).get("colours" if colours else "titles", [])
		if m.data.get("looks", {}).is_empty():
			list.add_child(Ui.para("Asking the server..."))
		for x in all:
			if only == 1 and x.from != "yours" or only == 2 and int(x.on) == 0:
				continue
			var cost: String = Ui.commas(int(x.price)) + " coins" if int(x.price) > 0 else ("free for %s" % ["", "VIP", "VIP+", "VIP++"][int(x.tier)] if int(x.tier) > 0 else "")
			var b := button("" if colours else str(x.t), func():
				open = x
				draw_all(), "main" if str(open.get("id", "")) == str(x.id) else "")
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			if colours:
				var l := NameLabel.make(m, str(x.get("n", x.id)).capitalize(), str(x.s), 13)
				l.label_settings.font_color = Color.WHITE
				var back := Ui.night(l)
				back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				back.mouse_filter = Control.MOUSE_FILTER_IGNORE
				l.mouse_filter = Control.MOUSE_FILTER_IGNORE
				b.custom_minimum_size.y = 34
				b.add_child(back)
			var bits: Array = [Ui.wide(b)]
			for y in [[FROM.get(x.from, ""), 54], [cost, 104], ["%d have it" % int(x.own), 74], ["%d wearing" % int(x.on), 74]]:
				var l2 := Ui.text(str(y[0]), 12, "muted")
				l2.custom_minimum_size.x = y[1]
				bits.append(l2)
			list.add_child(Ui.row(bits))

	func draw_edit() -> void:
		clear(edit)
		var mine: bool = open.get("from", "") == "yours"
		if not open.is_empty():
			var name_it: String = str(open.get("n", open.get("t", "")))
			var kind := "colour" if colours else "title"
			var acts: Array = [Ui.text(name_it.capitalize() if colours else name_it, 16, null, true), Ui.gap()]
			if who != "":
				acts.append(button("Give it to %s" % who_name, func(): tell("!give%s %s %s" % [kind, who, open.id]), "go"))
				acts.append(button("Take it", func(): tell("!take%s %s %s" % [kind, who, open.id])))
			else:
				acts.append(Ui.text("Pick a player on the left to give it to.", 12, "muted"))
			acts.append(button("Who has it?", func(): tell("!whohas " + str(open.id))))
			acts.append(button("Make a new one", func():
				open = {}
				draw_all()))
			edit.add_child(Ui.row(acts))
			if not mine:
				return
		var words := field("Its name" if colours else "The title, up to 20 letters", 190, str(open.get("n", open.get("t", ""))) if mine else "")
		words.max_length = 20
		var price := field("0", 74, str(int(open.get("price", 0))) if mine else "0")
		hinted(price, "0 = not in the shop.")
		var free := choice(["Nobody", "VIP and up", "VIP+ and up", "VIP++"], int(open.get("tier", 0)) if mine else 0, func(_i): pass, 116)
		var spec := field("ff8800, rainbow, cycle:ff0000,0000ff, glow strobe:ff0000,0000ff", 0, str(open.get("s", "")) if mine else "")
		if colours:
			var show_it := NameLabel.make(m, "Your name here", str(open.get("s", "")) if mine else "", 20)
			show_it.label_settings.font_color = Color.WHITE
			spec.text_changed.connect(func(v):
				show_it.label_settings.font_color = Color.WHITE
				show_it.spec = v.strip_edges() if m._has_spec(v.strip_edges()) else "")
			edit.add_child(Ui.row([maker_bits(spec), Ui.wide(spec), Ui.night(show_it)]))
		var acts: Array = [words, Ui.text("Price"), price, Ui.text("Free for"), free, Ui.gap(), button("Save" if mine else "Make it", func():
			if words.text.strip_edges() == "":
				w.toast("Give it a name first.")
				return
			var tail := " | %d | %d%s" % [int(price.text), free.selected, " | " + str(open.id) if mine else ""]
			tell(("!newcolour %s | %s" % [words.text, spec.text] if colours else "!newtitle " + words.text) + tail), "go")]
		if mine:
			acts.append(button("Delete", func(): w.ask("Delete this for good?", Ui.para("%d players have it. It comes off anyone wearing it." % int(open.own), "text"), "Delete it", func():
				tell(("!delcolour " if colours else "!deltitle ") + str(open.id))
				open = {}, "red"), "red"))
		edit.add_child(Ui.row(acts))

	func maker_bits(spec: LineEdit) -> Control:
		var a := Swatch.new()
		var b := Swatch.new()
		a.color = Color("ff8019")
		b.color = Color("3366ff")
		var style: Drop = choice(["One", "Rainbow", "Fade", "Flash"], 0, func(_i): pass, 84)
		var put := func(_x = null):
			var one: String = a.color.to_html(false)
			spec.text = [one, "rainbow", "cycle:%s,%s" % [one, b.color.to_html(false)], "strobe:%s,%s" % [one, b.color.to_html(false)]][style.selected]
			spec.text_changed.emit(spec.text)
		style.item_selected.connect(put)
		for s in [a, b]:
			s.edit_alpha = false
			s.custom_minimum_size = Vector2(40, 26)
			s.color_changed.connect(put)
		return Ui.row([style, a, b], 4)

	func refresh(topic: String) -> void:
		super(topic)
		if topic == "looks":
			if not open.is_empty():
				var again: Array = m.data.looks["colours" if colours else "titles"].filter(func(x): return x.id == open.id)
				open = again[0] if not again.is_empty() else {}
			draw_all()

class Prices extends Control:
	var past: Array = []
	var full := false
	var paid := 0.0
	var at := -1

	func _ready() -> void:
		if full:
			mouse_exited.connect(func():
				at = -1
				queue_redraw())
		else:
			mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _gui_input(e: InputEvent) -> void:
		if full and e is InputEventMouseMotion and past.size() > 1:
			at = clampi(roundi((e.position.x - 8.0) / maxf(size.x - 60.0, 1.0) * (past.size() - 1)), 0, past.size() - 1)
			queue_redraw()

	func _draw() -> void:
		if past.is_empty():
			return
		var area := Rect2(8, 12, size.x - 60, size.y - 24) if full else Rect2(0, 3, size.x, size.y - 6)
		var low := float(past.min())
		var high := float(past.max())
		if full and paid > 0.0:
			low = minf(low, paid)
			high = maxf(high, paid)
		var room := maxf((high - low) * 0.12, 1.0)
		low -= room
		high += room
		var y := func(v: float) -> float: return area.end.y - (v - low) / (high - low) * area.size.y
		var x := func(i: int) -> float: return area.position.x + area.size.x * (i / maxf(past.size() - 1, 1.0))
		var c := Color("35b34a") if past[-1] >= past[0] else Color("e0524d")
		if full:
			draw_style_box(Ui.box(Ui.col("field"), Ui.col("line"), 3, 0, 0), Rect2(Vector2.ZERO, size))
			for i in 4:
				var v := lerpf(low, high, (i + 0.5) / 4.0)
				draw_line(Vector2(area.position.x, y.call(v)), Vector2(area.end.x, y.call(v)), Color(Ui.col("line"), 0.45), 1.0)
				draw_string(Ui.font(), Vector2(area.end.x + 6, y.call(v) + 4), Ui.commas(roundi(v)), HORIZONTAL_ALIGNMENT_LEFT, 48, 11, Ui.col("muted"))
		if past.size() < 2:
			draw_circle(Vector2(area.end.x, y.call(float(past[0]))), 3.0, c)
			return
		var pts := PackedVector2Array()
		for i in past.size():
			pts.append(Vector2(x.call(i), y.call(float(past[i]))))
		if full:
			for i in range(1, pts.size()):
				draw_colored_polygon(PackedVector2Array([pts[i - 1], pts[i], Vector2(pts[i].x, area.end.y), Vector2(pts[i - 1].x, area.end.y)]), Color(c, 0.13))
		draw_polyline(pts, c, 2.0 if full else 1.5, true)
		if full and paid > 0.0:
			draw_dashed_line(Vector2(area.position.x, y.call(paid)), Vector2(area.end.x, y.call(paid)), Ui.col("gold"), 1.0, 5.0)
			draw_string(Ui.font(), Vector2(area.position.x + 4, y.call(paid) - 4), "You paid %s" % Ui.commas(roundi(paid)), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Ui.col("gold"))
		if full and at >= 0 and at < pts.size():
			draw_line(Vector2(pts[at].x, area.position.y), Vector2(pts[at].x, area.end.y), Color(Ui.col("text"), 0.35), 1.0)
			draw_circle(pts[at], 4.0, c)
			var ago := past.size() - 1 - at
			var words := "%s now" % Ui.commas(int(past[at])) if ago == 0 else "%s, %d round%s ago" % [Ui.commas(int(past[at])), ago, "" if ago == 1 else "s"]
			draw_string(Ui.font(true), Vector2(clampf(pts[at].x - 60, area.position.x, area.end.x - 130), area.position.y + 8), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Ui.col("text"))

class StocksPage extends Page:
	var chosen := ""
	var many := 1

	func build() -> void:
		m.wj("stocks")
		draw()

	func refresh(topic: String) -> void:
		if topic == "stocks":
			draw()

	func money(n: int) -> String:
		return ("+" if n > 0 else "") + Ui.commas(n)

	func turn(h: Array, back: int) -> float:
		var was := float(h[maxi(h.size() - 1 - back, 0)])
		return (float(h[-1]) / maxf(was, 1.0) - 1.0) * 100.0

	func turned(p: float) -> Label:
		return Ui.text("%s%.1f%%" % ["+" if p > 0.0 else "", p], 12, "good" if p > 0.0 else ("bad" if p < 0.0 else "muted"), true)

	func draw() -> void:
		clear(self)
		var d: Dictionary = m.data.get("stocks", {})
		if d.is_empty():
			Ui.panel("Stocks", self).add_child(Ui.para("Asking the server..."))
			return
		if not bool(d.get("on", true)):
			Ui.panel("Stocks", self).add_child(Ui.para("The stock market is closed.", "text"))
			return
		var list: Array = d.list
		if chosen == "":
			chosen = str(m.pref("stock", list[0].k))
		var now: Dictionary = list[0]
		var put_in := 0
		for x in list:
			put_in += int(x.paid)
			if x.k == chosen:
				now = x
		var worth := int(d.worth)
		add_child(Ui.row([Ui.tile("Coins", Ui.commas(int(d.coins)), "coin"), Ui.tile("Your shares are worth", Ui.commas(worth)), Ui.tile("Up or down", money(worth - put_in) if put_in > 0 else "-"), Ui.tile("Paid to you today", "%s of %s" % [Ui.commas(int(d.div)), Ui.commas(int(d.div_cap))])]))
		if bool(d.paused):
			add_child(Ui.para("The market is paused. Orders wait until it opens again.", "bad"))
		var two := HBoxContainer.new()
		two.add_theme_constant_override("separation", 10)
		add_child(Ui.tall(two))
		var left := VBoxContainer.new()
		left.custom_minimum_size.x = 268
		left.add_theme_constant_override("separation", 5)
		two.add_child(left)
		for x in list:
			left.add_child(line(x))
		var right := Ui.wide(VBoxContainer.new())
		right.add_theme_constant_override("separation", 8)
		two.add_child(right)
		detail(right, now, d)

	func line(x: Dictionary) -> Button:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size.y = 46
		for s in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(s, Ui.box(Ui.col("field"), Ui.col("sel") if x.k == chosen else (Ui.col("muted") if s == "hover" else Ui.col("line")), 4, 8, 4))
		var g := Prices.new()
		g.past = x.h.slice(-25)
		g.custom_minimum_size = Vector2(62, 30)
		g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var price := Ui.text(Ui.commas(int(x.h[-1])), 15, null, true)
		var nums := Ui.stack([price, turned(turn(x.h, 1))], 0)
		nums.custom_minimum_size.x = 48
		var inside := Ui.row([Ui.wide(Ui.stack([Ui.row([Ui.text(x.k, 14, null, true), Ui.text("x%d" % int(x.own) if int(x.own) > 0 else "", 12, "gold", true)], 6), Ui.text(x.n, 11, "muted")], 0)), g, nums], 8)
		inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
		b.add_child(inside)
		for c in inside.find_children("*", "Control", true, false):
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hinted(b, str(x.w) + ".")
		b.pressed.connect(func():
			m.sound("nav")
			chosen = x.k
			m.set_pref("stock", chosen)
			draw())
		return b

	func detail(into: Control, x: Dictionary, d: Dictionary) -> void:
		var price := int(x.h[-1])
		var own := int(x.own)
		var order: Array = []
		for o in d.orders:
			if o[0] == x.k:
				order = o
		into.add_child(Ui.row([Ui.text(x.n, 18, null, true), Ui.gap(), Ui.text(Ui.commas(price), 20, null, true), turned(turn(x.h, 1)), Ui.text("in 20 rounds", 12, "muted"), turned(turn(x.h, 20))]))
		into.add_child(Ui.para(str(x.w) + "."))
		var g := Prices.new()
		g.full = true
		g.past = x.h
		g.paid = float(x.paid) / own if own > 0 else 0.0
		g.custom_minimum_size.y = 130
		into.add_child(Ui.tall(Ui.wide(g)))
		if own > 0:
			into.add_child(Ui.row([Ui.text("You own %d, worth %s." % [own, Ui.commas(own * price)], 13, null, true), Ui.text("%s since you bought" % money(own * price - int(x.paid)), 13, "good" if own * price >= int(x.paid) else "bad")]))
		if not order.is_empty():
			var n := int(order[1])
			into.add_child(Ui.row([Ui.wide(Ui.para("Order in: %s %d when this round ends%s." % ["buy" if n > 0 else "sell", absi(n), ", with %s coins set aside" % Ui.commas(int(order[2])) if n > 0 else ""], "text")), button("Cancel it", func(): m.run("!cancelorder " + x.k))]))
		var f := field("", 56, str(many))
		f.max_length = 5
		var cost := Ui.text("", 12, "muted")
		var most := int(d.max)
		var say := func():
			cost.text = "About %s coins" % Ui.commas(many * price)
		var put := func(n: int):
			many = clampi(n, 1, most)
			f.text = str(many)
			say.call()
		f.text_changed.connect(func(t):
			many = clampi(int(t), 1, most)
			say.call())
		say.call()
		var sell := button("Sell", func(): m.run("!sellshares %s %d" % [x.k, many]), "", "Less a %d%% fee. Goes through at the next price." % int(d.fee))
		sell.disabled = own < 1
		into.add_child(Ui.row([f, button("+10", func(): put.call(many + (9 if many == 1 else 10))), button("All mine" if own > 0 else "Most", func(): put.call(own if own > 0 else most)), cost, Ui.gap(), sell, button("Buy", func(): m.run("!buyshares %s %d" % [x.k, many]), "go", "Goes through at the next price, when this round ends. You can own %d of each." % most)]))
		for n in d.news.slice(-2):
			var full := ""
			for y in d.list:
				if y.k == n[1]:
					full = y.n
			into.add_child(Ui.row([Ui.text("%+d%%" % int(n[3]), 12, "good" if int(n[3]) > 0 else "bad", true), Ui.para("%s %s" % [full, n[2]], "text")]))
		into.add_child(Ui.para("Prices move once a round, when it ends with %d or more players. Selling costs %d%%. Holding shares pays you a little each round you play." % [int(d.need), int(d.fee)]))

class Shop:
	const RED := "d6281f"

	static func card(m) -> Dictionary:
		return m.data.get("shop", {})

	static func price(m, item: String, tier: int) -> Array:
		var c := card(m)
		var s: Dictionary = m.data.get("server", {})
		if c.is_empty():
			var old: Array = s.get("prices", [])
			var p := int(s.get("title_price", 2000)) if tier < 0 else (int(old[tier]) if tier < old.size() else 0)
			return [p, p]
		if c.get("hide", []).has(item) or not bool(c.get("on", true)):
			return [0, 0]
		var p: Array = c.get("x", {}).get(item, c.title if tier < 0 else c.tiers[tier])
		return [int(p[0]), int(p[1])]

	static func sales(m) -> Array:
		return card(m).get("sales", []) if bool(card(m).get("on", true)) else []

	static func any(m, kind: String) -> bool:
		var c := card(m)
		if sales(m).is_empty():
			return false
		for p in (c.tiers if kind == "color:" else [c.title]):
			if p[0] < p[1]:
				return true
		for k in c.x:
			if k.begins_with(kind) and c.x[k][0] < c.x[k][1] and not c.hide.has(k):
				return true
		return false

	static func left(m, x: Dictionary) -> int:
		return -1 if int(x.left) < 0 else maxi(int(x.left) - int((Time.get_ticks_msec() - int(card(m).get("at", 0))) / 1000.0), 0)

	static func span(sec: int) -> String:
		if sec >= 86400:
			return "%dd %dh" % [int(sec / 86400.0), int(sec % 86400 / 3600.0)]
		if sec >= 3600:
			return "%dh %02dm" % [int(sec / 3600.0), int(sec % 3600 / 60.0)]
		return "%d:%02d" % [int(sec / 60.0), sec % 60]

	static func off(p: Array) -> int:
		return roundi((1.0 - float(p[0]) / p[1]) * 100.0) if p[0] < p[1] and p[1] > 0 else 0

	static func tag(words: String, px := 11) -> Control:
		var t := PanelContainer.new()
		t.add_theme_stylebox_override("panel", Ui.box(["ff5a3c", 0.0, RED, 1.0], Color("7d120c"), 3, 5, 0))
		t.add_child(Ui.text(words, px, Color.WHITE, true))
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return t

class WasPrice extends Label:
	static func make(n: int, px := 13, tint = null) -> WasPrice:
		var l := WasPrice.new()
		var s := LabelSettings.new()
		s.font = Ui.font()
		s.font_size = px
		s.font_color = tint if tint != null else Ui.col("muted")
		l.label_settings = s
		l.text = Ui.commas(n)
		return l

	func _draw() -> void:
		draw_line(Vector2(-1, size.y * 0.56), Vector2(size.x + 1, size.y * 0.5), Color(Shop.RED), 2.0, true)

class SaleBar extends VBoxContainer:
	var m
	var _clocks := []

	static func make(mod) -> SaleBar:
		var b := SaleBar.new()
		b.m = mod
		b.add_theme_constant_override("separation", 4)
		for x in Shop.sales(mod).slice(0, 3):
			var p := PanelContainer.new()
			p.add_theme_stylebox_override("panel", Ui.box(["ff6a3d", 0.0, "e2321f", 0.55, "b81a12", 1.0], Color("7d120c"), 5, 12, 5))
			var clock := Ui.text("", 13, Color("ffe9b0"), true)
			b._clocks.append([clock, x])
			var words := Ui.text("%d%% off %s" % [int(x.pct), str(x.w)], 13, Color.WHITE)
			words.clip_text = true
			words.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			p.add_child(Ui.row([Ui.text(str(x.n), 15, Color.WHITE, true), Ui.wide(words), clock], 12))
			b.add_child(p)
		return b

	func _process(_d: float) -> void:
		for c in _clocks:
			var t := Shop.left(m, c[1])
			c[0].text = "" if t < 0 else ("Ends in " + Shop.span(t) if t > 0 else "Ending now")

class Host extends Node:
	const ONE_TEAM := ["ARENA", "UNDERCOVER", "FREEPLAY"]
	const PHASES := ["Waiting room", "Starting", "Setup", "Round on", "Round over", "Match over"]
	const DEFAULTS := {
		"auto": false, "need": 1, "delay": 20, "rounds": 5, "shuffle": true, "modes": [], "maps": [],
		"tk_limit": 0, "welcome": "", "repeat": "", "repeat_min": 10,
		"keep": false, "name": "", "limit": 0, "type": 2}
	var m
	var log: Array = []
	var out := {}
	var strikes := {}
	var since := {}
	var countdown := -1.0
	var rounds := 0
	var up_next: Array = []
	var _lobby := 0
	var _wait := 0.0
	var _phase := -1
	var _here: Array = []
	var _chat = null
	var _loading := 0.0
	var _in_lobby := 0.0
	var _repeat := 0.0
	var _said := 0.0
	var _order: Array = []
	var _mix := ""
	var _greet := {}

	func _ready() -> void:
		Signalbuffer.human_killed.connect(_on_killed)

	func of(key: String):
		return m.pref("host_" + key, DEFAULTS[key])

	func put(key: String, value) -> void:
		m.set_pref("host_" + key, value)

	func gm():
		var level = Globals.get_level() if Globals.main != null else null
		return level.gamemode if level != null and is_instance_valid(level.gamemode) and Globals.main.lobby_menu.in_level else null

	func name_of(id: int) -> String:
		return Steam.getFriendPersonaName(id)

	func say(t: String, id := 0) -> void:
		if id == 0 or Globals.get_player_by_id(id) != null:
			Globals.send_system_message(id, t)

	func playing() -> bool:
		var g = gm()
		return g != null and int(g.current_phase) in [2, 3] and m.tools.body_of(Network.steam_id) != null

	func quiet() -> bool:
		var g = gm()
		return playing() or g == null or not int(g.current_phase) in [2, 3]

	func note(kind: String, a: String, b := "", x := "") -> void:
		log.append({"t": int(Time.get_unix_time_from_system()), "k": kind, "an": a, "bn": b, "x": x})
		if log.size() > 500:
			log = log.slice(-400)

	func _process(delta: float) -> void:
		if Globals.main == null or not m.hosting():
			_lobby = 0
			return
		if _lobby != Network.lobby_id:
			_opened()
		_wait -= delta / maxf(Engine.time_scale, 0.05)
		if _wait > 0.0:
			return
		_wait = 1.0
		_people()
		_listen()
		_gate()
		var g = gm()
		if g == null:
			_phase = -1
			_in_lobby += 1.0
			_load_step()
		else:
			_in_lobby = 0.0
			_watch(g)
		if str(of("repeat")) != "":
			_repeat += 1.0
			if _repeat >= maxf(float(of("repeat_min")), 1.0) * 60.0:
				_repeat = 0.0
				say(str(of("repeat")))

	func _opened() -> void:
		_lobby = Network.lobby_id
		log.clear()
		out.clear()
		strikes.clear()
		since.clear()
		_here = []
		_greet.clear()
		countdown = -1.0
		rounds = 0
		up_next = []
		_mix = ""
		_order = []
		_repeat = 0.0
		if bool(of("keep")):
			if str(of("name")) != "":
				lobby_name(str(of("name")))
			if int(of("limit")) >= 2:
				lobby_limit(int(of("limit")))
			lobby_type(int(of("type")))

	func _people() -> void:
		var now: Array = Network.lobby_verified_members.duplicate()
		for id in now:
			if not _here.has(id):
				since[id] = Time.get_ticks_msec()
				if id != Network.steam_id:
					note("join", name_of(id), "", "joined")
					_greet[id] = 5
		for id in _here:
			if not now.has(id):
				note("join", name_of(id), "", "left")
				_greet.erase(id)
		_here = now
		for id in _greet.keys():
			if Globals.get_player_by_id(id) == null:
				continue
			_greet[id] -= 1
			if _greet[id] <= 0:
				_greet.erase(id)
				if str(of("welcome")) != "":
					say(str(of("welcome")).replace("{name}", name_of(id)), id)

	func _listen() -> void:
		var me = Globals.get_player_by_id(Network.steam_id)
		if me == null or me.comms_center == null or me.comms_center.system_messages_vbox == null or me.comms_center.system_messages_vbox == _chat:
			return
		_chat = me.comms_center.system_messages_vbox
		_chat.child_entered_tree.connect(func(node):
			if not m.hosting() or not node is Label:
				return
			var hit = m._rx_chat.search(str(node.text))
			if hit != null:
				note("chat", hit.get_string(1), "", hit.get_string(2)))

	func _gate() -> void:
		for id in out.keys():
			if Time.get_ticks_msec() > int(out[id][0]):
				out.erase(id)
			elif Network.lobby_verified_members.has(id):
				Network.send(0, Network, "RPC_kick", [id])
			elif Network.lobby_waitlisted_members.has(id):
				Network.send(0, Network, "RPC_deny_entry", [id])

	func _on_killed(human) -> void:
		if not m.hosting() or gm() == null or int(gm().current_phase) != 3 or human.id <= 0 or human.enable_brainless:
			return
		var by: int = human.death_contributors[-1] if human.death_contributors.size() > 0 else 0
		if by <= 0 or by == human.id:
			note("kill", "", name_of(human.id))
			return
		var g = gm()
		var same: bool = not ONE_TEAM.has(mode_now()) and g.player_stats.has(by) and g.player_stats.has(human.id) and g.get_player_stat(by, "team") == g.get_player_stat(human.id, "team")
		note("tk" if same else "kill", name_of(by), name_of(human.id))
		if not same:
			return
		strikes[by] = int(strikes.get(by, 0)) + 1
		var most := int(of("tk_limit"))
		if most <= 0 or by == Network.steam_id:
			return
		if int(strikes[by]) >= most:
			say("%s was removed for team killing." % name_of(by))
			remove(by, 10, false)
		else:
			say("That was a teammate. %d more and you're out." % (most - int(strikes[by])), by)

	func mode_now() -> String:
		var mode = Globals.main.lobby_menu.selected_gamemode
		return str(mode.name).to_upper() if mode != null else ""

	func map_now() -> String:
		var level = Globals.main.lobby_menu.selected_level
		return str(level.name) if level != null else ""

	func fits(level_idx: int, mode_idx: int) -> bool:
		var l = Globals.level_references[level_idx]
		var g = Globals.gamemode_references[mode_idx]
		return l != null and g != null and (l.is_arena and g.compatable_with_arena or l.is_atkdef and g.compatable_with_atkdef or l.is_vip and g.compatable_with_vip)

	func indexes(refs: Array) -> Array:
		return range(refs.size()).filter(func(i): return refs[i] != null)

	func _next() -> Array:
		var modes: Array = of("modes")
		var maps: Array = of("maps")
		if _order.is_empty():
			for g in indexes(Globals.gamemode_references):
				var g_name := str(Globals.gamemode_references[g].name)
				if g_name.to_upper() == "FREEPLAY" and not modes.has(g_name) or not modes.is_empty() and not modes.has(g_name):
					continue
				for l in indexes(Globals.level_references):
					if fits(l, g) and (maps.is_empty() or maps.has(str(Globals.level_references[l].name))):
						_order.append([l, g])
			if bool(of("shuffle")):
				_order.shuffle()
			var last := [map_now(), mode_now()]
			if _order.size() > 1 and [str(Globals.level_references[_order[0][0]].name), str(Globals.gamemode_references[_order[0][1]].name).to_upper()] == last:
				_order.append(_order.pop_front())
		return _order[0] if not _order.is_empty() else []

	func reorder() -> void:
		_order = []

	func load_map(level_idx: int, mode_idx: int) -> void:
		up_next = [level_idx, mode_idx]
		_loading = 0.0
		var g = gm()
		if g != null:
			g.return_to_lobby()

	func _load_step() -> void:
		var menu = Globals.main.lobby_menu
		if menu.in_level or Network.lobby_verified_members.is_empty():
			return
		if up_next.is_empty():
			if not bool(of("auto")) or _in_lobby < 6.0 or Network.lobby_verified_members.size() < 2:
				return
			up_next = _next()
			if up_next.is_empty():
				return
			_order.pop_front()
		if _loading > 0.0:
			_loading -= 1.0
			return
		if _in_lobby < 2.0 or not Network.are_all_members_confirmed():
			return
		if menu.selected_level != Globals.level_references[up_next[0]] or menu.selected_gamemode != Globals.gamemode_references[up_next[1]]:
			Network.send(0, menu, "RPC_update_lobby_settings", [up_next[0], up_next[1], Network.lobby_name])
			menu.sync_settings.call_deferred()
			return
		_loading = 30.0
		rounds = 0
		note("map", "Map", "", "%s on %s" % [mode_now().capitalize(), map_now()])
		menu._on_start_button_hold_pressed()
		up_next = []

	func teams(g) -> Array:
		return [g.get_all_player_ids(1), g.get_all_player_ids(2)]

	func can_start(g) -> String:
		var t := teams(g)
		var need := maxi(int(of("need")), 1)
		if ONE_TEAM.has(mode_now()):
			return "" if t[0].size() + t[1].size() >= (1 if mode_now() == "FREEPLAY" else maxi(need, 2)) else "Waiting for more players to pick a team."
		return "" if t[0].size() >= need and t[1].size() >= need else "Waiting for %d on each team." % need

	func _watch(g) -> void:
		var phase := int(g.current_phase)
		if phase != _phase:
			if phase == 3 and _phase == 2:
				rounds += 1
			_phase = phase
			countdown = -1.0
		if phase != 0:
			return
		if _mix != "":
			_mix_now(g)
		if not bool(of("auto")):
			return
		_said += 1.0
		if int(of("rounds")) > 0 and rounds >= int(of("rounds")):
			var n := _next()
			if not n.is_empty() and [str(Globals.level_references[n[0]].name), str(Globals.gamemode_references[n[1]].name).to_upper()] != [map_now(), mode_now()]:
				_order.pop_front()
				say("Next up: %s on %s." % [str(Globals.gamemode_references[n[1]].name).capitalize(), Globals.level_references[n[0]].name])
				load_map(n[0], n[1])
				return
			rounds = 0
		var why := can_start(g)
		if why != "":
			countdown = -1.0
			if _said >= 40.0:
				_said = 0.0
				say(why)
			return
		if countdown < 0.0:
			countdown = maxf(float(of("delay")), 3.0)
			say("The round starts in %d seconds. Pick your team!" % int(countdown))
			return
		countdown -= 1.0
		if countdown <= 0.0:
			countdown = -1.0
			g._on_start_match_button_hold_pressed()

	func step(what: String) -> String:
		var g = gm()
		if g == null:
			return "Load a map first."
		var phase := int(g.current_phase)
		match what:
			"start":
				if phase != 0:
					return "The round has already started."
				countdown = -1.0
				g._on_start_match_button_hold_pressed()
				return "Starting."
			"cancel":
				if phase != 1:
					return "There's nothing to cancel."
				g._on_cancel_button_hold_pressed()
				return "Cancelled."
			"skip":
				if not phase in [1, 2, 3]:
					return "There's nothing to skip right now."
				g._on_skip_button_hold_pressed()
				return "Skipped."
			"lobby":
				g.return_to_lobby()
				return "Back to the lobby."
		return ""

	func add_time(sec: float) -> String:
		var g = gm()
		if g == null or not int(g.current_phase) in [2, 3] or g.round_timer.is_stopped():
			return "There's no clock running."
		var left := maxf(g.round_timer.time_left + sec, 5.0)
		g.round_timer.start(left)
		for id in Network.lobby_verified_members:
			if id != Network.steam_id:
				Network.send(id, g, "RPC_start_phase", [int(g.current_phase), left, 0.0])
		note("map", "You", "", "set the clock to %d:%02d" % [int(left / 60.0), int(left) % 60])
		return "%d:%02d left." % [int(left / 60.0), int(left) % 60]

	func move(id: int, team: int) -> String:
		var g = gm()
		if g == null:
			return "Load a map first."
		if ONE_TEAM.has(mode_now()) and team == 2:
			return "Everyone is on one team in this mode."
		if int(g.current_phase) == 0:
			g.RPC_request_join_team(id, team)
			return "Moved %s." % name_of(id)
		g.set_player_stat(id, "team", team)
		Network.send(id, g, "RPC_update_joined_team", [team])
		g.update_team_member_lists()
		return "%s changes side the next time they spawn." % name_of(id)

	func mix(how: String) -> String:
		var g = gm()
		if g == null or ONE_TEAM.has(mode_now()):
			return "There aren't two teams to change right now."
		_mix = how
		if int(g.current_phase) == 0:
			_mix_now(g)
			return "Done."
		return "That happens once this round is over."

	func _mix_now(g) -> void:
		var t := teams(g)
		var all: Array = t[0] + t[1]
		var how := _mix
		_mix = ""
		if ONE_TEAM.has(mode_now()) or all.size() < 2:
			return
		if how == "swap":
			for id in all:
				g.RPC_request_join_team(id, 2 if t[0].has(id) else 1)
			say("The teams have swapped sides.")
		else:
			all.shuffle()
			for i in all.size():
				g.RPC_request_join_team(all[i], 1 if i % 2 == 0 else 2)
			say("The teams have been mixed: %d v %d." % [ceili(all.size() / 2.0), int(all.size() / 2.0)])

	func respawn(id: int) -> String:
		var g = gm()
		if g == null or not int(g.current_phase) in [2, 3]:
			return "You can do that once a round is on."
		if not int(g.get_player_stat(id, "team")) in [1, 2]:
			return "%s isn't on a team." % name_of(id)
		g.distributed_kit_player_ids.erase(id)
		var h = g.respawn_player(id)
		if h == null:
			return "That didn't work."
		_dress(g, h, id)
		note("admin", "You", "", "brought back %s" % name_of(id))
		return "%s is back in." % name_of(id)

	func _dress(g, h, id: int) -> void:
		await get_tree().create_timer(1.2).timeout
		if not is_instance_valid(h) or not h.alive or not is_instance_valid(g):
			return
		if "saved_vip_id" in g:
			if h.team == 2:
				g.equip_human(h, "handcuffs")
				g.distribute_kit(h, g.kit_list["vip_police_mid"])
			else:
				g.distribute_kit(h, g.kit_list["vip_bandit_grunt"])
		elif not g.loadouts.is_empty():
			g.equip_human(h, "knife_A" if h.team == 1 else "baton")
			if int(g.get_player_stat(id, "kit_index")) < 0:
				g.set_player_stat(id, "kit_index", randi() % g.loadouts.size())
			g.distribute_kit(h)

	func warn(id: int, why: String) -> String:
		var t := "WARNING from the host" + (": " + why if why != "" else ". Please play nicely.")
		say(t, id)
		var g = gm()
		if g != null and g.context_menu != null:
			Network.send(id, g.context_menu, "RPC_remote_add_announcement_to_queue", [t.to_upper()])
		note("admin", "You", "", "warned %s" % name_of(id) + (": " + why if why != "" else ""))
		return "Warned %s." % name_of(id)

	func remove(id: int, minutes: int, by_you := true) -> String:
		if id == Network.steam_id:
			return "That's you."
		if minutes > 0:
			out[id] = [Time.get_ticks_msec() + minutes * 60000, name_of(id)]
		note("admin", "You" if by_you else "Team kill limit", "", "kicked %s" % name_of(id) + (" for %d min" % minutes if minutes > 0 else ""))
		Network.send(0, Network, "RPC_kick", [id])
		return "Kicked %s%s." % [name_of(id), " for %d minutes" % minutes if minutes > 0 else ""]

	func ban(id: int) -> String:
		if id == Network.steam_id:
			return "That's you."
		note("admin", "You", "", "banned %s" % name_of(id))
		Network.send(0, Network, "RPC_ban", [id])
		return "Banned %s." % name_of(id)

	func unban(id: int) -> void:
		SaveSystem.settings_banned_users.erase(id)
		SaveSystem.save_settings()
		out.erase(id)

	func give(ids: Array, item: String) -> String:
		var n := 0
		for id in ids:
			var h = m.tools.body_of(id)
			if h != null:
				Globals.spawn_object(item, id, h.midsection.global_position + Vector3(0, 0.6, 0) - h.midsection.global_transform.basis.z * 0.5)
				n += 1
		if n == 0:
			return "Nobody there is alive right now."
		if not Globals.achievements_disabled:
			Globals.disable_achievements()
		note("admin", "You", "", "gave %s to %s" % [item.replace("_", " "), name_of(ids[0]) if ids.size() == 1 else "%d players" % n])
		return "Handed over." if n == 1 else "Given to %d players." % n

	func lobby_name(t: String) -> void:
		Network.set_lobby_name(t)
		var menu = Globals.main.lobby_menu
		menu.lobby_name_lineedit.text = t

	func lobby_limit(n: int) -> void:
		Network.lobby_member_limit = clampi(n, 2, 64)
		Steam.setLobbyMemberLimit(Network.lobby_id, Network.lobby_member_limit)

	func lobby_type(kind: int) -> void:
		Network.lobby_type = kind as Steam.LobbyType
		Steam.setLobbyType(Network.lobby_id, kind)

	func lobby_password(t: String) -> void:
		Network.lobby_password = t
		Steam.setLobbyData(Network.lobby_id, "password_protected", str(t != ""))

class LobbyPage extends AdminPage:
	var tiles: HBoxContainer
	var state: Label
	var starts: Button
	var strip: HBoxContainer

	func build() -> void:
		tiles = HBoxContainer.new()
		add_child(tiles)
		var a := Ui.panel("This round", self)
		state = Ui.para("", "text")
		a.add_child(state)
		strip = Ui.row([])
		a.add_child(strip)
		starts = button("Start the round", func(): done(m.host.step("start")), "go", "Skips the wait for anyone who hasn't picked a team.")
		for b in [starts, button("Cancel the start", func(): done(m.host.step("cancel"))), button("Skip this part", func(): w.ask("Skip this part?", Ui.para("Setup goes straight to the round. A round that's on ends as if time ran out.", "text"), "Skip", func(): done(m.host.step("skip"))), "", "Setup goes to the round. A round ends as if time ran out."),
			button("+2 min", func(): done(m.host.add_time(120.0))), button("-1 min", func(): done(m.host.add_time(-60.0))), Ui.gap(),
			button("Back to the lobby", func(): w.ask("Leave this map?", Ui.para("Everyone goes back to the lobby screen.", "text"), "Leave", func(): done(m.host.step("lobby")), "red"), "red")]:
			strip.add_child(b)
		var p := Ui.panel("Your lobby", self)
		var called := field("Lobby name", 0, Network.lobby_name)
		called.max_length = 60
		var most := field("", 60, str(Network.lobby_member_limit))
		p.add_child(Ui.row([label("Name"), called, button("Save", func():
			if called.text.strip_edges() != "":
				m.host.lobby_name(called.text.strip_edges())
				remember()
				w.toast("Saved."))]))
		p.add_child(Ui.row([label("Most players"), most, button("Save", func():
			if most.text.is_valid_int():
				m.host.lobby_limit(int(most.text))
				most.text = str(Network.lobby_member_limit)
				remember()
				w.toast("Up to %d players." % Network.lobby_member_limit)), Ui.wide(Ui.para("The game is built for 8. More than that marks the lobby as modded in the list, and big lobbies are slower for everyone."))]))
		p.add_child(Ui.row([label("Who can join"), choice(["Invited only", "Friends", "Anyone"], clampi(int(Network.lobby_type), 0, 2), func(i):
			m.host.lobby_type(i)
			remember(), 150), Ui.gap()]))
		var word := field("No password", 200, Network.lobby_password)
		p.add_child(Ui.row([label("Password"), word, button("Set", func():
			m.host.lobby_password(word.text.strip_edges())
			w.toast("Password set." if word.text.strip_edges() != "" else "No password now.")), Ui.gap()]))
		p.add_child(check("Use this name, size and who can join next time too", bool(m.host.of("keep")), func(v):
			m.host.put("keep", v)
			remember()))
		var q := Ui.panel("Good to know", self)
		q.add_child(Ui.para("Everything here works in any lobby you host, and nobody else needs a mod. While you're alive in a round, these tools don't show you who has died."))
		tick()

	func label(t: String) -> Label:
		var l := Ui.text(t)
		l.custom_minimum_size.x = 110
		return l

	func remember() -> void:
		if bool(m.host.of("keep")):
			m.host.put("name", Network.lobby_name)
			m.host.put("limit", Network.lobby_member_limit)
			m.host.put("type", int(Network.lobby_type))

	func done(t: String) -> void:
		w.toast(t)
		tick.call_deferred()

	func _process(d: float) -> void:
		wait -= d
		if wait <= 0.0:
			wait = 1.0
			tick()

	func tick() -> void:
		if not m.hosting():
			return
		var g = m.host.gm()
		clear(tiles)
		tiles.add_child(Ui.tile("Players", "%d of %d" % [Network.lobby_verified_members.size(), Network.lobby_member_limit]))
		if g != null:
			var t: Array = m.host.teams(g)
			tiles.add_child(Ui.tile("Teams", "%d v %d" % [t[0].size(), t[1].size()]))
		tiles.add_child(Ui.tile("Playing", "%s, %s" % [m.host.mode_now().capitalize(), m.host.map_now()] if g != null else "In the lobby"))
		tiles.add_child(Ui.tile("Your speed", "%d fps" % Engine.get_frames_per_second()))
		if g == null:
			state.text = "Pick a map under Maps and rounds, or in the game's own lobby screen."
		else:
			var left := int(g.round_timer.time_left) if not g.round_timer.paused and not g.round_timer.is_stopped() else 0
			var phase := int(g.current_phase)
			state.text = m.host.PHASES[phase] + (", %d:%02d left" % [int(left / 60.0), left % 60] if left > 0 else "") + (". Round %d on this map." % (m.host.rounds + (1 if phase < 3 else 0)))
			if m.host.countdown > 0.0:
				state.text += " Starts by itself in %d seconds." % int(m.host.countdown)
		for b in strip.get_children():
			if b is Button:
				b.disabled = g == null

class MinePage extends AdminPage:
	var head: Label
	var about: Label

	func build() -> void:
		var two := HBoxContainer.new()
		two.add_theme_constant_override("separation", 10)
		add_child(Ui.tall(two))
		var left := VBoxContainer.new()
		left.custom_minimum_size.x = 290
		two.add_child(left)
		list_into(Ui.panel("Players", left, true))
		var right := Ui.wide(VBoxContainer.new())
		right.add_theme_constant_override("separation", 10)
		two.add_child(right)
		head = Ui.text("Pick a player", 18, null, true)
		about = Ui.para("")
		right.add_child(Ui.stack([head, about], 0))
		var a := Ui.panel("Keep order", right)
		var why := field("Reason (optional)")
		var mins := field("", 60, "10")
		a.add_child(Ui.row([Ui.text("Reason"), why, button("Warn", func(): go(func(id): return m.host.warn(id, why.text.strip_edges())), "", "They see it in chat and across the top of their screen.")]))
		a.add_child(Ui.row([button("Kick", func(): sure("Kick %s?", "They can come straight back.", "Kick", func(id): return m.host.remove(id, 0)), "red"),
			button("Kick for", func(): sure("Kick %s for a while?", "They can't come back until the time is up, or until you close this lobby.", "Kick", func(id): return m.host.remove(id, clampi(int(mins.text), 1, 10000))), "red"), mins, Ui.text("min"), Ui.gap(),
			button("Ban for good", func(): sure("Ban %s?", "They can't join any lobby you host until you unban them. The Bans page has the list.", "Ban", func(id): return m.host.ban(id)), "red")]))
		var t := Ui.panel("Team and round", right)
		var g := GridContainer.new()
		g.columns = 4
		for x in [["To Zelenomash", func(id): return m.host.move(id, 1), "During a round it takes effect the next time they spawn."], ["To SMOG", func(id): return m.host.move(id, 2), "During a round it takes effect the next time they spawn."], ["To watching", func(id): return m.host.move(id, 0), ""], ["Bring back", func(id): return m.host.respawn(id), "Puts them in the round again with full health and a kit, even if they're alive."],
			["Slay", func(id): return m.tools.act("slay", id), "They die on the spot."], ["Disarm", func(id): return m.tools.act("disarm", id), "Drops what they're holding."], ["Freeze", func(id): return m.tools.act("freeze", id), "Stops them on the spot until you unfreeze them."], ["Unfreeze", func(id): return m.tools.act("unfreeze", id), ""],
			["Bring to me", func(id): return m.tools.act("bring", id), "You need to be alive."], ["Go to them", func(id): return m.tools.act("goto", id), "You need to be alive."], ["Steam profile", func(id):
				Steam.activateGameOverlayToUser("steamid", id)
				return "Opening it in the Steam overlay.", ""], ["Mute for me", func(id):
				m.voices.mute(id, not m.voices.muted(id))
				return ("Muted %s. Only for you." if m.voices.muted(id) else "Unmuted %s.") % who_name, "Press again to unmute. Only changes what you hear."]]:
			var b := button(x[0], go.bind(x[1]), "", x[2])
			b.custom_minimum_size.y = 36
			g.add_child(Ui.wide(b))
		t.add_child(g)

	func go(what: Callable) -> void:
		if need():
			w.toast(str(what.call(int(who))))
			picked()

	func sure(title: String, body: String, yes: String, what: Callable) -> void:
		if need():
			w.ask(title % who_name, Ui.para(body, "text"), yes, func(): w.toast(str(what.call(int(who)))), "red")

	func picked() -> void:
		head.text = who_name
		var id := int(who)
		var bits := PackedStringArray()
		if m.host.since.has(id):
			bits.append("Here for %d min" % int((Time.get_ticks_msec() - int(m.host.since[id])) / 60000.0))
		if int(m.host.strikes.get(id, 0)) > 0:
			bits.append("%d team kill%s" % [m.host.strikes[id], "" if int(m.host.strikes[id]) == 1 else "s"])
		if id == Network.steam_id:
			bits.append("That's you")
		about.text = ". ".join(bits)

class RoundsPage extends AdminPage:
	var modes: Drop
	var maps: Drop
	var fit: Array = []
	var mode_ids: Array = []
	var sizes := {}
	var opts: HFlowContainer

	func build() -> void:
		var a := Ui.panel("Play this", self)
		mode_ids = m.host.indexes(Globals.gamemode_references)
		var menu = Globals.main.lobby_menu
		var now: int = mode_ids.find(Globals.gamemode_references.find(menu.selected_gamemode))
		maps = choice([], -1, func(_i): pass, 200)
		modes = choice(mode_ids.map(func(i): return Globals.gamemode_references[i].name), maxi(now, 0), func(_i): list_maps(), 200)
		a.add_child(Ui.row([Ui.text("Mode"), modes, Ui.text("Map"), maps, button("Load it", func():
			if maps.selected >= 0:
				m.host.load_map(fit[maps.selected], mode_ids[modes.selected])
				w.toast("Loading %s." % maps.get_item_text(maps.selected)), "go"), Ui.gap()]))
		a.add_child(Ui.para("Ends the match that's on. Only maps this mode works on are listed."))
		list_maps()
		var r := Ui.panel("Round settings", self)
		for x in [["Round length", "round_length_spinbox", "sec"], ["Starting money", "starting_cash_spinbox", "P"], ["Money needed to win the match", "target_profits_spinbox", "P"]]:
			var f := field("", 90, str(int(menu.get(x[1]).value)))
			var l := Ui.text(x[0])
			l.custom_minimum_size.x = 210
			sizes[x[1]] = f
			r.add_child(Ui.row([l, f, Ui.text(x[2]), Ui.gap()]))
		opts = HFlowContainer.new()
		r.add_child(opts)
		r.add_child(Ui.row([button("Use from the next map", save, "main"), Ui.wide(Ui.para("Changing the mode puts these back to that mode's own, so load the mode first."))]))
		_options()
		var t := Ui.panel("Teams", self)
		t.add_child(Ui.row([button("Mix the teams", func(): w.toast(m.host.mix("mix")), "", "Random and even. During a round it waits until it's over."), button("Swap sides", func(): w.toast(m.host.mix("swap")), "", "Everyone goes to the other team. During a round it waits until it's over."), Ui.gap()]))

	func list_maps() -> void:
		fit = m.host.indexes(Globals.level_references).filter(func(l): return m.host.fits(l, mode_ids[modes.selected]))
		maps.clear()
		for l in fit:
			maps.add_item(str(Globals.level_references[l].name))
			if Globals.level_references[l] == Globals.main.lobby_menu.selected_level:
				maps.select(maps.item_count - 1)

	func _options() -> void:
		clear(opts)
		for node in Globals.main.lobby_menu.lobby_settings_vbox.get_children():
			if node.has_meta("other_setting"):
				opts.add_child(check(node.text, node.button_pressed, func(v):
					if is_instance_valid(node):
						node.button_pressed = v
						Globals.main.lobby_menu.sync_settings()))

	func save() -> void:
		var menu = Globals.main.lobby_menu
		for k in sizes:
			if sizes[k].text.is_valid_int():
				menu.get(k).value = int(sizes[k].text)
			sizes[k].text = str(int(menu.get(k).value))
		menu.sync_settings()
		w.toast("Saved for the next map.")

	func _process(_d: float) -> void:
		pass

class RunPage extends AdminPage:
	var state: Label

	func build() -> void:
		var inside := VBoxContainer.new()
		inside.add_theme_constant_override("separation", 10)
		inside.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add_child(Ui.tall(Ui.scroll(inside)))
		var a := Ui.panel("Let it run itself", inside)
		a.add_child(check("Start rounds and change maps for me", bool(m.host.of("auto")), func(v):
			m.host.put("auto", v)
			tick()))
		state = Ui.para("", "text")
		a.add_child(state)
		a.add_child(slider("Players on each team", 1, 8, 1, int(m.host.of("need")), func(v): return "At least %d" % int(v), func(v): m.host.put("need", int(v)), "A round doesn't start with fewer."))
		a.add_child(slider("Countdown", 5, 90, 5, int(m.host.of("delay")), func(v): return "%d sec" % int(v), func(v): m.host.put("delay", int(v)), "Time to pick a team once there are enough players."))
		a.add_child(slider("Rounds per map", 0, 15, 1, int(m.host.of("rounds")), func(v): return "%d" % int(v) if v > 0 else "Stay", func(v): m.host.put("rounds", int(v)), "Stay keeps the map until the match is won."))
		a.add_child(check("Shuffle the order", bool(m.host.of("shuffle")), func(v):
			m.host.put("shuffle", v)
			m.host.reorder()
			tick()))
		_ticks(a, "Modes", "modes", Globals.gamemode_references)
		_ticks(a, "Maps", "maps", Globals.level_references)
		var b := Ui.panel("Keep it friendly", inside)
		b.add_child(slider("Team kills allowed", 0, 6, 1, int(m.host.of("tk_limit")), func(v): return "Any" if v <= 0 else "Out at %d" % int(v), func(v): m.host.put("tk_limit", int(v)), "They're warned each time, then kicked for 10 minutes. Counts for as long as the lobby is open."))
		var hello := field("Welcome message for new players. {name} becomes their name", 0, str(m.host.of("welcome")))
		hello.text_changed.connect(func(t): m.host.put("welcome", t.strip_edges()))
		b.add_child(hello)
		var again := field("Message to repeat in chat", 0, str(m.host.of("repeat")))
		again.text_changed.connect(func(t): m.host.put("repeat", t.strip_edges()))
		b.add_child(again)
		b.add_child(slider("Repeat it every", 1, 60, 1, int(m.host.of("repeat_min")), func(v): return "%d min" % int(v), func(v): m.host.put("repeat_min", int(v))))
		tick()

	func _ticks(into: Control, title: String, key: String, refs: Array) -> void:
		into.add_child(Ui.text(title, 13, null, true))
		var f := HFlowContainer.new()
		for i in m.host.indexes(refs):
			var n := str(refs[i].name)
			f.add_child(check(n.capitalize(), (m.host.of(key) as Array).has(n), func(v):
				var now: Array = (m.host.of(key) as Array).duplicate()
				now.erase(n)
				if v:
					now.append(n)
				m.host.put(key, now)
				m.host.reorder()
				tick()))
		into.add_child(f)

	func _process(d: float) -> void:
		wait -= d
		if wait <= 0.0:
			wait = 1.0
			tick()

	func tick() -> void:
		if not m.hosting() or not is_instance_valid(state):
			return
		var n: Array = m.host.up_next if not m.host.up_next.is_empty() else m.host._next()
		var t := "Nothing ticked under Modes or Maps means all of them, apart from Freeplay. "
		if n.is_empty():
			t = "None of those maps work with those modes. Tick more of either."
		elif bool(m.host.of("auto")):
			t += "Next: %s on %s." % [str(Globals.gamemode_references[n[1]].name).capitalize(), Globals.level_references[n[0]].name]
		state.text = t

class GivePage extends AdminPage:
	var grid: HFlowContainer
	var made := {}

	func build() -> void:
		var two := HBoxContainer.new()
		two.add_theme_constant_override("separation", 10)
		add_child(Ui.tall(two))
		var left := VBoxContainer.new()
		left.custom_minimum_size.x = 290
		two.add_child(left)
		var p := Ui.panel("Who gets it", left, true)
		var quick: Array = []
		for x in [["Everyone", "all"], ["Zelenomash", "1"], ["SMOG", "2"]]:
			quick.append(Ui.wide(button(x[0], func():
				who = x[1]
				who_name = x[0]
				w.toast("%s gets the next thing you pick." % x[0])
				fill())))
		p.add_child(Ui.row(quick, 4))
		list_into(p)
		var right := Ui.wide(VBoxContainer.new())
		two.add_child(right)
		var find := field("Search: rifle, medkit, plank...")
		var r := Ui.panel("Pick something", right, true, null)
		r.add_child(find)
		grid = HFlowContainer.new()
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(Ui.scroll(grid))
		for id in items():
			var b := button(str(id).replace("_", " "), give.bind(id))
			b.icon = Globals.get_item_inventory_icon(id)
			b.expand_icon = true
			b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.custom_minimum_size = Vector2(136, 84)
			b.clip_text = true
			made[id] = b
			grid.add_child(b)
		find.text_changed.connect(func(t):
			for id in made:
				made[id].visible = t.strip_edges() == "" or str(id).replace("_", " ").containsn(t.strip_edges()))
		r.add_child(Ui.para("Giving anything turns achievements off for everyone until the next map, as the game's own spawn menu does."))

	func items() -> Array:
		return Globals.object_list.keys().filter(func(k): return k != "box" and ResourceLoader.exists("res://assets/textures/item/inventory_icons/icon_%s_0.png" % k))

	func give(id: String) -> void:
		if not need():
			return
		var ids: Array = [int(who)] if not who in ["all", "1", "2"] else []
		if ids.is_empty():
			var g = m.host.gm()
			if g != null:
				ids = g.get_all_player_ids(1) + g.get_all_player_ids(2) if who == "all" else g.get_all_player_ids(int(who))
		w.toast(m.host.give(ids, id) if not ids.is_empty() else "Nobody is on a team yet.")

class BansPage extends AdminPage:
	var list: VBoxContainer

	func build() -> void:
		var p := Ui.panel("Can't join your lobbies", self, true)
		p.add_child(Ui.para("The same list as the game's own, so bans made in the pause menu are here too."))
		list = VBoxContainer.new()
		p.add_child(Ui.scroll(list))
		fill()

	func fill() -> void:
		clear(list)
		var bans: Dictionary = SaveSystem.settings_banned_users
		for id in m.host.out:
			var left := ceili((int(m.host.out[id][0]) - Time.get_ticks_msec()) / 60000.0)
			list.add_child(Ui.row([Ui.wide(Ui.text(str(m.host.out[id][1]), 13, null, true)), Ui.text("back in %d min" % left, 12, "muted"), button("Let them in", func():
				m.host.out.erase(id)
				fill())]))
		for id in bans:
			list.add_child(Ui.row([Ui.wide(Ui.text(str(bans[id]), 13, null, true)), Ui.text(str(id), 12, "muted"), button("Unban", func():
				m.host.unban(id)
				w.toast("They can join again.")
				fill())]))
		if bans.is_empty() and m.host.out.is_empty():
			list.add_child(Ui.para("Nobody is banned."))

class HostLogPage extends AdminPage:
	const KINDS := [["all", "Everything"], ["kill", "Kills"], ["tk", "Team kills"], ["chat", "Chat"], ["join", "Joins"], ["admin", "What you did"]]
	var kind := "all"
	var strip: HFlowContainer
	var list: VBoxContainer
	var shown := ""

	func build() -> void:
		strip = HFlowContainer.new()
		add_child(strip)
		var p := Ui.panel("Newest first", self, true)
		list = VBoxContainer.new()
		list.add_theme_constant_override("separation", 1)
		p.add_child(Ui.scroll(list))
		pick("all")

	func pick(k: String) -> void:
		kind = k
		clear(strip)
		for x in KINDS:
			strip.add_child(button(x[1], pick.bind(x[0]), "main" if x[0] == k else ""))
		shown = ""
		tick()

	func _process(d: float) -> void:
		wait -= d
		if wait <= 0.0:
			wait = 1.0
			tick()

	func tick() -> void:
		var quiet: bool = m.host.playing()
		var now := "%s %d %s" % [kind, m.host.log.size(), quiet]
		if now == shown:
			return
		shown = now
		clear(list)
		if quiet and kind in ["all", "kill", "tk"]:
			list.add_child(Ui.para("Kills are hidden while you're alive in the round."))
		var all: Array = m.host.log.filter(func(e): return (kind == "all" or e.k == kind) and not (quiet and e.k in ["kill", "tk"]))
		all.reverse()
		if all.is_empty():
			list.add_child(Ui.para("Nothing yet."))
		for e in all.slice(0, 120):
			list.add_child(LogPage.line(m, e))

class Wild extends Node:
	const FFA := ["ARENA", "UNDERCOVER", "FREEPLAY"]
	const HEALTH := 2500.0
	const KEEP := 85.0
	const PUSH := 5.0
	const THROW := 3.0
	const MOST_GUARDS := 8
	const WHAT := {"follow": "follow", "hunt": "hunt the other team", "stay": "hold where they are"}
	var monsters := {}
	var guards: Array = []
	var orders := {}
	var _lobby := 0
	var _level = null
	var _phase := -1
	var _map := RID()
	var _region := RID()
	var _mesh: NavigationMesh = null
	var _baking := false
	var _seen_by := {}
	var _tick := 0.0

	func _exit_tree() -> void:
		_drop_map()

	func _gm():
		var level = Globals.get_level() if Globals.main != null else null
		return level.gamemode if level != null and is_instance_valid(level.gamemode) and Globals.main.lobby_menu.in_level else null

	func _body(id: int):
		var h = Globals.get_human_by_id(id)
		return h if h != null and is_instance_valid(h) and h.alive else null

	func _who(id: int) -> String:
		return Steam.getFriendPersonaName(id)

	func _tell(id: int, t: String) -> void:
		if Globals.get_player_by_id(id) != null:
			Globals.send_system_message(id, t)

	func _no_achievements() -> void:
		if not Globals.achievements_disabled:
			Globals.disable_achievements()

	func _ffa() -> bool:
		var mode = Globals.main.lobby_menu.selected_gamemode
		return mode != null and FFA.has(str(mode.name).to_upper())

	func _clear() -> void:
		monsters.clear()
		guards.clear()
		orders.clear()
		_seen_by.clear()
		_drop_map()

	func _physics_process(delta: float) -> void:
		if monsters.is_empty() and guards.is_empty() and not _map.is_valid():
			return
		if Globals.main == null or not Network.is_host or Network.lobby_id == 0 or _lobby != Network.lobby_id:
			_clear()
			return
		var g = _gm()
		if g == null or _level != Globals.get_level():
			_clear()
			return
		var phase := int(g.current_phase)
		if phase != _phase:
			var was := _phase
			_phase = phase
			if not phase in [2, 3]:
				if phase < 2:
					for x in guards.duplicate():
						_dismiss(x)
					monsters.clear()
			elif was == 2 and not guards.is_empty():
				_bake()
		_tick += delta
		var beat := _tick >= 0.1
		if beat:
			_tick = 0.0
			_monsters()
		for id in monsters:
			var body = _body(id)
			if body != null and body == monsters[id].body:
				_top_up(id, body, monsters[id], delta)
		for x in guards.duplicate():
			_guard(x, delta)

	func _start(needs_round := true) -> String:
		if not Network.is_host or Network.lobby_id == 0:
			return "Only the host can do that."
		var g = _gm()
		if g == null:
			return "Load a map first."
		if needs_round and not int(g.current_phase) in [2, 3]:
			return "Wait for the round to start."
		if _lobby != Network.lobby_id or _level != Globals.get_level():
			_clear()
			_lobby = Network.lobby_id
			_level = Globals.get_level()
			_phase = int(g.current_phase)
		return ""

	func is_monster(id: int) -> bool:
		return monsters.has(id)

	func monster(id: int, on := true) -> String:
		var no := _start()
		if no != "":
			return no
		var h = _body(id)
		if not on:
			if not monsters.has(id):
				return "%s isn't a monster." % _who(id)
			monsters.erase(id)
			if h != null and h.authority:
				h.head.sever_resistance = 12.0
			_tell(id, "You're back to normal.")
			return "%s is back to normal. The mask stays on until their next life." % _who(id)
		if h == null:
			return "%s isn't alive right now." % _who(id)
		if monsters.has(id):
			return "%s is already a monster." % _who(id)
		_no_achievements()
		monsters[id] = {"left": HEALTH, "body": h, "trail": [], "held": {}, "warned": false}
		if not h.has_gasmask:
			Network.send(0, h, "RPC_equip_gasmask")
		Network.send(0, h, "RPC_disarm")
		_shield(h)
		_tell(id, "You're a monster! Kick or punch people to send them flying. Hold left click with empty hands to grab, look where you want it and let go to throw.")
		return "%s is a monster now." % _who(id)

	func _shield(h) -> void:
		if h.authority:
			h.head.sever_resistance = 9999999.0
		Network.send(0, h.head, "RPC_take_damage", [-60.0, HumanBone.DAMAGETYPE.GAS, "", 1])
		Network.send(0, h.head, "RPC_take_damage", [-20.0, HumanBone.DAMAGETYPE.BRUISE, "", 1])

	func _monsters() -> void:
		for id in monsters.keys():
			var x: Dictionary = monsters[id]
			var h = _body(id)
			if h == null or h != x.body:
				monsters.erase(id)
				continue
			_push(h, x)
			_throw(id, h, x)
		if monsters.is_empty():
			_seen_by.clear()
			return
		for o in Globals.get_all_humans():
			if not is_instance_valid(o):
				continue
			var n: int = o.death_contributors.size()
			var was: int = _seen_by.get(o.get_instance_id(), n)
			_seen_by[o.get_instance_id()] = n
			if n > was:
				var by: int = o.death_contributors[-1]
				if monsters.has(by) and by != o.id:
					_smash(by, o)

	func _top_up(id: int, h, x: Dictionary, delta: float) -> void:
		x.wait = float(x.get("wait", 0.0)) - delta
		if h.protected or x.wait > 0.0 and (h.blood >= KEEP or not h.authority):
			return
		if x.left <= 0.0:
			if not x.warned:
				x.warned = true
				_tell(id, "You're nearly finished: the next hits will hurt like anyone else's.")
			return
		var hurt: float = 100.0 - float(h.blood)
		var hit: bool = hurt > 1.0 or h.head.skin_health < 1.0
		if not hit and x.get("calm", 0.0) < 2.0:
			x.calm = float(x.get("calm", 0.0)) + delta
			return
		x.calm = 0.0
		x.wait = 0.3 if h.blood >= KEEP else 0.15
		_shield(h)
		if h.blood < KEEP:
			var give := minf(hurt, x.left)
			x.left -= give
			var part = h.midsection
			var each: float = part.blood_multiplier / part.damage_resistance * 0.4 * (0.5 if h.is_vip else 1.0)
			Network.send(0, part, "RPC_take_damage", [-give / maxf(each, 0.01), HumanBone.DAMAGETYPE.BRUISE, "", 2])
		if h.authority:
			h.consciousness = maxf(h.consciousness, 0.9)

	func _push(h, x: Dictionary) -> void:
		x.trail.append(h.hips.global_position)
		if x.trail.size() > 6:
			x.trail.pop_front()
		if x.trail.size() < 4:
			return
		var v: Vector3 = (x.trail[-1] - x.trail[0]) / (0.1 * (x.trail.size() - 1))
		v.y = 0.0
		if h.is_ragdoll or h.is_stunned or v.length() < 1.6 or v.length() > 7.0:
			return
		Network.send(h.id, h, "RPC_apply_velocity", [v.normalized() * PUSH])

	func _look(h) -> Vector3:
		return h.eyespoint.global_transform.basis.z.normalized()

	func _smash(id: int, o) -> void:
		var h = _body(id)
		if h == null or h.hips.global_position.distance_to(o.hips.global_position) > 3.5:
			return
		if h.armR_manager.attached_item is Weapon or h.armL_manager.attached_item is Weapon:
			return
		var way: Vector3 = _look(h)
		way.y = 0.0
		_launch(o, way.normalized() * 11.0 + Vector3.UP * 6.0)
		if o.alive:
			var p = Globals.get_player_by_id(id)
			Network.send(0, o.midsection, "RPC_take_damage", [14.0, HumanBone.DAMAGETYPE.BRUISE, str(p.get_path()) if p != null else "", 2])
			_seen_by[o.get_instance_id()] = o.death_contributors.size()

	func _launch(o, v: Vector3) -> void:
		if o.alive:
			Network.send(0, o, "RPC_toggle_ragdoll", [true])
			Network.send(0, o, "RPC_stun", [1.2])
		Network.send(0, o, "RPC_apply_velocity", [v * THROW])

	func _throw(id: int, h, x: Dictionary) -> void:
		for side in ["L", "R"]:
			var now = h.get("grabbed_object_" + side)
			var had = x.held.get(side)
			if is_instance_valid(now) and (now is HumanBone or now is PhysicsObject):
				if had == null or had.thing != now:
					x.held[side] = {"thing": now, "t": 0.0}
				else:
					had.t += 0.1
				if now is HumanBone and now.human.alive and Engine.get_physics_frames() % 3 == 0:
					Network.send(0, now.human, "RPC_stun", [0.6])
				continue
			if had == null:
				continue
			x.held.erase(side)
			var thing = had.thing
			if had.t < 0.2 or not is_instance_valid(thing) or thing.global_position.distance_to(h.hips.global_position) > 3.5:
				continue
			if x.held.values().any(func(e): return is_instance_valid(e.thing) and (e.thing == thing or thing is HumanBone and e.thing is HumanBone and e.thing.human == thing.human)):
				continue
			var way: Vector3 = _look(h)
			var v := way * 15.0 + Vector3.UP * 4.0
			if thing is HumanBone:
				if thing.human == h:
					continue
				_launch(thing.human, v)
				if thing.human.alive:
					var p = Globals.get_player_by_id(id)
					Network.send(0, thing, "RPC_take_damage", [8.0, HumanBone.DAMAGETYPE.BRUISE, str(p.get_path()) if p != null else "", 2])
					_seen_by[thing.human.get_instance_id()] = thing.human.death_contributors.size()
			elif thing.id != "door_body":
				Network.send(0, thing, "RPC_remote_apply_impulse", [v * thing.mass * 0.9, Vector3.ZERO])

	func rocket(id: int) -> String:
		var no := _start(false)
		if no != "":
			return no
		var h = _body(id)
		if h == null:
			return "%s isn't alive right now." % _who(id)
		_no_achievements()
		var way: Vector3 = _look(h)
		way.y = 0.0
		Globals.spawn_object("rpg", id, h.midsection.global_position + way.normalized() * 0.9 + Vector3.UP * 0.3)
		return "One rocket launcher, in front of %s." % ("you" if id == Network.steam_id else _who(id))

	func guards_of(id: int) -> Array:
		return guards.filter(func(x): return x.owner == id)

	func order(id: int, what: String) -> String:
		if not WHAT.has(what):
			return "They can follow, hunt or stay."
		orders[id] = what
		for x in guards_of(id):
			x.do = what
			x.post = x.h.hips.global_position if is_instance_valid(x.h) else Vector3.ZERO
			x.path = PackedVector3Array()
		return "Your bodyguards %s." % WHAT[what] if not guards_of(id).is_empty() else "You have no bodyguards yet. The next ones will %s." % WHAT[what]

	func send_away(id: int) -> String:
		var mine := guards_of(id)
		for x in mine:
			_dismiss(x)
		return "%d bodyguard%s sent home." % [mine.size(), "" if mine.size() == 1 else "s"]

	func hire(id: int, n := 1) -> String:
		var no := _start()
		if no != "":
			return no
		var h = _body(id)
		if h == null:
			return "You need to be alive for that." if id == Network.steam_id else "%s isn't alive right now." % _who(id)
		n = clampi(n, 0, MOST_GUARDS - guards.size())
		if n == 0:
			return "There can be %d bodyguards at a time." % MOST_GUARDS
		_no_achievements()
		if not _map.is_valid():
			_bake()
		for i in n:
			_spawn(id, h, i, n)
		return "%d bodyguard%s on your side." % [n, "" if n == 1 else "s"]

	func _spawn(id: int, owner, i: int, n: int) -> void:
		var h = Globals.spawn_human(0, owner.team)
		if h == null:
			return
		h.enable_brainless = true
		Network.send(0, h, "RPC_setup", [false, false, false, false, true])
		var spot := _free_spot(owner, i, n)
		Network.send(0, h, "RPC_teleport_to", [spot, owner.rotation_core.global_rotation])
		var x := {"h": h, "gun": null, "mag": null, "owner": id, "do": orders.get(id, "follow"), "post": spot, "path": PackedVector3Array(), "goal": Vector3.INF,
			"repath": randf_range(0.0, 0.4), "look": randf_range(0.0, 0.3), "foe": null, "sees": false, "aimed": 0.0, "shot": 0.0, "reload": 0.0, "stuck": 0.0, "last": spot, "slot": i}
		guards.append(x)
		get_tree().create_timer(0.8).timeout.connect(func():
			if is_instance_valid(h) and h.alive and guards.has(x):
				_arm(x))

	func _free_spot(owner, i: int, n: int) -> Vector3:
		var at: Vector3 = owner.midsection.global_position
		var space = owner.get_world_3d().direct_space_state
		var best := at
		for k in 12:
			var way: Vector3 = Vector3(0, 0, 1).rotated(Vector3.UP, TAU * (float(i) / maxi(n, 1) + k / 12.0))
			var q := PhysicsRayQueryParameters3D.create(at, at + way * 1.7, 1)
			if space.intersect_ray(q).is_empty():
				return at + way * 1.3
			best = at
		return best

	func _arm(x: Dictionary) -> void:
		var h = x.h
		var gun = Globals.spawn_object("tt", h.id, h.armR_manager.hand.global_position)
		if gun == null:
			return
		x.gun = gun
		Network.send(0, gun, "RPC_attach", [h.armR_manager.hand.get_path(), h.armR_manager.get_path()])
		_load(x)

	func _load(x: Dictionary) -> void:
		if not is_instance_valid(x.gun):
			return
		if is_instance_valid(x.mag):
			_drop(x.mag, 4.0)
		var mag = Globals.spawn_object("magazine_tt", x.h.id, x.gun.magazine_point.global_position)
		x.mag = mag
		x.rounds = 8
		if mag != null:
			Network.send(0, mag, "RPC_attach", [x.gun.magazine_point.get_path(), x.gun.get_path()])
			Network.send(0, x.gun.weapon_mag_in, "RPC_play_networked", [])

	func _drop(thing, after: float) -> void:
		if not is_instance_valid(thing):
			return
		Network.send(0, thing, "RPC_detach", [])
		var ref := weakref(thing)
		get_tree().create_timer(after, true, false, true).timeout.connect(func():
			var item = ref.get_ref()
			if is_instance_valid(item) and item.is_inside_tree() and not item.is_attached:
				Globals.remove_object(item))

	func _dismiss(x: Dictionary) -> void:
		guards.erase(x)
		_drop(x.mag, 0.5)
		_drop(x.gun, 0.5)
		var h = x.h
		if not is_instance_valid(h):
			return
		h.input_dir = Vector3.ZERO
		var ref := weakref(h)
		get_tree().create_timer(0.3, true, false, true).timeout.connect(func():
			var gone = ref.get_ref()
			if is_instance_valid(gone) and gone.is_inside_tree():
				Globals.remove_human(gone))

	func _guard(x: Dictionary, delta: float) -> void:
		var h = x.h
		if not is_instance_valid(h):
			guards.erase(x)
			return
		if not h.alive:
			guards.erase(x)
			return
		if not Network.lobby_verified_members.has(x.owner):
			_dismiss(x)
			return
		var owner = _body(x.owner)
		x.look -= delta
		if x.look <= 0.0:
			x.look = 0.25
			if not _ffa() and not Globals.get_all_humans().any(func(o): return o.alive and o.team == h.team and o.player != null) or _ffa() and owner == null:
				Network.send(0, h, "RPC_kill")
				return
			_watch(x, owner)
		if h.is_ragdoll or h.is_stunned:
			h.input_dir = Vector3.ZERO
			x.down = float(x.get("down", 0.0)) + delta
			if x.down > 6.0 and h.consciousness > 0.3:
				_set_down(x, h.hips.global_position)
			return
		x.down = 0.0
		_aim(x, owner, delta)
		_walk(x, owner, delta)

	func _foe(h, o, owner_id: int) -> bool:
		if o == h or not is_instance_valid(o) or not o.alive or o.is_arrested or o.is_hostage or o.id == owner_id or o.protected:
			return false
		if guards.any(func(y): return y.h == o and y.owner == owner_id):
			return false
		return true if _ffa() else o.team != h.team and o.team in [1, 2]

	func _watch(x: Dictionary, owner) -> void:
		var h = x.h
		var seen = null
		var near = null
		var d1 := 45.0
		var d2 := INF
		for o in Globals.get_all_humans():
			if not _foe(h, o, x.owner):
				continue
			var d: float = o.hips.global_position.distance_to(h.hips.global_position)
			if d < d2:
				d2 = d
				near = o
			if d < d1 and _clear_shot(h, o):
				d1 = d
				seen = o
		if seen != null and seen != x.foe:
			x.aimed = 0.0
		x.sees = seen != null
		x.foe = seen if seen != null else near

	func _clear_shot(h, o) -> bool:
		var space = h.get_world_3d().direct_space_state
		var from: Vector3 = h.eyespoint.global_position
		var skip: Array[RID] = []
		for b in h.bones.get_children():
			skip.append(b.get_rid())
		for part in [o.midsection, o.head]:
			var mine := skip.duplicate()
			for i in 5:
				var q := PhysicsRayQueryParameters3D.create(from, part.global_position, 0xFFFFFFFF & ~((1 << 15) | (1 << 16)))
				q.exclude = mine
				var hit: Dictionary = space.intersect_ray(q)
				if hit.is_empty():
					return true
				if hit.collider is HumanBone:
					if hit.collider.human == o:
						return true
					break
				if hit.collider is Item:
					mine.append(hit.rid)
					continue
				break
		return false

	func _turn(h, to: Vector3, delta: float, speed: float) -> void:
		var way: Vector3 = to - h.pivot.global_position
		if way.length() < 0.05:
			return
		var flat := Vector2(way.x, way.z).length()
		h.pivot.global_rotation.y = lerp_angle(h.pivot.global_rotation.y, atan2(way.x, way.z), clampf(delta * speed, 0.0, 1.0))
		h.pivot.global_rotation.x = lerp_angle(h.pivot.global_rotation.x, clampf(-atan2(way.y, flat), -1.2, 1.2), clampf(delta * speed, 0.0, 1.0))
		h.torso_bend = h.pivot.rotation.x / 4.0

	func _aim(x: Dictionary, _owner, delta: float) -> void:
		var h = x.h
		x.shot -= delta
		if x.reload > 0.0:
			x.reload -= delta
			if x.reload <= 0.0:
				_load(x)
		if not x.sees or not is_instance_valid(x.foe) or not x.foe.alive:
			x.aimed = 0.0
			return
		var spot: Vector3 = x.foe.midsection.global_position
		_turn(h, spot, delta, 9.0)
		x.aimed += delta
		var gun = x.gun
		if x.aimed < 0.7 or x.shot > 0.0 or x.reload > 0.0 or not is_instance_valid(gun) or gun.anchor_master != h.armR_manager or _phase != 3:
			return
		var barrel: Vector3 = gun.muzzle_point.global_position
		var way: Vector3 = (spot - barrel).normalized()
		if gun.shooter.global_transform.basis.y.normalized().dot(way) < 0.9 or not _clear_shot(h, x.foe):
			return
		x.shot = randf_range(0.35, 0.7)
		var off := deg_to_rad(2.6)
		way = way.rotated(Vector3.UP, randf_range(-off, off)).rotated(gun.shooter.global_transform.basis.x.normalized(), randf_range(-off, off))
		var boss = Globals.get_player_by_id(x.owner) if Globals.get_human_by_id(x.owner) != null else null
		Globals.spawn_bullet(gun.bullet_type, barrel, way * gun.bullet_velocity, gun.bullet_damage_multiplier, boss, gun)
		Network.send(-1, gun, "RPC_primary_action_sequence", [true, false])
		_bang(gun)
		x.rounds -= 1
		if x.rounds <= 0:
			x.reload = 2.2

	func _bang(gun) -> void:
		Globals.spawn_local_effect(gun.muzzle_flash_effect, gun.muzzle_point.global_position, gun.muzzle_point.global_transform.basis.y)
		var casing: String = Globals.get_bullet_casing(gun.bullet_type)
		if casing != "":
			Globals.spawn_local_effect(casing, gun.ejection_point.global_position, gun.ejection_point.global_transform.basis.z)
		gun.can_chamber_round = false
		gun.chamber_round(gun.find_attachment("magazine"), gun.firing_speed)

	func _walk(x: Dictionary, owner, delta: float) -> void:
		var h = x.h
		var at: Vector3 = h.hips.global_position
		var goal := Vector3.INF
		var close := 1.0
		match x.do:
			"stay":
				goal = x.post
			"hunt":
				if is_instance_valid(x.foe) and x.foe.alive:
					goal = x.foe.hips.global_position
					close = 7.0 if x.sees else 1.5
				elif owner != null:
					goal = owner.hips.global_position
					close = 2.5
			_:
				if owner != null:
					goal = owner.hips.global_position
					close = 2.0 + 0.35 * x.slot
		h.input_movement_state = 2 if x.sees else 1
		if goal == Vector3.INF or at.distance_to(goal) < close:
			h.input_dir = Vector3.ZERO
			x.path = PackedVector3Array()
			x.stuck = 0.0
			return
		x.repath -= delta
		if x.repath <= 0.0 or x.path.is_empty():
			x.repath = 0.6
			x.path = _route(at, goal)
		while x.path.size() > 1 and Vector2(x.path[0].x - at.x, x.path[0].z - at.z).length() < 0.45:
			x.path.remove_at(0)
		var next: Vector3 = x.path[0] if not x.path.is_empty() else goal
		var way := Vector3(next.x - at.x, 0.0, next.z - at.z)
		if way.length() < 0.1:
			way = Vector3(goal.x - at.x, 0.0, goal.z - at.z)
		way = way.normalized()
		for y in guards:
			if y != x and is_instance_valid(y.h):
				var gap: Vector3 = at - y.h.hips.global_position
				gap.y = 0.0
				if gap.length() < 0.8 and gap.length() > 0.01:
					way += gap.normalized() * 0.5
		if not x.sees:
			h.input_movement_state = 0 if at.distance_to(goal) > 5.0 else 1
			_turn(h, h.pivot.global_position + way * 3.0, delta, 5.0)
		h.is_moving = true
		h.input_dir = h.input_dir.lerp(way.rotated(Vector3.UP, -h.pivot.global_rotation.y).normalized(), clampf(delta * 8.0, 0.0, 1.0))
		x.stuck += delta
		if x.stuck >= 1.0:
			if at.distance_to(x.last) < 0.5:
				_unstick(x, at, way)
			elif at.distance_to(x.last) > 1.5:
				x.tries = 0
			x.stuck = 0.0
			x.last = at

	func _unstick(x: Dictionary, at: Vector3, way: Vector3) -> void:
		x.tries = int(x.get("tries", 0)) + 1
		var ahead: Vector3 = x.path[mini(2, x.path.size() - 1)] if x.path.size() > 1 else Vector3.INF
		x.path = PackedVector3Array()
		x.repath = 0.0
		if x.tries >= 4 and ahead != Vector3.INF:
			x.tries = 0
			_set_down(x, ahead + Vector3.UP * 1.0)
			return
		for door in get_tree().get_nodes_in_group("Door"):
			if door is Door and is_instance_valid(door.door_body) and door.door_body.global_position.distance_to(at) < 2.2:
				var side := 1 if door.doorknob.global_transform.basis.z.dot(way) > 0.0 else -1
				Network.send(0, door, "RPC_use_doorknob", [side, x.tries % 3 == 0])
				return
		if x.tries % 2 == 0:
			x.h.jump_charge = 0.5
			x.h.jump()

	func _set_down(x: Dictionary, at: Vector3) -> void:
		x.down = 0.0
		x.last = at
		Network.send(0, x.h, "RPC_teleport_to", [at + Vector3.UP * 0.2, Vector3(0, x.h.pivot.global_rotation.y, 0)])
		Network.send(0, x.h, "RPC_toggle_ragdoll", [false])

	func _drop_map() -> void:
		if _region.is_valid():
			NavigationServer3D.free_rid(_region)
		if _map.is_valid():
			NavigationServer3D.free_rid(_map)
		_region = RID()
		_map = RID()

	func _bake() -> void:
		if _baking:
			return
		var level = Globals.get_level()
		var mesh := NavigationMesh.new()
		mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
		mesh.geometry_collision_mask = 1 | (1 << 17)
		mesh.cell_size = 0.15
		mesh.cell_height = 0.1
		mesh.agent_radius = 0.3
		mesh.agent_height = 1.7
		mesh.agent_max_climb = 0.5
		mesh.agent_max_slope = 50.0
		var shape := NavigationMeshSourceGeometryData3D.new()
		NavigationServer3D.parse_source_geometry_data(mesh, shape, level)
		_baking = true
		NavigationServer3D.bake_from_source_geometry_data_async(mesh, shape, func():
			_baking = false
			if not is_instance_valid(level) or level != _level:
				return
			_drop_map()
			_map = NavigationServer3D.map_create()
			NavigationServer3D.map_set_cell_size(_map, 0.15)
			NavigationServer3D.map_set_cell_height(_map, 0.1)
			NavigationServer3D.map_set_active(_map, true)
			_region = NavigationServer3D.region_create()
			NavigationServer3D.region_set_map(_region, _map)
			NavigationServer3D.region_set_navigation_mesh(_region, mesh)
			_mesh = mesh)

	func _route(from: Vector3, to: Vector3) -> PackedVector3Array:
		if not _map.is_valid() or NavigationServer3D.map_get_iteration_id(_map) == 0:
			return PackedVector3Array([to])
		var way := NavigationServer3D.map_get_path(_map, from, to, true)
		return way if not way.is_empty() else PackedVector3Array([to])
