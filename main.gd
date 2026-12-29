# Wee Johns Server Pack for Standard Procedures
# https://github.com/ohsafety/weejohns

extends Node

const VERSION := "2.16.0"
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
	add_child(LabelFix.new())
	_start_tweaks()
	print("[WeeJohnsServerPack] v%s Ready" % VERSION)

func _start_tweaks() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if Engine.has_meta("wjtweaks_loaded") or not bool(pref("tweaks", true)):
		return
	var code := GDScript.new()
	code.source_code = TWEAKS
	if code.reload() != OK:
		return
	var node := Node.new()
	node.name = "WeeJohnsTweaks"
	node.set_meta("bundled", true)
	node.set_script(code)
	add_child(node)

func tweaks_here() -> bool:
	return Engine.has_meta("wjtweaks_node") and is_instance_valid(Engine.get_meta("wjtweaks_node"))

func tweaks_open() -> void:
	if tweaks_here():
		Engine.get_meta("wjtweaks_node").toggle()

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
	_run_beds(minf(delta, 0.1))
	if Globals.main == null:
		return
	if layer == null:
		_build_layer()
	if joiner == null and is_instance_valid(Globals.main.main_menu) and Globals.main.main_menu.is_node_ready():
		joiner = JoinButton.new()
		joiner.m = self
		joiner.theme = Ui.make_theme()
		Globals.main.main_menu.add_child(joiner)
		var keys := HelpButton.new()
		keys.m = self
		Globals.main.main_menu.add_child(keys)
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

const SIDES := ["", "Zelenomash", "SMOG"]
var _round_told := 0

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
	var b: Dictionary = g.get("round", {})
	if b.get("s", "") == "betting" and secs(b) > 0.0 and (int(b.mine) > 0 or str(b.why) == ""):
		out.append(["round", ("%s on %s, bets close in %d" % [Ui.commas(int(b.mine)), SIDES[int(b.side)], ceili(secs(b))]) if int(b.mine) > 0 else "Bet on the round: %d" % ceili(secs(b)), int(b.mine) > 0, see.bind("games", "round")])
	elif b.get("s", "") == "running" and int(b.mine) > 0:
		out.append(["round", "%s on %s" % [Ui.commas(int(b.mine)), SIDES[int(b.side)]], false, see.bind("games", "round")])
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
		for k in ["crash", "race", "round"]:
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
		"round":
			var g: Dictionary = data.get("games", {})
			var was: Dictionary = g.get("round", {})
			stamp(d, was)
			g["round"] = d
			data["games"] = g
			if win != null and win.game != null:
				win.game.news(topic, d)
			if d.s == "betting" and str(d.why) == "" and str(was.get("why", "-")) != "" and int(d.mine) == 0 and _round_told < 3 and bool(pref("popups", true)) and (win == null or not win.visible):
				_round_told += 1
				popup("games", "Bets are open", "Think %s will win? F6, then Games." % SIDES[int(d.team)], 6.0)
			return
		"rounddone":
			if int(d.net) != 0:
				history.push_front(["Round, %s" % SIDES[int(d.win)], int(d.net)])
			set_balance(int(d.bal))
			if win != null and win.game != null and win.game.news(topic, d):
				return
			sound("win" if int(d.net) > 0 else ("lose" if int(d.net) < 0 else "coin"))
			popup("games", "You won %s coins!" % Ui.commas(int(d.net)) if int(d.net) > 0 else ("You lost %s coins" % Ui.commas(-int(d.net)) if int(d.net) < 0 else "Bet returned"), str(d.t), 6.0)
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
		"scare":
			if bool(pref("scares", true)) and layer != null:
				var boo := Scare.new()
				boo.kind = clampi(int(d.get("k", 0)), 0, 2)
				layer.add_child(boo)
				sound("scream", randf_range(0.94, 1.06), 1.25)
			return
		"ach":
			sound("win")
			popup("top", "Achievement: %s" % d.name if int(d.get("n", 1)) < 2 else "%d achievements" % int(d.n), "You can wear the title %s. See it in F6, Achievements." % d.title if int(d.get("n", 1)) < 2 else "Each unlocks a title. They're in F6, Achievements.", 7.0)
			wj("me")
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

static var _clips := {}

static func clip(id: String) -> AudioStream:
	if not SND.has(id):
		return Ui.wave(id)
	if not _clips.has(id):
		var made := AudioStreamOggVorbis.load_from_buffer(Marshalls.base64_to_raw(SND[id]))
		made.loop = id in SND_LOOPS
		_clips[id] = made
	return _clips[id]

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
		if _players_audio.size() >= 20:
			return
		player = AudioStreamPlayer.new()
		add_child(player)
		_players_audio.append(player)
	player.stream = clip(id)
	player.pitch_scale = pitch
	player.volume_db = linear_to_db(level)
	player.play()

var _beds := {}

func bed(id: String, loud := 1.0, pitch := 1.0) -> void:
	if not _beds.has(id):
		var made := AudioStreamPlayer.new()
		made.stream = clip(id)
		add_child(made)
		_beds[id] = {"player": made, "want": 0.0, "now": 0.0, "seen": 0}
	var b: Dictionary = _beds[id]
	b.want = 0.0 if bool(pref("mute", false)) else float(pref("volume", 0.7)) * loud
	b.seen = Time.get_ticks_msec()
	b.player.pitch_scale = clampf(pitch, 0.3, 4.0)

func _run_beds(delta: float) -> void:
	for id in _beds:
		var b: Dictionary = _beds[id]
		if Time.get_ticks_msec() - int(b.seen) > 120:
			b.want = 0.0
		b.now = move_toward(b.now, b.want, delta * (5.0 if b.want > b.now else 3.2))
		if b.now > 0.005:
			b.player.volume_db = linear_to_db(b.now)
			if not b.player.playing:
				b.player.play()
		elif b.player.playing:
			b.player.stop()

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
	"heads": "<defs><linearGradient id='g' x1='4' y1='2' x2='19' y2='22' gradientUnits='userSpaceOnUse'><stop offset='0' stop-color='#fff3b8'/><stop offset='.35' stop-color='#f7c93c'/><stop offset='.7' stop-color='#dc9a14'/><stop offset='1' stop-color='#f6d060'/></linearGradient><linearGradient id='h' x1='5' y1='3' x2='18' y2='21' gradientUnits='userSpaceOnUse'><stop offset='0' stop-color='#e0a21c'/><stop offset='1' stop-color='#ffdf78'/></linearGradient></defs><circle cx='12' cy='12' r='11.9' fill='#a86c08'/><circle cx='12' cy='12' r='11.5' fill='url(#g)'/><circle cx='12' cy='12' r='9.7' fill='#a86c08' opacity='.55'/><circle cx='12' cy='12' r='9.4' fill='url(#h)'/><circle cx='22.60' cy='12.00' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.47' cy='13.66' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.08' cy='15.28' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='21.44' cy='16.81' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='20.58' cy='18.23' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='19.50' cy='19.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='18.23' cy='20.58' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='16.81' cy='21.44' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='15.28' cy='22.08' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='13.66' cy='22.47' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='12.00' cy='22.60' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='10.34' cy='22.47' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='8.72' cy='22.08' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='7.19' cy='21.44' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='5.77' cy='20.58' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='4.50' cy='19.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='3.42' cy='18.23' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='2.56' cy='16.81' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.92' cy='15.28' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.53' cy='13.66' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.40' cy='12.00' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.53' cy='10.34' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.92' cy='8.72' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='2.56' cy='7.19' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='3.42' cy='5.77' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='4.50' cy='4.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='5.77' cy='3.42' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='7.19' cy='2.56' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='8.72' cy='1.92' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='10.34' cy='1.53' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='12.00' cy='1.40' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='13.66' cy='1.53' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='15.28' cy='1.92' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='16.81' cy='2.56' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='18.23' cy='3.42' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='19.50' cy='4.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='20.58' cy='5.77' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='21.44' cy='7.19' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.08' cy='8.72' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.47' cy='10.34' r='.27' fill='#8f5c06' opacity='.75'/><g transform='translate(.35 .45)' opacity='.6'><path d='M6.300 8l2.500 8.200L12 9.800l3.200 6.400L17.700 8' fill='none' stroke='#7a4c04' stroke-width='2.100' stroke-linejoin='round' stroke-linecap='round'/></g><g transform='translate(-.2 -.22)'><path d='M6.300 8l2.500 8.200L12 9.800l3.200 6.400L17.700 8' fill='none' stroke='#fff6cc' stroke-width='2.100' stroke-linejoin='round' stroke-linecap='round'/></g><path d='M6.300 8l2.500 8.200L12 9.800l3.200 6.400L17.700 8' fill='none' stroke='#c07f0c' stroke-width='2.100' stroke-linejoin='round' stroke-linecap='round'/>",
	"tails": "<defs><linearGradient id='g' x1='4' y1='2' x2='19' y2='22' gradientUnits='userSpaceOnUse'><stop offset='0' stop-color='#fff3b8'/><stop offset='.35' stop-color='#f7c93c'/><stop offset='.7' stop-color='#dc9a14'/><stop offset='1' stop-color='#f6d060'/></linearGradient><linearGradient id='h' x1='5' y1='3' x2='18' y2='21' gradientUnits='userSpaceOnUse'><stop offset='0' stop-color='#e0a21c'/><stop offset='1' stop-color='#ffdf78'/></linearGradient></defs><circle cx='12' cy='12' r='11.9' fill='#a86c08'/><circle cx='12' cy='12' r='11.5' fill='url(#g)'/><circle cx='12' cy='12' r='9.7' fill='#a86c08' opacity='.55'/><circle cx='12' cy='12' r='9.4' fill='url(#h)'/><circle cx='22.60' cy='12.00' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.47' cy='13.66' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.08' cy='15.28' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='21.44' cy='16.81' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='20.58' cy='18.23' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='19.50' cy='19.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='18.23' cy='20.58' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='16.81' cy='21.44' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='15.28' cy='22.08' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='13.66' cy='22.47' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='12.00' cy='22.60' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='10.34' cy='22.47' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='8.72' cy='22.08' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='7.19' cy='21.44' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='5.77' cy='20.58' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='4.50' cy='19.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='3.42' cy='18.23' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='2.56' cy='16.81' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.92' cy='15.28' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.53' cy='13.66' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.40' cy='12.00' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.53' cy='10.34' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.92' cy='8.72' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='2.56' cy='7.19' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='3.42' cy='5.77' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='4.50' cy='4.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='5.77' cy='3.42' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='7.19' cy='2.56' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='8.72' cy='1.92' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='10.34' cy='1.53' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='12.00' cy='1.40' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='13.66' cy='1.53' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='15.28' cy='1.92' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='16.81' cy='2.56' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='18.23' cy='3.42' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='19.50' cy='4.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='20.58' cy='5.77' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='21.44' cy='7.19' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.08' cy='8.72' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.47' cy='10.34' r='.27' fill='#8f5c06' opacity='.75'/><g transform='translate(.35 .45)' opacity='.6'><polygon points='12.00,5.90 13.53,10.10 17.99,10.25 14.47,13.00 15.70,17.30 12.00,14.80 8.30,17.30 9.53,13.00 6.01,10.25 10.47,10.10' fill='#7a4c04' stroke='#7a4c04' stroke-width='.6' stroke-linejoin='round'/></g><g transform='translate(-.2 -.22)'><polygon points='12.00,5.90 13.53,10.10 17.99,10.25 14.47,13.00 15.70,17.30 12.00,14.80 8.30,17.30 9.53,13.00 6.01,10.25 10.47,10.10' fill='#fff6cc' stroke='#fff6cc' stroke-width='.6' stroke-linejoin='round'/></g><polygon points='12.00,5.90 13.53,10.10 17.99,10.25 14.47,13.00 15.70,17.30 12.00,14.80 8.30,17.30 9.53,13.00 6.01,10.25 10.47,10.10' fill='#c07f0c' stroke='#c07f0c' stroke-width='.6' stroke-linejoin='round'/>",
	"rocket": "<defs><linearGradient id='b' x1='8.500' y1='0' x2='15.500' y2='0' gradientUnits='userSpaceOnUse'><stop offset='0' stop-color='#9aa6c2'/><stop offset='.35' stop-color='#ffffff'/><stop offset='1' stop-color='#8a94b2'/></linearGradient><linearGradient id='r' x1='6' y1='0' x2='18' y2='0' gradientUnits='userSpaceOnUse'><stop offset='0' stop-color='#a01c22'/><stop offset='.4' stop-color='#ff6a55'/><stop offset='1' stop-color='#a01c22'/></linearGradient></defs><path d='M8.700 14.500L5.600 19.600c-.3.6.1 1 .7.8l3.200-1.200zM15.300 14.500l3.100 5.100c.3.6-.1 1-.7.8l-3.200-1.200z' fill='url(#r)'/><path d='M10 20h4l.7 1.800H9.300z' fill='#4a5270'/><path d='M12 1.500c2.700 2.300 3.900 5.700 3.900 9.200 0 3.700-.8 7-1.700 9.600H9.800c-.9-2.600-1.700-5.900-1.700-9.600C8.100 7.200 9.300 3.800 12 1.500z' fill='url(#b)'/><path d='M12 1.500c1.700 1.450 2.800 3.300 3.400 5.300H8.600c.6-2 1.700-3.850 3.400-5.300z' fill='url(#r)'/><circle cx='12' cy='10.600' r='2.200' fill='#59627f'/><circle cx='12' cy='10.600' r='1.650' fill='#2b7de0'/><circle cx='11.400' cy='10' r='.6' fill='#d6ecff'/><path d='M11.600 14.500h.8v6h-.8z' fill='#a01c22'/><path d='M8.500 15.600h7' stroke='#c7cee0' stroke-width='.35'/>",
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
			var body: String = fan(id) if id.begins_with("fan") else PICS[id] if PICS.has(id) and not ICONS.has(id) else ICONS.get(id, "").replace("'C'", "'%s'" % hex)
			var img := Image.new()
			img.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='%s' stroke-width='%s' stroke-linecap='round' stroke-linejoin='round'>%s</svg>" % ["none" if id.begins_with("fan") or PICS.has(id) and not ICONS.has(id) else hex, "2", body], size / 24.0)
			_tex[key] = ImageTexture.create_from_image(img)
		return _tex[key]

	static func fan(id: String) -> String:
		var n := int(id.trim_prefix("fan").trim_suffix("u"))
		var top: String = ["#d8444f", "#3f78d8", "#e8b33a", "#f0efe8", "#7b52c4", "#35a07a", "#d8703a", "#5b6b86", "#c94f8e", "#2f9fc0", "#8a9a3c", "#b8303f"][n]
		var skin: String = ["#f3cfa8", "#e0ac7e", "#8d5a3a", "#f0c49a", "#c68a5e"][n % 5]
		var hair: String = ["#3a2a1e", "#1c1a1c", "#8a5a2a", "#d8b46a", "#5a5a60", "#a8442a", "#2a2230"][n % 7]
		var arms := "<path d='M6.5 15.5L3.600 7.500M17.500 15.500L20.400 7.500' stroke='%s' stroke-width='2.800' stroke-linecap='round'/><circle cx='3.400' cy='6.400' r='1.500' fill='%s'/><circle cx='20.600' cy='6.400' r='1.500' fill='%s'/>" % [top, skin, skin] if id.ends_with("u") else ""
		var hat := "<path d='M7.700 6.800c0-3 1.800-4.600 4.300-4.600s4.300 1.600 4.300 4.600z' fill='%s'/><path d='M6.800 6.800h10.400' stroke='%s' stroke-width='1.200' stroke-linecap='round'/>" % [top, top] if n % 4 == 1 else "<path d='M7.700 7.800C7.200 3.600 9.400 2.200 12 2.200s4.800 1.400 4.300 5.600C15.600 5.800 14.300 5.200 12 5.200s-3.600.6-4.300 2.600z' fill='%s'/>" % hair
		return arms + "<path d='M4.500 24v-5.200c0-3.600 2.800-5.600 7.500-5.600s7.500 2 7.500 5.600V24z' fill='%s'/><path d='M9.700 13.300l2.300 2.900 2.300-2.900z' fill='%s'/><circle cx='12' cy='7.800' r='4.300' fill='%s'/>%s<circle cx='10.400' cy='8.200' r='.6' fill='#2a2220'/><circle cx='13.600' cy='8.200' r='.6' fill='#2a2220'/><path d='M10.400 10.100c1 .8 2.200.8 3.200 0' stroke='#8a4a3a' stroke-width='.6' fill='none'/>" % [top, skin, skin, hat]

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
			"round": return RoundStage.new()
			"crash": return CrashStage.new()
			"race": return RaceStage.new()
			"ticket": return LotteryStage.new()
			"spin": return WheelStage.new()
		return CoinStage.new()

	static func halo() -> Texture2D:
		if not _tex.has("halo"):
			var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
			for y in 64:
				for x in 64:
					var far := minf(Vector2(x - 31.5, y - 31.5).length() / 31.5, 1.0)
					img.set_pixel(x, y, Color(1, 1, 1, pow(1.0 - far, 1.8)))
			_tex["halo"] = ImageTexture.create_from_image(img)
		return _tex["halo"]

	static func grain() -> Texture2D:
		if not _tex.has("grain"):
			var img := Image.create(96, 96, false, Image.FORMAT_RGBA8)
			var dice := RandomNumberGenerator.new()
			dice.seed = 5
			for y in 96:
				for x in 96:
					img.set_pixel(x, y, Color(1, 1, 1, pow(dice.randf(), 3.0) * 0.55))
			_tex["grain"] = ImageTexture.create_from_image(img)
		return _tex["grain"]

	static func curve(pts: PackedVector2Array, steps: int) -> PackedVector2Array:
		var out := PackedVector2Array()
		var n := pts.size()
		for i in n:
			for k in steps:
				out.append(pts[i].cubic_interpolate(pts[(i + 1) % n], pts[(i - 1 + n) % n], pts[(i + 2) % n], k / float(steps)))
		return out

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

class HelpButton extends Button:
	var m
	var sheet: Control = null

	func _ready() -> void:
		text = "?"
		tooltip_text = "Keys"
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		add_theme_font_override("font", Ui.font(true))
		add_theme_font_size_override("font_size", 22)
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			add_theme_color_override(c, Color.WHITE)
		for s in [["normal", "3b77e0", "0a3a96"], ["hover", "5a93f2", "1c55bd"], ["pressed", "0a3a96", "082c74"]]:
			add_theme_stylebox_override(s[0], Ui.box([s[1], 0.0, s[2], 1.0], Color(1, 1, 1, 0.65), 20, 0, 0))
		anchor_left = 1.0
		anchor_right = 1.0
		offset_left = -58
		offset_right = -18
		offset_top = 18
		offset_bottom = 58
		pressed.connect(flip)

	func _process(_d: float) -> void:
		var here: bool = m.joiner != null and m.joiner.on_main_page()
		visible = here
		if not here and sheet != null:
			shut()

	func _input(e: InputEvent) -> void:
		if sheet != null and e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
			shut()
			get_viewport().set_input_as_handled()

	func shut() -> void:
		sheet.queue_free()
		sheet = null

	func flip() -> void:
		if sheet != null:
			shut()
			return
		sheet = Control.new()
		sheet.theme = Ui.make_theme()
		sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sheet.mouse_filter = Control.MOUSE_FILTER_STOP
		sheet.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed:
				shut())
		var dim := ColorRect.new()
		dim.color = Color(0, 0, 0, 0.45)
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sheet.add_child(dim)
		var card := VBoxContainer.new()
		card.custom_minimum_size.x = 860
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		var inner := Ui.panel("Keys", card)
		var two := HBoxContainer.new()
		two.add_theme_constant_override("separation", 26)
		inner.add_child(two)
		var ping := OS.get_keycode_string(int(m.pref("ping_key", KEY_N)))
		var ours := [["F6", "Wee Johns menu: games, stocks, shop, achievements"], ["F7", "Admin tools, or lobby tools when you host"], ["F10", "View, crosshair and graphics"],
			["F5", "Ready up between rounds"], [ping, "Ping a spot for your team. Twice quickly marks danger"], ["Mouse thumb", "Also pings"], ["F9", "Close every menu, if the cursor gets stuck"], ["Esc", "Close the open menu"], ["Space", "Play again in the games"], ["!help", "Typed in chat: every server command"]]
		if not m.tweaks_here():
			ours = ours.filter(func(x): return x[0] != "F10")
		two.add_child(Ui.wide(side("Wee Johns", ours)))
		var game: Array = []
		for x in [["begin_chat_message", "Type in chat"], ["push_to_talk", "Talk"], ["change_communication_mode", "Switch between nearby voice and radio"], ["show_buy_menu", "Buy menu"], ["show_inventory", "Inventory"], ["primary_item_action", "Use right hand"], ["alt_primary_item_action", "Use left hand"],
				["grab", "Grab"], ["drop_item", "Drop or throw"], ["mount_item", "Load, or pull a pin"], ["convenience_slot", "Take out a magazine"], ["secondary_item_action", "Rack the gun"], ["hand_signal_menu", "Hand signals"], ["blindfire", "Blind fire"], ["toggle_flashlight", "Flashlight"]]:
			var id: String = "keybind_" + x[0]
			if id in SaveSystem:
				var key := str(SaveSystem.get_keybind_name(SaveSystem.get(id)))
				if key != "":
					game.append([key, x[1]])
		two.add_child(Ui.wide(side("The game, as you have it set", game)))
		var bye := Button.new()
		bye.text = "Close"
		bye.focus_mode = Control.FOCUS_NONE
		bye.custom_minimum_size.x = 110
		Ui.dress(bye, "main")
		bye.pressed.connect(shut)
		inner.add_child(Ui.row([Ui.wide(Ui.text("Change the ping key in F6, Menu settings. The game's own keys are in its Settings.", 12, "muted")), bye]))
		var mid := CenterContainer.new()
		mid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mid.add_child(card)
		sheet.add_child(mid)
		(m.layer if m.layer != null else get_parent()).add_child(sheet)

	func side(title: String, keys: Array) -> VBoxContainer:
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		v.add_child(Ui.text(title, 14, "sel", true))
		for k in keys:
			var cap := PanelContainer.new()
			cap.custom_minimum_size.x = 108
			cap.add_theme_stylebox_override("panel", Ui.box(Ui.col("field"), Ui.col("line"), 4, 7, 3))
			var l := Ui.text(str(k[0]), 12, null, true)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cap.add_child(l)
			v.add_child(Ui.row([cap, Ui.wide(Ui.para(k[1], "text"))], 10))
		return v

class Scare extends Control:
	const LAST := 1.15
	var kind := 0
	var t := 0.0

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		get_tree().create_timer(2.0, true, false, true).timeout.connect(queue_free)

	func _process(d: float) -> void:
		t += minf(d, 0.1)
		if t >= LAST:
			queue_free()
		queue_redraw()

	func blob(at: Vector2, r: Vector2, c: Color, rough := 0.0, turn := 0.0) -> void:
		var pts := PackedVector2Array()
		for i in 72:
			var a := TAU * i / 72.0
			var k := 1.0 + rough * (sin(a * 5.0 + 1.3) * 0.5 + sin(a * 11.0) * 0.3 + sin(a * 17.0 + 2.0) * 0.2)
			pts.append(at + (Vector2(cos(a) * r.x, sin(a) * r.y) * k).rotated(turn))
		draw_colored_polygon(pts, c)

	func _draw() -> void:
		var gone := clampf((LAST - t) / 0.3, 0.0, 1.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.0, 0.0, 0.96 * gone))
		var rush := 1.0 - pow(1.0 - minf(t / 0.16, 1.0), 3.0)
		var s := size.y / 720.0 * (0.35 + 0.75 * rush + t * 0.22)
		var shake := Vector2(sin(t * 91.0), cos(t * 77.0)) * 9.0 * gone
		draw_set_transform(size / 2.0 + shake + Vector2(0, 20), sin(t * 60.0) * 0.025, Vector2(s, s))
		var skin: Color = [Color("b9b3a2"), Color("8f9a8a"), Color("c4b6b0")][kind]
		var fade := func(c: Color) -> Color: return Color(c, c.a * gone)
		blob(Vector2.ZERO, Vector2(262, 345), fade.call(skin.darkened(0.72)), 0.035)
		blob(Vector2(0, -8), Vector2(236, 322), fade.call(skin.darkened(0.42)), 0.03)
		blob(Vector2(0, -22), Vector2(196, 290), fade.call(skin.darkened(0.14)), 0.03)
		blob(Vector2(0, -120), Vector2(140, 120), fade.call(skin.lightened(0.08)), 0.05)
		for side in [-1.0, 1.0]:
			blob(Vector2(side * 128, 78), Vector2(52, 108), fade.call(skin.darkened(0.55)), 0.06, side * 0.25)
			blob(Vector2(side * 92, -66), Vector2(82, 74), fade.call(skin.darkened(0.66)), 0.06, side * 0.2)
			blob(Vector2(side * 90, -62), Vector2(63, 58), fade.call(Color("0a0303")), 0.08, side * 0.2)
			blob(Vector2(side * 84, -58), Vector2(15, 15), fade.call(Color("f3ead0")))
			blob(Vector2(side * 84, -58), Vector2(5.5, 5.5), fade.call(Color("a00000")))
			draw_line(Vector2(side * 28, -112), Vector2(side * 168, -160), fade.call(skin.darkened(0.7)), 15.0)
			for k in 4:
				var x: float = side * (58.0 + k * 21.0)
				draw_line(Vector2(x, -22), Vector2(x + side * 5.0, 62.0 + fmod(k * 23.0, 71.0)), fade.call(Color(0.16, 0.0, 0.0, 0.9)), 6.0 - k)
		blob(Vector2(-13, 42), Vector2(11, 21), fade.call(Color("120606")), 0.0, 0.25)
		blob(Vector2(13, 42), Vector2(11, 21), fade.call(Color("120606")), 0.0, -0.25)
		var wide_open := 74.0 + 74.0 * minf(t / 0.35, 1.0)
		var mouth := Vector2(0, 122 + wide_open * 0.55)
		blob(mouth, Vector2(116, wide_open + 17), fade.call(skin.darkened(0.68)), 0.05)
		blob(mouth, Vector2(99, wide_open), fade.call(Color("0b0101")), 0.04)
		blob(mouth + Vector2(0, wide_open * 0.5), Vector2(52, wide_open * 0.36), fade.call(Color("4a0a0a")), 0.05)
		for i in 9:
			var x := (i - 4) * 20.0
			var edge := wide_open * sqrt(maxf(1.0 - pow(x / 99.0, 2.0), 0.02))
			var long := 26.0 + float((i * 7) % 5) * 6.0
			for v in [-1.0, 1.0]:
				var top: float = mouth.y + v * (edge - 2.0)
				draw_colored_polygon(PackedVector2Array([Vector2(x - 8.5, top), Vector2(x + 8.5, top), Vector2(x + 2.0, top - v * long)]), fade.call(Color("cfc19a") if i % 3 else Color("9c8a62")))
		for c in [[-60, -300, -30, -210], [-30, -210, -54, -165], [90, -270, 64, -196], [150, 10, 118, 46], [-168, -20, -136, 14]]:
			draw_line(Vector2(c[0], c[1]), Vector2(c[2], c[3]), fade.call(skin.darkened(0.75)), 4.0)
		draw_set_transform(Vector2.ZERO)

class AchPage extends Page:
	const SORTS := [
		["Combat", "duel", ["kills", "headshots", "assists", "fatal_damage"]],
		["Winning", "top", ["wins", "mvps", "arrests", "score"]],
		["Gambling", "games", ["won", "lost", "bigwin", "bigloss", "coldest", "betwins", "lottowins", "jackpots"]],
		["Hall of shame", "fun", ["deaths", "suicides", "teamkills", "beers"]],
		["Infected", "wild", ["infections", "cures"]],
		["Around town", "people", ["heals", "karma", "loots", "chats", "coins", "spent", "rounds", "playtime", "level"]]]
	static var sort := "All"
	var bars: HFlowContainer
	var list: VBoxContainer

	static func now_at(me: Dictionary, stat: String) -> int:
		return int(me.get("have", me).get(stat, me.get({"fatal_damage": "fatal", "level": "lvl"}.get(stat, stat), 0)))

	static func amount(stat: String, n: int) -> String:
		return "%d h" % (n / 3600) if stat == "playtime" else Ui.commas(n)

	func build() -> void:
		clear(self)
		var me: Dictionary = m.data.get("me", {})
		var all: Array = m.data.get("server", {}).get("ach", [])
		if me.is_empty() or all.is_empty():
			Ui.panel("Achievements", self).add_child(Ui.para("Asking the server..."))
			return
		var have: Array = me.get("ach", [])
		var got := all.filter(func(a): return have.has(a[0])).size()
		var top := Ui.panel("Achievements", self, false, Ui.text("%d of %d" % [got, all.size()], 13, Color.WHITE, true))
		top.add_child(bar(got, all.size(), 12))
		var close := all.filter(func(a): return not have.has(a[0]) and now_at(me, a[2]) > 0)
		close.sort_custom(func(a, b): return float(now_at(me, a[2])) / float(a[3]) > float(now_at(me, b[2])) / float(b[3]))
		if not close.is_empty():
			top.add_child(Ui.text("Nearly there", 13, "sel", true))
			top.add_child(Ui.row(close.slice(0, 3).map(func(a): return Ui.wide(card(a, me, false))), 8))
		bars = HFlowContainer.new()
		add_child(bars)
		var p := Ui.panel("Each one unlocks a title you can wear", self, true)
		list = VBoxContainer.new()
		list.add_theme_constant_override("separation", 6)
		p.add_child(Ui.scroll(list))
		show_sort(sort)

	func show_sort(which: String) -> void:
		sort = which
		var me: Dictionary = m.data.me
		var have: Array = me.get("ach", [])
		var all: Array = m.data.server.ach
		clear(bars)
		clear(list)
		for s in [["All", "level", []], ["Unlocked", "titles", []]] + SORTS:
			var some := members(s, all, have)
			var done := some.filter(func(a): return have.has(a[0])).size()
			bars.add_child(button("%s  %d/%d" % [s[0], done, some.size()] if s[0] != "Unlocked" else "Unlocked  %d" % done, show_sort.bind(s[0]), "main" if s[0] == which else "", "", s[1]))
		for s in SORTS:
			var some := members(s, all, have)
			if which == "Unlocked":
				some = some.filter(func(a): return have.has(a[0]))
			elif which != "All" and which != s[0]:
				continue
			if some.is_empty():
				continue
			list.add_child(Ui.text(s[0], 14, "sel", true))
			var g := GridContainer.new()
			g.columns = 2
			for k in ["h_separation", "v_separation"]:
				g.add_theme_constant_override(k, 6)
			for a in some:
				g.add_child(Ui.wide(card(a, me, true)))
			list.add_child(g)
		if list.get_child_count() == 0:
			list.add_child(Ui.para("None yet. The three at the top are the closest."))

	func members(s: Array, all: Array, _have: Array) -> Array:
		if s[2].is_empty():
			return all
		var out: Array = []
		for stat in s[2]:
			out.append_array(all.filter(func(a): return a[2] == stat))
		if s[0] == SORTS[-1][0]:
			out.append_array(all.filter(func(a): return SORTS.all(func(x): return not a[2] in x[2])))
		return out

	func bar(n: int, most: int, high: int) -> ProgressBar:
		var b := ProgressBar.new()
		b.max_value = most
		b.value = n
		b.show_percentage = false
		b.custom_minimum_size.y = high
		return b

	func card(a: Array, me: Dictionary, full: bool) -> PanelContainer:
		var done: bool = me.get("ach", []).has(a[0])
		var now := mini(now_at(me, a[2]), int(a[3]))
		var c := PanelContainer.new()
		c.add_theme_stylebox_override("panel", Ui.box(["fffdf0", 0.0, "ffefbf", 1.0] if done and Ui.P == LIGHT else (["4a3d16", 0.0, "2f2811", 1.0] if done else Ui.col("field")), Color("d9a400") if done else Ui.col("line"), 4, 10, 7))
		var head := Ui.row([Ui.wide(Ui.text(str(a[1]), 13, null, true)), Ui.text("[%s]" % a[4], 12, "gold" if done else "muted", done)], 6)
		var foot: Array = [Ui.wide(bar(int(a[3]) if done else now, int(a[3]), 9)), Ui.text("Unlocked" if done else "%s / %s" % [amount(a[2], now), amount(a[2], int(a[3]))], 11, "good" if done else "muted")]
		if full:
			var board := TopPage.has_kind(a[2])
			if board:
				foot.append(small("Leaderboard", func():
					m.set_meta("top_kind", a[2])
					w.go("top")))
			if done:
				var worn: bool = str(me.get("title", "")) in [str(a[4]), str(a[0])]
				foot.append(small("Take off" if worn else "Wear", func():
					m.run("!title clear" if worn else "!title " + str(a[0]))
					get_tree().create_timer(1.8).timeout.connect(func(): m.wj("me")), "" if worn else "main"))
		c.add_child(Ui.stack([head, Ui.row(foot, 8)], 5))
		return c

	func small(label: String, act: Callable, kind := "") -> Button:
		var b := button(label, act, kind)
		b.add_theme_font_size_override("font_size", 11)
		return b

	func refresh(topic: String) -> void:
		if topic in ["me", "server"]:
			build()

class LabelFix extends Node:
	func _ready() -> void:
		process_priority = 100

	func _process(_d: float) -> void:
		var p = Globals.get_player_by_id(Network.steam_id) if Globals.main != null else null
		if p == null or not (p.avatar is Human) or not is_instance_valid(p.avatar.pivot):
			return
		var at = p.avatar.pivot.closest_interaction_point
		if is_instance_valid(at) and not is_instance_valid(at.local_player):
			at.local_player = p
			at.is_outlining_mesh = true
			at._process(0.0)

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
		"home": ["Home", "home"], "games": ["Games", "games"], "stocks": ["Stocks", "stocks"], "duel": ["Challenge", "duel"], "level": ["Level and rewards", "level"], "ach": ["Achievements", "top"],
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
			return [["Start", ["home"]], ["Play", ["games", "duel"] + (["stocks"] if m.data.get("me", {}).get("stocks", false) else [])], ["You", ["level", "ach", "colours", "titles"]], ["Server", ["top", "people", "info"]], ["This PC", ["gear"]]]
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
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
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

	func felt(a := Color("15854a"), b := Color("06351b")) -> void:
		draw_texture_rect(Ui.grad([a.to_html(false), 0.0, b.to_html(false), 1.0]), Rect2(Vector2.ZERO, size), false)
		draw_texture_rect(Ui.grain(), Rect2(Vector2.ZERO, size), true, Color(1, 1, 1, 0.09))
		light(Vector2(size.x / 2.0, size.y * 0.32), size.x * 0.62, Color(a.lightened(0.45), 0.3))
		draw_texture_rect(Ui.grad(["00000066", 0.0, "00000000", 0.16, "00000000", 0.84, "00000066", 1.0], true), Rect2(Vector2.ZERO, size), false)
		draw_texture_rect(Ui.grad(["00000040", 0.0, "00000000", 0.12, "00000000", 0.8, "00000070", 1.0]), Rect2(Vector2.ZERO, size), false)

	func light(at: Vector2, r: float, c: Color) -> void:
		draw_texture_rect(Ui.halo(), Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false, c)

	func crop(pic: Texture2D, to: Rect2, window: Rect2, c: Color) -> void:
		var seen := to.intersection(window)
		if seen.size.x > 0.0 and seen.size.y > 0.0:
			var by := pic.get_size() / to.size
			draw_texture_rect_region(pic, seen, Rect2((seen.position - to.position) * by, seen.size * by), c)

	func disc(at: Vector2, r: float, c: Color) -> void:
		draw_circle(at, r, c, true, -1.0, true)

	func orb(at: Vector2, r: float, c: Color) -> void:
		disc(at, r, c.darkened(0.38))
		disc(at - Vector2(r, r) * 0.07, r * 0.9, c)
		light(at - Vector2(r, r) * 0.32, r * 0.75, Color(1, 1, 1, 0.75))
		disc(at - Vector2(r, r) * 0.36, r * 0.16, Color(1, 1, 1, 0.95))

	func fill(shape, c: Color) -> void:
		var pts := PackedVector2Array(shape)
		draw_colored_polygon(pts, c)
		if c.a == 1.0:
			pts.append(pts[0])
			draw_polyline(pts, c, 1.0, true)

	func oval_line(at: Vector2, rx: float, ry: float, c: Color, w := 2.0) -> void:
		var pts := PackedVector2Array()
		for i in 65:
			pts.append(at + Vector2(cos(i / 64.0 * TAU) * rx, sin(i / 64.0 * TAU) * ry))
		draw_polyline(pts, c, w, true)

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
	var paper: Array = []
	var words: Array = []
	var glow := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func shower(n: int) -> void:
		for i in n:
			bits.append({"p": Vector2(size.x / 2.0 + randf_range(-60, 60), size.y * 0.62), "v": Vector2(randf_range(-330, 330), randf_range(-560, -260)), "a": randf() * TAU, "r": randf_range(7.0, 14.0), "s": randf_range(6.0, 12.0), "w": randf_range(0.0, 0.3), "b": 0})

	func confetti(n: int) -> void:
		for i in n:
			var left := i % 2 == 0
			paper.append({"p": Vector2(-8.0 if left else size.x + 8.0, size.y * randf_range(0.45, 0.8)), "v": Vector2(randf_range(120, 520) * (1.0 if left else -1.0), randf_range(-520, -180)), "a": randf() * TAU, "r": randf_range(4.0, 11.0), "c": Color(["ff5a6e", "ffd447", "4fc3ff", "6fe08a", "c58bff", "ffffff"][i % 6]), "w": randf_range(0.0, 0.35), "k": randf() * TAU})

	func say(s: String, c: Color, big := false) -> void:
		var line := 0
		while words.any(func(x): return x.line == line):
			line += 1
		words.append({"line": line % 5, "s": s, "n": 0, "c": c, "t": 0.0, "px": 46 if big else 32, "long": 2.6 if big else 1.8})

	func count(n: int, c: Color, big := false) -> void:
		say("", c, big)
		words.back().n = n

	func _process(delta: float) -> void:
		glow = maxf(glow - delta * 0.6, 0.0)
		for b in bits:
			b.w -= delta
			if b.w <= 0.0:
				b.v.y += 1150.0 * delta
				b.p += b.v * delta
				b.a += delta * b.r
				if b.p.y > size.y - b.s and b.v.y > 0.0 and b.b < 1:
					b.b += 1
					b.v = Vector2(b.v.x * 0.6, -b.v.y * 0.32)
		bits = bits.filter(func(b): return b.p.y < size.y + 30.0)
		for b in paper:
			b.w -= delta
			if b.w <= 0.0:
				b.v = b.v.lerp(Vector2(sin(b.a * 0.3 + b.k) * 60.0, 95.0), delta * 2.1)
				b.p += b.v * delta
				b.a += delta * b.r
		paper = paper.filter(func(b): return b.p.y < size.y + 14.0)
		for x in words:
			x.t += delta
		words = words.filter(func(x): return x.t < x.long)
		if not bits.is_empty() or not paper.is_empty() or not words.is_empty() or glow > 0.0:
			queue_redraw()
		elif glow == 0.0 and has_meta("drawn"):
			remove_meta("drawn")
			queue_redraw()

	func _draw() -> void:
		if not bits.is_empty() or not paper.is_empty() or not words.is_empty() or glow > 0.0:
			set_meta("drawn", true)
		if glow > 0.0:
			var mid := size / 2.0
			var strong := minf(glow, 1.0)
			for i in 12:
				var a := i / 12.0 * TAU + Time.get_ticks_msec() / 2600.0
				draw_polygon(PackedVector2Array([mid, mid + Vector2.from_angle(a) * 620.0, mid + Vector2.from_angle(a + 0.24) * 620.0]), PackedColorArray([Color(1.0, 0.88, 0.45, 0.24 * strong), Color(1.0, 0.8, 0.3, 0.0), Color(1.0, 0.8, 0.3, 0.0)]))
			draw_texture_rect(Ui.halo(), Rect2(mid - Vector2(230, 230), Vector2(460, 460)), false, Color(1.0, 0.85, 0.4, 0.26 * strong))
		for b in paper:
			if b.w <= 0.0:
				draw_set_transform(b.p, b.a * 0.35 + b.k, Vector2(1.0, cos(b.a)))
				draw_rect(Rect2(-4.5, -3, 9, 6), b.c if cos(b.a) > 0.0 else b.c.darkened(0.25))
		var gold := Ui.glyph("coin", 32)
		for b in bits:
			if b.w > 0.0:
				continue
			var turn := cos(b.a)
			draw_set_transform(b.p, 0.0, Vector2(maxf(absf(turn), 0.16), 1.0))
			draw_circle(Vector2(1.6 * signf(turn), 0.6), b.s, Color("8a5a00"))
			draw_texture_rect(gold, Rect2(Vector2(-b.s, -b.s), Vector2(b.s, b.s) * 2.0), false, Color.WHITE.darkened(0.28 * (1.0 - absf(turn))))
		draw_set_transform(Vector2.ZERO)
		for x in words:
			var grow := minf(x.t / 0.18, 1.0)
			var px := int(x.px * (0.5 + 0.5 * grow + 0.16 * sin(grow * PI)))
			var f := Ui.font(true)
			var s: String = x.s if x.n == 0 else "+" + Ui.commas(int(x.n * (1.0 - pow(1.0 - minf(x.t / 0.55, 1.0), 3.0))))
			var full: String = x.s if x.n == 0 else "+" + Ui.commas(x.n)
			var p := Vector2(size.x / 2.0 - f.get_string_size(full, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2.0, size.y * 0.5 - x.t * 24.0 + [0, 40, -40, 80, -80][x.line])
			var c: Color = x.c
			c.a = clampf((x.long - x.t) / 0.5, 0.0, 1.0)
			draw_string_outline(f, p + Vector2(0, 3), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 12, Color(0, 0, 0, c.a * 0.35))
			draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 9, Color(0.05, 0.05, 0.1, c.a * 0.9))
			draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, c)
			draw_string(f, p - Vector2(0, 1), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(1, 1, 1, c.a * 0.22))

class CoinStage extends Stage:
	var spin := 0.0
	var up := 0.0
	var state := 0
	var from := 0.0
	var to := 0.0
	var fall := 0.0
	var d := {}
	var mine := "heads"
	var shown := ""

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
		shown = ""
		m.sound("flip")

	func play_out(r: Dictionary) -> void:
		d = r

	func cancel() -> void:
		state = 0
		spin = 0.0

	func step(delta: float) -> void:
		if state == 1:
			fall += delta
			spin += delta * 21.0
			up = 1.0 - pow(1.0 - minf(fall / 0.5, 1.0), 2.0)
			if not d.is_empty() and fall > 0.62:
				state = 2
				fall = 0.0
				from = spin
				to = ceilf((spin + TAU * 2.0) / TAU) * TAU + (0.0 if d.r == "heads" else PI)
		elif state == 2:
			fall += delta / 0.62
			var p := minf(fall, 1.0)
			spin = lerpf(from, to, p)
			up = 1.0 - p * p
			if fall >= 1.0:
				m.sound("coinland")
				state = 3
				fall = 0.0
				shown = d.r
		elif state == 3:
			fall += delta
			up = absf(sin(fall * 13.0)) * 0.14 * maxf(1.0 - fall / 0.34, 0.0)
			spin = to + sin(fall * (20.0 + fall * 46.0)) * 0.62 * pow(maxf(1.0 - fall / 0.72, 0.0), 1.4)
			if fall > 0.42 and not d.is_empty():
				var r := d
				d = {}
				home.finished(r)
			if fall > 0.74:
				state = 0
				spin = 0.0 if shown == "heads" else PI

	func _draw() -> void:
		felt()
		var ground := Vector2(size.x / 2.0, size.y * 0.7)
		light(ground - Vector2(0, 90), 260.0, Color(1, 1, 0.85, 0.16))
		for k in 3:
			oval(ground + Vector2(0, 40), 96.0 - up * 46.0 - k * 9.0, 19.0 - up * 9.0 - k * 2.0, Color(0, 0, 0, 0.17 - up * 0.1))
		var at := ground - Vector2(0, up * (size.y * 0.44) + (sin(t * 2.0) * 1.5 if state == 0 else 0.0))
		var turn := cos(spin) if state != 0 else cos(spin) * 0.84
		var flat := maxf(absf(turn), 0.035)
		var r := 68.0
		var thick := 13.0 * sqrt(1.0 - flat * flat) + 2.0
		for i in int(thick):
			draw_set_transform(at + Vector2(0, thick - i), 0.0, Vector2(1.0, flat))
			disc(Vector2.ZERO, r, Color("7a5000").lerp(Color("d09a1c"), i / thick))
		draw_set_transform(Vector2.ZERO)
		if thick > 5.0:
			for i in 33:
				var a := i / 32.0 * PI
				var e := at + Vector2(cos(a) * r, sin(a) * r * flat)
				draw_line(e + Vector2(0, 1), e + Vector2(0, thick - 1.0), Color(0.36, 0.22, 0.0, 0.5), 1.0)
		draw_set_transform(at, 0.0, Vector2(1.0, flat))
		draw_texture_rect(Ui.glyph("heads" if turn > 0.0 else "tails", 192), Rect2(-r, -r, r * 2.0, r * 2.0), false, Color.WHITE.lerp(Color("c99a30"), (1.0 - flat) * 0.55))
		draw_set_transform(Vector2.ZERO)
		var g := fposmod(t * 0.45, 2.2) - 0.6
		if g < 1.0 and g > 0.0 and state == 0:
			var gx := lerpf(-r, r, g)
			var gy := sqrt(maxf(r * r - gx * gx, 0.0)) * flat
			draw_line(at + Vector2(gx + 6, -gy * 0.96), at + Vector2(gx - 6, gy * 0.96), Color(1, 1, 0.9, 0.5 * sin(g * PI)), 7.0, true)
		for side in [["HEADS", 0.14, "heads"], ["TAILS", 0.86, "tails"]]:
			var lit: bool = home.pick == side[2]
			var c := Vector2(size.x * side[1], size.y * 0.46)
			var won: bool = shown == side[2]
			if won:
				light(c, 80.0, Color(1.0, 0.85, 0.35, 0.35 + 0.15 * sin(t * 6.0)))
			plate(Rect2(c.x - 52, c.y - 62, 104, 124), Color(0, 0, 0, 0.4 if lit else 0.2), Color("ffd447") if lit else Color(1, 1, 1, 0.12), 12)
			draw_texture_rect(Ui.glyph(side[2], 192), Rect2(c.x - 29, c.y - 50, 58, 58), false, Color(1, 1, 1, 1.0 if lit or won else 0.5))
			say(c + Vector2(0, 26), side[0], 15, Color("ffe38a") if lit or won else Color(1, 1, 1, 0.65))
			if lit:
				say(c + Vector2(0, 45), "YOUR CALL", 10, Color(1, 1, 1, 0.8))

class SlotStage extends Stage:
	const FACES := ["7", "BAR", "BELL", "CHRY", "LMN"]
	var strips: Array = []
	var at := [0.0, 0.0, 0.0]
	var mode := [0, 0, 0]
	var from := [0.0, 0.0, 0.0]
	var to := [0.0, 0.0, 0.0]
	var when := [0.0, 0.0, 0.0]
	var long := [0.6, 0.6, 0.6]
	var knock := [0.0, 0.0, 0.0]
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
		m.sound("lever")

	func play_out(r: Dictionary) -> void:
		d = r

	func cancel() -> void:
		mode = [0, 0, 0]
		for i in 3:
			at[i] = roundf(at[i])

	func step(delta: float) -> void:
		lever = maxf(lever - delta * 2.2, 0.0)
		flash = maxf(flash - delta, 0.0)
		for i in 3:
			knock[i] = maxf(knock[i] - delta * 5.0, 0.0)
		if not busy():
			return
		clock += delta
		var turning := mode.count(1)
		if turning > 0 and clock > 0.12:
			m.bed("reels", 0.35 + 0.22 * turning, 0.94 + 0.04 * turning)
		for i in 3:
			if mode[i] == 1:
				at[i] += delta * 21.0 * minf(clock * 5.0, 1.0)
				if not d.is_empty() and clock > 0.6 + i * 0.38 and (i == 0 or mode[i - 1] == 0):
					var target := int(at[i]) + 5
					while strips[i][posmod(target, 15)] != d.reels[i]:
						target += 1
					var tease: bool = i == 2 and d.reels[0] == d.reels[1]
					from[i] = at[i]
					if tease:
						target += 15
						m.sound("tease")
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
					m.sound("flap", 0.9 + p * 0.4, 0.7)
				if when[i] >= 1.0:
					at[i] = to[i]
					mode[i] = 0
					knock[i] = 1.0
					m.sound("reelstop", 1.0 + i * 0.07)
		if not busy():
			var r := d
			d = {}
			flash = 2.4 if int(r.net) > 0 else 0.0
			home.finished(r)

	func bulb(p: Vector2, lit: bool) -> void:
		if lit:
			light(p, 13.0, Color(1.0, 0.8, 0.35, 0.75))
		disc(p, 4.2, Color("5a3410"))
		disc(p, 3.3, Color("fff3c0") if lit else Color("a8722a"))
		disc(p - Vector2(1, 1), 1.1, Color(1, 1, 1, 0.95 if lit else 0.35))

	func _draw() -> void:
		felt(Color("6a1522"), Color("22060c"))
		light(size / 2.0, size.x * 0.55, Color(1.0, 0.45, 0.35, 0.22))
		var cab := Rect2(size.x / 2.0 - 184.0, 12, 368, size.y - 24)
		for k in 3:
			plate(Rect2(cab.position + Vector2(-4 - k * 4, 6 + k * 2), cab.size + Vector2(8 + k * 8, k * 3)), Color(0, 0, 0, 0.14), Color.TRANSPARENT, 20)
		plate(cab.grow(4), ["ffe9a0", 0.0, "c98a1e", 0.25, "fff0b8", 0.5, "a86c10", 0.8, "f1c75a", 1.0], Color("5a3a08"), 18)
		plate(cab, ["f04a5c", 0.0, "b81b2f", 0.45, "7a0d1c", 1.0], Color("5a0a14"), 14)
		var frame := Rect2(cab.position.x + 30, cab.position.y + 48, 308, cab.size.y - 78)
		var cell := frame.size.y / 3.0
		var mid := frame.get_center().y
		var wide_one := frame.size.x / 3.0
		plate(frame.grow(9), ["fff2c0", 0.0, "b57a14", 0.3, "ffe9a0", 0.55, "8a5a0a", 1.0], Color("4a2e04"), 8)
		draw_rect(frame, Color("15100c"))
		var on := flash > 0.0 and int(t * 7.0) % 2 == 0
		for i in 3:
			var x := frame.position.x + i * wide_one
			var window := Rect2(x + 3, frame.position.y, wide_one - 6, frame.size.y)
			draw_texture_rect(Ui.grad(["6f6b60", 0.0, "e9e4d4", 0.22, "ffffff", 0.5, "e9e4d4", 0.78, "6f6b60", 1.0]), window, false)
			if flash > 0.0:
				draw_rect(Rect2(window.position.x, mid - cell / 2.0, window.size.x, cell), Color(1.0, 0.85, 0.25, 0.42 if on else 0.2))
			var base := floorf(at[i])
			var fast: float = 1.0 if mode[i] == 1 and clock > 0.12 else (clampf((1.0 - when[i]) * 1.4, 0.0, 1.0) * 0.6 if mode[i] == 2 and long[i] < 1.0 else 0.0)
			for k in range(-2, 3):
				var y: float = mid + (base + k - at[i]) * -cell + sin(knock[i] * PI) * 5.0
				var off := (y - mid) / (frame.size.y / 2.0)
				if absf(off) > 1.35:
					continue
				var px := minf(cell * 0.82, 84.0)
				var bend := cos(clampf(off, -1.3, 1.3) * 0.75)
				var r := Rect2(x + wide_one / 2.0 - px / 2.0, y - px * bend / 2.0, px, px * bend)
				var pic := Ui.glyph(strips[i][posmod(int(base) + k, 15)], 128)
				if fast > 0.0:
					for g in 5:
						var s := (g - 2) * 13.0 * fast
						crop(pic, Rect2(r.position + Vector2(0, s), r.size), window, Color(1, 1, 1, lerpf(0.5, 0.26, fast)))
				else:
					if flash > 0.0 and k == 0:
						r = r.grow(4.0 + 4.0 * sin(t * 9.0 + i))
					else:
						crop(pic, Rect2(r.position + Vector2(2, 4), r.size), window, Color(0, 0, 0, 0.16))
					crop(pic, r, window, Color.WHITE)
			draw_texture_rect(Ui.grad(["000000b0", 0.0, "00000000", 0.3, "00000000", 0.7, "000000b0", 1.0]), window, false)
		plate(Rect2(cab.position + Vector2(1, 1), Vector2(cab.size.x - 2, 38)), ["f04a5c", 0.0, "d8364a", 1.0], Color.TRANSPARENT, [13, 13, 0, 0])
		draw_texture_rect(Ui.grad(["fff2c0", 0.0, "b57a14", 1.0]), Rect2(frame.position.x - 9, frame.position.y - 9, frame.size.x + 18, 9), false)
		draw_texture_rect(Ui.grad(["b57a14", 0.0, "8a5a0a", 1.0]), Rect2(frame.position.x - 9, frame.end.y, frame.size.x + 18, 9), false)
		plate(Rect2(cab.position.x + 1, frame.end.y + 9, cab.size.x - 2, cab.end.y - frame.end.y - 10), ["8a1322", 0.0, "7a0d1c", 1.0], Color.TRANSPARENT, [0, 0, 13, 13])
		for i in range(1, 3):
			draw_texture_rect(Ui.grad(["fff2c0", 0.0, "b57a14", 0.5, "ffe9a0", 1.0], true), Rect2(frame.position.x + i * wide_one - 3, frame.position.y, 6, frame.size.y), false)
		draw_colored_polygon(PackedVector2Array([frame.position + Vector2(18, 0), frame.position + Vector2(84, 0), Vector2(frame.position.x + 24, frame.end.y), Vector2(frame.position.x, frame.end.y), Vector2(frame.position.x, frame.position.y + 60)]), Color(1, 1, 1, 0.1))
		draw_colored_polygon(PackedVector2Array([frame.position + Vector2(104, 0), frame.position + Vector2(124, 0), Vector2(frame.position.x + 64, frame.end.y), Vector2(frame.position.x + 44, frame.end.y)]), Color(1, 1, 1, 0.08))
		var line := Color("ffe45a") if on else Color("e02a3a")
		if on:
			light(Vector2(frame.get_center().x, mid), 170.0, Color(1.0, 0.85, 0.3, 0.3))
		draw_line(Vector2(frame.position.x, mid), Vector2(frame.end.x, mid), Color(line, 0.9 if on else 0.4), 3.0 if on else 1.5)
		for side in [-1.0, 1.0]:
			var tip := Vector2(frame.position.x - 2 if side < 0 else frame.end.x + 2, mid)
			fill([tip + Vector2(9 * -side, 0), tip + Vector2(6 * side, -9), tip + Vector2(6 * side, 9)], line)
		var name_plate := Rect2(size.x / 2.0 - 104, cab.position.y + 7, 208, 26)
		plate(name_plate, ["3a0710", 0.0, "1a0308", 1.0], Color("ffcf5a"), 13)
		say(name_plate.get_center(), "LUCKY SEVENS", 15, Color("ffe38a") if int(t * 2.0) % 8 != 0 or busy() else Color("fff8dc"))
		var ring := cab.grow(-9)
		for i in 44:
			var p := i / 44.0 * 4.0
			var side := int(p)
			var q := p - side
			var spot: Vector2 = [Vector2(q, 0), Vector2(1, q), Vector2(1.0 - q, 1), Vector2(0, 1.0 - q)][side]
			if side == 0 and absf(q - 0.5) < 0.33:
				continue
			bulb(ring.position + spot * ring.size, (i + int(t * (13.0 if flash > 0.0 or busy() else 2.5))) % 4 == 0 or on)
		var pivot := Vector2(cab.end.x + 15, size.y * 0.58)
		var pull := sin(minf(lever, 1.0) * PI)
		var knob := pivot + Vector2(17 + pull * 6.0, lerpf(-104.0, 64.0, pull))
		plate(Rect2(cab.end.x + 3, pivot.y - 26, 22, 52), ["fff2c0", 0.0, "b57a14", 0.5, "8a5a0a", 1.0], Color("4a2e04"), 6)
		disc(pivot, 9, Color("6b6f7a"))
		draw_line(pivot, knob, Color("7e8593"), 9.0, true)
		draw_line(pivot + Vector2(-1.5, 0), knob + Vector2(-1.5, 0), Color("eef1f6"), 3.5, true)
		orb(knob, 15, Color("e8394b"))

class DiceStage extends Stage:
	const NORMALS := {1: Vector3.UP, 6: Vector3.DOWN, 2: Vector3.BACK, 5: Vector3.FORWARD, 3: Vector3.RIGHT, 4: Vector3.LEFT}
	const PIPS := {1: [[0, 0]], 2: [[-1, -1], [1, 1]], 3: [[-1, -1], [0, 0], [1, 1]], 4: [[-1, -1], [1, -1], [-1, 1], [1, 1]], 5: [[-1, -1], [1, -1], [0, 0], [-1, 1], [1, 1]], 6: [[-1, -1], [1, -1], [-1, 0], [1, 0], [-1, 1], [1, 1]]}
	var state := 0
	var clock := 0.0
	var d := {}
	var face := [3, 4]
	var turn := [Quaternion.IDENTITY, Quaternion.IDENTITY]
	var start_turn := [Quaternion.IDENTITY, Quaternion.IDENTITY]
	var axis := [Vector3(1, 0.4, 0.2), Vector3(-0.6, 0.5, 1)]
	var yaw := [0.42, -0.5]
	var hop := [0.0, 0.0]
	var slide := 0.0
	var sum := ""
	var good := false

	func set_up() -> void:
		id = "dice"
		word = "ROLL"
		for i in 2:
			turn[i] = lying(face[i], yaw[i])

	func rules() -> Array:
		return [["Doubles", "x3"], ["Total of 7 or 11", "x2"]]

	func busy() -> bool:
		return state != 0

	func lying(n: int, around: float) -> Quaternion:
		var q := Quaternion(Vector3.RIGHT, PI) if n == 6 else (Quaternion.IDENTITY if n == 1 else Quaternion(NORMALS[n], Vector3.UP))
		return (Quaternion(Vector3.UP, around) * q).normalized()

	func start(_bet: int, _pick: String) -> void:
		state = 1
		clock = 0.0
		sum = ""
		good = false
		for i in 2:
			axis[i] = Vector3(randf_range(-1, 1), randf_range(-0.5, 0.5), randf_range(-1, 1)).normalized()

	func play_out(r: Dictionary) -> void:
		d = r

	func cancel() -> void:
		state = 0
		hop = [0.0, 0.0]

	func step(delta: float) -> void:
		if state == 0:
			return
		clock += delta
		if state == 1:
			m.bed("shake", 0.85, 1.0 + 0.06 * sin(clock * 9.0))
			slide = minf(slide + delta * 5.0, 1.0)
			for i in 2:
				hop[i] = 46.0 + sin(clock * 15.0 + i * 1.7) * 13.0
				turn[i] = (Quaternion(axis[i], delta * 14.0) * turn[i]).normalized()
				axis[i] = (axis[i] + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * delta * 3.0).normalized()
			if not d.is_empty() and clock > 0.8:
				state = 2
				clock = 0.0
				face = [int(d.a), int(d.b)]
				yaw = [randf_range(0.25, 0.6), randf_range(-0.6, -0.25)]
				start_turn = turn.duplicate()
				m.sound("diceland")
		else:
			var p := minf(clock / 0.62, 1.0)
			slide = 1.0 - p
			for i in 2:
				hop[i] = 52.0 * absf(cos(minf(p * 1.12 + i * 0.05, 1.0) * PI * 2.5)) * pow(1.0 - p, 1.5)
				var left := pow(1.0 - p, 1.7)
				turn[i] = (Quaternion(axis[i], left * (7.5 + i)) * start_turn[i].slerp(lying(face[i], yaw[i]), minf(p * 1.6, 1.0))).normalized()
			if clock > 0.74:
				state = 0
				for i in 2:
					turn[i] = lying(face[i], yaw[i])
					hop[i] = 0.0
				sum = "%d + %d = %d" % [face[0], face[1], face[0] + face[1]]
				var r := d
				good = int(r.net) > 0
				d = {}
				home.finished(r)

	func die(at: Vector2, q: Quaternion, h: float) -> void:
		var view := Basis(Vector3.RIGHT, 0.98)
		var sun := Vector3(-0.35, 0.85, 0.45).normalized()
		var all := PackedVector2Array()
		var faces: Array = []
		for n in NORMALS:
			var up: Vector3 = q * NORMALS[n]
			var side: Vector3 = q * (Vector3.RIGHT if absf(NORMALS[n].x) < 0.5 else Vector3.UP)
			var over := up.cross(side)
			var pts := PackedVector2Array()
			for k in 28:
				var a := k / 28.0 * TAU
				var c := Vector2(cos(a), sin(a))
				var s := 1.0 / pow(pow(absf(c.x), 7.0) + pow(absf(c.y), 7.0), 1.0 / 7.0)
				var v := view * (up + (side * c.x + over * c.y) * s * 0.93) * h
				pts.append(at + Vector2(v.x, -v.y))
			all.append_array(pts)
			if (view * up).z > 0.02:
				faces.append([n, up, side, over, pts])
		fill(Geometry2D.convex_hull(all), Color("cfc8b4"))
		for f in faces:
			var lit := 0.6 + 0.4 * maxf(f[1].dot(sun), 0.0)
			fill(f[4], Color("fffdf5").lerp(Color("8f8873"), 1.0 - lit))
			for p in PIPS[f[0]]:
				var red: bool = f[0] == 1
				var ring := PackedVector2Array()
				var inner := PackedVector2Array()
				for k in 18:
					var a := k / 18.0 * TAU
					for w in [[ring, 0.17 if not red else 0.26, 0.0], [inner, 0.13 if not red else 0.21, 0.02]]:
						var v: Vector3 = view * (f[1] + f[2] * (p[0] * 0.5 + cos(a) * w[1]) + f[3] * (p[1] * 0.5 + sin(a) * w[1] - w[2])) * h
						w[0].append(at + Vector2(v.x, -v.y))
				fill(ring, Color("8c1420") if red else Color("15171c"))
				fill(inner, Color("d3283c") if red else Color("343842"))

	func _draw() -> void:
		felt()
		var mid := Vector2(size.x / 2.0, size.y * 0.5)
		light(mid, 300.0, Color(1, 1, 0.85, 0.15))
		oval_line(mid + Vector2(0, 26), 262, 128, Color(1, 1, 1, 0.13), 2.5)
		oval_line(mid + Vector2(0, 26), 250, 119, Color(1, 1, 1, 0.07), 1.5)
		say(mid + Vector2(0, -128), "DOUBLES PAY 3 TO 1", 13, Color(1, 1, 1, 0.2), true, false)
		for i in 2:
			var at := mid + Vector2((-92.0 if i == 0 else 92.0) * lerpf(1.0, 0.62, slide), 10.0 + (8.0 if i else -6.0))
			var h: float = hop[i]
			for k in 3:
				oval(at + Vector2(4, 44), 62.0 - h * 0.28 - k * 7.0, 25.0 - h * 0.12 - k * 3.0, Color(0, 0, 0, 0.17 - h * 0.0012))
			if good:
				light(at, 105.0, Color(1.0, 0.85, 0.3, 0.3 + 0.12 * sin(t * 6.0)))
			die(at - Vector2(0, h), turn[i], 43.0)
		if sum != "":
			var q := Rect2(size.x / 2.0 - 92, size.y - 62, 184, 40)
			plate(q, Color(0, 0, 0, 0.5), Color("ffd447") if good else Color(1, 1, 1, 0.2), 20)
			say(q.get_center(), sum, 20, Color("ffe38a") if good else Color.WHITE)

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
			m.bed("ball", 1.0, 1.12)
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
			if p < 0.62:
				m.bed("ball", 1.0 - p * 0.7, 1.12 - p * 0.5)
			elif int(before / TAU * 37.0) != int((ball - wheel) / TAU * 37.0):
				m.sound("fret", randf_range(0.92, 1.12), 0.9)
			if clock >= 2.95 and clock - delta < 2.95:
				m.sound("drop")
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
		var r := minf(size.y / 2.0 - 34.0, 146.0)
		var c := Vector2(r + 24, size.y / 2.0)
		for k in 4:
			disc(c + Vector2(4, 9), r + 20 - k * 3, Color(0, 0, 0, 0.13))
		disc(c, r + 15, Color("2e1808"))
		for k in 7:
			draw_arc(c, r + 13.0 - k * 2.0, 0, TAU, 72, Color("8a4f20").lerp(Color("c98a4a"), sin(k / 6.0 * PI)), 2.4, true)
		draw_arc(c, r + 7, PI * 1.05, PI * 1.6, 30, Color(1, 0.9, 0.7, 0.45), 4.0, true)
		disc(c, r, Color("1a0e05"))
		draw_arc(c, r - 0.5, 0, TAU, 72, Color("e6c46a"), 1.5, true)
		for i in 8:
			var v := c + Vector2.from_angle(i / 8.0 * TAU + 0.2) * (r - 5.0)
			fill([v + Vector2(0, -4), v + Vector2(3, 0), v + Vector2(0, 4), v + Vector2(-3, 0)], Color("f4dc8e"))
		for i in 37:
			var a := wheel + (i - 0.5) / 37.0 * TAU
			var pts := PackedVector2Array()
			var deep := PackedVector2Array()
			for k in 4:
				pts.append(c + Vector2.from_angle(a + k / 3.0 * TAU / 37.0) * (r - 10))
				deep.append(c + Vector2.from_angle(a + k / 3.0 * TAU / 37.0) * (r - 34))
			for k in 4:
				pts.append(c + Vector2.from_angle(a + (3 - k) / 3.0 * TAU / 37.0) * (r - 54))
				deep.append(c + Vector2.from_angle(a + (3 - k) / 3.0 * TAU / 37.0) * (r - 54))
			var hit: bool = state == 0 and last == ORDER[i]
			var col := tint(ORDER[i])
			draw_colored_polygon(pts, col.lightened(0.35 + 0.15 * sin(t * 8.0)) if hit else col)
			draw_colored_polygon(deep, Color(0, 0, 0, 0.34))
			draw_line(pts[0], pts[7], Color("e6c46a"), 1.4, true)
			var mid := wheel + i / 37.0 * TAU
			draw_set_transform(c + Vector2.from_angle(mid) * (r - 22), mid + PI / 2.0)
			say(Vector2.ZERO, str(ORDER[i]), 10, Color.WHITE, true, false)
			draw_set_transform(Vector2.ZERO)
		draw_arc(c, r - 34, 0, TAU, 72, Color("e6c46a"), 1.2, true)
		disc(c, r - 54, Color("e6c46a"))
		disc(c, r - 56, Color("4a2810"))
		for k in 10:
			disc(c, (r - 58) * (1.0 - k * 0.09), Color("5b3214").lerp(Color("a5662e"), k / 9.0))
		for i in 12:
			var v := Vector2.from_angle(wheel + i / 12.0 * TAU)
			draw_line(c + v * 20.0, c + v * (r - 60.0), Color(0.2, 0.09, 0.02, 0.35), 1.2, true)
		for i in 4:
			var v := Vector2.from_angle(wheel + i * PI / 2.0)
			draw_line(c + Vector2(1, 3), c + Vector2(1, 3) + v * 46.0, Color(0, 0, 0, 0.3), 6.0, true)
			draw_line(c, c + v * 46.0, Color("b98a2e"), 6.0, true)
			draw_line(c - Vector2(0, 1), c - Vector2(0, 1) + v * 46.0, Color("fbe8a8"), 2.0, true)
			orb(c + v * 47.0, 6, Color("e6c46a"))
		orb(c, 17, Color("e6c46a"))
		draw_arc(c, r - 44, PI * 1.08, PI * 1.45, 24, Color(1, 1, 1, 0.13), 16.0, true)
		if state != 0 or last >= 0:
			var bp := c + Vector2.from_angle(ball) * lerpf(r - 43, r - 4, clampf(out, 0.0, 1.0))
			if state != 0:
				for k in range(1, 7):
					disc(c + Vector2.from_angle(ball + k * 0.045 * (1.0 if state == 1 else clampf(1.0 - clock / 2.2, 0.0, 1.0))) * lerpf(r - 43, r - 4, clampf(out, 0.0, 1.0)), 5.0 - k * 0.5, Color(1, 1, 1, 0.16 - k * 0.02))
			disc(bp + Vector2(1.5, 3), 6.5, Color(0, 0, 0, 0.45))
			orb(bp, 6.5, Color("f4f6fa"))
		if state == 0 and last >= 0:
			disc(c, 34, Color(0, 0, 0, 0.45))
			disc(c, 31, Color("ffe38a"))
			disc(c, 28, tint(last))
			say(c, str(last), 28)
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
				for k in 3:
					var at := chip + Vector2(0, 3 - k * 3)
					disc(at + Vector2(1, 2), 12, Color(0, 0, 0, 0.3))
					disc(at, 12, Color("1d4fae") if k < 2 else Color("2f6bd8"))
					for i in 6:
						draw_arc(at, 10.2, i / 6.0 * TAU, i / 6.0 * TAU + 0.45, 5, Color.WHITE, 3.2, true)
				disc(chip - Vector2(0, 3), 7, Color("f4f6fa"))
				disc(chip - Vector2(0, 3), 5.6, Color("2f6bd8"))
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
					m.sound("chip", randf_range(0.95, 1.08))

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
				m.sound("peg", pow(2.0, [0, 2, 4, 7, 9, 12, 14, 16, 19, 21][int(b.t) - 1] / 12.0), 0.75)
		var landed := balls.filter(func(b): return b.t >= 11.3)
		balls = balls.filter(func(b): return b.t < 11.3)
		for b in landed:
			lit[int(b.d.slot)] = t
			m.sound("bucket", pow(2.0, [0, 2, 4, 7, 12, 19][absi(int(b.d.slot) - 5)] / 12.0))
			home.finished(b.d)

	func _draw() -> void:
		felt(Color("2c3a92"), Color("0a0d2a"))
		var g := gap_x()
		var apex := pin(0, 0) - Vector2(0, 26)
		var wing := g * 5.5
		fill([apex - Vector2(g * 0.55, 0), apex + Vector2(g * 0.55, 0), Vector2(size.x / 2.0 + wing, floor_y() + 42), Vector2(size.x / 2.0 - wing, floor_y() + 42)], Color(0.03, 0.04, 0.16, 0.5))
		draw_line(apex - Vector2(g * 0.55, 0), Vector2(size.x / 2.0 - wing, floor_y() + 42), Color("8fa2ff"), 2.5, true)
		draw_line(apex + Vector2(g * 0.55, 0), Vector2(size.x / 2.0 + wing, floor_y() + 42), Color("8fa2ff"), 2.5, true)
		for r in 10:
			for k in r + 1:
				var p := pin(r, k)
				var age := t - float(hits.get("%d,%d" % [r, k], -9.0))
				if age < 0.5:
					light(p, 24.0 + age * 40.0, Color(1.0, 0.85, 0.45, 0.9 * (1.0 - age / 0.5)))
				disc(p + Vector2(1.5, 3), 5.5, Color(0, 0, 0, 0.35))
				orb(p, 5.5, Color("fff0c0") if age < 0.18 else Color("b9c4ee"))
		for i in 11:
			var x := size.x / 2.0 + (i - 5) * g
			var since := t - float(lit.get(i, -9.0))
			var drop := 7.0 * maxf(1.0 - since / 0.3, 0.0)
			var edge := absf(i - 5) / 5.0
			var c := Color("f2c230").lerp(Color("e0263a"), edge)
			var q := Rect2(x - g / 2.0 + 2, floor_y() + drop, g - 4, 34)
			if since < 0.9:
				light(q.get_center() - Vector2(0, 8), 62.0, Color(c.lightened(0.4), 0.9 * (1.0 - since / 0.9)))
			plate(q.grow_individual(0, 0, 0, 5), c.darkened(0.55), Color.TRANSPARENT, 7)
			plate(q, [c.lightened(0.38 if since > 0.3 else 0.7).to_html(false), 0.0, c.to_html(false), 0.45, c.darkened(0.18).to_html(false), 1.0], Color(1, 1, 1, 0.28), 7)
			say(q.get_center(), ("%.1f" % PAYS[i]).trim_suffix(".0") + "x", 13, Color("241a00") if edge < 0.5 else Color.WHITE, true, false)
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
			var trail: Array = b.get_or_add("trail", [])
			trail.push_front(p)
			if trail.size() > 9:
				trail.resize(9)
			for q in range(trail.size() - 1, 0, -1):
				light(trail[q], 13.0 - q, Color(1.0, 0.6, 0.2, 0.42 * (1.0 - q / 9.0)))
			disc(p + Vector2(2, 5), 8.5, Color(0, 0, 0, 0.3))
			orb(p, 9, Color("ff8a2a"))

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
			m.sound("launch")
		elif c.s == "bust":
			since = 0.0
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
			m.sound("till")
			home.sparkle.shower(34)
			home.sparkle.say("x%.2f" % float(c.out), Color("9dff8a"))
		return true

	func step(delta: float) -> void:
		since += delta
		if c.s == "betting":
			c.left = m.secs(c)
		if c.s == "running":
			since = m.climbed(c)
			m.bed("engine", 0.8, 0.75 + log(mult()) * 0.42)
			if randf() < delta * 60.0:
				smoke.append([tip() + Vector2(-20, 13) + Vector2(randf_range(-4, 4), randf_range(-4, 4)), t])
		smoke = smoke.filter(func(s): return t - s[1] < 1.1)
		home.crash_button(self)

	func tip() -> Vector2:
		var p := minf(since / 9.0, 1.0) if c.s == "running" else 1.0
		return Vector2(lerpf(70, size.x - 120, p), lerpf(size.y - 52, 74, pow(p, 1.8)))

	func _draw() -> void:
		var hot: bool = c.s == "bust" and since < 0.25
		felt(Color("5a1a2c") if hot else Color("1a2260"), Color("05071a"))
		if c.s == "bust" and since < 0.5:
			var hard := 11.0 * (1.0 - since / 0.5)
			draw_set_transform(Vector2(randf_range(-hard, hard), randf_range(-hard, hard)))
		var drift := since * 0.06 * mult() if c.s == "running" else t * 0.004
		light(Vector2(size.x * 0.24, size.y * 0.2), 210, Color(0.55, 0.25, 0.85, 0.26))
		light(Vector2(size.x * 0.72, size.y * 0.62), 260, Color(0.15, 0.45, 0.95, 0.24))
		for s in stars:
			var p := Vector2(fposmod(s[0].x - drift * s[1], 1.0), fposmod(s[0].y + drift * 0.5 * s[1], 1.0)) * size
			var tw: float = 0.45 + 0.4 * sin(t * s[1] * 2.0 + s[0].x * 40.0)
			if c.s == "running":
				draw_line(p, p + Vector2(1.0, -0.5) * s[1] * minf(3.0 * mult(), 22.0), Color(1, 1, 1, tw * 0.6), s[1], true)
			disc(p, s[1], Color(1, 1, 1, tw))
			if s[1] > 1.45:
				light(p, 8.0, Color(0.8, 0.9, 1.0, tw * 0.7))
		var world := Vector2(size.x * 0.83 - fposmod(drift * 90.0, size.x * 1.5), size.y * 0.27 + fposmod(drift * 40.0, size.y * 1.4) * 0.5)
		light(world, 86, Color(1.0, 0.65, 0.4, 0.3))
		disc(world, 36, Color("7a3a4a"))
		disc(world - Vector2(5, 5), 30.5, Color("b85f58"))
		disc(world - Vector2(9, 9), 23, Color("e08d68"))
		light(world - Vector2(13, 13), 25, Color(1.0, 0.9, 0.7, 0.55))
		draw_set_transform(world, -0.35, Vector2(1.0, 0.26))
		draw_arc(Vector2.ZERO, 58, -0.35, PI + 0.35, 44, Color(1.0, 0.85, 0.65, 0.75), 5.0, true)
		draw_arc(Vector2.ZERO, 67, -0.3, PI + 0.3, 44, Color(1.0, 0.85, 0.65, 0.35), 3.0, true)
		draw_set_transform(Vector2.ZERO)
		for i in 5:
			draw_line(Vector2(46, size.y - 40 - i * 52), Vector2(size.x - 14, size.y - 40 - i * 52), Color(1, 1, 1, 0.06), 1.0)
		var end := tip()
		if c.s == "running" or c.s == "bust":
			var pts := PackedVector2Array()
			for i in 41:
				var q := i / 40.0
				pts.append(Vector2(lerpf(46, end.x, q), lerpf(size.y - 40, end.y, pow(q, 1.8))))
			var line := Color("ff5a5a") if c.s == "bust" else Color("7dff8c")
			if end.x > 60:
				var under := pts.duplicate()
				var tones := PackedColorArray()
				for p in pts:
					tones.append(Color(line, 0.34))
				for i in range(pts.size() - 1, -1, -1):
					under.append(Vector2(pts[i].x, size.y - 38))
					tones.append(Color(line, 0.0))
				for i in 40:
					draw_polygon(PackedVector2Array([pts[i], pts[i + 1], Vector2(pts[i + 1].x, size.y - 38), Vector2(pts[i].x, size.y - 38)]), PackedColorArray([Color(line, 0.34), Color(line, 0.34), Color(line, 0.02), Color(line, 0.02)]))
			draw_polyline(pts, Color(line, 0.16), 15.0, true)
			draw_polyline(pts, Color(line, 0.35), 8.0, true)
			draw_polyline(pts, line.lightened(0.35), 3.0, true)
		for s in smoke:
			var age: float = t - s[1]
			var q := age / 1.1
			light(s[0] + Vector2(-age * 46.0, age * 34.0), 9.0 + age * 32.0, Color("fff0c0").lerp(Color("7f86b0"), minf(q * 2.4, 1.0)) * Color(1, 1, 1, 0.62 * (1.0 - q)))
		if c.s == "bust":
			if since < 1.6:
				var q := since / 1.6
				light(end, 90.0 + 190.0 * sqrt(q), Color(1.0, 0.55, 0.2, 0.95 * (1.0 - q)))
				light(end, 60.0 + 60.0 * sqrt(q), Color(1.0, 0.95, 0.75, maxf(1.0 - q * 2.2, 0.0)))
				draw_arc(end, 20.0 + 230.0 * sqrt(q), 0, TAU, 60, Color(1.0, 0.8, 0.5, 0.65 * (1.0 - q)), 5.0 * (1.0 - q) + 1.0, true)
				for i in 26:
					var v := Vector2.from_angle(i * 2.4) * (60.0 + (i * 53) % 130)
					var p := end + v * (1.0 - pow(1.0 - q, 2.4)) * 1.5 + Vector2(0, 150.0 * q * q)
					light(p, 13.0 * (1.0 - q), Color(1.0, 0.6, 0.2, 1.0 - q))
					disc(p, 3.6 * (1.0 - q) + 0.4, Color("ffe0a0") if i % 3 else Color("8d96ad"))
		else:
			if c.s != "running":
				var pad := Vector2(74, size.y - 26)
				oval(pad, 46, 8, Color("39406e"))
				oval(pad - Vector2(0, 3), 46, 8, Color("6b74ad"))
				draw_line(pad + Vector2(30, -3), pad + Vector2(30, -72), Color("4b5388"), 5.0, true)
				for i in 5:
					draw_line(pad + Vector2(30, -12 - i * 13), pad + Vector2(17, -12 - i * 13), Color("4b5388"), 2.0, true)
				light(pad + Vector2(30, -74), 13, Color(1.0, 0.25, 0.25, 0.5 + 0.5 * sin(t * 5.0)))
			var shiver := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (1.3 if c.s == "running" or c.s == "betting" and float(c.left) < 3.0 else 0.0)
			rocket((end if c.s == "running" else Vector2(74, size.y - 66)) + shiver, -0.55 if c.s == "running" else 0.0, c.s == "running")
		draw_set_transform(Vector2.ZERO)
		var mid := Vector2(size.x / 2.0, size.y * 0.42)
		match str(c.s):
			"running", "bust":
				light(mid, 150.0, Color(Color("ff4a4a") if c.s == "bust" else Color("7dff8c"), 0.16))
				say(mid, "x%.2f" % mult(), 64 + int(3.0 * sin(t * 6.0)) if c.s == "running" else 64, Color("ff7a7a") if c.s == "bust" else Color.WHITE.lerp(Color("ffe38a"), clampf((mult() - 1.5) / 4.0, 0.0, 1.0)))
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
		var tilt_by := lean + PI / 2.0 + 0.1 if burning else 0.0
		if burning:
			var tail := at + Vector2(0, 30).rotated(tilt_by)
			light(tail, 48.0 + randf() * 12.0, Color(1.0, 0.55, 0.15, 0.7))
		draw_set_transform(at, tilt_by)
		if burning:
			var f := 34.0 + randf() * 16.0
			fill([Vector2(-8, 23), Vector2(8, 23), Vector2(4, 23 + f * 0.6), Vector2(0, 23 + f), Vector2(-4, 23 + f * 0.6)], Color("ff7a1e"))
			fill([Vector2(-5, 23), Vector2(5, 23), Vector2(0, 23 + f * 0.66)], Color("ffd24a"))
			fill([Vector2(-2.6, 23), Vector2(2.6, 23), Vector2(0, 23 + f * 0.36)], Color("fffbe6"))
		draw_texture_rect(Ui.glyph("rocket", 192), Rect2(-38, -45, 76, 76), false)
		draw_set_transform(Vector2.ZERO)

class RaceStage extends Stage:
	const SILKS := ["e23a4c", "2f7df0", "f2b012", "35a344", "a040e6"]
	const TRIM := ["ffffff", "ffe27a", "20232b", "ffffff", "ffd447"]
	const COATS := ["7a4522", "2e2420", "9a5f2c", "a9a6a2", "4e3020"]
	const SHAPE := [[-25, -3], [-23, -10], [-15, -12.5], [-5, -10.5], [5, -11], [12, -14], [19, -21], [25, -28], [30, -29], [35, -24], [40, -17.5], [40.5, -14], [36, -13], [31, -16.5], [27, -16], [24, -8], [22, 0], [17, 6], [8, 7.5], [-3, 6.5], [-12, 4.5], [-19, 7], [-24, 4]]
	var r := {"s": "idle", "pos": [0, 0, 0, 0, 0], "bets": []}
	var x := [0.0, 0.0, 0.0, 0.0, 0.0]
	var goal := [0.0, 0.0, 0.0, 0.0, 0.0]
	var pace := [0.0, 0.0, 0.0, 0.0, 0.0]
	var beat := [0.0, 1.3, 2.4, 3.9, 5.1]
	var win := 0
	var ended := 0.0
	var result := {}
	var dust: Array = []
	var fans: Array = []
	var flashes: Array = []
	var noise := 0.0

	func set_up() -> void:
		id = "race"
		for i in 5:
			picks.append([str(i + 1), "Horse %d" % (i + 1), "main"])
		var now = m.data.get("games", {}).get("race", {})
		if now is Dictionary and not now.is_empty():
			r = {"s": "betting"}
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
		m.sound("chip")

	func news(topic: String, d: Dictionary) -> bool:
		if topic == "race":
			if d.s == "betting" and r.s != "betting":
				x = [0.0, 0.0, 0.0, 0.0, 0.0]
				goal = x.duplicate()
				win = 0
				m.sound("bugle", 1.0, 0.8)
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
		var fastest := 0.0
		var lead := 0.0
		for i in 5:
			var was: float = x[i]
			if x[i] < goal[i] - 0.002:
				x[i] = move_toward(x[i], goal[i], delta * maxf((goal[i] - x[i]) * 1.5, 0.05))
			var speed: float = (x[i] - was) / maxf(delta, 0.001)
			var want := clampf(0.55 + speed * 4.0, 0.0, 1.0) if r.s == "running" or win > 0 and ended < 1.9 else 0.0
			pace[i] = move_toward(pace[i], want, delta * (2.4 if want > pace[i] else 1.3))
			beat[i] += delta * lerpf(0.0, 15.5, pace[i])
			fastest = maxf(fastest, pace[i])
			lead = maxf(lead, x[i])
			if pace[i] > 0.4 and randf() < delta * 26.0 * pace[i]:
				dust.append([foot(i) + Vector2(randf_range(-30, -12), randf_range(-3, 2)), Vector2(randf_range(-46, -14), randf_range(-20, -5)), 0.0, randf_range(5.0, 11.0)])
		for p in dust:
			p[0] += p[1] * delta
			p[2] += delta
		dust = dust.filter(func(p): return p[2] < 0.75)
		if fastest > 0.05:
			m.bed("gallop", fastest * 0.9, 0.9 + 0.14 * fastest)
		noise = move_toward(noise, 0.95 if win > 0 and ended < 3.0 else (0.3 + lead * 0.6 if r.s == "running" else (0.22 if r.s == "betting" else 0.0)), delta * 0.8)
		if noise > 0.02:
			m.bed("crowd", noise)
		if noise > 0.5 and randf() < delta * 7.0 and not fans.is_empty():
			flashes.append([fans.pick_random()[0] + Vector2(randf_range(-3, 3), -4), 0.0])
		for f in flashes:
			f[1] += delta
		flashes = flashes.filter(func(f): return f[1] < 0.16)
		if win > 0:
			var before := ended
			ended += delta
			if before < 0.35 and ended >= 0.35:
				m.sound("cheer")
			if ended > 0.6 and ended < 2.2:
				for i in 5:
					goal[i] = minf(goal[i] + delta * 0.035, 1.05 if i + 1 == win else 0.985)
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

	func top() -> float:
		return 104.0

	func lane() -> float:
		return (size.y - top() - 10.0) / 5.0

	func foot(i: int) -> Vector2:
		return Vector2(lerpf(74.0, size.x - 74.0, x[i]), top() + (i + 0.5) * lane() + 24.0)

	func stand() -> void:
		draw_texture_rect(Ui.grad(["6fb7ee", 0.0, "cfeafb", 1.0]), Rect2(0, 0, size.x, top()), false)
		light(Vector2(size.x * 0.86, 4), 90.0, Color(1.0, 0.97, 0.8, 0.8))
		for i in 4:
			var c := Vector2(fposmod(i * 210.0 + t * 4.0, size.x + 160.0) - 80.0, 11.0 + (i % 2) * 7.0)
			for k in 3:
				light(c + Vector2((k - 1) * 20.0, 2.0 if k != 1 else -2.0), 22.0, Color(1, 1, 1, 0.75))
		for i in 15:
			var tx := i * size.x / 14.0
			oval(Vector2(tx, 92), 40, 30.0 + (i * 7) % 11, Color("4d9a52") if i % 2 else Color("5aa85c"))
		var a := 34.0
		var b := size.x - 34.0
		draw_texture_rect(Ui.grad(["39465e", 0.0, "5c6b88", 1.0]), Rect2(a, 22, b - a, 70), false)
		if fans.is_empty() or absf(float(get_meta("wide", 0.0)) - size.x) > 1.0:
			set_meta("wide", size.x)
			fans.clear()
			var pick := RandomNumberGenerator.new()
			pick.seed = 11
			for line in 3:
				var seats := int((b - a - 24.0) / 15.0)
				for s in seats:
					if pick.randf() < 0.06:
						continue
					fans.append([Vector2(a + 16.0 + (s + (0.5 if line % 2 else 0.0)) * 15.0, 44.0 + line * 17.0), "fan%d" % pick.randi_range(0, 11), pick.randf() * TAU, line, pick.randf()])
		var wild := clampf(noise * 1.25 - 0.2, 0.0, 1.0)
		for line in 3:
			for f in fans:
				if f[3] != line:
					continue
				var up: float = maxf(sin(t * (5.0 + f[4] * 4.0) + f[2]), 0.0) * 5.0 * wild * (1.0 if f[4] < 0.35 + wild * 0.6 else 0.0)
				var arms: bool = up > 1.6
				draw_texture_rect(Ui.glyph(f[1] + ("u" if arms else ""), 48), Rect2(f[0].x - 11.0 + sin(t * 1.3 + f[2]) * 0.5, f[0].y - 14.0 - up, 22, 22), false, Color.WHITE.darkened(0.2 - line * 0.1))
			draw_texture_rect(Ui.grad(["dfe5ee", 0.0, "9aa6ba", 1.0]), Rect2(a, 47.0 + line * 17.0, b - a, 5), false)
			draw_rect(Rect2(a, 52.0 + line * 17.0, b - a, 5 if line < 2 else 8), Color(0.12, 0.16, 0.25, 0.35))
		for f in flashes:
			light(f[0], 17.0, Color(1, 1, 1, 0.95 * (1.0 - f[1] / 0.16)))
		for i in 6:
			draw_rect(Rect2(lerpf(a + 2, b - 6, i / 5.0), 20, 4, 72), Color("c3ccda"))
		fill([Vector2(a - 14, 20), Vector2(a + 4, 8), Vector2(b - 4, 8), Vector2(b + 14, 20)], Color("b8303f"))
		draw_texture_rect(Ui.grad(["8a1f2d", 0.0, "6a1420", 1.0]), Rect2(a - 14, 20, b - a + 28, 5), false)
		var n := int((b - a + 28) / 18.0)
		for i in n:
			var fx := a - 14 + i * (b - a + 28) / n
			fill([Vector2(fx, 25), Vector2(fx + (b - a + 28) / n, 25), Vector2(fx + (b - a + 28) / n / 2.0, 31)], Color("f4f1e6") if i % 2 else Color("b8303f"))
		for i in 5:
			var pole := Vector2(lerpf(a + 20, b - 20, i / 4.0), 8)
			draw_line(pole, pole - Vector2(0, 9), Color("7a869c"), 1.5, true)
			var w := sin(t * 4.0 + i) * 1.6
			fill([pole - Vector2(0, 9), pole + Vector2(12, -7 + w), pole - Vector2(0, 4)], Color(SILKS[i]))
		draw_texture_rect(Ui.grad(["58ab4e", 0.0, "3f8a3a", 1.0]), Rect2(0, 92, size.x, 14), false)
		for i in int(size.x / 44.0) + 1:
			draw_line(Vector2(i * 44.0 + 8, 95), Vector2(i * 44.0 + 8, 105), Color("d6dbe2"), 2.5)
		draw_line(Vector2(0, 95), Vector2(size.x, 95), Color("8d95a3"), 4.0)
		draw_line(Vector2(0, 94), Vector2(size.x, 94), Color.WHITE, 3.0)

	func _draw() -> void:
		stand()
		var h := lane()
		var end := size.x - 40.0
		for i in 5:
			var y := top() + i * h
			draw_texture_rect(Ui.grad(["b98a52", 0.0, "caa067", 0.5, "ab7c46", 1.0]), Rect2(0, y, size.x, h + 1), false)
			draw_texture_rect(Ui.grain(), Rect2(0, y, size.x, h), true, Color(0.32, 0.18, 0.06, 0.5))
			for k in 4:
				draw_line(Vector2(0, y + h * (0.2 + k * 0.2)), Vector2(size.x, y + h * (0.2 + k * 0.2)), Color(0.36, 0.2, 0.08, 0.1), 1.5)
			if i > 0:
				for k in int(size.x / 26.0) + 1:
					draw_line(Vector2(k * 26.0, y), Vector2(k * 26.0 + 13.0, y), Color(1, 1, 1, 0.5), 1.5)
		for k in range(1, 4):
			var px := lerpf(74.0, end, k / 4.0)
			draw_line(Vector2(px, top() + 2), Vector2(px, size.y - 10), Color(1, 1, 1, 0.13), 2.0)
		for k in int((size.y - top() - 10.0) / 7.0):
			for q in 2:
				draw_rect(Rect2(end + q * 7.0, top() + k * 7.0, 7, 7), Color.WHITE if (k + q) % 2 == 0 else Color("20232b"))
		draw_texture_rect(Ui.grad(["4c9e3a", 0.0, "357a2b", 1.0]), Rect2(0, size.y - 10, size.x, 10), false)
		var backed := int(r.get("mine", 0)) if int(r.get("mine", 0)) > 0 else (int(result.get("mine", 0)) if not result.is_empty() else 0)
		for i in 5:
			var y := top() + (i + 0.5) * h
			var chosen: bool = home.pick == str(i + 1) if backed == 0 else backed == i + 1
			plate(Rect2(7, y - 14, 26, 28), Color(0, 0, 0, 0.3), Color.TRANSPARENT, 5)
			plate(Rect2(6, y - 15, 26, 28), Color(SILKS[i]), Color.WHITE if chosen else Color(0, 0, 0, 0.35), 5)
			say(Vector2(19, y - 1), str(i + 1), 15)
		for p in dust:
			light(p[0], p[3] * (1.0 + p[2] * 2.2), Color(0.86, 0.71, 0.5, 0.6 * (1.0 - p[2] / 0.75)))
		for i in 5:
			horse(foot(i), i, minf(h / 60.0, 1.15))
			if backed == i + 1 and r.s != "idle":
				var mark := foot(i) + Vector2(8, -72.0 * minf(h / 60.0, 1.15) - 6.0 + sin(t * 5.0) * 2.0)
				fill([mark + Vector2(-7, 0), mark + Vector2(7, 0), mark + Vector2(0, 8)], Color("ffd447"))
		var post := Vector2(end + 7.0, top())
		draw_line(post + Vector2(0, 4), post - Vector2(0, 34), Color("e9edf3"), 4.0, true)
		disc(post - Vector2(0, 38), 10, Color("c8202f"))
		disc(post - Vector2(0, 38), 6.5, Color.WHITE)
		disc(post - Vector2(0, 38), 3, Color("c8202f"))
		var cap := ""
		if r.s == "betting":
			cap = "Off in %d. Pick a horse." % ceili(float(r.left))
		elif win > 0 and ended > 0.5:
			cap = "HORSE %d WINS!" % win
		elif r.s == "idle":
			cap = "Pick a horse and place a bet to start a race."
		if cap != "":
			var wpx := Ui.font(true).get_string_size(cap, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 44.0
			var q := Rect2(size.x / 2.0 - wpx / 2.0, top() + h * 2.5 - 20, wpx, 40)
			plate(Rect2(q.position + Vector2(0, 3), q.size), Color(0, 0, 0, 0.3), Color.TRANSPARENT, 20)
			plate(q, Color(0.06, 0.07, 0.1, 0.8), Color(SILKS[win - 1]) if win > 0 else Color("ffd447"), 20)
			say(q.get_center(), cap, 18)

	func leg(hip: Vector2, phase: float, run: float, hind: bool, c: Color) -> void:
		var a := sin(phase) * 0.86 * run + (0.2 if hind else 0.0)
		var fold := maxf(cos(phase), 0.0) * 1.55 * run + (0.42 if hind else 0.0)
		var knee := hip + Vector2(sin(a), cos(a)) * 11.5
		var low := a - fold
		var hoof := knee + Vector2(sin(low), cos(low)) * 11.0
		draw_line(hip, knee, c, 6.0 if hind else 5.2, true)
		disc(knee, 2.7, c)
		draw_line(knee, hoof, c.darkened(0.12), 3.4, true)
		var toe := Vector2(sin(low + 1.2), cos(low + 1.2))
		draw_line(hoof - toe * 0.5, hoof + toe * 3.2, Color("1c1613"), 3.6, true)

	func horse(ground: Vector2, i: int, big: float) -> void:
		var run: float = pace[i]
		var b: float = beat[i]
		var coat := Color(COATS[i])
		var dark := coat.darkened(0.5) if i != 3 else Color("55524f")
		var silk := Color(SILKS[i])
		var trim := Color(TRIM[i])
		for k in 3:
			oval(ground + Vector2(4, 1), (36.0 - k * 5.0) * big, (6.0 - k) * big, Color(0.12, 0.06, 0.0, 0.17))
		var lift := (sin(b * 2.0 * 0.5 + 0.4) * 2.6 * run) + sin(t * 1.6 + i) * 0.35 * (1.0 - run)
		draw_set_transform(ground + Vector2(0, (-27.0 + lift) * big), sin(b + 1.1) * 0.055 * run, Vector2(big, big))
		leg(Vector2(-18, 1), b + 0.5, run, true, dark.lerp(coat, 0.35))
		leg(Vector2(16, 2), b + 3.0, run, false, dark.lerp(coat, 0.35))
		var tail := PackedVector2Array()
		for k in 8:
			var q := k / 7.0
			tail.append(Vector2(-23, -7) + Vector2(-q * lerpf(7.0, 24.0, run), q * lerpf(24.0, 5.0, run) + sin(b * 1.0 - q * 3.4 + t * 2.0 * (1.0 - run)) * (1.5 + 2.4 * run) * q))
		for k in 7:
			draw_line(tail[k], tail[k + 1], dark, lerpf(5.5, 2.2, k / 6.0), true)
		var nod := Vector2(sin(b + 0.3) * 2.4 + 2.0, sin(b + 0.3) * 2.0 + 3.0) * run
		var outline := PackedVector2Array()
		for p in SHAPE:
			outline.append(Vector2(p[0], p[1]) + nod * clampf((p[0] - 10.0) / 18.0, 0.0, 1.0) * (1.0 if p[1] < -8.0 else 0.0))
		var smooth := Ui.curve(outline, 4)
		fill(smooth, coat)
		var back := PackedVector2Array([Vector2(-23, -9.5), Vector2(-14, -11.8), Vector2(-4, -9.8), Vector2(6, -10.4), Vector2(6, -6.5), Vector2(-6, -5.5), Vector2(-18, -6.5)])
		fill(Ui.curve(back, 3), Color(1, 1, 1, 0.13))
		fill(Ui.curve(PackedVector2Array([Vector2(-20, 5), Vector2(-10, 3), Vector2(6, 4), Vector2(18, 3), Vector2(16, 6), Vector2(8, 7), Vector2(-4, 6)]), 3), Color(0, 0, 0, 0.16))
		var head := nod
		var mane := PackedVector2Array()
		for k in 7:
			var q := k / 6.0
			mane.append(Vector2(10, -14).lerp(Vector2(27, -30), q) + nod * q + Vector2(-2.5 - sin(b * 1.0 - q * 4.0) * 1.8 * run - 2.0 * run, -0.5))
		for k in 6:
			draw_line(mane[k], mane[k + 1], dark, 4.6, true)
		fill([Vector2(26, -28) + head, Vector2(26.5, -34.5) + head, Vector2(29.5, -28.5) + head], coat.darkened(0.12))
		if i in [0, 2]:
			fill([Vector2(31, -27) + head, Vector2(33.5, -26) + head, Vector2(38.5, -18) + head, Vector2(37, -17.5) + head], Color(1, 1, 1, 0.85))
		disc(Vector2(31, -23.5) + head, 1.5, Color("14100d"))
		disc(Vector2(31.5, -24) + head, 0.5, Color.WHITE)
		disc(Vector2(38.8, -16) + head, 0.8, Color("2a1b14"))
		draw_line(Vector2(28, -27) + head, Vector2(32, -16.5) + head, Color("1d1a18"), 1.3, true)
		draw_line(Vector2(34.5, -22) + head, Vector2(32, -16.5) + head, Color("1d1a18"), 1.3, true)
		leg(Vector2(-19, 1), b, run, true, coat)
		leg(Vector2(18, 2), b + 2.4, run, false, coat)
		var cloth := PackedVector2Array([Vector2(-16, -11), Vector2(4, -11.5), Vector2(5, 1.5), Vector2(-16, 3.5)])
		fill(cloth, silk.darkened(0.08))
		draw_polyline(PackedVector2Array([cloth[1], cloth[2], cloth[3], cloth[0]]), trim, 1.3, true)
		say(Vector2(-10.5, -3.5), str(i + 1), 10, Color.WHITE, true, false)
		var post := sin(b + 2.0) * 1.5 * run
		var seat := Vector2(lerpf(-5.0, -8.0, run), lerpf(-15.0, -19.0, run) + post)
		var neck := seat + Vector2(lerpf(2.5, 14.0, run), lerpf(-17.0, -10.0, run))
		var kn := Vector2(lerpf(5.5, 7.0, run), lerpf(-8.0, -14.0, run) + post * 0.5)
		var boot := Vector2(lerpf(2.0, -3.0, run), lerpf(3.0, -3.0, run))
		var hand := Vector2(lerpf(12.0, 19.0, run), -17.0) + nod * 0.6
		draw_line(hand, Vector2(33, -16.5) + head, Color("1d1a18"), 1.2, true)
		draw_line(seat, kn, Color("f3f1ea"), 6.4, true)
		disc(kn, 3.1, Color("f3f1ea"))
		draw_line(kn, boot, Color("17181c"), 4.6, true)
		draw_line(boot, boot + Vector2(5, 0.8), Color("17181c"), 3.6, true)
		disc(seat, 4.6, Color("f3f1ea"))
		var over := (neck - seat).normalized()
		var out := Vector2(-over.y, over.x)
		fill(Ui.curve(PackedVector2Array([seat - out * 4.6, seat - over * 2.0, seat + out * 4.6, neck + out * 4.8, neck + over * 3.0, neck - out * 5.0]), 3), silk)
		draw_line(seat.lerp(neck, 0.2) - out * 4.0, seat.lerp(neck, 0.75) + out * 4.0, trim, 2.4, true)
		var elbow := neck.lerp(hand, 0.45) + Vector2(-1.0, 4.5)
		draw_line(neck, elbow, silk.lightened(0.12), 4.6, true)
		draw_line(elbow, hand, silk.lightened(0.12), 3.8, true)
		disc(hand, 2.0, Color("f0c9a0"))
		var skull := neck + over * 4.0 + Vector2(2.0, -4.5)
		disc(skull + Vector2(1.2, 1.4), 4.0, Color("f0c9a0"))
		var hat := PackedVector2Array()
		for k in 13:
			hat.append(skull + Vector2(cos(PI + k / 12.0 * PI) * 5.2, sin(PI + k / 12.0 * PI) * 5.4 + 0.6))
		fill(hat, silk)
		draw_line(skull + Vector2(-5, 0.6), skull + Vector2(8, 0.9), trim, 1.8, true)
		draw_line(skull + Vector2(1.6, 2.0), skull + Vector2(5.0, 2.0), Color("20232b"), 2.0, true)
		draw_set_transform(Vector2.ZERO)

class RoundStage extends Stage:
	const INK := [Color("ffb35c"), Color("7db4ff")]
	var r := {"s": "idle", "why": "", "team": 0, "pot": [0, 0], "num": [0, 0], "mine": 0, "side": 0, "max": 5000, "least": 0, "cut": 0}
	var shown := [0.0, 0.0]
	var tilt := 0.5
	var over := {}
	var ended := 0.0

	func set_up() -> void:
		id = "round"
		var now = m.data.get("games", {}).get("round", {})
		if now is Dictionary and not now.is_empty():
			r = now
			shown = [float(r.pot[0]), float(r.pot[1])]

	func rules() -> Array:
		var out := [["You can only back", "your own team"], ["Winners share", "the losing bets"], ["Most you can bet", Ui.commas(int(r.max))]]
		if int(r.least) > 0:
			out.insert(2, ["Winners make at least", "%d%%" % int(r.least)])
		if int(r.cut) > 0:
			out.append(["The server keeps", "%d%% of losing bets" % int(r.cut)])
		return out

	func open_now() -> bool:
		return r.s == "betting" and str(r.why) == "" and m.secs(r) > 0.0

	func busy() -> bool:
		return asking > 0 or not open_now() or int(r.mine) >= int(r.max)

	func label() -> String:
		if open_now():
			return "ADD TO YOUR BET" if int(r.mine) > 0 else "BACK %s" % str(m.SIDES[int(r.team)]).to_upper()
		return "BETS ARE CLOSED"

	func play_out(d: Dictionary) -> void:
		m.hold_balance = false
		m.set_balance(int(d.bal))
		m.sound("coin")

	func news(topic: String, d: Dictionary) -> bool:
		if topic == "round":
			if d.s == "betting" and r.s != "betting":
				over = {}
			r = d
			return true
		if topic == "rounddone":
			over = d
			ended = 0.0
			home.fill_recent()
			if int(d.net) != 0:
				home.sparkle.say(("+" if int(d.net) > 0 else "") + Ui.commas(int(d.net)), Color("ffe38a") if int(d.net) > 0 else Color("ffb0b0"), int(d.net) >= 1000)
				m.sound("win" if int(d.net) > 0 else "lose")
				if int(d.net) > 0:
					home.sparkle.shower(40)
			else:
				m.sound("coin")
			return true
		return false

	func step(delta: float) -> void:
		ended += delta
		for i in 2:
			shown[i] = lerpf(shown[i], float(r.pot[i]), 1.0 - pow(0.004, delta))
		var all: float = shown[0] + shown[1]
		tilt = lerpf(tilt, clampf(shown[0] / all, 0.28, 0.72) if all > 0.5 else 0.5, 1.0 - pow(0.01, delta))
		home.crash_button(self)

	func gain() -> int:
		var side: int = int(r.side) if int(r.mine) > 0 else int(r.team)
		if side == 0:
			return 0
		var more: int = clampi(home.bet(), 0, maxi(int(r.max) - int(r.mine), 0)) if open_now() else 0
		var n: int = int(r.mine) + more
		var losing := int(r.pot[2 - side])
		losing -= losing * int(r.cut) / 100
		return maxi(losing * n / maxi(int(r.pot[side - 1]) + more, 1), n * int(r.least) / 100)

	func _draw() -> void:
		felt(Color("24365f"), Color("0b142b"))
		var x := size.x * tilt
		var lean := 34.0
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(x + lean, 0), Vector2(x - lean, size.y), Vector2(0, size.y)]), Color("8a3d16"))
		draw_colored_polygon(PackedVector2Array([Vector2(x + lean, 0), Vector2(size.x, 0), Vector2(size.x, size.y), Vector2(x - lean, size.y)]), Color("173f86"))
		draw_line(Vector2(x + lean, 0), Vector2(x - lean, size.y), Color(1, 1, 1, 0.75), 3.0, true)
		var mine: int = int(r.side) if int(r.mine) > 0 else int(r.team)
		for i in 2:
			var at := Vector2(x / 2.0 if i == 0 else (x + size.x) / 2.0, size.y * 0.36)
			if mine == i + 1:
				plate(Rect2(at.x - 105, at.y - 62, 210, 134), Color(1, 1, 1, 0.07 + 0.03 * sin(t * 3.0)), Color(INK[i], 0.8), 10)
			say(at - Vector2(0, 42), str(m.SIDES[i + 1]).to_upper(), 19, INK[i])
			say(at, Ui.commas(roundi(shown[i])), 38)
			say(at + Vector2(0, 34), "%d backing them" % int(r.num[i]) if int(r.num[i]) > 0 else "Nobody yet", 13, Color(1, 1, 1, 0.85), false)
			if mine == i + 1:
				say(at + Vector2(0, 57), "YOUR TEAM", 11, INK[i])
		var low := Vector2(size.x / 2.0, size.y * 0.8)
		plate(Rect2(low.x - 210, low.y - 34, 420, 68), Color(0, 0, 0, 0.55), Color(1, 1, 1, 0.2), 9)
		var top := ""
		var under := ""
		if not over.is_empty() and ended < 12.0:
			top = "YOU WON %s" % Ui.commas(int(over.net)) if int(over.net) > 0 else ("YOU LOST %s" % Ui.commas(-int(over.net)) if int(over.net) < 0 else "BET RETURNED")
			under = str(over.t)
		elif open_now():
			top = "Bets close in %d" % ceili(m.secs(r))
			under = ("You have %s on. " % Ui.commas(int(r.mine)) if int(r.mine) > 0 else "") + "If you win, you make about %s" % Ui.commas(gain())
		elif int(r.mine) > 0:
			top = "%s on %s" % [Ui.commas(int(r.mine)), m.SIDES[int(r.side)]]
			under = "If they win, you make about %s" % Ui.commas(gain())
		else:
			top = "Betting is closed" if r.s == "running" else "Waiting for a round"
			under = str(r.why) if str(r.why) != "" else "Betting opens when the next round is being set up."
		say(low - Vector2(0, 11), top, 19)
		say(low + Vector2(0, 15), under, 13, Color(1, 1, 1, 0.88), false)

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
		m.sound("chip", 0.9)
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
		felt(Color("6a35a3"), Color("1c0936"))
		var c := Vector2(size.x * 0.25, size.y * 0.45)
		light(c, 190.0, Color(0.8, 0.65, 1.0, 0.35))
		oval(c + Vector2(0, 142), 84, 12, Color(0, 0, 0, 0.35))
		fill([c + Vector2(-26, 82), c + Vector2(26, 82), c + Vector2(40, 122), c + Vector2(-40, 122)], Color("a87a1c"))
		fill([c + Vector2(-26, 82), c + Vector2(-6, 82), c + Vector2(-12, 122), c + Vector2(-40, 122)], Color("f3d67c"))
		plate(Rect2(c.x - 66, c.y + 120, 132, 20), ["ffe9a0", 0.0, "b57a14", 0.6, "7a4f08", 1.0], Color("5a3a08"), 7)
		disc(c, 96, Color("8a5a0a"))
		disc(c - Vector2(1, 1), 94, Color("f1cf6e"))
		disc(c, 88, Color("3a2360"))
		disc(c, 86, Color("e9f4ff", 0.9))
		light(c + Vector2(0, 30), 90.0, Color(0.55, 0.7, 1.0, 0.45))
		var behind := bits.duplicate()
		behind.sort_custom(func(a, b): return a.n < b.n)
		for b in behind:
			var bc := Color.from_hsv(b.n / 49.0, 0.72, 0.92)
			disc(c + b.p + Vector2(1.5, 3), 12, Color(0, 0, 0, 0.16))
			orb(c + b.p, 12.5, bc)
			disc(c + b.p, 7, Color("fffdf6"))
			say(c + b.p, str(b.n), 9, Color("20232b"), true, false)
		draw_arc(c, 82, PI * 0.1, PI * 0.42, 20, Color(0.3, 0.35, 0.8, 0.25), 9.0, true)
		draw_arc(c, 76, PI * 1.08, PI * 1.42, 20, Color(1, 1, 1, 0.75), 8.0, true)
		disc(c + Vector2.from_angle(PI * 1.52) * 76, 4, Color(1, 1, 1, 0.75))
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
		var before := floori(turn / TAU * 24.0)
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
		if state != 0 and floori(turn / TAU * 24.0) != before:
			kick = 1.0
			m.sound("flap", randf_range(0.94, 1.05))

	func _draw() -> void:
		felt(Color("1a6ae6"), Color("041b4c"))
		var c := Vector2(size.x / 2.0, size.y / 2.0 + 6)
		var r := size.y / 2.0 - 34.0
		light(c, r * 1.7, Color(0.6, 0.85, 1.0, 0.3))
		for k in 4:
			disc(c + Vector2(4, 9), r + 24 - k * 3, Color(0, 0, 0, 0.12))
		disc(c, r + 20, Color("6e4300"))
		for k in 8:
			draw_arc(c, r + 18.0 - k * 2.0, 0, TAU, 72, Color("b8790e").lerp(Color("ffe99a"), sin(k / 7.0 * PI)), 2.4, true)
		var shades := ["e23a4c", "f7f3e6", "2f7df0", "f7f3e6", "35a344", "f7f3e6", "a040e6", "f7f3e6"]
		var o := order()
		for i in 8:
			var a := turn - PI / 2.0 + i / 8.0 * TAU
			var pts := PackedVector2Array([c])
			var tones := PackedColorArray()
			var base := Color("ffb020") if o[i] == 7 else Color(shades[i])
			tones.append(base.darkened(0.3))
			for k in 11:
				pts.append(c + Vector2.from_angle(a + k / 10.0 * TAU / 8.0) * r)
				tones.append(base.lightened(0.12))
			draw_polygon(pts, tones)
			if o[i] == 7:
				for k in 5:
					light(c + Vector2.from_angle(a + 0.12 + k * 0.13) * r * (0.5 + 0.09 * ((k * 3) % 5)), 11.0, Color(1, 1, 0.8, 0.5 + 0.5 * sin(t * 5.0 + k * 1.9)))
			var mid := a + TAU / 16.0
			draw_set_transform(c + Vector2.from_angle(mid) * r * 0.69, mid)
			say(Vector2.ZERO, Ui.commas(int(prizes()[o[i]])), 21 if o[i] == 7 else 19, Color.WHITE if i % 2 == 0 and o[i] != 7 else Color("20232b"), true, i % 2 == 0 and o[i] != 7)
			draw_set_transform(Vector2.ZERO)
		for i in 8:
			var v := Vector2.from_angle(turn - PI / 2.0 + i / 8.0 * TAU)
			draw_line(c + v * 24.0, c + v * r, Color("fff3c4"), 2.5, true)
		draw_arc(c, r - 4, 0, TAU, 90, Color(0, 0, 0, 0.22), 7.0, true)
		draw_arc(c, r, 0, TAU, 90, Color("d9a53a"), 3.0, true)
		draw_arc(c, r * 0.78, PI * 1.1, PI * 1.5, 26, Color(1, 1, 1, 0.1), r * 0.3, true)
		for i in 24:
			orb(c + Vector2.from_angle(turn - PI / 2.0 + i / 24.0 * TAU) * (r + 2), 3.6, Color("f1cf6e"))
		for i in 24:
			var p := c + Vector2.from_angle((i + 0.5) / 24.0 * TAU) * (r + 12)
			var bright := (i + int(t * (12.0 if state else 3.0))) % 3 == 0
			if bright:
				light(p, 12.0, Color(1.0, 0.9, 0.5, 0.8))
			disc(p, 3.4, Color("fffbe0") if bright else Color("9a6410"))
		disc(c + Vector2(1, 4), 32, Color(0, 0, 0, 0.3))
		disc(c, 31, Color("8a5a0a"))
		disc(c, 29, Color("f1cf6e"))
		draw_texture_rect(Ui.glyph("coin", 96), Rect2(c - Vector2(26, 26), Vector2(52, 52)), false)
		var hang := c - Vector2(0, r + 25)
		draw_set_transform(hang + Vector2(2, 4), kick * -0.42)
		draw_colored_polygon(PackedVector2Array([Vector2(-11, -4), Vector2(11, -4), Vector2(3, 32), Vector2(-3, 32)]), Color(0, 0, 0, 0.3))
		draw_set_transform(hang, kick * -0.42)
		fill([Vector2(-11, -4), Vector2(11, -4), Vector2(3, 32), Vector2(-3, 32)], Color("8f1224"))
		fill([Vector2(-8, -4), Vector2(3, -4), Vector2(0, 29), Vector2(-2, 29)], Color("f04a5c"))
		draw_set_transform(Vector2.ZERO)
		orb(hang, 9, Color("f1cf6e"))

const GAMES := [["round", "The round"], ["flip", "Coinflip"], ["slots", "Slots"], ["dice", "Dice"], ["roulette", "Roulette"], ["plinko", "Plinko"], ["crash", "Crash"], ["race", "Horses"], ["ticket", "Lottery"], ["spin", "Daily spin"]]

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
			if g[0] == "round" and not has_round():
				continue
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

	func has_round() -> bool:
		return bool(m.data.get("me", {}).get("rb", false))

	func open(id: String) -> void:
		if id == "round" and not has_round():
			id = "slots"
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
		if not stage.id in ["crash", "race", "ticket", "round"]:
			flying += 1
			m.hold_balance = true
			m.balance -= n
			m.data["coins"] = int(m.data.get("coins", 0)) - n
			m.sound("chip", randf_range(0.95, 1.06))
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
			sparkle.glow = 4.0
			sparkle.shower(150)
			sparkle.confetti(90)
			sparkle.say("JACKPOT!", Color("ffd447"), true)
			m.sound("jackpot")
			note("JACKPOT", int(d.net) + int(d.jackpot))
			return
		show_result(title, int(d.net), int(d.get("bet", 0)))

	func show_result(title: String, net: int, stake := 0) -> void:
		if net > 0:
			var great := stake > 0 and net >= stake * 5 or stake == 0 and net >= 800
			sparkle.count(net, Color("ffe38a"), great)
			sparkle.shower(80 if great else 22)
			if great:
				sparkle.confetti(60)
			sparkle.glow = 2.6 if great else 0.35
			m.sound("big" if great else "win")
			m.sound("coins", 1.0, 0.7 if great else 0.4)
		elif net < 0:
			m.sound("lose", 1.0, 0.6)
			sparkle.say(Ui.commas(net), Color("ffb0b0"))
		else:
			sparkle.say("Bet returned", Color.WHITE)
			m.sound("nudge")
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
			for k in ["crash", "race", "round"]:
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
			"ach": return AchPage.new()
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
			if x[0] != "spin" and (x[0] != "round" or bool(me.get("rb", false))):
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
				m.sound("flap", 0.8 + clock * 0.3, 0.8)
			if clock > 1.9:
				state = "done"
				m.sound("reelstop")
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
		var have: Array = me.get("ach", [])
		var all: Array = m.data.get("server", {}).get("ach", [])
		var a := Ui.panel("Achievements", self)
		a.add_child(Ui.row([Ui.wide(Ui.para("%d of %d unlocked. Each one gives you a title to wear." % [have.size(), all.size()], "text")), button("See them all", func(): w.go("ach"), "main")]))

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
	const FUNNY := [["won", "Won gambling"], ["lost", "Lost gambling"], ["bigwin", "Biggest win"], ["bigloss", "Biggest loss"], ["coldest", "Losing streak"], ["teamkills", "Team kills"], ["suicides", "Suicides"], ["deaths", "Deaths"], ["beers", "Beers"], ["loots", "Looting"], ["chats", "Talking"], ["betwins", "Round bets won"], ["infections", "Infected"]]
	var kind := "score"
	var list: VBoxContainer
	var strip: HFlowContainer
	var fun: HFlowContainer
	var mine: Label
	var prizes: HFlowContainer

	static func has_kind(k: String) -> bool:
		return (KINDS + FUNNY).any(func(x): return x[0] == k)

	func build() -> void:
		kind = str(m.get_meta("top_kind", kind))
		strip = HFlowContainer.new()
		add_child(strip)
		fun = HFlowContainer.new()
		add_child(fun)
		prizes = HFlowContainer.new()
		add_child(prizes)
		mine = Ui.text("", 13, Color.WHITE, true)
		var p := Ui.panel("Top 50", self, true, mine)
		list = VBoxContainer.new()
		list.add_theme_constant_override("separation", 2)
		p.add_child(Ui.scroll(list))
		pick(kind)

	func show_prizes() -> void:
		clear(prizes)
		var me: Dictionary = m.data.get("me", {})
		var some: Array = m.data.get("server", {}).get("ach", []).filter(func(a): return a[2] == kind)
		prizes.visible = not some.is_empty() and not me.is_empty()
		if not prizes.visible:
			return
		prizes.add_child(Ui.text("Titles:", 12, "muted"))
		var next := false
		for a in some:
			var got: bool = me.get("ach", []).has(a[0])
			var line: String = "[%s]" % a[4]
			if not got:
				line += "  %s" % AchPage.amount(kind, int(a[3])) if next else "  %s of %s" % [AchPage.amount(kind, AchPage.now_at(me, kind)), AchPage.amount(kind, int(a[3]))]
				next = true
			prizes.add_child(Ui.text(line + "   ", 12, "gold" if got else "text", got))

	func pick(k: String) -> void:
		kind = k
		m.set_meta("top_kind", k)
		show_prizes()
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
		c.add_child(check("Jumpscares", bool(m.pref("scares", true)), func(v): m.set_pref("scares", v), "Server admins can make one jump out at you, as a joke. Off: nothing happens."))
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
		var x := Ui.panel("View, crosshair and graphics", inside)
		x.add_child(Ui.row([Ui.wide(Ui.para("Field of view, crosshair, resolution, shadows and a calmer frame rate in big fights. Works on any server.", "text")), button("Open (F10)", func():
			w.shut()
			m.tweaks_open(), "main" if m.tweaks_here() else "")]))
		x.add_child(check("Load it with the game", bool(m.pref("tweaks", true)), func(v): m.set_pref("tweaks", v), "Off: the game's own view and graphics, after a restart."))
		var u := Ui.panel("Updates", inside)
		m.updates.rows(self, u)
		var k := Ui.panel("Keys", inside)
		k.add_child(Ui.para("N or mouse thumb button: ping.   F5: ready, between rounds.   F6: this menu.   F7: admin tools, or lobby tools when you host.   Esc: close.   F9: close every menu and hide a stuck cursor.   F10: view, crosshair and graphics.   Space: play again in the games.", "text"))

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
			"pop":
				Network.send(0, h, "RPC_kill")
				for part in ["head", "armL", "armR", "legL", "legR"]:
					Network.send(0, h, "RPC_sever_limb", [part, 0])
				Globals.spawn_effect("explosion", at)
				for bone in h.bones.get_children():
					if bone is HumanBone:
						Network.send(id, bone, "RPC_remote_apply_impulse", [Vector3(randf_range(-1.0, 1.0), randf_range(0.7, 1.6), randf_range(-1.0, 1.0)) * bone.mass * 7.0])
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
			"scare":
				Network.send(id, h, "RPC_shake_screen", [1.6, 0.45])
				var ahead: Vector3 = h.eyespoint.global_transform.basis.z
				for e in ["severed_limb_explosion", "bottle_explosion", "flash_explosion"]:
					Network.send(id, Globals.main.world.effect_spawner, "RPC_spawn", [Network.steam_id, randi_range(900000000, 2000000000), {"effect_id": e, "position": at + ahead * 0.75, "normal": -ahead, "parent_path": NodePath("")}])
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
	["ball", "Drop a ball", "A basketball to the head."], ["party", "Confetti", ""], ["scare", "Jumpscare", "A face and a scream with the mod, a bang in the face without it. Only they see it."], ["pop", "Pop", "They explode and die. Nobody near them is hurt."], ["bring", "Bring to me", "You need to be alive."], ["goto", "Go to them", "You need to be alive."]]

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
		a.add_child(Ui.row([button("Warn", func(): cmd("!warn % " + why.text)), button("Slay", func(): cmd("!slay %")), button("Pop", func(): cmd("!pop %"), "", "They explode and die. Nobody near them is hurt."), button("Time out for", func(): cmd("!timeout % " + mins.text + " " + why.text)), mins, Ui.text("min"), button("Undo", func(): cmd("!untimeout %")), Ui.gap()]))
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
		g.add_child(Ui.row([look, button("Give title", func(): cmd("!givetitle % " + look.text)), button("Give colour", func(): cmd("!givecolor % " + look.text))]))
		g.add_child(Ui.row([Ui.text("VIP for"), vip, Ui.text("days"), button("VIP", func(): cmd("!vipgrant % VIP " + vip.text)), button("VIP+", func(): cmd("!vipgrant % VIP+ " + vip.text)), button("VIP++", func(): cmd("!vipgrant % VIP++ " + vip.text))]))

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
		a.add_child(Ui.row([Ui.text("Next round"), button("Infected", func(): m.run("!infected"), "", "Anyone they catch joins them. Loads Team Deathmatch if it isn't on."), button("Hunted", func(): m.run("!hunted"), "", "One beast against everyone. Loads Team Deathmatch if it isn't on."), button("Normal", func(): m.run("!infected off"))]))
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
			["Slay", func(id): return m.tools.act("slay", id), "They die on the spot."], ["Pop", func(id): return m.tools.act("pop", id), "They explode and die. Nobody near them is hurt."], ["Disarm", func(id): return m.tools.act("disarm", id), "Drops what they're holding."], ["Freeze", func(id): return m.tools.act("freeze", id), "Stops them on the spot until you unfreeze them."], ["Unfreeze", func(id): return m.tools.act("unfreeze", id), ""],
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

const SND_LOOPS := ["ball", "crowd", "engine", "gallop", "reels", "shake"]
const SND := {
	"chip": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAE0A4AAAAAAAAAAAAAAgAAAHCWBVoQKCTEHiYlKSAhIh8fICW4MyxLxnPlufT+zDyLmKgVjVke+VSZdSzR81yuajPa7zMj68dEASaMXgZUS8Zakf+xavJciQNt07Ebr5xUHRSu7cbWhosltdBL249gBxESGRtyWjDOweId2QnvdMz/zEX39W99YowcY4xRUkKTJOFEWK+a/PXn+L7vG7/927/926+5OFRdL3+5O9Hr68rr21vKq+fPVw3DMAxDwvTmAbA2DL++pmpIwzAMQ/K8eXDeBOz5l6cgAL2+Xl9fXy+GtxTe3jzaPm9vBDDwsL5e/Lyl8Cq8vr29CSzr9qLw+gZrvKXAuv0m5xFePd5SeN68ZX3dJgGA8/b2dlmDQq/Tura+vl7c68VHeH17k17X17c3eRUA7CTC55P8f2ECUQ0GMIKCovdUIAIlkdAxseiifTYBJEXvQGEf/qhmZ9H0fPeQ8/irv7/6ltK7C62/ev5OrL9KNUxmzQJMRR9FCufn6cDJGMmamf2dMe27snkIMsvnw4RuX9zubGjh3aYGPEHWGjX5n1YBzyUEkmn/zM2vNVBPBXiQYXvKuow9pUORNxu15VXuUgQ8OR+zr3Heph7Mf6qUqNyyDRsTRyKJyqtwUqCYZBfEACQ11sLN1YJB+JnDyoMvkpaPbbD6aEPLZf0R0kW25wjdBAwv1kw9rIMRnK3hKq+Zaa47cSs4eYwnRArU2Uvzf6grvgMUpZPd/3BNgAQSfHa4SmCh4M5QrA/2t9WQk2aWXnwDDKdTfHPy378C+1+VkEACgG+XOqzdFYgKmzD1ZzhTAPxA6gDuD5nnJNjwNv+mW49tujMzrgLfX41letYs+JsULEcGmnAuqgUXcqY2I/tpmn6+O+muOqgzkCz5j/QZnruGXDOkDzr5QgUJ7nWFy/Qv8m5Q+/AwLmT+9nvT55xzzoEsJxoAJbgkSWIgninwvBJjjDE+X77/GTVGAOr//u+1r1+e+Pi/u2Oni2lhfX1dn7e327cUoA3DMAzD2cuLCdgkP+V42ADA8s82Nzd19Pr6OuAeWjne0+vr+rxdvr2l8CZ08eOVAOfNe3t7k3VdX19XbBZ7HQDWlbX14vP29ly+ecDb29ubnBTg7U0AXdbXIaGBUdCwtl4MCwA8b2/eaHpcIndIMHy/fI2gB3bI0CMDAEhCQAEAAAAAqJ7HDwAA2C/3nYoAgOH62roK8MB5qAA=",
	"coin": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAE9TkAAAAAAAAAAAAAAgAAAIN5h4UXKCpbJSMkKSgkbVpXXFVSUkhoUU1gNwHcXFYMT/OihlKO91LfRKUwv5gObW75wpQ6dnhRmFvaw3oTQhwQf+oP5FbwtEFeVFYg31eALuEQgIPAC967oJQ2AOC9ClAOQARga5i+jI1N6PsBcqr899xk4S3+94jgX1go8mNgDAgcegwA+3rUADIAYjIBCgszAAAI2AEAAFW1hfgCiEgbfXiOUdEoCgAAHJPY+RyzwXIWuvI8AHR9ZG6A04+ABAAm4Hf/vqYbAOxMsDyMAHDh2ACHGnDS/0egpgUAuQDohUjmH4wCzBUBewkAvwzsSrA8zACoofICSpzYKlDbBECpxOfelUSALzD6/wH6E0C5AOxKOWsPAFSQLxIgIA8n619gBwAIBYCTSGTTdB1gvw3cqgX8TdxIMAcLgAaOj8BhBhwEGi6X8BYBB38KAAA1mvzSGo47/F+kwONbAAcA3F4uX5YXdSJPiRd8Dxx1XOXy821hMIS9Ho04JfqVgZVxVp0xSEf0NQxVsKw9OYD+h3CrLBTyogSK8X7ZEXYBWUAcABwaB0D/DwR4BdoK3ezjHwl3MVQRgrlRz7rSgMEKHBZwH4BjALABFi4CAJAEkEGZAACQAUANUADg8Z5NAAAAAKBtK8Z45t4EAIBqX08RAAAAAKimCSgFs2Fx4LxQn8CRCpIv4oMCDQD08HUKQAKAPR1AHwQYAgCeyvx7bGbh7YMt+Hc1qvEWzRAFLACgQQboBIAcMmwBAJACyLBTAABAEgAAAABKFABfDwAAGrYIAABAsBEAAABk6PqcL6OCzNcHeVwyrRkoYAKr3cFHGgBcHANeSvx9bFrhrWAlSugDdsFZYYwQgQUALMgAXQJAIUM/AwCkADLEAgCAJAAAAAD4EAAcUQCAapsCAAAwrQIAAIDFPUU/5kSuT92V8wmnqyoAthI+kgGAgxneafzZbhbh7SAVLfTI1LM8oxFigQUADJABlACwQwaTAAApgAxKAACQAUAnAAAAAEBFAWAdCgBAPx0AAAAPAAAAAADg1gDAX/bSMDVo+blRl+XHrh9+4gEAo8FHAX7p+338g/B2oAb8PQr2iODgAFHAAgACZAAJADtkcAkAIAAkASQBAAAA4HkGAIRdAQAYNAAAABDOmPv4aAioXd496mlUxnyMAACuF8AmTCMBAAC8iwDeePvcbhbhHaBztPA+YaPxQyPEAocMIAEghwxdCQAQADL0DAAAUgAAYCsAAOifAgAA8CwBAABgM0uswtUtcm6sLOy4R63GAgD6I4FVdbAAn5MD3gj7c2wW4a5gE0Logj0SDEsICgsAGCADKAGgkGFvAIAAkMEAAAApAAAAAPQCAHwoAADrFQAAAHwCAAAARS2Es5OpYUlH9+4nDFotEIAECfi/DN7I+n38Ft4K1iBEvyL2LqkKEBYAECADSAAoZHAAAAJACiAJAAAAAPIAADcrAADhKwAAAMXhTQTdn2GtHDECHZAg8VQAAPZuAN6Y2l43Vbg3YAHe3QcFi6qwLSWwgE0AKGQwCQAAQBJACgAAyAEAAFoRAAAAgG7+7Tt5ZCrcOav+rHrlXX5xc3g8duf0o1rj00T+uSrzfaayOf0fG3+frWIp+ADQPVoCgPtJlwEA7BIA3nj6OX+EtwMu8OweVAKSQUhQlEAGWABQyCAAAAJACiCFAgCqJQAAaEYAAADkMYmiZd8Zt696PMtNUm2UK8zopJ0SAKD9HIAvILCPEYDNSjQA3nj6fWxabq4KnHRRERSntwWFDLAAoJAEAFIAKYQAVOsAAMBL6AOA3U91dfW5ZdV5T/I53h1DDjvNwHpq4Cs4/VsAeAcjAF8LPIAOPADeqPp1bAo31xqYXaUw2byHKCjMBgsJAAoHkGrcz6gCAACQONu3twh0Q/sNDQ0Yltu3t7ctjgi+bpsNAPV3zbdNFgAA9N0APLCnJwA+UAABAFY/Vw0AAPttFxMIgAR6BwDeuPpzbsjNdgd3KBQXzHwAEAI5JCEApABSAEAAtDnYCsDOPkcAX8ciH6+dFgD4QXGwjQB8x+QADg==",
	"coins": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAAgHwAAAAAAAAAAAAAAgAAAK04zd98KikmIygjLCYnsqSYJSgqpigsLSgpKCgoJyUoJismJCYlIygkKK4gJCIhICQpp6wlJyUnKqEiKSkumZiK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",
	"flip": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAEU10AAAAAAAAAAAAAAgAAAEdswFUaKSmcfHNmb2JqYV1TUUxDNTMzMC8xLy0vMiUMX5eX8hR/UQZw2AFUQI0ZZca5VWc1DQBCuL9NT5XoeiaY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",
	"coinland": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAEC24AAAAAAAAAAAAAAgAAAJq0hSxYKit+dnMkIyMiIyEqKHFncyIpKWxgIyIiISQoKGRoKCdgIB8hHx0jKCZnIR4iJWMdKSslISEgISAjJScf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",
	"till": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAAQIAAAAAAAAAAAAAAAgAAAOEFG7s6IiSpHx4eHx4eHiIqi4AjJSYkJikrlyEgKCScIiIjIyImKpWJen1zeWNlX2hdWVZTU0hMREU9Q0JAO0xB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",
	"lever": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAEPFYAAAAAAAAAAAAAAgAAAGMXIkROJSW8Hh0jJiEcHh4eHyUkIB0eHR0dJyMkHyAeHh8nJCEeHx8eHiYoIB8eHh4dIyEeHxwdIB4nH5MdHhwfHR8dJSOxjIOFjIODvXxyZk8RTEeshC9ETAcHjIv80mo66y9EW7mrF9oE1f/sd9NUl2bjOVrZA3xFwrh0IZqOArg4N9QH0VlTzYLZu7w0pDcwrGxcnNx1vwtf5QDye/MNEzNzy0ASCJwB9vAwxtiw6JVlWQoOTBgRHsznsGDz53j+cYO1/o31U517837Yl5PHHz785OHnJ49vQ82Lb/+O2JbLNarlC5uKNzfRVhtExhvFJM3rlkWDXW5CTNL1x6SYBj42ld7cHBGv108Kix4PSDksjE321eY1YJ+3t1tArftBQ8miKe7tTdpeAGfERS3/yC66BXEo31LgVUpY5016vZhXd94WTk9nhsxRXbysawk1mzRAF7O+DkwvG9wvBAHAawc+/qFh56BK30RdaRKLygyGf9GCBkyviSYfJAD4FuDj7bJ9btMHllJSFypf4U865yw6NK81QXgT0fBSACWbp11wX/0Ef+s/mcdxr8LObXfzc71yngc0tZOrJDUD4BVsmpFAE3w/J4VmrfMFrr7EGm0yvejwenEvxSzFCiytrViuJ0ABwHcciPlC9at26id2+q2ycCk483wrK/5wAjQr172qgxAAfA/YfT62Sn13I9nhIgupRkwtCwk8LU9au2AEAG8jcPuoiajZ3Hngb+oWKiYYnpyyRQJELU9EepAA4CLgYf0fQ7rsGqtz7ddHF92hCxNmKwAkKRcILxgBwKUBYNEwGoe380FCzhBPHSoWTo91JTwsKWawvmABwH8AZt5bttxMpcl97R+UVkKVnw76BFwHNK81OHnBkd4EHAnupwtzVZ7wPr3bX//kArtqG/gF5q///VX+AiS1kylU6mDTTAEllqdSVX29cYwe/nckFkM3DBeHZV1X1+l1BSSnNfl1HRzgowSmDywqLyVfx+g9KAZS36YgiEJbtgsNJCU3+agOEgD8BKy8yy2fJsdZC7+mS3yZ3mOQIgAkJzd8dEECgO0A5k1b3Y6yD+qk962ZNJ8rTeSTcAkcJTdYPkgA8HjA/Vy45UEnzzRu/q+I49q0ddrNtRwlN/nsAojgC2DfzqDFlLYX3hESfT2bCcUa1XQFLCcfw5b3Xz5ngAUA0+MrLXym8RX74Ca4ml5NoAgcLR8F5BdsepTARwuFx7KW67oXr1ey2tfrTz7V7vp3V/hbzd9q/QAUtZPRhutgwxeAH5lyU9OnBw6CfHVsSmmVBZbh61Icel2dE/yskxF0akLAwTkAuDQBL9D/Yn0JDvZ3bBd4Ad+geX10p27fARQhHweVdRCC+wSO202LNXX2jqnxsyqKaVdnlbCnQAD8Hh8tlRdkAPhvwNf35bHc2DA5C1/pvfNjhqzjt7YvAAQhN/XxAhJsCeAfQ+NUYDCwvwPPtgemUtZZRZUQAAwfH5XEBwkAHhvA5eGjm8Ni11VLfRslHVX5JBCdCfwgF/HxAih4GMDcuYbQlpL/QRi+hDp1eCcUopl5RALsKB+tjdfBppkGcL2e3DBtmnXnOfP0ovJT54y11VlWnmX9d9xhlgAEs1NKlOsAmh4Azljx9dMbbSoMg750bIp8iqzZKWvFgXVkUQAMr5OD89YEcHAAgFfAD5QWI1rGVE2w/TEwxkXOb0OFZQAEIx/Fx+tgAoBdAK6l6fDVrPpywMtBjRRyutNXGwD0IndVVNXBAoBmAMf7TeVGqw+aJuqPldDSZpFhtdAA3CJ3VVHtyd+ClEYA8G2nPYcexa7en7tWIhQi8UqjA/Qgd1WULlgAMAVwa2uvaC053iXkESjV7XyO7PSQAPwgHxXV+3+PaKxYADDaH6Nsh2dwboyqbhTN17zJAsQs90rn62BT2wS2hK+btMYc67qu9+thz4qTIExmUZtlMSuOySxp7Cofm0J1TQD1gEwHT2AX2vPdfM/bS8uPp0Q22eVfrkVTFvvp9eOtAdSmk3lTP/+vjQULA2QAMFtOK/i+NYivE3KG96ZbdU8U5KKTUYR1EAKASwBFp8tHpqRovxzY11ZKIZsOV92GCdygkxkI6yABwGMAFoL89nLP+bda3nRcsAoyuCMRHcyikxtQPH/oXqQFADHaUM2MEUEMXVJAOPZuizjqANywNUV9/oVZSpBgz7v46DymIXPsfsOa4v/9cF6heNyitWLw/C2aQAKAfnzpOCM/dA/FqoiRetKK5mwW3KhdhbfrgEwfgPFb/9RgdnV1zOrr/9+rROEkTnoWPUuYZQHsNB+b9pH8O+kBONhQXLb/OWMXIprzOmRlMbqs272uLAvcru8jmnPyr0gBCw8AIAFAvbanHuUT8C/TMfgNoQHcorXHt2tCJjYgAcARIDmo7VzYu2PoULwyTfJL8bs/3KKTGU/p/8wCJDjH2EcMfgm+VtmGXSFF3AnoANyktcHbD0IAcAI+zPSF2/Z4arQrsofR3Pwc0jQT1KK1h9n5/7+CGWBOSACwb+E5UQ2bVDfHqmF9j3bWlwC8opN7KX0+y54PhAAg9ntkD/w9EFEhwlKh+emgaQrEqJOfRPX5VzknZDq/cQzCFjunr9+MT0RYsbNmzZo1a2rWrNqsWQDsMB+bbnb+dTIGAicJwTHY23fGboms7VwHTStVmcUC0ogytyq8G7AdNeLHMFuS8HRefDudul9RSpkyZ5gb+zHAOcBMwsiqoNvqJ/39I0ax79qkJ32r5FGGUqJBnn2N0aS1PLjp4nBmLrjpVd4lv6utkxAuCoBoGxpe7XBXNYECMIFb0OQKVYbKw01tbD8arxun15CC7MW0a82gDE5OjS+2vSxNl+kpAHeCxtMBaNABPEABvKKTeVB9etA1CMEIz1/Cq1eOf5n6irkKoaaiewC8pJN5HZd/HSdhIUGC/35uebO1OziPXhgUdwQmswG8JB+boP55JxuQAIA6VIOROxGu3547aJ2IHhUJvKSTeR2/v2lzAwn+/zq+J/TLQQefW6xQLDGdZNEmDcSkk5nL5X+hm0TiDSQYvxv7q9Ucrc3SMWF3pgkCvKKTeZbNf/IJ8iBRgwTXteW71yNOu1ZrBFMQ48qjA8SitWom/z9BA7xAAoDZN/3mErG/RK9cD/QCR4QOLDdJtnWwqX0BZrtK9foKOdfH9cG4f3+WxP3/nZHq8N0wI3GYD4RFIOL+78wAm8bW5h6k67dh0hhZ7TE/bnTn0sftvr2wUeUB+lvTI0NYgz4HHXlI7B2cAbZfF80B0nolNQlzZHz6MAGcT3uep6ksK+zJobtWHbm5b+a1PY39gWWvL0rX+rZ8vO2s6vxgw9Lq5jpGqS5cr5hVxMgbZGxYrxe/MgyrUQ+H4yHF8Rlf19e9YRLMWnjOAslis+4wQmvfvcmRxWZZ1ofX9fVwKC5Zz0/KOR7Hu6aA059zIj8r6zZrvlYmWLe93kUW5UnpBVt3BpAKHhjW1xMWfpybzxEu5c369CBP948G9Tz1ZAIAU08AnAJeAOt1zVBVmJo0Kv3hzDgMGVAAdHEAqFQAoDevEPk4akGo9Vp7PDTbV0WbRA/nrwc3U63bgYYkibQp6H6lyEC2EimWfSdkWa/arldyGdRs1/vwmSHdOupOvqIQo2NwZKzZAQXMVMBsDTpYAGgAFhaggwR+SyvHhL0yO5+3jn5P/8GijicBAKYGAPuooZVVAV4qIhXaE2JEoJukoDgACbwyAmR3qw1yxxx24tGKTtbpCA231OektvkZKPqMKZjoIwns8wtgHIVbFxgQhf/ex/dd/EHY48Dcc8DmOUWMIkh9+jyt246wF/gF2oNGJmEI0KBAAWAGAP4aK48oOADjk387+rI9wPpJx1NC4jnAfggAnAAYAOttPVoVCuDsejHrzyEAkNoUAIBYAOBGAOheBWWhw5kgez9jd9FeXzhIm+khAh/1PE3/I03rOlkwPROq7rBlWBGg77MqA7kcc/Jd+oq7OoUcAu6Mi+i2YYixCAxu6g2YDNEDFgALwAMe2nK3JjgC5xF/2y4zkn/UpsqTQKoT+DIAWNeFsS6oiniFXew5npAUB5sPpQBAC9h/BbRa4bAvOHJidHQcbpry2VqkRhFEucEPP2W0JR3snJxQEq6yD+4NFe9E05P4N29UUI4mMddo0IIY7aDoxrh+hAPed/QPNGyDnLe2pwijG9ASKLCgBjq2AYCFAt6pctsmOALVW/jcerN51Cc1SPIksLGAvwQAa5o1JqoQBPe6SVnzDwFA0gsAUALgbsLaBCbFVj5D8Oe+kXjDe20pgNfdZEbrvWvg2QbQGNk64+HM9axD5aB6WtdCSTSpk5fMKg49e7LJ79DrMpuiSuF0q9Tzq5+BLmqARjYIkACmBdAA3onq2ypogaVb+m1Y8FtL5nU20COA3wCA9bJkUFWF+M4+1Fe4PwDaNgBQBADfB4ge7i2WSDaBAF7sxnqMCmtRXJoFEjMi36pEz2Noo+cmCGSuUhebI6ekGa+pd012VdByXSnSm4R7R3TUHFSBU7q95ivQoICuAA3MAMBk0gjgGyAAaAD+iPL7KDgAyn5BFsJspbxOQAvgTwCwjS0wS5IkvCbuhfaenj0ASD0AAABsqngOQh5nDDVUdjfbn6SkTR9YX4g9oYsxcC1Wb8YVx6+YkJuIXq0+AzWOy9WFqyi0RTBdJYdKtD1lXilGbHwfrZjxbHQ77W6nv5ifbmfVv9j4e6yync5m/ITK5nSOjb/XnTWdY356urJZzzF/O6lY0zk2vp1UrHqOjW+jlc16NuPbSWWz/sX890nFqn/GbUPFqmceiepnF9yBMm8wrfiGMs+K1nQAfgoAdVlSVlUoeMWQ3pJvZgGgnyAAAHhjsP2ZLvMjhKsIGNcqMXIInbxGWLvLBCmdna/bXUnF6WogHUpylLOCyrFY3qSxUshtXBexq3MEe7UxCqqNS9sSxhgyXQEeQAMEJkAABSAAkA0Avjiq8yi4A8INjw6HtZhH9x5JB/ANANQxSyErAADCX7UFs87XAuC5AQAg4MAgPv2WPkdIppbERk8y++dbb2m9FKZKQn1PJYMYNPMxSKoxB62+rgWm3KE5k0i4oh5ahqDG8XQ9rgYpyHk8XMNEA+gAoNMA3jhqxyy4AzpPOCqe1PH0kgGAjwDQtVZkFQoAdH+Oe37dNAComwEAAPyXCGfOs5E86E1zCzB6mNsoWlvXl3Yy0hAoJTw6E92PEoY5ITxa8FwED7YaSnGIObm9NFgUTIAFBEAACUABnkh6nZp1vcPvwycO+npg4TkAMCrPVCgAAFCyDwAAACz4jnthL3g8Me1PJeu4jWHC+mtmZT3LGyTl6wQCwAVos3sTfNABPgAagAIkABQUAN5o+ncH3AAAAAAAAAAAAAAA",
	"reels": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAEAH0AAAAAAAAAAAAAAgAAAE2TAi1sJyClHRsmI50cGyAmHqEaHSclmhwcIigioxscKCKTHRwfJiKgHBwiJpsbHSEoH6YbGyQknh0bIiUjpRwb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",
	"reelstop": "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AACcc84555xzzjnnnHPOOeecc8455xhjjDHGGGOMMcYYY4wxxhhjjDHGGGOMMcYYY4wxxgQA7EQ4AOxEWAiFhqwEAMIBAACEFIKSUimllBI556SUUkoppZTIQQillFJKKaVE0kkppZRSSimlcVBKKaWUUkopoZRSSimllFJKCaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSgEAJg8OAFAJNs6wknRWOBpcaMhKACA3AABQijnGJJSQSkglhBBK5RiEzkkJKbVWQgqthAo6aJ2jkFJLrZWUSkmZhBBCKKGEUlopJbVSMgihhFBKCCGlUkoJoWVQQgollJRSSS20VErJIIRQWgmpldRaCiWVlEEpqYSSUiqttZRKSq2D0lIprbXWSkohlZZSB6WkllIppbUWSmuttU5SKS2k1lJrrZVWSimdpZRKSa21llprKaVWQimttNJaKSW11lJrLZXUWkutpdZSa62l1kopJaWWWmuttZZaKim1lEIppZWSQmqppdZKKi2E0FJJpZVWWmsppZRKKCWVlFoqqbWWUmilhdJKSSWllkoqKaXUUiqhlBJSKqGV1FJrqaWWSiottdRSK6mUlkpKqRQAAHTgAAAQYESlhdhpxpVH4IhChgkoAAAQBAAYiJCZQKAACgxkAMABQoIUAFBYYChd6IIQIkgXQRYPXDhx44kbTujQBgAYiJCZAKEYIiRkA8AERYV0ALC4wChd6IIQIkgXQRYPXDhx44kbTujQAgEAAAAAwAEAHwAABwYQEdFchsYGR4fHB0iICAAAAAAAAAAAAAAAgE9nZ1MABDQbAAAAAAAAAAAAAAIAAADlSnNeD2lYRUBFSkRIQUBERkY+FpaXgkprADtpnmeFPQOqlywlVX3pbb0V/d6stVn4rxhZL729xchz76KOGXMdXPnfs0t5CCXqldSWDv7wwdb+YXehLsBq2AJtT6ywTAxUh5cm3wql2LAb68lTP5+JkS96UR26ROdOvl8SJpp9KHG2waBWfJLydC8LK8kEe4ZS0tM0W/B1GSAvBQCGV5sAE+jHCAjWq4TpevBDdcNYb4LRvmlolgfNKm7LUymaya26ULW9h1kfyAQWi4INXhEhJGHuanh+YdzY7eRQtYm5XgLodRVAAMCuPPVJCe2XA14AQHwFi+4EPxN2sXv2j0NoCic4Nm7jjyJ/GWzmBAHfEB6f1VhwMCQoMwB2W1jYailQlaU56WdZ0CsF7K06t+tMWDoDPg9AjiQNgHguQIMsx2/eDmssBmUjDdAE/FyS9MYcUf0oCPOyQ1cAZllUaQwN5sWSvDImUBIBNuVpXMuREu+SJyAvBQC2OrWEYJHWzGjfIq3qEyxZgILFGYBO6QSJgibwENhaWaE9CMsJpZcEVlNUGLw5VMVmXskNOn0AmHWGtJ3nhblngK0AAPq5lc60PBCiiTfJKdJ538usgAU7IMB5y9AlBi1GXGp22Eg4qMepoTR0LDB5CQBKTZRp8aNALQQnJQM65QBKU5nvt0QmVZod+AwU9n+2tymrQY+XEMYJSrBMuorJ7Jg6FhcmCjDVARfGN0kDm/yLhlI6AE5HCjRuCfPEkvzaAWUAmJTrszypkbRfDuiRBHCT6RpOkbA3t6kqa0mqe8xXrHD4DvhFS1omdcnLDrpaq4E5VMPBTc0GqdMnAEI/jFj6DeLUWZKTGuh1AerW9GnrWYpZlwHrBb1+gqDoDSGkmIeiMUIM9f5wSoEOPtGPBzhbAcfpPqIEDwIUSxoANkHcOOttzEwVSfIKQK8EYFOeLmMK3Zm1gBIA0L9YQAYqmDsVhe55XPKlnPkvAV1rJqaz7FPAwdtGHBpKA0hrACY/oJz1YVCVtQDHawmsjMDezWVP1NMn3jcD9gLF7DWTxCBI/d3SkZjEmQ2j0ZNgAfhUkexwcur0HuShVoiheBDYBMYAHj2lNCTlRAWkP3FWAysHzJTLpmo9gyuWdiA8U+mcYyI/mDrnAOMlIvIbXeYK7Bo0DYEsy8ZodEZB81KIx4Ftp1EwscVRABI7JbZwFqjC+gsn4aDkACVVne1otyEtrUD94FTvphLhpNmCLGiwV/9SxDwHVGg2SLgPfqlwHXoyzT5hDgqpMz9ImChAAQAWQZ3KetO6+1WW0TvQqwBKuTLUcST7YtsLcBoBoLM/fqZlYBZHicf62QChMUACvKqdABAO07pqzGLcK1AIABJHX+OPceChGQMA+M88t5kaMBQANgA=",
	"tease": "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",
	"shake": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAEAHMAAAAAAAAAAAAAAgAAAJOhdTi2JSSEGhobJSQeHxsiJycfHx0bGRkbJSd4GRwlJCQcHh0bGhknJSAgHB8lJX0aJigkHBwcGhslJCQeHh0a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",
	"diceland": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAET08AAAAAAAAAAAAAAgAAADwA3jMyJSmpICAiKCQmsq2mth8kJyevJSQorKGmHRsjJyi1Hh4kJ6enHh8mKasgHyUlJKmXgBhUSxdl4lR/yxoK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",
	"ball": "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",
	"fret": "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",
	"drop": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAESycAAAAAAAAAAAAAAgAAAO6OSjYNJBpafY6geXNrcGZWATwzn5Vt/+U5gU0hf36kThvxV77T2LiAvzluVceNW9Ux32jMAVS5nSFbEw4EAAAAAHCWnMgF14VhoXJ1L8EBumoj4yo4nd3lw29p+oPvZprUPfjjP3ti5DCGMQyyqbXu3I6RALABAAAAAABA1whDtid+z/m0OLId+tS05f97uEcHAFCg6nzVMAxnPzcWQFWRAMDQf+9OEwIAHgoLxs0Fgb08RBV/cB2UefhlckAmbJIrWc162WRUoQAAZbSe/Ngt2G7f/bHPY75qutrrox5OGJ5DXdfm+e/fv/9/3WF5FpHxPwHEQxOLuAgWsM4OLk8SEgCiBL296kr2rz+7PMIIdVGiD3SQv/P35+aaDwjAJJMHoABgPgA+mdrY/C/Z86F/Nibf+5BCeQi17BzZujM7e/QYQ2fatnUKWagQUKj/63NbbXuC9bI+mtSwPOZ803EOw9DN0G24HkCXMJxuJrvT4/yQA6cFiFi5N3G+utjzsihZ1tfq6+vr6+vrdRSS5zYRoL6+ur7eXENDQ0NDQ+roArC5liWvr9sZBQAs0yIBwIQCgKkAfonaYPlXUOntlhkppo/1EgLxeIV7BWy9jpjrbSmt5QQANdC4IKMqVLjHq6p37GH/dX/0O9Bq6Rhh7eUeXb3iHTYUFZT36McIRKmjo+V9ex/VaBSXTSy65eLvyVLxeONhRgCafDbDdKZ779S67/mZG++b++g8IxcBvb7eebsZouMb6fd9dHpUGf4CgPodsd2j7Ya/AEA2HsR1BzQAHYEFFn6Jso6/7F+E103dfDM3D7n3cHLQPdeRGbOzkYFl2zCqCgF3BWN6P8eDPjbW39Z2PPmIyTZZG1/sLxaFOey/tHM59QG2/pQBCyzsuv3ypaEeMEkIKMkg+P2EmcvSUxY1SdJoadF609APE80CWBZIJADQO4AGAA0NEgDemMrsfwQfeMrrBN3g4/vlQnmoH26MULeVqTMzZWO23mRVBcC9H3oe5rXz/9s9Ro1l1gfv3g33LfHwFH05DHodE06HMciqenxnvdklpBgAxHQ4D0AAHXhw533m1XFqpPtdCgiggAYAUwcAkwCAxUICAKkB3ojizi+er4dFlCO/dSsQx8NGhZUbmTSZqQ4dWGYbhKoKgDps6GfftmnW2Z5zT6bGtO+709EbHSiIDb/kNmfcmOUuwMOE1e8ewR66JgMA8yU7AzQAVE0CUAoCQAGABwRgSgB4gI4CQAAPFADeiFIuX4IP/EI/6QrffVw0HA+Zd2bMp0bXhNwjNZbZpqoKBZ7H6xlvyvbQo35+a5/agwnVc8zB5geE4eG0faIhJLnA+BzGRIEaukW9CZi2q3cTD+ABfW7ogngQ2IQOCExgAoAJCmABKBMAHpgIAKAA3pgi7p/s/18g3nxvL1DiwoiHsgmRsW+tqlABUM+U7bo+/J8tTpV/Xoz8t+r2tePPG925k20xwvY86Gt9NNg8LsNwp9SgPCDPf4FqDGIyMXwfAH5hAbAm4AEgUAAagAUdkAAdeKAA3phq9517vYWpv/mjQTHLbKkqBIQAAADW7nKTyhsUd8a0k83y1brnvs8ejNvTVNl8sRriW228jV20DbBn6lVXAtY5srxejkLXGoUCLPBgARbQgQkC6AAO",
	"peg": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAERjwAAAAAAAAAAAAAAgAAAKwjDfMSJCVuZ2t3cXB5e3dwbWZZPDsWTD0KGP32gy8NyExbWKF79QI4yiRDE1luXr/padaWsZRKXAubTD3CkFgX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",
	"bucket": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAEyUoAAAAAAAAAAAAAAgAAAP75hAcWIiKOd25rbW96aHJlYGpiTkZBNjUsAWQ9GIt+srcZRJOGcx0SjBfc+uW7f0wUM6vlP+7/8E1LWwCEP6D5+bQqhWDTuRQbkLybDH+6Uq7tJMlvwlhqsWu3qsMletuj5JX5n14HPX/x8I2Mvi4g4QGO+gUAbJB04UZV9NmwLgJ0f1prACgoUE2esX7ZUrtWs+9ndYZZ6Dkd1tBc1ZFpmqYpgB5SD0j4eWkOowC8HBIAQG0IjCy2VORG90lb8wxMfT0bUkaOtQEIZjoalm7jJ4UdHUsigdeUqwhQ0wG4rAU92DESAA0oJkygAd7r8/AiPB92y35oV3Ttl1G4A4kD/BYAgEkAYIPjIkNAAQBYUAB2FQAAAFQtAACgBeffFhBbw0voWwd1JQxOv7u5YWJt5hQXTyEJpYxRoa+Cne5mAtB5vnFfFINd0LNqO5ErKpY9tUdI94UaYBHAqQc3Dag10MADXnur5Ey7Pyz7xSqUq1YySiindKJ/DIvfAAAUAMBWgosCAAAAbISYFG6DfQAAAKBPh1igUIVyFXMHznZjRgrrfXNkHhIOmiDnthigK4qpoTF1zl9HjqZAgYj275Wfp3juiynDQM46wAPaQf0DRgH+W1vpyn2/6OdDu3ioG7bywSmdeP0DGoetBKMQUAAAxGFgb1GQCMRdPOCRvnf57lqdCfSPyxMImcisAyJm58aGsjSFMYh53N4B88sFxFo06nQlJUDQV8KRxcXPir30oURmDWAUYG0DGiDwAB47a2jneX9cOxgLOWiUHJwi4C9jcaQEANYlmSmAAgAga4PjbKgt2HEBKApxZOaaTTlw+hc7RwRA19lpaTm8jCIbgMJ8hUOu2WCnj2ElDIli4FxEa6FKgOsWqt7dd4bIkWqA4QRIwJsDMLWABgDeCutg5b0/rHvRVnI3jN4pkHABXgAAWwMAxwAggZNFIaAAAIAaYAkAAACsDICigABq0aLhVPRecDvIQWOdKpdtWEkcK1iHO1/+EAyHmwFoHDOvak15EwxtwNJ4asvWtiCvMNZ+nQAkQP6eDhRAIAEe6krkLiAw/vhsn+bKg8iNInICYD9MmPEbAIADAKxpClUBAJcGYzq0BmcQAAAAvAEAquLgJYWvVsBFrkQ9my4MVXHAMJi+ujCYXw3cv4+ymnQCSng1G+ERQHKoVxeyXKCeoQ7mCr1+Bd5UeChlr7F7BqDDAgkwAQVYAN7ZiuQpIBISfmu/7F5Kf56wkdcdcYpG/xE1jiQAsBGsCqAAAPB3F/xtVIiwTguCAxQ49KP+8+cIAJD1ZM5ma6ejEYH4oXph/sR3duT0Bh07DtEbwyNzJK710tN7cjxcVgkgAJvAgwkAnrka+VlAQLjjt/RhknxRkzInILC/iRknvgIA2ErmVSEAAAD8LNAvghUQCwAAABC4yP09UurEkdqj6rqFyHYtlKeayWKsevj/5Uxx967TTTe7plABE+Or3dpX+wZKc+N8yvzpgWvYvdY8ADqQAPgOGqADfqlq3C6g/EH8Vi6jl3x5YyUKJEQB/gUAEADAmiArAAAAgFkEDgEAAKCa6QAKCBDBVUYwfJbAHgU4Az1c7M0G6Jz/3iEA8pziumb8APdNn0LtEDhD4p2FwYBTjf1rD6sAOoB9Ag8+iVr4SQC8X/zuIS9Srv1rFO8cA/pDUeIuAGCDIysAAADwO2AmoAzIJgAAAIDr2uW5+6VrWxu4jUi7LFsqp4JwpKXtgT0dJtACbim973r+wOGaj3zEjEQbJKgDoAEQoAD+WKrcKqB4C37HXKT/UPfJKLk4BeyvUOBIAgA7QVahAACAK9QfkcfC3QEARwRX0FO//1IZhgRgkpFMcDYys8zEJmHN01o17qcmJkVrkMnoN+L3atq7eby1I9FotLRh2AVgARwTgAUAegEAvkia1EVAcScCsKso+fD3bBQujgH9LSZxJACANVxWIaBQAHAqz2owBB5pAgAA7qBm/isAAMOwPSTo4T7JDmp3acgO9MgUgIDEBaQ8HQuKG2bfDTq0CegQABSABgsAAvBAAhLeSLqoRQCaP36XHFLtFytwDDAVpvELALAAgEQVCgAEAASwISJ/BxEAAABYRgAAAAA8OndwCqJ0gz45jjcGVyYB0E08pAmAxAMogAl4gALeOLrzUQCcH37FZpCz0UNmw2rAVgsPOKgKhUJAQAEgwGFBbYCPBAD6UoAFGpRiL3WJGxSwrgAmGgDaAzABFADBBIBFhwkA3kj6pVABKCY+4w1pE8FqQH/HN9hVVQAAAADUFmwFH2UASN82yIoaHjNQOsU1v2yv7MAMmgngQQNIAJIEKAAUoAHeWNpcAQKgg4/4hFTBasB+jo/YVYUCAAAAAPYnwnQwAgDp9QgYB7wHhQaYoAEegAUIBdABQALeSPqrAAGwwMMTUgWrAS7hBVWFCgAAAEB7Cq8Bo0DeDWAcPD4BAeBhAix0AFiQAAs6ABLoAN5I+iUo/zsRgRSwGvDwOBkJUBUAAAAAAHluwMcGJgAK4AMLYCEB0ABMaOABDg==",
	"flap": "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",
	"gallop": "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",
	"crowd": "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AACcc84555xzzjnnnHPOOeecc8455xhjjDHGGGOMMcYYY4wxxhhjjDHGGGOMMcYYY4wxxgQA7EQ4AOxEWAiFhqwEAMIBAACEFIKSUimllBI556SUUkoppZTIQQillFJKKaVE0kkppZRSSimlcVBKKaWUUkopoZRSSimllFJKCaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSgEAJg8OAFAJNs6wknRWOBpcaMhKACA3AABQijnGJJSQSkglhBBK5RiEzkkJKbVWQgqthAo6aJ2jkFJLrZWUSkmZhBBCKKGEUlopJbVSMgihhFBKCCGlUkoJoWVQQgollJRSSS20VErJIIRQWgmpldRaCiWVlEEpqYSSUiqttZRKSq2D0lIprbXWSkohlZZSB6WkllIppbUWSmuttU5SKS2k1lJrrZVWSimdpZRKSa21llprKaVWQimttNJaKSW11lJrLZXUWkutpdZSa62l1kopJaWWWmuttZZaKim1lEIppZWSQmqppdZKKi2E0FJJpZVWWmsppZRKKCWVlFoqqbWWUmilhdJKSSWllkoqKaXUUiqhlBJSKqGV1FJrqaWWSiottdRSK6mUlkpKqRQAAHTgAAAQYESlhdhpxpVH4IhChgkoAAAQBAAYiJCZQKAACgxkAMABQoIUAFBYYChd6IIQIkgXQRYPXDhx44kbTujQBgAYiJCZAKEYIiRkA8AERYV0ALC4wChd6IIQIkgXQRYPXDhx44kbTujQAgEAAAAAwAEAHwAABwYQEdFchsYGR4fHB0iICAAAAAAAAAAAAAAAgE9nZ1MAAABcAAAAAAAAAAAAAAIAAABpjc5RL2ZjT01KTVFLUE5QSU1JUU5LT0lQUEtNS1JQTlBMTkpMTk1MTk9MU01SSE5JTlJNGkkHDAipDng8PatnVanMl1IylzT3X9V8bbY/5/reu/O/IbrumDuOI+vNevOpsusV473J3+TbO3SqpfwD/KlbDcpWTJE/PqrEgPAXY/BD+metxAyDAsZvpLfUt4LB29dP60IG16gAIk0XmQ4gOdgpLbyY7G8PSv8/duvbkXvP73O3T5PT2LWe0xJDtj043H9yxah+UJ5WbacZltev7YiOgfRSP9hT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",
	"cheer": "T2dnUwACAAAAAAAAAAAAAAAAAAAAAA8XCm0BHgF2b3JiaXMAAAAAAcBdAAAAAAAAwF0AAAAAAACqAU9nZ1MAAAAAAAAAAAAAAAAAAAEAAABSKsHNDjD///////////////+aA3ZvcmJpcwYAAABmZm1wZWcBAAAAFgAAAGVuY29kZXI9TGF2YyBsaWJ2b3JiaXMBBXZvcmJpcyJCQ1YBAAgAAIAgChnGgNCQVQAAEAAAQohGxlCnlASXgoUQR8RQh5DzUGrpIHhKYcmY9BRrEEII33vPvffeeyA0ZBUAAAQAQBgFDmLgMQlCCKEYxQlRnCkIQghhOQmWch46CUL3IIQQLufecu699x4IDVkFAAACADAIIYQQQgghhBBCCimlFFKKKaaYYsoxxxxzzDHIIIMMOuikk04yqaSTjjLJqKPUWkotxRRTbLnFWGutNefca1DKGGOMMcYYY4wxxhhjjDHGCEJDVgEAIAAAhEEGGWQQQgghhRRSiimmHHPMMceA0JBVAAAgAIAAAAAAR5EUyZEcyZEkSbIkS9Ikz/Isz/IsTxM1UVNFVXVV27V925d923d12bd92XZ1WZdlWXdtW5d1V9d1Xdd1Xdd1Xdd1Xdd1Xdd1IDRkFQAgAQCgIzmOIzmOIzmSIymSAoSGrAIAZAAABADgKI7iOJIjOZZjSZakSZrlWZ7laZ4maqIHhIasAgAAAQAEAAAAAACgKIriKI4jSZalaZrnqZ4oiqaqqqJpqqqqmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmkBoyCoAQAIAQMdxHMdRHMdxHMmRJAkIDVkFAMgAAAgAwFAUR5Ecy7EkzdIsz/I00TM9V5RN3dRVGwgNWQUAAAIACAAAAAAAwPEcz/EcT/Ikz/Icz/EkT9I0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdOA0JBVAAACAAAgiEKGMSA0ZBUAAAQAgBCikTHUKSXBpWAhxBEx1CHkPJRaOgieUlgyJj3FGoQQwvfec++99x4IDVkFAAABABBGgYMYeEyCEEIoRnFCFGcKghBCWE6CpZyHToLQPQghhMu5t5x7770HQkNWAQCAAAAMQgghhBBCCCGEkEJKKYWUYooppphyzDHHHHMMMsgggw466aSTTCrppKNMMuootZZSSzHFFFtuMdZaa8059xqUMsYYY4wxxhhjjDHGGGOMMYLQkFUAAAgAAGGQQQYZhBBCSCGFlGKKKcccc8wxIDRkFQAACAAgAAAAwFEkRXIkR3IkSZIsyZI0ybM8y7M8y9NETdRUUVVd1XZt3/Zl3/ZdXfZtX7ZdXdZlWdZd29Zl3dV1Xdd1Xdd1Xdd1Xdd1Xdd1HQgNWQUASAAA6EiO40iO40iO5EiKpAChIasAABkAAAEAOIqjOI7kSI7lWJIlaZJmeZZneZqniZroAaEhqwAAQAAAAQAAAAAAKIqiOIrjSJJlaZrmeaoniqKpqqpomqqqqqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmiYQGrIKAJAAANBxHMdxFMdxHEdyJEkCQkNWAQAyAAACADAUxVEkx3IsSbM0y7M8TfRMzxVlUzd11QZCQ1YBAIAAAAIAAAAAAHA8x3M8x5M8ybM8x3M8yZM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0IDRkJQAABACAIMe0gyQJhKCC5BnEHMSkGYWgguQ6BiXF5CGnoGLkOcmYQeSC0kWmIggNWREARAEAAMYgxhBzyDknpZMUOeekdFIaCKGljlJnqbRaYswoldpSrQ2EjlJILaNUYi2tdtRKrSW2AgAAAhwAAAIshEJDVgQAUQAAhDFIKaQUYow5yBxEjDHoGGSGMQYhc05BxxyFVCoHHXVQUsMYc45BqKCDVDpHlYNQUkedAACAAAcAgAALodCQFQFAnACAQZI0zdI0z7M0z/M8UVRVTxRV1RI90/RMU1U901RVUzVlV1RNWbY80TQ901RVzzRVVTRV2TVN1XU9VbVl01V1WXRV3XZt2bddWRZuT1VlW1RdWzdVV9ZVWbZ9V7ZtXxJFVRVV1XU9VXVd1XV123RdXfdUVXZN15Vl03Vt2XVlW1dlWfg1VZVl03Vt2XRd2XZlV7dVWdZt0XV9XZVl4Tdl2fdlW9d9WbeVYXRd21dlWfdNWRZ+2ZaF3dV1X5hEUVU9VZVdUVVd13RdW1dd17Y11ZRd03Vt2VRdWVZlWfddV9Z1TVVl2ZRl2zZdV5ZVWfZ1V5Z1W3RdXTdlWfhVV9Z1V7eNY7ZtXxhdV/dNWdZ9VZZ1X9Z1YZh129c1VdV9U3Z94XRlXdh93xhmXReOz3V9X5Vt4Vhl2fh14ReWW9eF33NdX1dt2RhW2TaG3feNYfZ941h12xhmWze6uk4YfmE4bt84qrYtdHVbWF7dNurGT7iN36ipqq+brmv8piz7uqzbwnD7vnJ8ruv7qiwbvyrbwm/runLsvk/5XNcXVlkWhtWWhWHWdWHZhWGp2royvLpvHK+tK8PtC43fV4aqbRvLq9vCMPu28NvCbxy7sTMGAAAMOAAABJhQBgoNWREAxAkAWCTJ8yzLEkXLskRRNEVVFUVRVS1NM01N80xT0zzTNE1TdUXTVF1L00xT8zTT1DzNNE3VdFXTNGVTNE3XNVXTdkVVlWXVlWVZdV1dFk3TlUXVdGXTVF1ZdV1XVl1XliVNM03N80xT8zzTNFXTlU1TdV3L81RT80TT9URRVVVTVV1TVWVX8zxT9URPNT1RVFXTNWXVVFVZNlXTlk1TlWXTVW3ZVWVXll3Ztk1VlWVTNV3ZdF3Xdl3Xdl3ZFXZJ00xT8zzT1DxPNU1TdV1TVV3Z8jzV9ERRVTVPNFVVVV3XNFVXtjzPVD1RVFVN1FTTdF1ZVlVTVkXVtGVVVXXZNFVZdmXZtl3VdWVTVV3ZVF1ZNlVTdl1XtrmyKqueacqyqaq2bKqq7Mq2beuu6+q2qJqya5qqbKuqqruya+u+LMu2LKqq65quKsumqsq2LMu6Lsu2sKuua9um6sq6K8t0WbVd3/Ztuuq6tq/Krq+7smzrru3qsm7bvu+ZpiybqinbpqrKsiy7tm3Lsi+Mpunapqvasqm6su26rq7LsmzbomnKsqm6rm2qpizLsmz7sizbturKuuzasu27rizbsm0Lu+wKs6+6sq27sm0Lq6vatuzbPltXdVUAAMCAAwBAgAlloNCQlQBAFAAAYAxjjEFolHLOOQiNUs45ByFzDkIIqWTOQQihpMw5CKWklDkHoZSUQgilpNRaCKGUlForAACgwAEAIMAGTYnFAQoNWQkApAIAGBxH00zTdWXZGBbLEkVVlWXbNobFskRRVWXZtoVjE0VVlWXb1nU0UVRVWbZt3VeOU1Vl2bZ9XTgyVVWWbVvXfSNVlm1b14WhkirLtm3rvlFJtm1dN4bjqCTbtu77vnEs8YWhsCyV8JVfOCqBAADwBAcAoAIbVkc4KRoLLDRkJQCQAQAAGKSUUUopo5RSSinGlFKMCQAAGHAAAAgwoQwUGrIiAIgCAACcc84555xzzjnnnHPOOeecc8455xhjjDHGGGOMMcYYY4wxxhhjjDHGGGOMMcYYY4wxxgQA7EQ4AOxEWAiFhqwEAMIBAACEFIKSUimllBI556SUUkoppZTIQQillFJKKaVE0kkppZRSSimlcVBKKaWUUkopoZRSSimllFJKCaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSgEAJg8OAFAJNs6wknRWOBpcaMhKACA3AABQijnGJJSQSkglhBBK5RiEzkkJKbVWQgqthAo6aJ2jkFJLrZWUSkmZhBBCKKGEUlopJbVSMgihhFBKCCGlUkoJoWVQQgollJRSSS20VErJIIRQWgmpldRaCiWVlEEpqYSSUiqttZRKSq2D0lIprbXWSkohlZZSB6WkllIppbUWSmuttU5SKS2k1lJrrZVWSimdpZRKSa21llprKaVWQimttNJaKSW11lJrLZXUWkutpdZSa62l1kopJaWWWmuttZZaKim1lEIppZWSQmqppdZKKi2E0FJJpZVWWmsppZRKKCWVlFoqqbWWUmilhdJKSSWllkoqKaXUUiqhlBJSKqGV1FJrqaWWSiottdRSK6mUlkpKqRQAAHTgAAAQYESlhdhpxpVH4IhChgkoAAAQBAAYiJCZQKAACgxkAMABQoIUAFBYYChd6IIQIkgXQRYPXDhx44kbTujQBgAYiJCZAKEYIiRkA8AERYV0ALC4wChd6IIQIkgXQRYPXDhx44kbTujQAgEAAAAAwAEAHwAABwYQEdFchsYGR4fHB0iICAAAAAAAAAAAAAAAgE9nZ1MAAABcAAAAAAAAAAAAAAIAAADd1i5GL2ZlT05YVVFPWFNRWFZUUVRHUFJZV1hUUlRaVlFTWVVRWVNRU1BSVlhQVFRRVExRDl+UUpgQUC0WD4u2bVVgVkoWDllqmtv1dU18ef1lXB234znPuo69KY35I+eb7OWO81f//Pt0XAn+Ron1/aP0VNzf/+sy3//E+tO/cqwUDjquAkP8TWRSohQH/98//+obVirhfCYCFnk9LgCAh0dbDs/0G31deClMc/Pmt+xdq2+mFD3d0Xt2vCcd81fe6N6FVOwOEs6HmUnvO45shlk0pcbxx4GWBjPQQ8jZRDX31NhYPREN5VwyMSTEYPhUNooL/gRDMCHrlpZcbA0mjT3rwAAseFQZ3goJSlMVqdu/q3M8WTrf6rOshyknN3XXadrut8ccpLWhRTysH66ARZSYfNRNnRyO5KAnIHXgJg8WorvQpCnpE/lJOxYAJpPb1sTQgQWPbIVwWuZTleqO5b/3t8ycbne+z/MU+znXMg15LYZy32Qx87hXOtf4WfpzHVfCmeWGEjgKf0wUQih02jQ5H6YClEkLDWYHKpXb0YUEAJPHGtbgtNWLmtju9/r1b4qsmW4am6rnNu0cGVmbxc3psOA6ZphE6vopyc6CmPkF1Mp/xmSOwlJkKiwBb5BcKaHgQs40gbSto0z5ZcAW4ptyDzqZK9qBAFhwUcv/aJMFADCfqqSn225n+z57lzW32Nt81lTV+cxUTnNuDKbsL4M9bQ0X3aiX6yWYt52Hb6EHFfRkWZwnJM5cac5bOdkC4in6K0pEXAA+m1PrwAAcPKrkd1C9VeG35Pu5Zrdtnfk7duassjvL2zbrsjxtPRTzNjbOKovBa7RJYG1PFPslCgwW/WFm3oPJQBbZDpg1Sstpsh5B4qDG+UgynYesjgOY8Ej1708Z9SxVqViy68qPPskq+/VZPea87MoQt1HMDdqqTj0QF554zHdeXO3GCBaHOoMuAVh0UHYUGVxBY1DXuFKY4skdzjIBMpuHtSMmgIeHql4gSdVrVeL4tvX+/77Zm277MkahMqJgdn6pd+fh5nlccxxbEFaqRkqmwIrtJQ9zrrNzvSP5Db6OnoB8itQSjanPxUHXPcliLG9qZcYLADabW9kMwCQsHzrpu2JSzVKumCX19d5vXRbd+tiy7+e7t0qsZPK2eFCC2saVSm1u3/WAH0RgO4I2rdvihvNqpq6X5hoMOIfLRrh9zXkIpG0UitQBNp0rWa8AJHhMOZ5Z9GwoTVWmvVvUpuKKewxZVTzp69EqPaXgxuq8qsPYcmTvcqsUsxCvQJDk7B2vkJfAhJBIreme1lH46PSuaxkKZpPKb4oCJp03rJkChAWPq7STCZSmmjTH5Mm+Zl02v6v6m9dpHDe16WY7idE2byXchYOLp2ssy8g4z5FIpd3JylyhkwRPsFhT+K4esis5aebG3yh86DGqZsUaRprfJTadB1rHAUx4bBW/ok31VCV5flvqYrr065fShc3LtqcphramLhrUn3Wdw9DTiumRwh2cQKsre6qSQ3f2QtpEdw1b8K+3hZS053q4N5BhsdAUvigrocsPLp2HrRkHwsGFGRekCgBAaVElfd07t6s/83TrdmF902L+EVFr+JFqDr3OmaQZk0BqbEf1qFtFnkhtn9s6HgqAkwJ/QPnTwI+1n8/ZT+jllPQ+PU0DOpvbXicBHDzW1mgFUJqqiHepZm3a/N+47djtvov18ZxxrTdO1zbkI+Rt21wOPxRiyyF/LI2XNfZsJQibEBzgHWns6L9WhJvsLTjRfKFP3gcPRp0Tb+oA5PDIbjkegVEyVZklrW9+HPvb7v1e6p2vlVN9jagVoq2tg2uKrbDRvEJu9mCIfMyFPZahRUugJydpBDCx3WfCu2bmJx+2tF4UhZK3VuAATp+9aOoARKgW0UYOQS5+MhWr/DfZ71rzpYsEWGUp/sNQ1DpPjvastxNicX1yFAPfVrcBZBAe5j666HBFMeDQ/+RP+GQmUABOnxOt96YDE86Q8dZxozRVqet2pKM7zrnOJh/XzjpuLZr1z56Q7oeWmc2htvYdIwjt4VRKJlRLO/uAg09H8olCE8tto2K+eQwOgwl1oyKKAjqbq9ExARDh4otQkUSdAIBZMpW6nv96Puux/aP/HVVJ26Wv1PNFpKRMju0Ml9Kha+bZx/RCKl6Oil3w3LZmKhMEntAwmLQ2lVLol9BQ7PZRxQNGm1tSpQCY8OhEC6SbVSmXea6u+tt6a29ns19ybX/Nxqrb1l0sLSUvMcv7Z9fSK0I50JZWmMuGiIV91Mzi5xX0dqUWtMWw6RX+2Y+4jTiDEMzrE+QKsUBvCUKfh6jIEEEy4vG2zgOyeqpSXff75WeznZNiPT6J+nvupsghjd+M3EzGZewQ0bNeETLzge0WWw2pYm5UIhf0ZJpTsSCWmJMJPpkmkd3Jpnn5XbwmWTxWADKdF7CZRndY8KBqkBXET65SSztu15v999Sc49s9HxZy6C5uTnW9mkWft+i0Qu/erPfSbkN3v3Emev/+xDbDYRVIXoP6NieuYMYiVTVG9KmkzphamTBmPgVCmdtWpwHh4JEeKRSQ1ZOoTNxv/W/J703d16pY1dN8eTZsTkNPWc9T15mlm1A0b3CqcVldgOyXVKe5P/fle3OhAhTkKZm6mgidvpEi8uyOiCvkkQVCnQfUxDYBB4+IXIPQbpRyVSa98fZNvq+65Vfxap5/sBld95yaykZfXBkRhaBCFq4mhJThbTIaWVhqwpkCOg+gm0cwmtOJ+SG9V5+6OSvCdVMDSpsrWo8FCAse2kosoFI9VZGpNk3eR6T3mwoMR+reiJzklrN73jo35no6TfWEWqYla5lHcU+opv9a86awMwBeFBKo62TdSyIVRWf/2nfg9KQ1K4EORplbUieB4jB6/NxakuqpSuX3btuPOWs926vHnuNxHWJzLIpdT7f1TivmOua5nAgq+Sr5E0l00m1i8ZLvfv68QUwUBdqX2ULVxHdni0ovyZKRkNk0ZDF2eE0FQpdbVscBHFxk6SFbyAQAzMfU5Omep/mlQ3Ujq3NO+9K2NZqqZyxFbQrDqee7kau8MF5kuFixUEwhhyG4swRqDDZgJ+ii8AW4yhf+Us3AghW4IIlikgpCm6verBPAwyMikE+rzFIVb1Nza6ed//9/vy2E6bmvtwpTYdkcW3Wjb/TAlZWN2e0mC7Vc3Lh5nanEoqYAHqAo8Lz7opjFsmlUHMQiqYOe5gM6nQfchAN4eCxDqiWC0lSlml9W72xvZGt/3Zuu9rpb1dGZKSjT2KHEzZpDsrKlaZv1DAm0C6zdaiNCh3bM1hOMzNP1NimGXZcXjtlkFE++kB3WADqbh6nIAPDwqB/ZXLCrXlTxO57b1d/zb/1VMx43PY11X1i7dfcWh2tuFCcj5cKp3ySl5fCqL9fdE9N0kJx2rKJdgI2jmJCAJRfQvK2YrWCnUFaEDB/CJkgmQpsrWsUAPDxWDG2UZSugNFWOmoqzv1L+Pkv6yHquw2m8SihUbtqaX0Q3Xw4+UZZWVKhVlsI9XQHbRJ/AXyrZW38XTXuKslZTLlhROHTFdF5h8JW7FUaZK14nATw82iy6GlmrXlSxdb/sTds5v+zuQ0REbp5tt+zsHfbYwc4HAwZyQk9ccf2lVSGqLeuCXM4mAx1AsKngkLumlUm0JvyI0JlkEVhEAz6Zh7SJBUTE+tHU0OaBkslVrOb2HtEc3bP9D2+TeuNyKVYohKzxH77nU7x5qOtZV/VkmiebnwlHAYbQ+hQHI19BGkJhldkKs5+ipd51ekPfx89tjhL4anIPRpsTq88AeHi8qRYRQPxWRXtP6X/vj2d5+7diNlP06D/qHQZ51293WYfrFLf0XZ6mtXx5CHWRWdBXqENFqGwkuskinLBUFBLaCjbhfuXQ4P5M+k9CmYewQAPw8Hhfsu0RDEprVZy/OE7t/WZLy6Vlm8Ow58pgno91jNonsLEp4WIWVhPwlfc1W504XaCr+Rw04MGsw099toKuWYSH1J+u/UB6QgFGmVOuHkl1lEac4W3DBU6pFmWavFt/WR/50i5NU7dOWAEFLWwVASM51EY1s5XWEFqDahEsazpLTHH0fWEyUr6w8mmTjdZ5DDfi3mdyiHctFUzNBTaZh6RDDQokePRiWouE6kUVaX/LfNecy2+e5x2GmqrKqdZ9FlW52bL/SrMOfkuf1CDZK2EnlezYVFNKW0bAC0AnxpiNw3F0XfFiSsGzr9MERpV9a54AcHDGb3JHPlalcmTR/d9sb3NNli7A3L5SxbHmrRbRyvDv1OayVPYZ2FwwaLcthOoWoynXO70xA14dtVLCPZds8kJa0MmO2XiXXboADUqXfWvqBuDh0aXJxyMBpa3KbPftmKO9pTXmeRERw9TelQNyQzatzcNXN11H1P3BIJ6DpMu9JOw6Oov0YmKwk7qwP4LsjtMCajP+Sn/mpMX9nD6mbLIAJpMXpFeaCiyoHp/L5UzT2eG/L19iZLg5+PJbX5/y6SCkI8cle2qvYVfHQrY8afvOfY3GFlA2s+XIDmmWprWzcBsBinqNLDhvnRdrmpPcz0m++LdbBYxTACqXh7SJpgMLLoI3vyCUqgCAWVGlZvrzur1Lf6Tw/6LSLLrqMbi/4EFtdUJFlVywGyrZ7ccSmWGsB4dIa+DoDSCzadJ00mFqMMfKyJweQSwCPpN9rx4AeDijzrFosKC0qGJtluP/9EfURC8/+/V7J9s2OXRhsnxxKvsGtXljqbS0mGzcElMOIR2oEDSj6WEyGjCrR2lCj22dU7YooekO2hXxBfMBPpNTqc9CgDPh8YfGEpLSWpXZat1v+d4t6yE+Q7Bx9mJ2POzpUutnh0Q1y48DUKu3IuW/m72ddDvTGOp2LoHytHQUjJoYe41pjcGJeFOfiKM1eloAQpUTLRwG4OGxViwrGEpTFd2W7Xv23y2r71HY1q36AJnxsPza621/nwwmjQoOx6u9+R6JlN4tMQlFFPta4+QEjiwwR7mXTgtFkSPMyYJ3JyABNpHb0syiZjgkH7rlbiAp1VRqv2ffdf33tD7pfC1ixwdVU6vcTcEvHj4+MKOu1JBA9vUaXRdGnaJ4Bq3tM6MBNMhr9DRNvjvuuiaVmaclloxm/24CMpNb2gEAJpyxYCyR8VMVzf/X/N6jj2PPlpbFRAu/pdowhJzi7XAdzUnFRVe1zayk7REOI/9E6wVnGEg0nYGkNFMYJVu+yWtMEGCjAjqVE27qxg84uMgqdVKABADEVxVbuqXX0963vCuhTVWePCrap30WGwms0aYPKwvqtrsk7yOYzBDdLhAdrLVhtMJIBL2OHd00RlHGNEA01vP5OE9nZ1MAAAC6AAAAAAAAAAAAAAMAAACHZ2f2L1JPW1BRVU1NUVZSUk1SUldYUUxRUk1TT1VPTVFVUlRVUlZOUGltbVFQUVFPT0xPOpOr2EzTgYMzLI9sic9SFb+zadu0Zrf/+vWbXxLqyGkX57t0aQ+cHD1SIBZMrqUYCdGms1jXmw+NYfKLklqJmW2jbK0XcoBz6jmzhadNzW/69zqRE6kfwwQS7NXTVByOXFo/33k9asiq0lR9MmyBsyGzpo+aW4pKMg2zQPoqu4c+UZIv4Dcs4zooZJsK2IVHM8EiG59n6qSYh9Y9vp2QrAE+jbVULyke8IgvGlnPgQAAzGvyRLtHt281x7JkyxMRKVuXpilfLYpZleGgN+1cebsQfldN6TLKaICAGH1YxPV7NnYOBF4shwHWzdTKfNwjscMNU4cUC9XS9FYANpErVuiODof4Ud8fIFDKiYpbfr+a+3HVWc1V4W3PomO65vZmoYkjZ2E3p15nHklUiPmZOAZ+4+k6PgFSHRBPac1rFMnrReHmNV2zGKIoFgMqlVtW7QCY8HiBnYqIWaoSR9tH16b6ztt+P7hmDBdPQ88U1BZPZfMdsls5xaaK3e8j46slcHOgFltLCsHxLADvPK13E7pQgFnooWnf0jzbdA0mk9tW7y6ACGcsg1hGLWpKM1Xq2ZfmuH8p/53f79Gtn9BPMb1O3eGoD4LXt4oVy17ptuzhqUQ26yCOtdKT2d0GXyzQ3X09ralDKLLwndJqzoMCtDUHIo3b1hwdIIcLZS2riLBnDACgNFXhcLx7fu+XL7IZdLE+q5SmRtZdcCsi2cdv0jJLNOmueuwIuKGFmR10SBQ7Ixr9QIEODmiGuQzMgnsmjdPoMgPg4KGORX6YWTIVx1N7f7ueJa7lfqHHYsioh2i2OA2oZPmFHlJLJd9WfXq8Jfzk7Q0mvNFWj8YSTWsIOKXTTQR6pz0WMN8MGiaL29KFJgIHj0cFT1L8VEWfP+e59GdzxNxvbwryXdirnUNdrL+27Uf6Ww/nhF2xW1lalBjK1iZk6owUBSPm84AkGJGa6XceYU7SpPFc843Jdy6Nq1ylADh4VFlBk6JgvkoV/2zTp/1oJu+bg9fL/bWxuueNjalQX9dteYqww/T5y+x2Kbb8BktjkNQwWRTFzaSYBo9tvGOEpFch0J8MSTNFKMX5gLUAMocrUu8FIGLwyA7nDkqLKtVtS3S3Nasrvq7iVSEyNktXm21mniMx4hhkQJ0dYrO3m4J7HVFjuCZZTgMyoKFP5VHnSfqEsvGZPVWkpjAyUyl6ATKNU6nPBSDB4ytmEmiC0kJUrPPItnzvnuPaKxgYWyrrZBgU4e0mxk/Tn8cGlyy7zuERoSAmLK11vXqhhqNm2sEoRSxq35mQJopEV2NYFlOh+QYyjVtUZ1AdFpzxzVlYmHFVpu225drSc1+eY+662+vP4eiOkcZ+flgxWq4xdmkSfsc1JiYmxmtHMHvD0KBDFtnP8ctEccWc1BUWAH+QCS6RW9xBE0GCR6/zIAZBaari1h73Ofvulvq9f909uMuwY10comBd2y0VRb6qw7ZQpqdvdZerKllNlcKWHxO0bKhHs+VpEy40rsTU6UlpFH3y3GsujSvUHApmeHi8UgdVpImvKnVYfvn0eW3P+//eOG/uaei+iSEYkGorsP+kFxruHcd/T/xcJzwtLzSLZhSi/JIifFeO9Dqnq0Zrim2GlyganI8GJour3EERZpiIHy13Y5HxtXDRHfd9O2a6f9M2lx/VcXmiizHWc9S6tskHwUUx95Ies3DmByRoS1oeVFPv8iP6nFARfC67yQrNBGiRpvBhJKsGH6mrE90nIo3b2oVCzTDhIdyHeXw15enaL9vOX9ud75UPxUJMFTrlNIxNEaqDXyrFhBzZdffJpmHP09gUUAQ90wrjFQPqXSolFHGUHn+vYAxuZseUUdapl3BfI8vWATKLveggMSMmpB/RSynP1Juq+PcVW7vdmzO3HHyeba2wUdmMr5Or4xfFGMQ8r9xNOKFrj6M2TvTrpYwQZw3oSQ9PZ+eANtNLCCwKlGf4m4F8ACaPk8JUAYjwaAfvsSL6ViV1mib+bX40X6RRqrZ7n+qpYDdXpi+1Zau8Ck8RDKM98GRZwbyvdHIjDaUFgCT/IBAkghZCIDLSO/cEbQUejdvaRNNBDg+tZL15EaWpSm3Nvzuyzbfcs/OO81TsIYd0lrGyvEnuKiMrdg2LgafPkuvkUhGcRjPBMFzmxkbhSo35ZQJeKTNP/tSBaySFKwAmj9PsCkB4LM/ItaclD6Wpiiy759t0b7u166nP8f/XusmL7v7JkGDt6LCidf3UIvtmTom0SEqxX9rsbhOXQBtDCZyBBl3D1DlRtqKTSEkb03gOJpErVgcABw85BB4ZP1WJ7P/7ZYd/Xk+zPXwaO/V01rva4NdFd5hwmkb7vlfvupLklJhgYo4saR5AR2rCFwqyn65OUPygJ+A54bOZQQEaiVvaQaNnWPDQS5MhhZlypb6jzqc5+3/E9R7sZ15eTdT5lAOJ5m/3YZWgfmU2Yd/ikAR2tg0bgfeV5GIEnCNch43mhBO0oN3YktmZNk6OMEs3ASKLq9pMqiDC47+LMZ+1Ktb0f652f92i65+OU10bphzqnY6nhoLRr3Rptr6/TPBL0VbG36SpE8+eWIxh4AFJtzzDjFpvRVI0vfMdGl6hoPMSkReiCQPClLZ8UEpFReYpTVVGdjtz63t8zdH8b9JP27Uwc1uXYo5+VjO3r1KFhnFX7lhn97JJGSg2yfFBWq7RBSqyWJp2mE3jS2qWA/9Kt9J8QcMBIosr1lwNwMMjkuoASlMV7XqebdPf85r4P5HDsHstie6d1m9Ze1VaOW6nom6A1vZsiVv/m6Q5RcuSfGMb6KkRvDx0NI4S7xyfkq6bpmnoHB6NW1KdALDg8V9Lcu2sqHJM9fOtqam9stthLVWcrpMYmDPR8lLLhpWVhaTOz+vU6BEYkjC6looSGiUAtIkb0yDgvERvJ3XZTWESnuYBGokHVKynOcJM8niGOuzYTFXm/uXPb8//+dSxlirD1XCdsm51uG8Z+mp2f+uQ18Qg0QWdxVR0YPrZmoayLHxmb4ul1kBrn2l+oX0SyuSyGJgAIolT68AAPJyhEFoiCZSmXJn16Lcs3n8Ws943rWmgnxitZBXmF5nqtl29qbWcqI04W/jZcyLsts1al2wR0wTOIka1VOIknxV39Q4v4NyZMzmlnQ6MAB6Pq940uw4sneZhdEfALFVO/DLP7eyavTm+7qtB7Llgd+X580UWHFWcPzFYH4qP7SqpSogfWAp0mq0iofClQPRMvC3nUfzIQVvG4bWO2dzGZAAOkYeyGQCAR8rTBIzSVJXi1myxrNfzznzzVBl13MjCOk1Zpw7jJXM5Loq5p9paFsqdGYfybaLz0I4NH1JJM6wBg2khrhU6ivPJiWKFT4j93+qA1wAOjweFAwEo4SG1F6QFJVOVObv7rcnqH0v75v89nca6nrpyp6w71942ZpuJ3gfX1mmMaxZrhZHWCZCSYWsAZciiFzgTsKCN6AowJLa8NgZbpHYUsKV4Eo3b3oEAmPAgv8jBtlSlOX9H/fvu2Z6p381e66hoszgrzrPYuWPncnbxzg7dDW8rcZHQ2JLBK0TlL8zeuZ5gaBBgNtC0PkUWlMDhl6WJV3kHABqHU21GhAoLHrnfXJr4pimqa27d817ze6fKRz8uX+VOU8ZYZlfTURtJd9HF3LqzLtKUj24bHWRa97ddsCGKK7extS2FNJTjbc41cxfvXFmkaXocI3YBIodTrTNcgIdHtYRx1SxVjmmPNj9bfXc8+ecpdhratYvbhakde3ujwRgaNpc88ryI1TvQnx3IfsCxaBDsN0I2XaMDDBxltic6mtw+QbsBGokrXq8GEOGMrNeGBWJbqlLd9h7/4/+Z9756o7rCZClqaja2w1nPw0H3nKbMfKp6HRclop1el2IZRkUa6ALXJhzMAXDnTonChHsoquwAvAASgdvUhAE4eBDNbYDSUkopTN/GfbP/Yk8pf+Xj3MlQ7/GA7iJP8Woi/xPLlimVTmMKmma9IRFnJUmhlCiSb3HeGZxqbdUrHI7VayvYUpSKEUn0LixgFbK4/iLCPFdUieRGLxKsUGJdgQAKh4esDgDATumsUFoKe654r3g4cjErvj73YrqvXMyxOeJ757CN2IjGGfPRMUpYu4V98bSHPKVLJcDi7Ch6IRrMZv/9tsVSQX42BXPlQ9xQhyqRtINXdogIeaOUqnVCY52OuBKlKLFoLKyD72p9Gn8TrSIATpBHG5iArD4rpRTq969f+h35v5lf98rwSlHqwqVmMWRPcoe9vDv5lxl9P9HI+/3skaqiHmoby3FPM/V8vbI0pSs33dbQQWrZ+wpfDQkpp0VYKUiYFIVs6uqZTDyXeXN4JyZzqFI8Ag6B294VA4hw4fUuIeMAgFkz5TzH/bdGdO/atr8muZ6plOZUywTTK4NfFBfHwS8XTKUn/t5Cu11XMbw6+AALIrssLRsTCTSTYirp9QgZT0NmBBqD/ewAAA+PXpWvkXyUpirq3e7/Nsu6PIt3+uwo5uRaWddzIVfsoSILTh2rmLJJdrEZMCjRaNG9QR0Km6BpFHmz9ATtKZsYhfrJSx/NA6kDEoOrVpwcwILHZdVImPlUZdKapX9EXu8S2+Gg4PjMXNltTdPbNWNS13W945lJtZYUtdio32ZLvWC7CRjGtrOghub3bQEbVQYBNIFH9yXC8doDDoGrVp0AcPDoO+yZQ8ZMVebMa493e5zL+b/2znKK46v9OQ1tSk1SMGRbwia/Fw8E7a2PFizGy0dYMoO15i/lv98yVevxhJPDRgS5zSJFA6YDFoH9SF8gwMEZ757EIFpKiyrTnNm7zzPZHtct43wemktsov6iiHGZZCbb3z8YEQmQkAh/iQX5WEvFREUpTYMO3nT8daSkL2ExHhRQ3AsuAQqDq9bcmxlTQvVZquLL2SVvb77cf266HasvmYx3FP6ht6xS1qstZ5c2ttc1HrsorKhUUtXsIYRPNQCm+cVystKYf8fNOEoTiqdhrWtH0wESgataYJhADo+qOwSNmRWmYm8nn6O7b/nypdvb984fUxZq5uu8zeb2BlCZol+TakXcktcCWNHMCheU98XYvkyaQpxW+I7MWUACPWcDFn91Fg4AHJzxXFsDR2mqUu213X5P1z/R1946Sx1aXmhPdalTJ09vxi4ZPLuWKcxaC0tIrzAuFdSCeEBP4NRab10wJY9O1x8llDDIJU7vBU9nZ1MABEcEAQAAAAAAAAAAAAQAAAA1AYitJlJTUlBNVVdSTVBWVU9LSUpWT1FKTExNTUpTTENKRElGR0hGRjgBFoETLdJ0UMEjukWDtrKbqYr8yq//sXZ/3+29uZt1fNa5pxzUU6Z8p3lho2gQJPHA8LmVX6IRbX83AdQIa4W04n5YVyzLfTFheqblJVCzSHM6ABJ/faujABJcZKpSAAkAoDRVsd2/vNnu8a7/ye+XdHaZ9iny9hpOQSHw9OLKqMEamX32bxdyJrPdiGn/0Z7WC7SNNmoFZxZKh3d2ijjfVbwlhBcADntTLwKAx+ARkQM/pahivd/crra799f1nb+/nnuqzKnY0Sr7hreDF+yUSVaEz18qX7EnuFCfFP9waQBRhSeU6LYuSaFd100EMlprz3UxpwEuAAp9/eyKAsjh0Q5pQQalqUrdvuvsuzXty3T/V8amGLLQbdvU8ffn9Bsm6l8iLvw2ewqUyv7CQLNjYERJ93gQgBDf8MWsQnue7ngtS40Ixz8NCnsrVu8AJHi8p70NPkuTy1TnjOf5dctEDdmz4e6g2T2ObbTmUG47Qst7owmLwrbkDTiYgnlzAgKEF4yN8MV1JkGTcrm3wLHp58seEx0OeytSJYHwGD7GYxCS0qJKZdfTfv/t1kW//o5M8znTRhQiwzWuosS39NoMybKZlxtuSGnVT4rO2jUvPXzSAKRWokDxMomiRXvXExne6a0cx08+ha4DDnsrVKWJKAkemkkfJn58Veq7pe8nrdu3fd+1OH92se7CUPdO9bzIORu54FJ13ejOvuqntNS7W3p7prey8TfOEwHTDFy/tMSzTYCiuBl6eFDHflxoFMUgDnn9qE4Ak2P0uExxRIifqpT8t515/Jfuft9Lhbmj6lTbYcU0e8nE0qk0l4R1t9T3rpR0V9KYGvKGKaQAIIbl96KbHu6Opjy//96oqf64kLQpARZ9E2mmAER4aFj8OEpTFX9Xu/TpWja3bKra9/5c1DHXdkQ+jg0/ESdm7ycSsR0NyaIVO3hI5GChRT8PTafRuQk6W2BqWn8KPfnGiJdoCnlTbqpFDIjwsDA/mHFV5umXJm+2rlI1b3VMOX5ceZKTq7AzqcxtrkkPSc6lWEe+Htv0kweaMqaaXVNem2Swf6kbTd1/MIt3Kc6xbOJgAWgOeX2tYgBeiEcjzM5S9VSTuX9ZN7f1qfbtf5ff18JNxGNJUuG2PMTOYzNdzK7npUEgXW1WrLlmkmwT+ixqmAV4KNhG8yYWa0ppr+ipS9GRTCXV10nbJhZ3E05RACI8mnq2Y4HSNJXKt2+Zr3kjvXk6nHeerpF9ZT6bwlLCDdnb9/OQWP7nqrHLQZ9CUmR9s/52BM6cCmbCDR0SBnPmJgVNfh2HoOMzaHR9WgwSd30p1AQo4VEPOj8zS1Wqm3e3vtM+tR8jp9xdN1sUm1l/69BPD0pzT8en+SKX+fT0hVrCY3PctgBYQAdevXqlY4bJnaKxma7RrpP5RRMADndTKVAAcnjcTMRoUJoyxf5F9/3zHse8L9edF8VttDrreiF4Yp0W6hZye8GGNCflIGsxdm297QXsPgAKpw1ClygRJwsaiknvpu4TCm+VNQUAKjjDTawWZtZMlZamab83z2Pfb9/iV/5GpUxPNGS1iEuXLTmq2chXd+3durIe0i4ujaHAg5JIoOg4i1LnEMEERn18ABJVOVPdadDAwwpjY8xUxTf3tcu2p2/f/zKdI57rFbpn19N/s2JOCBNiuP1z0FKRNlD2NRsL0Ch+QoZnkGIKlviC550MDVLRlfAAFlMya1dFdfTAg1vZFKR5eSpOt/Sc6Uy3dH7Du8emOupMcpp3mKuHLdre4Vg9RPPiMh6FljnG7CxPXQhoG6FCQj/vDoOz8Vr7NuWYJZ6pUOy0KLbw3QgOU4UHBaCEhyq1IZC2VMW/z+vW3tp0NLc5u5BxE8NJV04T9PycTJfXIId5dayG8RVfF+3EaeviqxBMTTYwSf4nIl28oNt3RHHaQz/ayCEBDlE5sjmBqOAMuWoAlKYqtjfvvzdl29k0/jXDNzax2E8GPhDGxPLQdv+d+kBVavMbs5urpqSTF5b4cpqjwQ68jGLyYIzJNKDO8jJZNBxCS5cAEk02swmADpxBsxoIs1RFu9ifs0u/Ov7Nw/TBQTO4rrZ0mKuZDMOJN8NQilXnCz+A2bELXDFBag9mnG+RzblOyNRe9wIhKRV/mAAWTTry6AA9UJ3SVMX120vP3Su+fOX4eJj7hQjN7Fk54KmkFeu9RaiqS4o3KQmLuWVjSnXbduux0OAe0IBWpuA19zDpUolJMgo7QwE6Fku0kNUAuuAMWY9uCeLXTEUt+Xtvr26VZtm4DJWR7t4rozRXzwtvfGBRtbNP9Xt7j1QjoSFihTeAs8hEvAiCZmAbgLFQmDB1s2CUCRZJ0mq9AKUDZ3jDl7DqVap4sttNPLc8Le3Ptq/GFcoLYerMlY/YQebZwIXtYTWD3mpveSkGabjrfwBvArxjGegCWoTSl0BOzRPaf2oeFkU6K3EAdGF+TCx1gzBLVXzRzhbtmdbI/8WQN5fzcTIHsW/D9PBAR0MGyfvXsL7YK7Nb6dIiZZtBQCcUE7C3Nd3j0SA48lCELke95gEWR9IrfYugC86wop3h86mK75vj667vny3pqHIWPwvhkj9nULXjB+qdorejEsNLzq5+7C9l70kHngAaaJc65SIoeDoDdwI61gBiAhZD1Bu1AKWNwRnamD8ApUXleLvzcd293uewLNmtVAukc++tnb4gCcuDtaTiTrpMWZrwc8VAdZ3TWoVzE0Bsi3c/4jtE0jXl9BIagNw0mWkkQsgKFkUoug8HaMMZHjJ3nqM0VaH6SGmOy62eon39sd2YxRSnxvb28S+53r6CYzbys3PfI1XjBGrqeJE0DRToKWUeyTbJFKegACxa6U9hAhZBkO0pAdpwhiXynFmq4vDz3quyubWXrsKnKWVVA6YLDGUsqO6sqmsqFsyejXaexqqVpR48TEBngkYDKCgoBw60B5kWQaA9x6mDOpxBEgHMUhXt//6PfDZpaR8oG7QCEZPVhiNyw1TwdKswZ2+RHN8VQK82fW7qrcNbKjQ9cAkZK2BC1xQiJPMUVV0DBxZByPrMCVCHMxxqYJaqmKOpdo2z0+0P21/7KguuZGgjk1KCW+g2P/ZoQuVee4pBGg9vnoTAHUy60wCp6QgK//a5zlQAGj/Cu6sDdEH1rZkKY5d42gofr+rTua0M4fDX414biph3nuaI6I3PuUPJNttMtXitC93TS31A7/iXYLC7pk8ngIlr4ukQgUkSABY9wnt3B6hD9TqZiuls9NljVPGs9mI4sxw/KGbO+mEtyIT3ePZ2/b2CvGc4cruwiCv14DLbUtCUQDmJztNRZFDwQNEaOh0WPSr61QRo4AywjJhEaZVMUZq6fm/dv3NJ3HXibao2HPaSye7iUmya56jmBIg+uMEatqaD1de/A9cRYPJ27ICfygHpeSSYJho9ZfYcAHTgDNiqgVmqgvz8P/++v7n2dXI9ZWU6l2TjQLYPF1Pus7iQGKxpwpW+2aykQqiPL3AAOwFoHeYzU8NkCkCI8yY6ABo9ifW7LBNED1CdXpXBbVe9fHEwOvrsq5tQchDUMdW79m/TlzTDXU9iHTQsS/nNtv0o2ty4py/QbQIJ0EwTf0gaC8cEABIWOalMveAgssEZsJSM+KoEWGa6X9V/PSSSeHvYFP1adJDxtdh0XNjUZxghXEyXsC18IZ4SaIx6w72pnSB2tjimsVGhASQAGkN7VJ8LLU00U30mkQHQOaSzV4az6gcL1a2BYSZ/+fdEXqRVNrbn0TYw7REfKMCawmRc5FQgpgMA",
	"bugle": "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",
	"launch": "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",
	"engine": "T2dnUwACAAAAAAAAAAAAAAAAAAAAAA8XCm0BHgF2b3JiaXMAAAAAAcBdAAAAAAAAwF0AAAAAAACqAU9nZ1MAAAAAAAAAAAAAAAAAAAEAAABSKsHNDjD///////////////+aA3ZvcmJpcwYAAABmZm1wZWcBAAAAFgAAAGVuY29kZXI9TGF2YyBsaWJ2b3JiaXMBBXZvcmJpcyJCQ1YBAAgAAIAgChnGgNCQVQAAEAAAQohGxlCnlASXgoUQR8RQh5DzUGrpIHhKYcmY9BRrEEII33vPvffeeyA0ZBUAAAQAQBgFDmLgMQlCCKEYxQlRnCkIQghhOQmWch46CUL3IIQQLufecu699x4IDVkFAAACADAIIYQQQgghhBBCCimlFFKKKaaYYsoxxxxzzDHIIIMMOuikk04yqaSTjjLJqKPUWkotxRRTbLnFWGutNefca1DKGGOMMcYYY4wxxhhjjDHGCEJDVgEAIAAAhEEGGWQQQgghhRRSiimmHHPMMceA0JBVAAAgAIAAAAAAR5EUyZEcyZEkSbIkS9Ikz/Isz/IsTxM1UVNFVXVV27V925d923d12bd92XZ1WZdlWXdtW5d1V9d1Xdd1Xdd1Xdd1Xdd1Xdd1IDRkFQAgAQCgIzmOIzmOIzmSIymSAoSGrAIAZAAABADgKI7iOJIjOZZjSZakSZrlWZ7laZ4maqIHhIasAgAAAQAEAAAAAACgKIriKI4jSZalaZrnqZ4oiqaqqqJpqqqqmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmkBoyCoAQAIAQMdxHMdRHMdxHMmRJAkIDVkFAMgAAAgAwFAUR5Ecy7EkzdIsz/I00TM9V5RN3dRVGwgNWQUAAAIACAAAAAAAwPEcz/EcT/Ikz/Icz/EkT9I0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdOA0JBVAAACAAAgiEKGMSA0ZBUAAAQAgBCikTHUKSXBpWAhxBEx1CHkPJRaOgieUlgyJj3FGoQQwvfec++99x4IDVkFAAABABBGgYMYeEyCEEIoRnFCFGcKghBCWE6CpZyHToLQPQghhMu5t5x7770HQkNWAQCAAAAMQgghhBBCCCGEkEJKKYWUYooppphyzDHHHHMMMsgggw466aSTTCrppKNMMuootZZSSzHFFFtuMdZaa8059xqUMsYYY4wxxhhjjDHGGGOMMYLQkFUAAAgAAGGQQQYZhBBCSCGFlGKKKcccc8wxIDRkFQAACAAgAAAAwFEkRXIkR3IkSZIsyZI0ybM8y7M8y9NETdRUUVVd1XZt3/Zl3/ZdXfZtX7ZdXdZlWdZd29Zl3dV1Xdd1Xdd1Xdd1Xdd1Xdd1HQgNWQUASAAA6EiO40iO40iO5EiKpAChIasAABkAAAEAOIqjOI7kSI7lWJIlaZJmeZZneZqniZroAaEhqwAAQAAAAQAAAAAAKIqiOIrjSJJlaZrmeaoniqKpqqpomqqqqqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmqZpmiYQGrIKAJAAANBxHMdxFMdxHEdyJEkCQkNWAQAyAAACADAUxVEkx3IsSbM0y7M8TfRMzxVlUzd11QZCQ1YBAIAAAAIAAAAAAHA8x3M8x5M8ybM8x3M8yZM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0TdM0IDRkJQAABACAIMe0gyQJhKCC5BnEHMSkGYWgguQ6BiXF5CGnoGLkOcmYQeSC0kWmIggNWREARAEAAMYgxhBzyDknpZMUOeekdFIaCKGljlJnqbRaYswoldpSrQ2EjlJILaNUYi2tdtRKrSW2AgAAAhwAAAIshEJDVgQAUQAAhDFIKaQUYow5yBxEjDHoGGSGMQYhc05BxxyFVCoHHXVQUsMYc45BqKCDVDpHlYNQUkedAACAAAcAgAALodCQFQFAnACAQZI0zdI0z7M0z/M8UVRVTxRV1RI90/RMU1U901RVUzVlV1RNWbY80TQ901RVzzRVVTRV2TVN1XU9VbVl01V1WXRV3XZt2bddWRZuT1VlW1RdWzdVV9ZVWbZ9V7ZtXxJFVRVV1XU9VXVd1XV123RdXfdUVXZN15Vl03Vt2XVlW1dlWfg1VZVl03Vt2XRd2XZlV7dVWdZt0XV9XZVl4Tdl2fdlW9d9WbeVYXRd21dlWfdNWRZ+2ZaF3dV1X5hEUVU9VZVdUVVd13RdW1dd17Y11ZRd03Vt2VRdWVZlWfddV9Z1TVVl2ZRl2zZdV5ZVWfZ1V5Z1W3RdXTdlWfhVV9Z1V7eNY7ZtXxhdV/dNWdZ9VZZ1X9Z1YZh129c1VdV9U3Z94XRlXdh93xhmXReOz3V9X5Vt4Vhl2fh14ReWW9eF33NdX1dt2RhW2TaG3feNYfZ941h12xhmWze6uk4YfmE4bt84qrYtdHVbWF7dNurGT7iN36ipqq+brmv8piz7uqzbwnD7vnJ8ruv7qiwbvyrbwm/runLsvk/5XNcXVlkWhtWWhWHWdWHZhWGp2royvLpvHK+tK8PtC43fV4aqbRvLq9vCMPu28NvCbxy7sTMGAAAMOAAABJhQBgoNWREAxAkAWCTJ8yzLEkXLskRRNEVVFUVRVS1NM01N80xT0zzTNE1TdUXTVF1L00xT8zTT1DzNNE3VdFXTNGVTNE3XNVXTdkVVlWXVlWVZdV1dFk3TlUXVdGXTVF1ZdV1XVl1XliVNM03N80xT8zzTNFXTlU1TdV3L81RT80TT9URRVVVTVV1TVWVX8zxT9URPNT1RVFXTNWXVVFVZNlXTlk1TlWXTVW3ZVWVXll3Ztk1VlWVTNV3ZdF3Xdl3Xdl3ZFXZJ00xT8zzT1DxPNU1TdV1TVV3Z8jzV9ERRVTVPNFVVVV3XNFVXtjzPVD1RVFVN1FTTdF1ZVlVTVkXVtGVVVXXZNFVZdmXZtl3VdWVTVV3ZVF1ZNlVTdl1XtrmyKqueacqyqaq2bKqq7Mq2beuu6+q2qJqya5qqbKuqqruya+u+LMu2LKqq65quKsumqsq2LMu6Lsu2sKuua9um6sq6K8t0WbVd3/Ztuuq6tq/Krq+7smzrru3qsm7bvu+ZpiybqinbpqrKsiy7tm3Lsi+Mpunapqvasqm6su26rq7LsmzbomnKsqm6rm2qpizLsmz7sizbturKuuzasu27rizbsm0Lu+wKs6+6sq27sm0Lq6vatuzbPltXdVUAAMCAAwBAgAlloNCQlQBAFAAAYAxjjEFolHLOOQiNUs45ByFzDkIIqWTOQQihpMw5CKWklDkHoZSUQgilpNRaCKGUlForAACgwAEAIMAGTYnFAQoNWQkApAIAGBxH00zTdWXZGBbLEkVVlWXbNobFskRRVWXZtoVjE0VVlWXb1nU0UVRVWbZt3VeOU1Vl2bZ9XTgyVVWWbVvXfSNVlm1b14WhkirLtm3rvlFJtm1dN4bjqCTbtu77vnEs8YWhsCyV8JVfOCqBAADwBAcAoAIbVkc4KRoLLDRkJQCQAQAAGKSUUUopo5RSSinGlFKMCQAAGHAAAAgwoQwUGrIiAIgCAACcc84555xzzjnnnHPOOeecc8455xhjjDHGGGOMMcYYY4wxxhhjjDHGGGOMMcYYY4wxxgQA7EQ4AOxEWAiFhqwEAMIBAACEFIKSUimllBI556SUUkoppZTIQQillFJKKaVE0kkppZRSSimlcVBKKaWUUkopoZRSSimllFJKCaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSgEAJg8OAFAJNs6wknRWOBpcaMhKACA3AABQijnGJJSQSkglhBBK5RiEzkkJKbVWQgqthAo6aJ2jkFJLrZWUSkmZhBBCKKGEUlopJbVSMgihhFBKCCGlUkoJoWVQQgollJRSSS20VErJIIRQWgmpldRaCiWVlEEpqYSSUiqttZRKSq2D0lIprbXWSkohlZZSB6WkllIppbUWSmuttU5SKS2k1lJrrZVWSimdpZRKSa21llprKaVWQimttNJaKSW11lJrLZXUWkutpdZSa62l1kopJaWWWmuttZZaKim1lEIppZWSQmqppdZKKi2E0FJJpZVWWmsppZRKKCWVlFoqqbWWUmilhdJKSSWllkoqKaXUUiqhlBJSKqGV1FJrqaWWSiottdRSK6mUlkpKqRQAAHTgAAAQYESlhdhpxpVH4IhChgkoAAAQBAAYiJCZQKAACgxkAMABQoIUAFBYYChd6IIQIkgXQRYPXDhx44kbTujQBgAYiJCZAKEYIiRkA8AERYV0ALC4wChd6IIQIkgXQRYPXDhx44kbTujQAgEAAAAAwAEAHwAABwYQEdFchsYGR4fHB0iICAAAAAAAAAAAAAAAgE9nZ1MAAABcAAAAAAAAAAAAAAIAAADr95ouL2BiVFFLVU1PUlBLT1JQTE9RUklKTkhPS1FMUVRNUU5PT1JWTVBSVE1NT0xSTE1NjmcLUU4AVuD8jETSClAay0x+nLY4l+3Munu7Slvx/m4dDzUhmWp5asm/l+JI6HrG9LwjaokY/2XM2KqSpeAsTqn0lYAOVDBalL4N5eLzxA+X9KJVh6KJwToruHCM5/sKlm8j0U4AtuD8PeojqhwojZmZx1fpqei0/+X/jO6f3O2LYXb0a/r/fc+o38LHphx5F8x3QT3rJQouMkRvvG/OqpUbO87WzdmduoRnfCxalN6LRMdjrRWH6mySC7NhU2lFM02acQsxNsDs4EknwwNmKdenO5+t0tYvE/mENbx7QxfGbpSHs6WEK4emavnH7B27wmIgXrR+OBtsbBIo1v3Q5AmThNdINjm1WDOvzLEX0zXlCK0TxwSab2uk3QBswosICHmYJVObqfz2z9/+e5u2SRiGYnkY4qyPo0OFN9Flmrgg/2ZlUoWA0U3pSJbTrcWmDnr7TkHRp/AL3mJnEx3K2ZR6m2dizQOacTNx/gFYhfO0OdhA/FR9fhFrqn776aeRNOOGVpLCg/pfKBoyb8kdPibzaqrtLIrYDbIASAvP0zQ+j6RoozA7zqQkHCdMJq6I3weidQvTTgC2YK+eRe17Lyv/3d1p/PF48VkVeqdijhnXWdcHe9EOW1c66K5zGlZ6/DQDJuMBfnotRgzAAlZ9YU2dYqjFZ7o4qUABl6Hbxm+kIZrXoI0ConELsRcAO6i+aaqLR0a+emXyc6yeDkeCkLDJpbkOf1X9x1zsYd6urz3tBmthkXDMIbGNPj2pc+VawENuJT4ilpjqT565iRE0tAeYSAGWbWswFgA7eEvjYWBWVJ+0bF9e992e7nf0rXnso6ech/rUhXhRxdMsOa3UelLSvqVVA1fdFXLGxNB5dkyNK0ggTGf6o+YKHvjo2ELpcPoElm0LGCcAm/BiNXgKUJqqM+v73FLkXXZdk5gyq2azfHGnHo63dh8dNQfmlBtwjCgJ0MZi+6a5VdrUlGDioZ3rwKYBO4X1mYJzdaZeUDpaUQITDqJxa2S/AdiCs4gIBrCpWvmsT3qzpWufJ+uFy7XPidXi5M1wUJ8bzzgFN4ve9a/oTjpamORpxqHFDFF0Dswl0RuleXkkGWTZRqc0Vhbo+TwAnnMbUEYF2MGZlkgMzFr1mOve7N3e7XOuiQ/ItOuc7E34l4qrDgViqUDjX3wf1Gvok8tCr2IJlphCAUwgFV5BN3k5myK4XhqI1zAJnm8LsgZADAVnOWlMwnwhprU8y3P9szbl2RH0BONH/9o4ZROnfdRdtbHTTj1xq1otRaCw3w+oAWzjhmBDQw05nZKzc602c1A6jcM+iVGdAppta9BOALag+nxRvY6+e7r5KIwfnvvlozrptjtve6RTw54b2464M8e1nHouFpvX02KNmb7TOfvss/7aZSygM9siCrMpNLqA0twEHVNrXGdZ8SSScwsybgC24C+FkJ5QXdU607RpKXFrbrHQUee8MZTm7uOeR6quY8+lsbPx46jr4O3d0jiqMtZi1oxfHWwoDe8wwaQl4Yjie7gGEw9X6CgPBY5zA2gnAKvwIhI8BpSmMue5luPMmv6Wfs7EDntag9reO9/vVYMJSyj2NCHkn+TWiEIFmHgaj/B12T3+7Qe0BgKaHRoaHfQK6Vqa7gGScQtYC4B1qF69qJ6qK9x+HVPVtfxZVfxoUE8GXnpmvvvhXKdToRiGThH9BV4Q6CA55knW+Pu9beFjHVwB1rpLnOBcgd/mdJ2pd+WBFwANkm8LkguAPZzJ2SVPVOeqxz//nrmdt25tfqmUp9Sp6xOf+uk/hp2qsnRcFXGdr9vcxT1zEr1U0PRvIkrRkRE4WAymLCjmXqEDCUVQCIFtilMAlm8zNj4As4XlWVsZbhXET1XH/33aX3atz7oXUfilVjkafHa1ReWr8RT09H3oqSusdJr+q5+CMlskCrcomcjkupVFsNigV+QrQ8+5DuRG02u6BpJzMzY2AJtQfZYqeV/6Jcbj4uNi5ZcKXazk4q3p+I1uvzHNsz0h4fKHn4L49QWX7PY6MYWdk+4tbXkPeOAd4mngyqIE+GJS0ACWcSMyFgB7OFO7gIT4qs71frf20yxLujfovy6aJ6bGMiUB/p1jUj5JNQ6zjxCKMzjMoE6tE0ULHuUe0P897oOTUmwJh8ZkCkWnAZpvG2o8ALfD5CwqM7hkXtVZ/7elffbqf3F0bLNTP3pz4B/D8Hw2DG2sHxmbjrPMi7cEiNxECGasUR8MfWJSsAvlUQSiBD0VGv8Bc/ITKJpvCzF+AGxCdUpVPR38/u/wOl2uqqx48zbrik4AGnjoTiagRF3z4CsqsVcuoAZ8FphnkXAgJigA2tQpwC3quu7o0uGgbbciAZJzMxgbQC2DJ11FpgezVq29765a1yXrmusetGv2PplbuJcnVd3JLdxPm07m4F4HZ82e3+q7W4J4GpXWXRAmMOdshCY7tTwNjqJPaK/gdACOcx3RbgB2sFOaqnv06fPb1yr39EqhHGJ7yFLN1NN8jbH8kH6qtcxrLWGoBVqeTHLJooLuVZ0nUYNRgEZjAB3QWHMKnP+mfUIFVQCOcQuyHwDW4fxd4myonqrH3j7HdKm9+uf/yyyxqsSiL76w2anOwzFznVPleBdqMrZDEcv5EZMonKcZ7YuYlqEUBoA0U+rqwIeT0uQJ71Kh4wGKbzM2bgC2oHr1VL0WfvPo9eLcNxcvWVUYaqzqpNSWuQkdHhmpR4UUPeQ8XpbqgHtIJzsX+Rs+XRNgFRSYQNEKCEXoJhYx0UCLLiAAlnEzUm4AtRR2SlWtR42qLB6e66ebVx2dNnC61vMcnJ3Nnwo6TE3J95B8ms4Dg+RWEbStmob5rPm6jK4f/gTMC/3zikJXbJr05fvSAhqNqUgkjnMjlhuAdTjT1iC0MJ+qRzq+q//79ujepcTJdjQ25VnMt5WFj7qnPo6iqTcK+iJeyUQ2gS/smk0GhNZaDhSApJ3sBZqpE2ZhdllhS2vTs+kbtrEJlm8jMk4A1uGMOEiJ+VSt/73Pl7NLTbcdqxBuV/bMj9U3S5PhVF9vojIKsTG5TwsdretjyKsvkvvxrGlAA2hghAQ/jbAt4Z6TNFIvxQOKbzNoDwBb8DIykkxNgtJUnWWJPGy/2O63FEymHuaNYd4tfmSb88TZW65Pa9sXafQMQ2G3HN4XZ4wacHUGxSKjetoG0FLMIwYoGgKAwtScBw6WcwsobwDWoXp1Vd/DNw9enu7/Ug/z/Vfj0lI58MQ4/5pfPF2WQ+VGd/WqreeI6rZRP3TmZkQ3G82w5RGw3ED6CTwPk+hMheen1EIRXDyCcYEpbwC24CzGP0jMUiWTPd/9dv6uLNW5lfytV9s3TV/c5KOKlwJfwkVfr4UUpbHC2t0SMdCJL2ETjTDSr3eUvU4UgWJJKmuai4lNnLjFinGN8AeALXgRASFrmKlaa7v/9z3v734Zhpj38jzbup6n0/PZCg3Carj05PJS4a2wXUvTNx206giTYroDpobSGRb9FYs7CF3hmgdCzDEmD4ptI9FuAHbwk9uQ2gClqfo869o98+VL2vJgiuHkZnve+Rr/CuOfyOHQ8lZq1cvL17A4cI2t9sIScZJlLwpTFoBGLqwx6owppKn7CChQxrTmAA6KcTMYJwCbsFdvU0+XPP9xr/vw3I/nH8OU2CHj2oXC+PA+Rb53ylNMV6do5qFcIdtb8/pIwGgX9B8lfnbjd0ufEvqCQQiJSZ3gDv34Tf1OUUADZMRxSKJ1CzLeAGxB9fipuhXvvvw7F08vP28Pqoqpmer5y+v45y8v2DbMEBaIatFTMmdp/JmJI+xQM7wJPfEwSVAUMtt0XHudbSIFGhS9URQAlnELyAXAJlyyCYk6AACIoDSZ+tx+V99nV9Zs9TQ5JQ+taZsx+yibfsE+ejtn0ioZtfhQMGi7TAiu5PELjKkCzDp6t0wfQVKSDEoqii7RoEiWb2uwTgB2cEU16TIBAFyYT1X7P9275RRP9gissX4TVWui5/jrj5updFuIQT2of0kt76s1MFbp0VWnyzItmefBQ1nsvWnmxIE3y7RN4hyKelsCim0zkQ2g7AmeRVwY2Q6UpuqRxlPpSV13fuvA1uYPzORveNqURoI8yRX4c7GUN3E6K2Sw2mnCHq2jI/MlCXY5NdR6FLttqQPWugYZeHVuahb0iRQAmnULsm8AtuBMjosbzHNlHvu3RLu2e4qnWXO9hn0tO6zM3eDp3PlY+bQxzzmnJZiXiDjDtDnbDVl+FUt3ZmURqTsA5uQTYML0eC2DnAqaczNYC4A9VN9UVbz/q19/ezV9uXM9fom1OIXwsO0LbQwOpp3msWka2vaPN08vTyp+WT5ec/TOgU1fD5bnRH8JI3AGCQH2S2gPbI6uAZJtM/JsADbhLD8RZ2A+VefWzLsf5+p4rA1hbvT6kiT8ttdD1x/TWKWpo3WX8Ctz02+aMAVAL1GK7IwZ5YkJbSq2GaRkEgqZkv4gKV6XJQCSbwsYG4A9PAnpnqBU1ef8P905Tx3XFRHCKYobIgqnLyGKTpqyelXAVxwtgkRJtcNVtr2jopSZCeiLoYHO4d5Rvi60IqmykACFI69ImnELODcAO3hRbeB5xC+qsc+vaWe6/cyaHaly+L6VkWfbp3ckdJXLpOuGU34qnTdtNwWn6vLLRRxzMTqGN3EK+tddQ3OqKf5Lw2k0xQEVrrCFB5JxA9IeAHZQfabq40WFf3Xl+Hzh/P33ZREhJw+a+yk7/EGebrludVDvduXLbT++7V2RTYdtsU5NG4HlA2wjYupIzgFkBKmzpEl653WWbyPRHgC2YJ+pepqPfqvql9uoejndLc0MoniKbKez7bGDJz27fZIx2clvpceL1BOkHU9Q17KVaBrRQcpG3xZKMcpUkn7SdAhCQoPTAY5vMzEeADbhZRiSB/ZUreXK8/z2Nr76VxGx0RtD5055kLe1PpRnUZwNmZ8dXdIDlXOYWyJ2RBWpT0VESSATQEBxSHqYmsn3KXiEMOE7T2dnUwAAALoAAAAAAAAAAAAAAwAAAC0MRP0vTVNPT1ROUE9QUlJKUFhOVFFUTUhGUElSUVBTUFJQW09PSkxOT05LTVdPS05TUVKOcSMybgDWYac0Va8v/3x7tHp8JMtjZ0/nQlo3itHXaZ5d8gmbrcv2UEq+A8egdGlk0Ik8Wn9HYgTQEnQkJyE6XX8KRwuFmKRy0jc2JpZzI7NugLYFL2q/QOvMp6r706bb+dmb7jiCOqd5r9mFecrnO1GVD/XZ1hFn16m3p1nezoz6tjeOJTp5krcpV5KOA/132Nc/FB4HW+g+LD6nAYQEjm8zNgYAW/AiArjArCiz1tt9OZbn1/ffPQLXepbxlWtUTXOlpumWXNV++o/05npdZ6cdCX+sHGnnRW2QzhWHYwIUpnLnu96maQXpBS18AIZvI5JvALagOqWpejr4c29LdfnSj19/TnNGX8mtQPl99+UV/+nS15mbqDUSKpUpJe+Svez5leBDmk47bXkC8EqL84oHMdUr/ZQGDWgYJRSWbwvYC4BNeK/hOWC+VY/7ZPMtx+9r9mZL5nXWXYjt7spCVfX5g8wYuW7fzDnPG7/pL4oThrKULRabniSxHEyKgSVYtIyWoGkutE4NQmOC1wUHfQSKcR0oG4AdvKxIPBJmqVrL3pxvU6vv2Yfd3pG6GbKnKcq2i6eUFDYHuI4pE4s49tSTuYRmh2EltgmQV4KJBpTQmZiyzdAnGR4oRy52SgOGcSVR3gCswvlLeaQ6ET9Vr3c5u7OZ9pemq2TdHf/5wj1SWJfkqvqQutQ/drYkGjYN+1iQnJzcMNJg8gKC/BFT6YSoQFy3sXBaSzqBGbMIdJJvC1bOwDS2QpJ7fK66912sGp8rzyrvTa+6NdjtHql7iDnPivLy25bWuznt6NZRaDHikupibqdoCsRjrh7vePCSo4Hono47szgTD+4E6AeSbzNyDgCGhNdEIOQHlKpaRx1vbXvetf2DdTYXc9P4ud2b8gZ61GwJbAPnxJ9SVVXJKrZYwsb2823ki2s7CECLKE0hrzRHaN2k4CjEAhR0D4ZvDbQGwDqc5yZSYRLxU3X53U36Z/Ln/JYERbAhvuYqH+aREIDTF8pM3Oqdp7e2+vmadKVWzFQo6UXTcMgMgNOne21qwXldnih0TbSuruQU2RuOcwtWBgBbsM+nXE93Hl8dLdVTjv88mIZAfc3rXnNq1aedCu/K8d7iFrLg7XQtDMnx9VkvWdtTCLVzfYuXTHRAwUQwcc6ZaiC4IunAk4ApG6UDnm9r5LwVBEMiWX2m6o4eO7v89XH1vzvnRwrjqTxCfst4fJ5Cx5RZ7i/0NLmhxs4cop98hjs9e8BpDnjKR3+tnJlwis6jEKAH/AGKbSOSDwBbcP5adiGrCrNk6qHbjq/WZNn/wQ/rc+6j7vCB0Wn9GT5pvDwHix6vWsna/+MVOK3V2G1iG81Wg1K0KTOmaUosf3hp8Ql0rUMoAZJzM1begAS8GIwKbKk6XzT33/ct2X4t1Ziuuz0bpvks8n+vDYWts97ed3ddDPvb0FsX3b7aHbFkfyAGHQyUAsam1iiaCM2PSGU4S7Ipvc86o4Rf8FfeTzqGcyWSC4AteBGEIAPip+oZvyX2L13fs1Za6LHczdm547HpcMuuZ5YrnG2Abvn31bPllFgVl6ZDDgIk8IDoS+VfLz40ywoN3SndVGDy0gOeb2viXACxx+hMbnfsqF6Ieuy/r7myqPmOYyHe4xGf6NdNfNU9fp2qzobVN58R67E+uhShGuFH27Shnfdjjhg7ud3KmOaCYnKdqUlSTnoq3WHqUweia3vwLAB2UH0+Vfvej9cvz8ZG+qb44/kOsSipx9JHhqWbqj5zin2K4zmn3WTVaMru0u6c9hFGMUcXMZntutkO0ETRaCpLCE7kCpcPjxoUkwCecTswBgB7OPP6YATzhamz337pPXLn77ml5Hb82IFm3GI0nMMw996OZyHX+KHSUAYuz8nJE4hG+sztNbsQoGB60bhpLKfQV/jquesTjejTgBIm5QCaczPSNgA7eFIk0mCWqk/XZP0tlu+2VeoSPe0U45t5cY6rOFU6StZJHMwpk6QvJuM0Y1UxhZ3tH9Orl3SALzpZ9jloAU04CCdwFBRdB4pzHZEPAJtwFkHwjIhkJlNn09/uWTp+T75mKIZ0x3XLaKnRyxpLpi2Rlb1O73VRbvjQ+hk7sMyEgNbpR5m96JEPWtMECj1ASYptA3IOAHZwFs0tTSwxU/WQT+xxTJMvW1ooP61LaC7kSDXpGjEvsGb3/l6H7JuStniE8PMUEBBCAYinB3RBc+/RwfNw5AOac2vkPAHYwdlzoE1AaVGtu192Ze903dNcjdpHJs8NPmVTWZcv/q534hEVAzl0f9q5k51SIoq4+/KHgzHS13QSRRYQgfI8WmqOb75omBBMFJZzC1Y2AFtQfV5Vr/42fz7fOf2o4/pibKa0njL1Xxa/5R1ZMM83fYEMZ+I+ql2JafObldn4ZqCBjwMmvfN9SgdTIKSjA6afpAmOcyMobwBWYKe0MPX6/Ptz4fxNfffs+PfLYzPDysuZ/ZjGpnRexlOV4s/bDGVT1/7qRtYK1ymEdgWHrJ7iu4CNHeEN7kKh3uHgXGsAc+qPRRIAkm1rbA8AtuCpfU4FziQAaNXpZuK/3sxT0ef+USmPVDVp2lqTuJ3JVL4jilVnGOjI6BNc7dZLTeo5W35Vo7EwQQJK0HvRkyggCt6NgdSRwR8Anm8bYm0AhoSziE0iDpSmqn/asvXXdG+6xS/JVuwBT1e9nrYT49/4TDt7uofSgcmEZVnOU3NZTU7XZ3ECOj8JelrS1PuCIALZ0ZVCKD+1nwCSbwMoG4BNOPOWhvwD1Vv1WNbmcK9sOdu2JRNaXrfW4S+6kvlLHO/Vm5xPZPKGBTkJLFVXTtOSveo6skfZR6KTkjJ4HdO9RAsT5XQuJvpE6W5qHp5xCyg3AJvwMiMFVsEsVY9fd2X/Pctry7fUYLxoiz0fxFBfp0Li+ao8I1N3+EqmEonO9FLxucPclacM3DKYsl73qXS6gmEUOQHMTn+6w0wBfmsNtAHAOpzVAYswmA9qrs/2ZpPiS2vWnCN+sDDMmd7xNwZ1vuc+zfNtb8ovxZJYNTDSphNK02weBegE2FnUymnZDrO0wpospiQotWCqUrhiApJtM7EeANZhn1f1+us/Ry6eXasvT1/dfMz0qsqhqrbRWxw/3Hp7ZK4LlWRncdm+bGwqm+ZpFD41/Jdtzy3hbjL6DDSBCdGcbA0HE43+rRX3knEzGAtg9rBvZnKvl0e/8ue4/N/xfPvNU2HWG/Vt9yk2x27nw8JUHRl1Pa3uPqv7U5t44zPnvSVzcKZebJoy7CU4REYDCKwgSPw7Ga2x5DXTZ9CvbRq3DGlNAo5zA+FvANahenxu6h5c4npuOjp93N4Zpgcuy+90q0pTfYF6ygW//yPW8tE07WPprjj7503jkpO6F2hgKvf8jMHkRCYFsMjwPqTzbgoCpfOWbzMxbgC2oDqlqh7v169+/jHv2LnrV9dSUiq9JPkvpNmn6q9zb8O0BTSHmmXzGhF1NlgM3T2nyK9n4gvjorjetGfGa3TahKlNPSZFTnQSmm1rZGwA1uEsxcEXmKVq/e59/65Nu1zyPunF1yVN//HbNv5hH+aSajrbT5tqv6phsKgTGPzAAAC9eXTFkW7CK7yEjmJqhYmJGQCacTOxTwB2cJbhsLhglqrPMvdrrzy2dp8eNDD98PCpRo37sdknK1lhOm2tuZiJ/rlBuUN8wmiYrUPLQgfkALSGVw6hY5rKAzn75CcPknMj4jcAW/Bfe4MmgdJUPd5bd3/v/Vppe1JjjYXizrULURzmqPRzMJIjR6Oa2+w9bYFXN5pSZKPwgwemDhqYo+UViqKgnkdHwWKpNfAamnFrbJ0A7OBZ1qCSmE/V6dbl93tTnPm77UFEoYsz28MwV32urqpPt8P74zZVDvNQrtgi05XCmVZcQNx1/DIOPsClNzkFPDJgVpEdhCb6A6JrG+RcAAwJZxFxQKK6qvX//otm3dflMslt5ZXzcJT113I3XD8nc9ZDJJmTBt8WscdUpMkp5iz2E2SZQE1pZkEQOn2q0cWV11HTyBnSBJJvA7FuANbhpzXsAmaqPn310p7PeW/TmrP6+tzTfL5Vxonpqz3xyqtfcoYxtTKqG+c8Oit7mqChSyB+1Dn6yeKTf1oD2ZQFoJfmH451A9IeADbhrCWrHWA+VR2pWfdfs7XH1LlaeOr5PLUvpih1IYt9NnXlHFki1avERc3tX6WcWmESkxVsCHD5AK9n0BF86CC9AGtT6HgAjnMzGBuAHbw6drAmA0oz1fn909Huke//e+xsD13bx5BT8WoYTPj6nf4mcLPuPiplHzWIo3btRMmYe/oPPydlxKkh9/NQYquI1JGyCJNDy1LTtNRwndMAjm87rJwaUCvCmfbDtAGUpuqcR/ySpZnbP38Ts+DL4cp9INQ5N1T4bmxDxdNHYRA8nlA07CIR0Db4vMEJhQZNG1MhmzvJQ68CE9HUKxKyAJpxG6SdAGzCWdiQUS9Bqaq+2/v+S/bP1mwYyxVfGJFvauHKvd9kdOJJOmTInNVBbpN00361WdTMjdC5Fgcwoj9QQI93gTABaep6B55xM7I+AKxD9flUPY19Y/538/WUt/3v5R08XX20apo7/fT7rG+PzDfTLJJhp/wTR7qbwuZP+9h5FDDQQCef+GFXEB0hafrppskwidnBIJJxAzIeADZhn3FTT4cXD168qFhVPHhdcQuTMBimqirOGA5nv27SOPLWobnV93XcJOE8paxEK/ZwoTEZk5/ogBXTLJrtWx6gFzlx2TqnEQodxdY9lm0LGDcAW1B9lqou+avP+uwVY2fn//c32Kc11uUvX8CT8VOXJ3+BIwz3KraQldq+cqFKUnZe79xmeWBRK0b5xzlNNLPZls1uTuQxTXLSeHAFlm8b4G8AdQHOxjFtQvVUnfV3Xtm3v/2RfTksYUb8uCqdCacd6flLn7+NHHKaFLwRKnyUKCgd52p7zCa0bJq5U4g1tQJoaD6FJn1KBccEUOgUBU9nZ1MABH+7AAAAAAAAAAAAAAQAAABbm7/cAVCGYVet3B0AjOYpzVQ/Cr8u//bgbH59N87ODwblSVpeV5b5Taro6942k9VgvZFYA1WagASPWFc9mFk8j3lTZA3gb1wU49I9KG7VTXjDExjmAA==",
	"boom": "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",
	"win": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAAwH4AAAAAAAAAAAAAAgAAAF7G/QgpJRphXSImHGlkIiNsZRshI4d/eHhtc21vamtqbmpwZ2pmb2poamxfcXRUr4OiPOf9DLBpPvN8Fa/r+bN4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",
	"big": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAAwHwAAAAAAAAAAAAAAgAAAG5TXttIJRliahoaGyIdYlscHBohIWZbGhwcHh8caGobGxsjIXNsaHFvcx0eISN6ICEgJCaMkyUnJ4+OJiaIjSAmKIh/IigpkY4lJyaJJCX6LzjXE28JNnEcj0v3nV9Uz73Dy7Hx9/10ZTPqtkGJaT7TACSt2hY435MvYAEAQtDKl18RduYACEmCogM6icLcXQAcLe6WdFFKF5GAIiiPPeecWL4cAK8J4IheAHgoAABbAwCACgAQQDv4RvoPSe+kWmvf11qrGR0gRp1NGgAAQAUBAABatdFyjAoAYZqm/5YT0MAEBDwAD0hoABIUADaJovxdABzAd3IlyXlBSTEP8zzP85z5GzUAr+oBHtwJAJMA8OhpAIAAQKgKAQAUAupNzBv9a79NITjXVn/zPUOQICCEEQAAqP6GJAEAAPA6AQAAAVaZAOBAAAKwgAWYAAsgABNMgAIgARIUK+8NqRYQAgBXChBDXHikAiq31U16Nz0FDfwqK1ujOiAEPXtAUjxemyBTPdwIVCgeBDoLDCunJ18HhKDrnmAvf/nUq5WjOhONnjy6rugADKuCL+nnrKyEaPg8MjwEuUPh3sWVVEBW4+IqpjqOuL+oACS1mtD9moAgASAEADY1eNRf7h6LPysZKmGElx4CenoDeisAbrbLc/3QcKWSjgecs+dU2Lh6SoIdwJsBAHsNAB5uAADQAJYFAAAAAAAAAQCqPRcT9lVHJY4claonx6i4rtGqFQBAa6Fp1AgAAHDFIwAAAAA4HaCZHAEAAAC3GgA2GmPixr+5wN/1IfVKF4l0nAQwL1kZALwAAHgBgIcDAAAaQBJAAAAAgAAAEDn/Gmp9PwIsgAQFBwAAVmUFAACA0gEAAAAAeOwK7K7zAsjntlq9EJCXywDAAwoAPLP9n7/5PrtUAyrtAAAACAA2m9+3dsT3T11AADS1fU+uJqCmAAAACAAcAeoXrygTN5eZFask0AAss6mnze9fqi5gWQAAgADgqjGnNh51WIcgASwxnxf39M9TLdjQpDoDypBzxeyq+Ds9i447zBJ/lmiwBCwzX5TujIu/lpAzNJXUKFe+h2G4I+oygYF121u33WJjBLqak24VECCw8fhaAy6u5dUU4oE455zzyDnVS/uaggSOsAAIWGAfDQDI0ABgAwAAAKAQALR/RdWV6txl1621rIQYYwTwVYCAUAJSrR35yXEXABoBAABg+GYCrlUDjCgAAFAxAYCEAJaKg2nLd92X95ICfyl/bJoWeaAF3g/9D/i9WcD1CLAALNAXACC5AQAAAFAAgLx1Vs+t85a9781B1ikA3DeDA+sQAQC01HgoAdBTFcx2bV5aNMC/AAAAIKoTAEg8t/MsOX71443lBEAAsKn/zZSP2bQveARAJTyx8xzn9D98WmOZCL7//W2HQRT1XR8J4NmqEQAst/N4pA6cAAgaPACjLT8OkQMsZp3yKEMJIEwAJK/zeOXkTycTOEgABI87nhC4UDhQ5VS7/iBI34wAJLVrJbcOXEFrBEiXkkXbTnLmpjyJOfSFhCC5EK2nACSzzyXu2a9/gcAJgGAwZ5aeJet1PJK6TH+FDRM6ahtw5b895N/ajPiv9O5aBSese8AufnDOeVrymmQBhz4GOgFgXw1AAwAAAEIAQExbarbFM1tD8WTte4xR3QHwrQEAAACARIDhaDDhPQDfXztNsVOAPUUpft+KVgMVACBGMiFALA3wABZqG9T9f7nQn6enr8tbC5bY4IO6npiow6PklzL31WwNXAEQYDsGbgCwww4AAEAIIGw25nnPYVIIXt/+PgJvCiGIiys4cDMAABJeqwBAf783b5JgO7CBnV9TAyOwlQBgHgESQJYLACwFgAA0tSur0n76PwoSJwCC5x8yzVkBv4yuiQpwpgA0sysc+vjVPysITAAEAOu9Vt8TVW0orer+NyYstSt4oT2u8oLACYBg7ObHZ/mmMgS/mz2DpwAcM99D496nfQGZYPjvRuiqTrcZtJrO3YH4WnXJHdJCOogwARQx32OWZ+cnJeQ3uMFTAAAAnH0bqSL3B2KLgJiCy8E3AXp6CwyT8Lqq/6o+TG9n395CEe6BOIHve857JQo2gfcCAOwEANhWwwJgNYAEYIEOAAByAAAUAqCeP7+txe84z3PLcW+tLVcA/CyhACwArOERAAAEWhs5AgAAACB7VACAaFsDAOj+fgj4ZgIqAEx8BxEACxJ+erMMk7hp6m/JanhX3vG0t5DCA8Bn+IgueA3gXQMAehoAHNMJmIDVUCcAsMMCAgCAHQAABQCAHiIyI/5l8EeqXgWgzggAFQHgWgMAAEQBUQBkWgDg7x4AAACYAwAAVALAn4sJQAXs3wbAAwBeWrMllbhp6p/QXOUd7ey6yQPAO0wG9+FVA+8rAKBnAHBMJ6CEY2gCYDWAACAJIAcAQAEAwoYT34FvBtYJtwOA5wIHygBAnQoAANVwDAB4MgDAnrsVAAAAQBIAYBAaCgD7ZwyA70YASF5MM53VUQVk/70NZZNO+nhLSFsnX4M72Qrg3QAAJQDYtg0OWhUCv/k/rr6jshnednBeeE4B4MYIAG4AoJYFAABcfy8CXpvgKzWw9w6uBYDeAICz/y1AAxDA/h0HECfk/CcBAXRgASwsIABMMCGkAIAA/nujUhcCRlX9j8ghiXliECbUblwHd4lqAy8AAGoAcNgPBHbIAQACPP++qeO9SPBbqE/pvwEYUQwsgdUBoIQXgAAAj2ogngA/KsUQdGhwJJcJaLkTgs8V4Hh5GQB4kQC4eILNWVQAYDoE/IsANlAAdnvjpatGsCbK/kfytOFJ0Rf3X8wX8fuSQZf0JdDXjAVg33vADgUACJG2kWf4+hM0b/v//ymEhtIPAeh6GtgFegTA6bWmhBlbYCiBrScw2bSwZPRnLgMw/r4Mngd4r2KbAAYJ+PYA1mByAOxoQEsACw0AElS121C3p3p8fQAIgOCjx5ncumgsmWJI3N4S8HQAZLUrE9KPL7dAHgAEAL2NP7aIAVFCSOTaeMe2S44AVDmbA/XXh0jIRXhO8kDYY8394wMbW0d81+q7SqDj/nEPbEkk4v3bQwKHAqioAQB4buuN5e4AQN0IUK2R9YaAjXnk9xGSW6SSYA1SsBdLCOFKPf0bEa+v9fmJ91tMZ+bngWNfDbwBAJAAgKw3YQeQAgA76N/8z3T+doZoxBiasNazZLoD95rgLIebAMA7VwEu0MXg+Yvjv4w3LqPoDwig6BggW9BPFTPPArAVgFMV4ANAZrFihQjsXmMBAOCpCFTFEqV36dGJACACABgA1LhuW6wbBICy2NZYSJKvAIwGZMM0iV1cOkWAAwQAcAD42zonRtYVAIqz2IdbqreuSoASZD0F0vsfRgdwLAHAc5jNurBGgzOn2wcftP8fDPcDcAhUUxQF/c+iJWLkZ5wNLGaEyDIDP/ZZboFxNznenN6crvzMjxZsUYjxua7eM2RlQHCQAmS1uy0XRAAvGoLCjWKq2IP2sedqGj7yEhp7JLGjG2MZRH2AYEpicQb4BA2VwFWgYQZjjOMFEgBySEJAEkDhFoS9tMG+KkelwswA1jSFB5BDAVrAAQOwNWAqeX2YXL4xRz5MTVveKtkKTgEzborGoDkc3/KqduEqVmles0Y00IdCMwF/8nOA3TngSf6yEvBGgP24CKAKAH32ZQbAAjgPz/PlaQIAVquEzLBbckZFFGuMDbpX68r76/d/rCtMJJMTtcZWAidKgASH/XCsAKABOyxAAEBABuABAACk0vfDVDCxV7+tz+d5XaaylgJ1VQW6ABGAJwCwAV4TAKAKAAAAoGUHIM7rL4DhEPTo43Hw6HEgXw1ugw2bmF/WoTOK8NLxFPBcBczVzDUAHglo/qsA2OcaUIAGqFoAPEF0I+tQ4jKf5qCfXxanbNXBzfTu9Y7TY1s4YHBWIlilZjWVRFRVRyrrUMoxswBEi39DrMJTPWfdU3d16tzom0PYsORNxalEY4dSB2xRA0C7q8cE5P2YQD6oS4CG//Y1pOpLACUAbg0A4Djvr3+PrQpdBVrLFFThzaxhLh41KNWPMp89A/xDBZIugDeCBYAEAKWQANj2Xg3KACDYACQB+nwNhg+khVcSPmKMbwMI1S0sAV8AUPAogAMlAC4ggOOKxpjfai0AAMumN315uX112d15s9hROQRFt90EfJRR75DoOr7Z68XhDBkAr+N+W6esoAWrwP0owHgAAPhxFBoAgKpR1lqEBMdtrSW9PAStqKrZ9j0D/KBAci9wHQDgsN56NZgGgIBjAKAHgKToab45MtchYUuSPOAdwEPvIAoMAMB9VC8UAAAAANBcvN50f3Z0Z6d/Qv+HnHveF+pISGzadwORQL/Y2Rx0kPBLFYYFsZ4PeBzviKdDGwAGYHzwSpBBJQiA11aBAYwBAOD2bgAEACxLcFRi7//+KBMcNoAjGR8VkBZTQHEsnceZHz0sPf9LdCOtH1V8bFNksPOqUswJDhGQh/MleqLTxYk48xbmau3ZnFs+cpgJEkOCaQSaqkQkQU+5E3p9WMjqhOVrO2VU//iXfN+L4PfDYkvgFQAJSAAwja0PQrLBAXB5/MsneW7hb5XPr7lpTZICNLERDCACABcCABHoagqsyUHxloDwL3xUcjJA7O1h7wE2BRbORtUI6IzytrALMI1KmQBA98/7p4AO8AD16AEAYF9BA6aDigAAAF0GlurjCchKmaVBh1t8BqhessEmyKtEQoLDOAUARF8wABCSgg0Ca9CXaQOBeeffM7QF0NPyAEZAEwBARBUigAqAEvAAAPnI0tKpZZuWt62hzsnOe583gwmFNN8OgDKwlScGbPibPgYMd0a81bGblEQCjGeYYewDgH4eyYUBgDPQ/VQFAOASCtAvqwAAFAkAXDeqAvXXKW8bAAIKV8k+JRHalWFxF8lU36F+Hw3VVxBMVRV6/ee6jECOS/UO3aX8+qALSf2eIm/nWR6C+c+cp4jmnvBVA2xTEsDP748yIHd0A059rRHbq3giOEPOp8GIvM6GF+WMzxDThbZBQwWaauQ4gkMmGRWdDB+FczoDFCVb0wFciQXgIgAB8D4GAG4NcQwABaCQBAArhcrGQsiR9cY9Pg2g2Q7kgpsBgMoAhLY5AAAOgPs2AQAgRitAXFba9Nu1nYHpzZJk0brczXenhCH4KOM42UR6TDTPT+1aagAQLgf7ZAqggH8BwAXBA9cBgMZ4CQAAdlq0ASSQRtYpI6Y+CKZg+Xhd10V/aDzKT5K/JQruBX0FAoBB+hgAeEAgNiikAFSV5nX3bI14CtswykbY2g7gjaVgLdwAAABQArgfXX1XJyyEvyIf5we+PPJLro/B+2SiP6dYw55vlLYvuOA2YAD0XAnuAcAEAOR9AWcAaJ4GAFRFdNr9qrIauABnyvH+WSxnoCFCO296LsXA85MW7UtojAVUU5ojzp8/zplIHPmQjzDKidNnzD3rCofo07uqIP9O7Pa0txSP3H8PZFE9AKrf7zIJ+d1YEFDRgHOk2Fq0S79MudCifAqAURyeQohUjBVwvRRaqgxIyRJaiNRLq07UIkU+A3ySdLCA66ABmMgx6ADI7QgAnQBwAHEMdgAAUC7GNuY4VozvaO05AJjmUHCHZQAA3PsUHMABAHCP9QIAbXsBAgCx/W3d+XGR6b5dBddyFB53zAFTcrbGYE0G/DsarsGimKomJn20QY/BEUjoCXi9q0iAIczvBGATqZ/vTQDGAUAHVgrMAEYgEEXklNYkFT1eD1H9kz9vxcUX8cQEHWwAV4lFA4fpGABwtlIA9ADEgICAHEDptv45ezZPqMl7BB9UeQAYegBW4B0AAOp7AwUICwAAvN8OfXw0FwyI5CnBRgIuWSSwubeDm6AVPXi+DWAjjIlKEFAn8Ahsgj8+JYIzgLlEhvryCAECfwzwp/6+AlQ/DAM7fhQgx5Ep8TepZ8+cFT44exp0RpgvTeUXTCoJL5sFkwNsVRj7Mz8uAMe8wIyMneawSfFynkXHYxrUtwVQ+f5Qst4d/pQXMB9MU6oMP9/ONeCYD3UC1ADgPVu4yQDNswEA2uDAtV7TR5Z8rFS+BXq6tEjA3tygU5cqy9RfZ3scP1y5vvnHcRHXwygLuqABh2nfD3AoxGrQAAA4gJIp//7I/dN3fjrF+xjwN4AX8GgHAAB5/4pS0mOgf17dgkCkiTkQYF9zySFnLENjjyY9A3W3o/UbT5A0KKfdqgFgA67xkQkssM+jTjQAEPMTGE9AAcD28Hw9mAIAT2dnUwAAwPsAAAAAAAAAAAAAAwAAAO6l4QsziigpkowfIiWZjiIlKJGPJCeSkSAlKZePHiUokJUkJCaZkSYnJ42Ojo+FjImLh4eGh4iN9rkMCIiXQbbqWpc6V4hXE/vxehz19V/aiXw/+H9xT9MJ4tUAAAkAjrAAMA1YAIDXgAo5BCQBsOdMTf17KfdoEkRLSwBCRoFTYE0A2KEpQASWQlUXmgICBgBAAJCguwTmGvDmcWExDYDrtaT5KILzI+MC3DI0uArdgQHwn+r8OAASGvATQAHorwEATE0UD/SjtwQcJiCjfZ7rVceFEEJ1PTPidC+m6a8FMF/N6vpF/V7NFURZlBMv5E2YYXNmDUihDOOlW4fUhjoR9RX8ZeeeLpmDjb6AMIbtPhICmvokAeZ4MvjQt8W1E6mlnQSv6puv3+in+W0C8K7RAJAWAPsOn/oYAHgBqwGAAAEBOTRjju+xT0+2cW9IAEaP8AIMANC/LQFAgQAAAFWtHQGALgAQ4VghybeyzUFAASrmEmgBfkvdqKKBejj7t1OCbjbYV5rK2/CA0PmtaVq4kXaA1GB/zDJ2ALeMAIwDJsCGIwC2mrQJz2rSYJVUl/cL5eNHX9LxgfnBx1YXJYsFXDMWEoy9FAAncehN2CGEnBC+9Xx5S53/Of7n/d/3pLoDMEMJnAIMBQAAALFNwedx34AT5knDetv4U64rI6vMv3YN9HVOuAdErT+pHDVAB/BY0CTYZ1aZoOaAEgBAlOYEAFU6ADFNwL6WBUAlzgBvBExFrJT36bcXC4ACoewGj4lqk7Ib8SNr8RluNni9JABUU5RT+5PJEhSC7dlaCoXictrPuuu3Dvap+5P57ziMwykBVE+URWe8XwqUKgRAySPZZp1q3kqIPOt3mobj6UEMUpYE/YsoZ1ratJFjCqOyS7amXEKiCE6P16OetxpPtzoqSjbpAN4MaMAmAJj2AykFALxgh0PBMQAWADxPnFGPcI8t14ib1drzHicAK8YGQ+F2AIpDLYAXoAAAAKD7AQAA8TUCJubgbhT6A40MMTwHaatzAMKqD7t9oTkusSCzYiCT/HokwGAYwibeS2BtE9gAgNsSkFikPvvPNIETfHwHADYqtEnMcQMWF1p1YuCxV2z5erL8vC+Cn9a8kg7g1WgALAAwxpEFAIQFABiww6EQQuFG11Tv994zS5y/sB0hrAnAf1GYDjEDUBxhKEAEAvUoVAYQAQAAABVIJhzYdhxEsutKtV/s84i3DYZrAlkKDQKNHwyP+8BdgwFqgPcB+IJIJCMJzOC2aQC4rWMBEgBMO6oWfeAYoSrAaKjt5oV3t5eefNaUhgNoY7xJCcY8rkYDVFN6wP3LE7VEKZL9ZB9yNaB9cTwXpd55+8VYxjYRKgMoTFuYcTxPTB7pT6vPEvkrwA04QIHTs7GHaqnbDuVRcBwAxa0U2GXTaPpxEACa2bRUkiLPVC9XlDrT5LU88+P16ec5Puhbn+LnYAebwFUDJDj0wVNgTANADgFrDgAAQMAOVPhGuyP/6Yi7y6j2KewKEIiuOgVKAIAYY7ZrCAhAbwIAAGB60UPAFVNyKgVkXwFDiU6kHdpqxsLmwrUhKKgcfQYB2b8GzhabwKYyAWcg/nVaA28aCcCeDjg/3wIAVopEBEGTuRFdXqFL3VrpZuofW6Hy9Ymf+ytbVrQNtgauGQsNRh88BTYAIIeYABR26J3e8qHzeZ/3PLdP1iHUHwTYvQwcCvcCAODte+sPCKD/bRagE4Onys877ciquSi0prWr7wLzT8fCzzwVkRD+TOgiVAFHqU8YHA+u1xM10I5KVAH8q1CqAQDY8HyWAABMSZrTTlRpOoBjHnja9W8os8/xr9MOBtYd2JY1Q9Z0BTx/1ABMUypGnI+VFQLAgwVyE0cmQLnmOHyIWj3XX41F9YS4cnu4e6jrMAI6muQUjulJ8RLrlToTa7Y9oPi4p/ui/3iqK1JWFjTuA1wLWIAcBvwUmAHADknBamAAgMJu1U10l7ht5/E8n8grXnsD6D6bcIEVAVAAbYYOAACgOSoK0KfJEHAHj4IhTi6MSU98xKUgyyE0gI6EF1Uad4vEhX9B9DnCBZkA+3E0AWjiZwCwH0UasD8HAOYgAacDABZqtHiCW1Lo5VwltzYW4TF+7F3VH3yZSpPBH9DJvcCpBixwmNalABLYGpIQ4BhsA4D291/HHZucM/1nSObi0tTv3nuv4gYHdSAIAAAQRBUgAtTKSRABeK9UJ8m1nwEGCfR/iwzoEOkn1RtM6ISX0ZGwtkyCfrSv2QK0FwD8n67TAmgCyGNK4AHY6sWgAA9cAwBkQwzYflVMCoS8sICMkH+JDqAGlGTQupmKBxi1cFSvBDxJFRX2/E0mcDnyc/9PGrs3phvfo46db4digjcWxiOpobB7BQA0U6zmXhgsMg5iIa8AldLKXaCI0Ql/KiicEQlmNhhmRDLp5CfMfnsgAHqqVADlWFQVrbq0FyVpePzoinv7y0+1fIpvksYrwV6NBeAINQCMPgUiARpOhB0KCwBwwOP7tLTcTglU0Bh5W9tWVGC70WPcgegAQLNAA1wpBVprcsaoKAAAANBam/24mgMWV/adoDvAR006lcfoDa/+4P6EFeCLAPfNpEHCEYDogAYAuD8B4CMC/Ciww1D87zQFAHbCAwD2ebQ4xp0lRedDtpUD4zPAdYlkGzgiLQDIgewbLABADIjVLACAnKCvLLMpY4Exdb+91xcE942obABsgAMAAAANSg8HAABy7p9q+XxIiCHQfO6QxJXdnZdkHhXgguw1JtV8RbE3/QBQyE5M8JSb+EsbYNsBNi99FQAOnQ78HDIBwKgFEgEyxgcTwBohLADwaVw/rAB7fZaREMBhxXCmFrzIq/84qvIA6y2xhEZsAkRTDAP69X4ZgNkkafao4l7PmuQV/KI8e5dJ2Lfs0n9/MmtoZhZMUwy153tdglJeLHBq28r4xEEUpE1/q25EV/Kwufu3YtL9HItdeJ4AeqokCcZutsg6ktRD6VDJks4ARSVKugTeAgSgAcAY2w4L2BoAYpdAAYRQCImWclQTY/8AyOG2RgMeC0A9xrEALgAA1bYzx6iAAol09XezNf7Qckv41tb0G7kTP9ZIooPvQStBpcYWtAuQi3T/ROcYoPvS0gSAfcUmagA4AQDdz6FwP0mOBw2gAeA+8Qv0C6AAFvpTeSoA9G0iLUKpQxcVFAIUThoA4DUaAAIAC06OASBwCiwAAikcECgUfS77AUNzPCGRQInCLxAmAKxHNgV4gd0AUBHK5ZkKANVbAACI9C7t2rh+YHDH3h1p7HthlPlmOBGaBjgwuT81oK5CslsdqHmqE2zRaR5hiQVerAe4wJTwPwgswIEBnEcHgELC4AHAm2I7FABMO6pO7denAbICruPLN3au+ssJv1PwkW/9iGDjbdYw75URhwlMUQyKvVVnABjz9dT2ouWUJnz2UdUwaA069qP3mFRkZwRyvHFcTZT15/tPZ3AIUOIMXzC5ucblsiiinh/dSfR7YT9mUkrvZdGiBFqq5AjNkZtQdXJcU1+44CIs6jLAGeBvUKIAjigAwCClBQCAwAKAGkISuBrYBIBihdBuboObqCYxziRAKRrlAagAvPQGIIAAAAC8rVVbAFC0LQMAENtvtOTh32YXdswdNp8kN78Mw/AVZ4UA55h1zvhi7Hbnj9o6nbKvN9tFyZGP0Oeq79iLAfeLmYVqAJCAHjBVHgKYACAnABba4zgsADTbzCq7Yu/iDMer5NN1Fdc+/uv8hE/wrkCiAI4oNAAOtbQAADQsAMgAApIQQqEevrV++42+qnL1lENoWes1AQgfseQCUECA4OAXAAAA9O4CHnOgP/DtZD4A9t3AKYD+UySSNURY9ddQvCUK7NXq4XGrdUKyCPaugwAqBwNgTuB7RYACMAAAaqglJgBUOSqUdP+gjsQhNHIUuqjxotT1iguZFRY2r6+dWf2zdfK7FHWRDExTdAXdVzbIC5tEMtvxvViKWls1yvAQoZN43PQwNTw5l0WYh5obAWRXotv9mqpIyOcAqEvyAMBp7DjKK75ONwD3/UXrNDEW240vC3liATqqVAjPMWOmhgWP5ELZMsKefY5z6Zt/7G9yOrmoYBMl6GvRABzWJe0x0AkAATsUDmhHbyOuvS9Tfp7M7wmZulYBLqrwG9h6AQCARAcA9P/tNbDH7HRKOwrE+AnwiQb1cF36KyzQ7MFNfum6B/OWY1MwPVUCoFIADitBGX3gVBwBLMYB3wMAFkACsB/jAB56tO3IPzPrlaqYXy6YGtXA+tiCfur2gN+xzWsAr8ZCAkoLgMMoBRbAgawGGgAE7AqALaz+aJV/gfsX1EOVVQBrdgUH3ACAbiwAXKBPAPT/AAAAcLUKANAT6Kq/AbxfpxMTHT9Gpom02Dr6mmStxCbEH+B5LmAD0PxJAPMkwf52LRBAPy8ANACQqAJuqwDeqVMzlG8O7mVRU+9gKlbMowtpirU4JRt8DbBHNgBAKRYA9kPDj4EGAAG5RCD0SlrxladRQ5xCaiUANsg8CvACEgHdYSm4NxSAGLUAgPpogXNJ1yAO44AswuMs0QlSnm5i3wMdWyPg3eC+igB4IvsG96NAtQAwBz4DQA9GJb6cBIwCwA+SPwVgrjJuAYAzfjkLLMpdSfiQhbi6jFck9LhX7ITIxl2yeAXYI1sDgMO6FLgB7PDNdgjuZ+XwSEySWb5USqgPAdjYrkQFCArYABDfCACQv6McKAHeM5AjgAuHSNTFXjw2sDCrUILrxJ1OWPIf0M+d6ANQOyZg4AHse0KdwO7jfAMAE7BoJkolMAEOAeCX078VXHPJMQoAHAFeKQtVypkmeck6XCpf3o8usYbEp9hgC+C6sQDs+wQnG7Yt0KePdSuGB/wLXYIF2QUg9j/AplAFgP6vSGjURfYQ9DyArxshmp/DcyHQEOYEggmcflSiQgn6TgESOAW3AJ4AqFxgRfU8w9Y/2gKADmi2I4Ur+JMECsAnAPYysFGwzoEOAJwOfkmzLc3ZrfAIWRc7P6EXquJjS2nSS423QNAVwHuhAaDUAChFzwCYxkYgh1QHFOhLzWs46gW8Xw0TbglAaStoQDkAEPQqAAoxALUaACWi1sGeXoGPGhYpoQeQrBI9MII7dasmDWD/BtwMiVcFji4KLGo0vLR/oA1n1RqXHRQ0wJ46ANh6ViXALwMYDAB+GSMsxjm5dKVFl3uXn6VKj1eNCrfEc9K4F7gaCQAsmABAnXY3202A/27SuPEK9YhoFdQHwKZJ4RNgAAC4BQFAxXh/2zXhlEzjhrkdDB+DnkmHjgePh5sgJLeL/j6jAezYIQB3c7LA8AmgZgJDlgAA9wFoDE7Hc3JQAKoA4Eag9xAAt4NDAwDuAV7J4lSStSxepaqBO5qaWHmoEC6swJ2t0QkcSmEGQI8+nAICgLSbwONh7sWUUni2cu0QswK+gN8IDhS4AlBVAgD0/wcHSc/A/r6R0MjalKgjq59OLk5D2WndBNI3uaZqgfsyTALjAB4pANCmxhMU8N8JfBW2+07Ca6VAHWBbB4A7GJDFEQDmTUEDADpeySJ4KDgxx6t86mVXeC1Tknjc03JvtYEM0YkauBoAKIUaAGtueJO2BZ7dxzJMnQJ/PG1vijwAnE2BHSADAAwHBArKXb/bgBrXgqlggX4HApY5D+hSoY8cz/+XOwiPqwZTQh8zkKcF0HfhXlj8LQA4J6DmRJuRNw8ROsDFAUDymBSBO6EBAPc+uYIqR585HuXhinTaCZfHPeMZBy8LegZ7OIIFwJgIvIWdDAE937w2fhEF05e8OzQHYAfeAgeIUVv9f3hjE9j7QsAZbtFlsGYoH6MQ+Lac9N2GS076A3qkAIDTG9AnBGgXBeBVbSsk3C8cGXCKAvygDHur82MCgEHWAaDUxDogAX4ZwBAAcAseuYI8oPdRuMZlrZ0LUBcv8FBVmCIM1MkGSuAaAMChwgIWwARviK0VsEJSQ9bdwYamK8DcFMBoASi0DIACoAIA4DT5BzK4CbYikDXg5tfUIKfaGvBBzryCcYl/VMK2RABMBwAqzwDcBEYTaOeYBnBfozvDpAyAAvC0AGBeOGwH/vYATAA4Az6JAgjRZobHrHLmMu7iYR6v0auQnpGaglcNXAcAmHZ4wzdbIqD9rmfDyFl44tH6BX8B2Ost2BRKAKCiKWGx6eCRswF/b4Ges+egqyFguQcLqw2fr0IRfJ8BMGE6PGDwhwCxI0XclxIM328iYAGGAOf74sY44SbHUgCOEwA/5mYHALupgwIADz6ZYgDSzig8Wq9X3Vb55YsUHq8JZS9utAYbwNUAQCkkAJo2LEAANCShKhC+Su9fn16HLb3m/ahtCODFEeEUCAAAiFUA6AEHgHIEloL4dteJDVzD2+IeHvmoRJA7+Et47OD5J9EdGvAmTILDMcB64K8EAOcRC8nWgXkS4B8AXMsdrAEXr2ECAA8+eRII0b4BLy9X5DKiciYeXbG1oS3esNgADkdQAmA0T9vUThDA07a/4PpbVNVrNMCuAtQJeIACnOba94L30g08/voJAoo8isCQCasqPSijaxxkg/xYqaSfCrfX0DCPsgGMA2ffBCADj7C0dnvpeAKAgSPgZ9B4JH0F778tMAiAYQBQ405IBOD5OCMAcAZPZ2dTAAQDNwEAAAAAAAAAAAAEAAAAUqhJxQ9/f4B7gXd8f316kHFxdWU+ucJA0p4MD1HoehfdenncKxRonJLFBogr0ACMemjS6ibgYXtk8rYQKR+XSuCHAFgWMAASAL4PvQEDsP/lHgQ+nXCDoRq3bR6o4oChGkgw81kNe+oFsF6W8fDDwKm7DvBtgvY6652GIwBnwFdQNbGVoAEsABgF2yUAnCswCgA8XtlizFBrkB7QVQ/GBs8Aj66UZmHxSckGAjjSAMARJADGQbJBtAMK6HO+e+a3s7FuQFnQHgEcvHABiAIARIUScBStD4OjgQJAhYCdZ3DHkgbN2nZy04BOELwrBFxLAMzBMwBbAejAvwotgB8TAKAH43ryXgoUgAcAF8EEAAmYAH6ZYlTS7oSHnry4zDsbKT623KG1xk8DgQSuwIEAkIUAQB8GfIOA3R0K9HN/qpPDp3jIaGsCFwArBbUrYAEA3AEBkML3owRc0c2LcOYBd+LdDtzTj26BAGk/DwJiATDVWcMQqgACgEcutwHwHAEAzGDYg0cNAB0AnAEHAcC/NCYAPlli1FAnCQ9R7V4ueDVsicerVjheEnNBYxM4TGNv+AYBtSEA9Imys6oJxBK9BvquQLXTpfi16Qk4jdgCbNJrTDyOwXw/G+zOmx5jAUy6DUEDelnafqSZOAloNsokmB2IBkCxZt8A7SAAgN5YHeca8ABgEKxDAwydDsAtPmlyDNNaCi+9K3PRUbg8VNErXQt81TrYGuw+jQnuBt+cBL7cEoY/FtRoj5aF9gKw5Sc7w1HwUdEeSTaNgS8Ebr4N2LqXMYGDeXe4DStT/iTsRzkBfD2nAvAZAArg7CvA+hwrIpGABHJIiEAZ9L4rAdAAZQKAiwV3qgPAIxMoAMACPnkS0tCbEV6qWLl8Dj3Fxz2txCxxsnWgAH0YBH5wI1AHBBCAvugSBDI9IXCtACzfUUiuI8Bp8AaJndTH+l249b88tqDSPUfN+gUPwMhJGfbHCA3A/o2AAEgfAcAEbrsa4D2yAMACFu2yDW4D6A0Aahh3QK8EwAM+ifJaUkW4PNQuuzxQlLAZ9XFfbKMW6MzoAgWYx95Tk41ACYEAusfGkKE/sIWhqgIiAMc5+fbwk8TuEFadDLclsEMm7F1J1k8Yh0I6nRZ9HFas6qMK9icAvBYFflBABz4HVYB9NwDgAbOCietiVgBjTgDcfRofQHN2dGABHqnyLlIydZes7y8XnMoUp9SHqgqUEqwuECCuxAJQigWA7s0NAnYJBPC7jyB85gBOeeVFWE2AmnoAUoABAMABAQilrt+9Exab2sedwRqLBJmLYRvXlfg8Qh0A74CtYe9rgLsAFwtDwH4kAKBXGdQE9QEAFADodzSGgP6FDwBwBh6pcrFQhu4li2vvwbA3xT1eo2dpGqyTXdABeoIsBADoaNIEKoEAbtBEq9OKQDRZ+i9UB+ABBACALuG/fY4SsPeZirDY5h2eC+Cz+Bf88X17dCCp0k/KrR8gKXhDQN0osIfAdgc1cJ+uAsACNoG2azBeCXQAcIhRwNv3Gg0A/qhqzhFybF4WS/dLlil1SKiPra5UG2ZQZy8dwKlEQoDDBgtYABLIISCHEAJ4ntpqutA6DD+D7+ATwKsWYACfAABQKACAqqaYJO9Il4GsAuw9oHcAWw0ThPLX+InYlh3XocB9AX4MoFtTwXqnoRQwAP4lAUBgAv22gQT+iKJphh4dvbS8tN7iSaWHc4Jjde7dwxg04FggACDZ0c3NBPy2zc4v1Hq/I9zRjuOtNX+JJTFKAVOh/wqgNqk0amz8Y3NM9Ka2r1EmYK+GdYAMZkjNI3hMPID7MGVORLOcbdwhD+YYoD0CYAEBSIZo2I8FAAIoTBZdS7BXotmdJdHnKb1dJ6YWzd4FDolmtwPeeDKl8XU5XRah+/AQbOFJAzy6kI5Q4y027kUA22HAAhqAwg4BOSAAuMF/9tEZgoc79TshZhzQBoBYAID+Fp4RQ8Ib9iF5F8DWNeD7DSAMs59RwwFrEtbGg6g8ozCK3wLoAAYP6BIABgM3OcADvtAgAN5o8rHzthTohL53ebaosYE8et7ulGaEl04EcDUWgDHgEtghCQVwAHh79t/U4dKE3jfLVJaAgpQBdgFXB3A9jgdYNO0FXsBcctj0MxZA1oJdO3zIEOARABhlXGGkAc4AxgDMBwBg3wWAdtcqwBAAngEA3ngq48QtZEOVu4frs1pMkkdPmpbO1skQ2SW9wDsAAAcATBVOSENADoQC79NOjLLqUDfFXgfUjgrgFjAKKgBQwg4ACirax92Efl4aWm+4VQiUeMCJZ/N5WFUHAJhMuCMDXAxg1Q+bUxmM1wJQA4/kAFCgBiYA3lg6riO3TpDJvIVclCRHeoyR9AAORYUr5AAKAPDptEP9/zIAwNn54ezVquF8Onu1Sg8D0xSgX1YBQ9rJeRPwAF40D5ihg/SfSh5pigF4Ujjnhw+4+TIWAGAMMAqYABrWPkc4VwE=",
	"jackpot": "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SimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAAQH8AAAAAAAAAAAAAAgAAAHyVVD44JBlfGRoZGRsjHHYdHhoeHSAdaRsbGxscJiJwe2R1aGxvdXJ7gnx5f3t2cnJ9dHhzHyEhInN3c3o8q5kDPPsOsOGX7XFI93pPhXn+WqyNZzOerenK5nRlM/hbqQAkM99UJX/+d7UAkgYAAAgADm4YQBbQ+4MA8ukS/sa/vcD5+OXCq5WpcRKwr/m1O88kwMsAABQA4BReAIADAAUAAAgA1I3RxNem43/bHQBALisiAgAAYgAQAABEUu8AAKxappIkIYkxy7ItKzzxYOfQEhBfAADQkQAUsVrLXAcAQADg08G3bz8PGsg8pbYjqYACHLE5z1gHAABAAOBTCByOvpYssbkXYq8XIAAcsTkvWQcAAEAAYFWgfdA4mUJwkGZ9XyAB/K6a12QdAAAAAIAGGDhfsq6QyMt6hzh9BRSv2ghYE5YgAQAAgs4CtGJKuZbr1iSmKoOQABytWd7+iX+IgGDKZXqfG4/U09z1fxQcJuPp9Hzpopx+J50GHLNrUDt//PwDAAQOWgAAAcBwKUnikwsCdQGAB3IJy8aVbzyfc2WPj+NnGu2bOOlOgu7ujw+ju7sBXAvoAKVgJwDALwAgAAAAACFgva/Ud8Ocer91YiUAezUB8PsUAK3aY3aP9OQ4AAAATUaN2zGef7ejVm/btu3U5v4Jm0BVaCb+QQDM4exwbAEwUswEAOAJwAMsr/MY0v23S8xwUCdA8I4098OvYwAQ4fug3eukACSv85xx+v+YQsJBnQDB9z1HO+Q6BoB5r/QBjUJVAhQxnyD89vOHJeAEQPDMl3b2cgURifb3BAgB9KyrHFGHsgYQZATYFQDTN8Obu2Uulh2nHWDqhtEkFLHU118HDmoAQWsCUAGg1//HawkhxvN7iArwSAEcLd8q7V5/BIKJ8LxzhfATrY8MkJlGK3Yj3RtpyWkhLRy1azKds1/vEjjYiQAAwf2aQWjuA3zC/LRW4swEUmrLLKM/YAvd3Zv69IlmAoYe7PHasyL8V9LYEjjSMwDkvq8GdAJgBwAAAIUA6jmm2UdMMrvBaqyvajuzRlX1u3ovBRTQBADxzQIAOQXd3d/fCwGg39NCMwSAuFvMBO4IAIDMo4UAfAEIHLOrU7ny9YMJHAQBAIIVdWFzlUO58DkPBWECHLVnvvDx73/XBE4ABACX+JXk8rFxMtgM/QkPFLFr0Ln33xMVwIkAYK3KmFYvcRXaDnspKMwEFLNr0Lj3a12QOAEQ3JYZ6Ki/7faXR4QdBUsH9K7POsEXOEHIFFC0vPk8atMOMBB3FvQnD8dELAQv34+mT98/mdBAXQuyZhZjfEuNivt3XJ31NIfMZ+6gcEw7vekADC/fQ5fj0+cpkN9gLmASAAAAxzE+S/m9AhIn0EXgZuY5Afo5C2bqF1SpZ89D9LK9NNVKPdBjjDE5xhhTplnsAN4ASEAJALbVMAcAsMMCGwAA7AAAKAQANYf9kzGPebb9+8RSjRwjUEcAAAQAalf3GB0AIsCYQQEAoCixAADwdBRQPSRoOkAPz0UQsMDfBAB8AjT+WcuP1S9AI3ONak2+P4slRN6Des465g68YfEGONEBbINjJKDhGF4AOAbYBAaAHACFgPrXP3rv2xPfKKaFek95kwTpgN8CAH8BgIUCsL3SEaBajzEAAABFqF0B8G/uPuemAF8aQAAeYN3P7UYF9zVnwCM5SMAD4BMFABKemuNP4xtEJxt991N+zhhwNJ288KoOvAeAAJQA4BgJSFgNJxcA7DuAHAAABY8KtVN1BwC8DgAFAHQAAAAWrKQAxAIAahIGAABE583wfToux+0fDADAxWoAQF+sgXdXBp9HCOABXnqzxyr4AhM/fdN7+9x1PLLe3oxsTc2qUQFczwDAvm8HsClUCNy0P9exrWe8t8Wzb+tNhkcFAFYBgF4AXI9BRuL6DSyIUoLNV8+AU7legBf2twDAVLiivt4bJADAfhQA+udoAPRnJQAAy4MAABoPPAAIBQACXnrj9iJ4g9Lf7li6d/lZMg+gBspAlUFPA28AAAQAFIcjDgDY4AB2AAAUAqB8860cgk8sQabxcgGA4ABQGQDKFAUAIBGxBgAAYNAAFwPAaxIAfg7PDQDoHMBBJQDUA7I6APB3AQBCAAk+auMX5xt4Q/caXPnPPV0gSZU+6I25Bfbo6IJ7gXcAAAIAcuo+ANgBAFAIwOvx7M/8zy9v/9tyfIS+A4AUuCiQAMAtgIsCsIcWPCammKAEwP3eq3lQBcfJsHUcWAUA8DED7J8CALnPCQAQQAJeakNHFXxAiN+9BJ/dcZc8F8akPiATUOccHw93AtdAA3DY+wBWowEAAACFAJBmzRs+zau1YSQThfoBoCzwC3gDANylAADA4zK4CNxNCoB8ngGOBgCm98f5ADBL4KcSfs9mAAD0UxFg+jsWAQCxIAAeWhtYJr9AOpo16Zavx9PTVfogxomxkRix7vRIAofR2/EmAADdFAIKAex3jvnU0dMd+zGDVtOJ5JJYaGgoABEAd/EBRey4nsER4EyLKUMzDEPAt4XvtoB6+PNBcQIaJODMSSWYAFssAcAEHgAelEUCQOfhAQV+esvcFsEb5PrsfojdU3N9UB9gVgfMQZcmI4FTiQZgHAsA4LgBAAfoaiwAAACgEED3EOKef5UZqvSIa8TbEyDAAhpQEagDA1GkAACyAoAWAAGpIQAAgERS/Gixf63JKSERnCoASD4aAIB+jABkB4CVoAD+Scut1Q9oRwct/7NXpEQ8DCc6beCpW5cWEtMECwkAsAAyALitUCGotj7bn7mG/J7vydxc6utaT29AVRkAAACAEjdEBXjdW0GCX2zCHi5or2vcUUR/qzoBXFxr0PjCfACYA8jr04WjgA7wOQLARA0aAFBICxPAuJcBAB0eOstdk1+QXcyFXW8rEoIHjXlOaBkqXWMHIDGAGgBZeAGgFAEAcDiThgoVQK67OQ+x94bNm43E2aGaAghAFQAoUF8BAADeAAAAaAs2FkYW3k7uiTHeTFK9QAAdmOd3ZWXsnDoAbAB8AEw2/9IBuwA0/vO+tJF2C6ABIEADWJiABoAHfnpTt943qEaO6vh06Z35SIH5AWcPjYyXLWWwgQcNIAAWcAGQUHoHAAALQC8gqwGwAEkoAFAIwJVqKw6dZ+Z8aUSVKXgCMEjbBFAACwCsBgCFuwJQTynw/K4CAAAAAGBpAgAAQImNCkzlBHAIGDtCYgI0AF8BACMBwATQAJ6K407jG6SzIxv54Q0FBsoDO89z0uHZc77SQuCCNwB5gNUJAMAC0JMAYjUAtgEZAMBCAYAAAP3PtYenmSen3M7GVqa3/r4AFtABRMAbv3QUAAAAAO3zUQABAKCqAQAAAFAG4DVAjUTwfkjo+qkBGDIMChbAySACEAAearMuzAd0V7Nb7LztGfkEEHqAPXEOIut80dgSpyASwAVAACxpAQAWwCYACwCwqwEgAAEFEAKIMcaSMG9f4+qfFD1clFpJAQGSgRKADUWBDi0JUM4hAAAAANA2LwAAAADARQAA4BkCIvXnGfnNwQIYMjqh4wEKgLslAHgoCBQA/ikbWIo/IAfp+OmGMds9Ye9DXZtndZhpt627g22cggHAAV4KIBPAoZCEqlK/tdcEd7veo2/Gtfi+u6TqAZjgBEAAfQEAWpgARFSmYXFbTt9fK8H+PgOsXoD3sSoA1PuDgYAjABAA369gawCAfCRAApDABArA1AHBA4Ds/jnLnNUPaEcTzxoMzBR7H8jeNRpMFgpzIHAKXgD6FNhAwpEAAA69GgACkAQAQCGgnhbDr0beVwdnGPZRlkXLCGCADXCAW4DCOmGfqvCIbA4AACoIAIADCH7aTmefRLgeBAnA4RgAAODOI1lPXQAEJgDgCcUDJv4ZG1pmwQ/I/mNoSzSVFFDAPbJjVm/Wts1eO6+DhsNhGg05pFAIFe5jrNurwnc2M7gpJsyE+wEO2afk+DgwAboE5uyQ9BH2UkD+rAagPTJ0yecC4NCBd7IlfkmzsQAkegpWTQDfDACgYGpMADghARMACr4Zy26rbzCFZr/1NTqngjAE3ANODjEvPOcrNCSuADRwmHZhJ5ADKBQCtMb5HvudNqymT9nGITkaIgoC4MD9ALeAvh94PYFDtgDwn2kkACYiwOPgvAEAZwDAayvwlCNxJ4CFnwG4joYFAP9JAJgAmA8KAL4ZCyfmD1QXFJ1tPHKM9pGxvR0Zc9Pq3MKKneFBQgIAwJjITqCQqoo3Oc/hdu9x++7+5YAblHOFExW1UEYgToVygFBaOwCYwDc1nufmpngAoMMOovJVpoENAPBIwvhMAXj+Fh8RK+ED4C+VAA+ADuhmPA0wgXKBXXgsBQA6XkpTn8LPoM4sQ4y3lYKxOWq3rhB8Co5AAtjDBCsBAJCBDQCgkIRQfaKHQnLkQxQAAAYAjCkAgJkAAGAFAADQdT+eih8HfZYK+JJcL4VY4AgNO9BP5YsAOtgWXbGYAYBKYMEHAMD3BDABEwAdHqAQFMAEQAf+OcvctfchMKjeyMIPInfoOTKSjLuABQf4IKcA2ATcVoUu1qaNW1eNTdHX8mIPdBH8AgBQYZYoRThhq2GGaxVFcB0p3E0n8WwC+nqvgwlM2YB7oXpwnwznZdxDB0BCTmcH99cZGWgAwFYCBABM4GEBAUC+sIAAgAUWOgtexvtgSSzE8SVRVHwAoe46gq1/XksNPcF72+EQqgLQde72kVtnHOmaJ6iL/rarxsa/8FHDPLwrOYH3cXQXdE1iDsC+z1aA8Y4naMOlHQCISvQAgPqSRxPOBoAF9PedAYD7ACQADQALWGBBWAkATAgL7K5z6km3+Ysl5IOEBhAASDmKvY9AqQuoGqA83ndRAvQy38/Uv5APAgQgAOCT0ByLiagoAnXohniP77QPFaEEE/QosDQmWPoCyHHCbyPIY9v8cfX/YjAfom4Gvf87rLeXBewiORmfyw9TZgkJWyUcOAHg13Y0qVJ/xFKPASRYlBrwUQQaWst8SMF9MB/9FOtLH1RkqaC4B2APkMWr0DTsARYEAAn3GAC6BAJ2SKEAQADAZ6Y/fj6tAtv/LWk0M3P0pNC2iAIAAgCAsyeJanHM/v0xDNSwVUPP4PqMqfsCJkUAMU0fZ/VVoEBiAmiAdX8CAIypCgAN3jnLX7zgDSq7TVUcn9alpSLjPZBtrmPBW2wVkoQ+BaAAsGAGANmPATBnCYEdUgAABJRu4zEp9+hqymt0XIbQJOE3AfyAdAFKIboAALwTACgNlbaDYhsp9011ulFfCTh4A15zR2YAUAkiCwALM9sKYC8CABgzFAD+KQvf2veAEa4qpEuLOjMOFB+AjQFeusICXkcgABQT2TbIAA0AdkgCAIUASlzl9Pu/r2s1YxlibBkfcAJgQQBoJwCuBQAwwVjy/Q0dODGlm+wvQwPer6kCygVTtaMSAFQCAHT+1mvqRgFwUwIAAHhuQEIAvinLzsIPaKMGSujMbvlB1nOfjIxF5B2wifoCkKAEfjUAsBPYIQVAoaIZb9vmanffV4tRnssWJTfKuxVgB3AFmloBAABqgVuAx1ugZI5JJfVHALwrh8EpbUgAsvxKZAAAAP3raQ6ev8U7AIk1FgHquwEAMC4TAB0PAA9PZ2dTAABA/gAAAAAAAAAAAAADAAAA4kMMTmSFeZIcHB4fIyiQIiAgJyWgIyAgJiWWIB8jIyaiIiAhJSWeJCMhIyabHiIeIyeZJCAiJieZIR8iJiqcHyIiKimXJCEiJiibIx8fIiinICIhJSKWISEiJyiXIiUiJSWIlZcnKp2hnmrjPrzvQQLSUXKaBoqh/AAQ4HaTfITyAQgAEkBZCglgYzpaAEApvAIAskFSFQBEI/p7aIiX7y9GSOeEwwBcoBaAAhSKAqBmAAkAgG1YAQAQAIDaSwAAiOyt8RHAhIkIAK4j8S8A4Ay8dPA6INEcANDfGwDABADmgwlIgAAAq1MAEgEAD/5aI05vQCpkRym2MIeSJATzY77Irus6mGeMuNMywzkcdnKAFHZIqhLS95mvwynz2GbXke9kgz4UbEKN031Qw58HAd6/BQgsHhN7LhZQVwgA3FYgAwc4SWBMWABgO0e1Zr8AAOMCxOMeAAAgnx10gA7AYwFoAAmQgAX2exOrK68ZqCAbkTFL8Gwxhvk+9beXa36QS6mJxF0KAkCMeeY4iGrv89jMaldy/kd6d07eyeDKA/y9b0cDAMDt/tgKnyu7Xo6V5KNirsbC4XBRiM6x39C9XGTjv/vD5GABk/fpCAAAf2XmtQGotvE8V8ApD5jZVgNA36rmAM9bbtwCAF48QAHgATDRAALokABgAXSxLGRX/b26BAYEgFqRTgvzqjcwzpmMwSm82wNUs1lB7y/PowFDABib8Xd7PYWYSjqsqQipcvkAbK9SYO/K5+cDGALA6/s66oxp/3U7lstsJuj3dvEJdLEBRPrTuroAwCEA7Oa8UaWyr5rohionz+bBiXeTAExNlLMfommqBcx9nS20eql781f3hHOnvAWxzl+YzIJZcv4qZFeFgqfi0TnkVvBCjv49boJZSoy71TgMHXFv0t1xZg+0x9Ujp0zEBvLaVIUhbcIY6EKNfl4qgLEgLN+tj4lxpef8YPAQa0s6E+JQd49hrxOAsABAAoVY3QAAAMl+/TkvyWwz+61+29GOFft9gjSRn2ot3ZVjdAAAAFDV3o9wGgEAAGD8PJ7p0+0Gu9fnFmwEbuq4TWY8hZ9wpF0CGZjwkZkvrGp8fOI1wFdtwBA0ABIBAEwA5PgoAGxNmIN+Wk8MAASwAOf8/vZdNREAEEN53r6TVCIfBwD8CwBsS3jT8/1BLkpcZnXftv3q1sXNX3vhYwbwogg8arBfBERLTEZeyLjMg9zg3OGFG05oVPM/xAwyXwJ+LQCPSjgQVFGUxaf8aR3AIWBz5DMv2+XSOw5zUtzhv1lfcKK5KaF+so/y3QQATFm1KrviUmUAwIH8XPZ/vBVufv7pZLmsjxzQY6vo2iGJrdcxAPKLpIlgbRwE3RICK1Rk+ET8vbvR067wdj7DdfKa0B0NDrBAAtDHAQDYjuFOAGABZKABEKsDAAD251ub+cQcc1zZgwma/2y3+/7lBrpC3z2KKgquXwEABQBAjRTVAQAAVPW1An/kiggAAEDhCPHKQIwN0I87G0lY9qbKeLHXuNnkvrSWDkOuVQLr5uUwSCkBOgEwBAAXAMih+PrBNIUAth1UQ6wAdQAYwJkTC1yuDIdyDmjni9w5H2HceMB7wkcFwPg/AFxBaomezyfuBEaJ7IrtVa9JRSZnjvIUwLUa8DgC+G0AXEOEDruuenkBwDzMqnPtYmp3hEoSWdTHAQL4XgkHdgBMSaqMuJDlaGyBuvaVfk3EnGRd7LsN46LFaecU7u4M/V2qsRLiAFxTdGL9qHwAGcDJbbZXoy/6jruV4h7QH8UhGasa5vJvMRNsyAEye0SSUpskQa0lsEyoqG2UwLsI3a/XEz3qHyZFmcY0GwF9mHrfjgGgSyCFHTSA62a/tquNn0nta6ObkY+tPZ5PAtUAmgIiNbYYT59rqs5023Vir4MMBvBgjGw3FPTNf+YsPheiEW6SSeGR2yaMpSjlf7CAdTcMYGTYzgR4eiYAqy0fDMWDsYgAGAZf3CsJgAXATq9XXABMTVWVOn+5MgCYYz5q/miaY7/W+lWuiPeyfhfYdwGfAFRHhC57f/slkMvDXPvzzodGXnft9BmND74RwDmKeANkSXp6zjcTDyS5ElNSHCZZtvjKDiEqFjYzbFDX1YDCE9AnAVxRlML99OucUC0gD2F8BCNBu9OUoOi1TQ5z4NfVjSGClScBVFlVFE9MvUgAuDntxFojIbaymJkfe5E/Dib052zKZ2PLWRtlgACye4QOcBIG1D4FvK2KCmJ9g9FV7z+8jZyqCF+1+zI7gAPM1IfjGQAACwkAsEOyIbb3iFZ3o3MbN2ON8Wd/xqv+fT3iz6iCAkC2DtDOCIgCosw/ko9i9/c7twGKlp7jRD++uhuOLfxOtWI+IE51f4mXJALY52HnfA1A9W5AD8NIoY4JCQB0D99JQAc4AABAVB5NyCSwxZAJAFzA2e3daQoAwABcP6zk+tEfR0sASdC4MG3r8QFEoB4/w5XYD1NwZ8GOYK8AbEFEcc71lIxsMJN5X3OYixteyawjPPI5E6JHZl+G7ABUR0wkevqPFQQlFtT1jN5BH+KH8hBOvC+tE1WzYNuXzw5UUYVD+8/3NShFyk+OoTueCF0yrTPN4e/4sGxpwETh+moCcUIDdFeIYc+VhyRvBhCY7xtXMCwRQLums2tasBxh4r3QLxvkbCO3AFILBQJxJykQvYIITvnVsck+bf465fkn9iPVKjPLwnk1RkLuMGPbjwOYBlBYagAA6mo7AMBr3thlRfvVdm7O/O/++KrnHahqyBHvwb96q5XCE40DAACU9+AAAEBhPLgzFvtx3AmJ1cVgcnfDHQOe3tsXBYiSzH5xGVgN/p5z93qhAwGcFoB8WTXPAQD3d2sAK+E0qXmGAA0A3BQAeAA3XE8yRnv67cvnQCkPBwOwxeOY4uoAQNlEBfkZAf2jQYDHfYE/XFF06J64VG8NgJdBJ6b4dswSFOBelCRy6qiK3c9CaDxbdQBkT0mA/dNPzgFAy0DifO71tpULQEX1gfi9H1bOTIBlywBsURHTfjxdgKwMtpE+Tz2lWihCoZQ41KonHFI/T9hU+B/fAExXTIZ3/bcHcBLYHNn5tqj4IKJCn79C+KQY+KjK1na6AMe7rGsGMqtElOSWIqG3LiUibbtvFcsPb19/uT80ov+46yEi5ypCAw7wiUywlwirQQCAQgq5m4/033Ob6yzff4sdK+ftBhp1t/d7ChtEAID51e7haNibihKyZAjqnlAMg2x2FBsVS3RGBM1P1OoCwL5m642vAF7rB/BL9UoyAMR0+RIXI5H9YSISiAWI3FbIYYBERNIAHQD2qAK0AvzJkgFkSwwi+/1hBXIseKY25mpVS4mLbC48p+lxVrtHrwRsSwSm5/vlCQFAuZxbHHEf2opRnlJnVfJu1BpyYe8ldgQAVEdEjde/mmwAsph3a98/o/mJFL2miqEwJD9jYCYDTEuqTO35iRfIuJTa0q7BE7HpAUIFJy7GE1vOhX2lvve8vwpkVxSi52tFgwMzSpy59b4HXBRGURuHpuPM8Uy2q8vQha4gLZheSRJSuyQo5RYu6KtUu/CyTMqokJBngJv+eHYXcAXAApidj2EnEsAGawEgARCwA0gChQJDfHl/7rs2DwQR+cqtahZ87RcAWttyiq4AsOEFgKLqFp+kp519eDnIGxlsmFFXpqJFWtwOYTLDdKLMGgyQFKrQN+OZIxEc4xy33zsDHwWiBlD0O36GNf9oNCwAgRkP5/+VIgAAQOZwtANUS0wEzm8+nQzIw+UsN+dvpaJ+b84dNQ4LotV9rSKY/lwDdxNMTWopnr//AJS4nIaz7JL67NGutY9kDmx/txDvCuBnA2xNevCu33VCHkA581pmH/PmjIWiz9pT6zT/bwh+SQD+BABcU2Wg/secGsgLWCD18aTqqz0FIKaX8WmtWcdIQapnTkK9HeN6AGxZFODzcHlBicF5bD0/SBs68ziLpWD6u+M7DYh47Gwyw7/UTJHaPzK75DHBY5sEV06htF0LTo3FJ+qJj3/p65fUJ36YPJdrp0BDH8hEjlADQMMCAAkcwAKABIDgXz+m4tP8jPdtT8td/mz79kZUf0RKAQAQOiiAgkaMAACABFeI84WIXxIr0af/3ytSwzkneGx3226SpMZq45ziRwRUCDqPYYRK3DAe2L35MZKdAPmbS2cBaAjA7r+nugZg8ADgEjRLZ8pQhxygcPPs4Nz2y2wiB/RgYIsdE/Q9CTwqkbgjeGxLDLh+++GkFXJcuEUxm8l3S/euC7tPUqCpCPKWeA9sSwJEz/eKt2WXy2WObs4jbFsl5sK7bmy/V5imS8DmJPIDVFGUj/SlH0yAAS1HM60e1ZZ2RZtFY4tE/Qu3hv/QsdUTmHn/ewBcVzKGL2R5OMiCQQG4/kSgVIt40JNddJl32sc3TTXi85gg7Bm9f8b0XABy+rR4jmZCgG45Ebl61IWKh/vn9+9v5re8HHwP+5qAhjgiAADZ+QDLZAAA4RDHCwAAcN+7HprnPOK33lbpNUv/JE8cBJFJNyLghUC9oX9WBAAAkEcAAADoEjGWvGugFX2cpubDj35lbDUUcU2UfbHmUzCtvCi4VwHQ7zlXWpCvNoBGe4xQgAn3TIC9GwHABG7AVy2AmKb/e64aEgBcT0zB+2TfCBhszvGnrLnduu0mSpEXOwpB8GNNgB/QbE0WgPbH8hqJAUAJAHO2e842uoMCfHwSyx22rT6Alt64DVRPqgLv9a8bEiDAOciCd0Ac0YEOULDcVnCR9yrrknwcIQBsTRSAfX1iGuQlQQOaE99rYRyP2qFBAS7R1BfPWYQYDl3uAqCuq4/OHQBUV0yU+/X+NShxwAzgNFU+ksTPKuB0nCKO8+c6U7P/wSCkfJnTJYZhAVLrhBBxg0Sn71oz1Ioys8szQAZdEUSAw7RtA5YQJQAgIIXYACQESPXq6JjefPYpwU7A/3ZNzFZVFQByJ/8Mu3La7b30YtmsXVONx3924yBT387Qj9lt2FbTeKoNAfo3X9Y8sWTAUQwzEka7VYkFdvp21WBOFcDfTIO/py8L5g1dA4xvwALqKtOLS4chAUACaFf3wO+RKQdMU0dL+0O+rgQgNAAYB5EQn/QFVW+uAA6vA2TZN1s+CWwThwB8US2lfV2tS5tgIE77n3rdXUmf9OSF4vQfSFU/ODBdAgBkTQTG/WleiwDgAOPUxLB2BJZ4xOlvasjfwApXFwMN3/8CXE8M8hcygHFmsUAXVFVl1RiJf27331gBmf9uppb//1WbZ5gvJQBEVazmdhW/FA0ZwPie+adqEfixh/edCRixfBo15FJVXhB3RxL4HQ0BMprMcJKyuUVS5Yi2u2WmwOnZ+f0//rNPP4wm6z/gY7T7Ahb6NRYaEABgyjEAIBqWZUEnCEkAhR0SdIIJz+lfvxVf6PnZW3t7D6sUXqJDUKjPAfBAKagUIOVAxCrVQxGbO3UUxNjnaEI862UL0OUIWN5tKGKiTWZzA3Cx7gZ8vXvAScIwxrrKwoQO0LuXAODiLgbgNDoBQNDBnwBsS7KQn99/vjsABJTzMOnJdC/Pu0PaOHF9Z1nUNqtGz+gRAHRNeOzeK2ckNot5j5HyTCFMijZeJsG6emAsWVWNA8hMR6wKeuJvm2jlYa6W6yddAzMLuq8W2irgASrfzF9kVFMM2v3u+glQMvOxTY2RRZ9XpOzHbNNu3wWkTk4BH1NWZGxVFIrn+9MZpBIHCWBkSlDrRJfokYPNrnMY/CFsx2OlYDAlXh+dNgAy2gwVQccaBEsnktc+F+IvEsszwESZ+xroBIept+0CABkQkEIGAHogFFYGAIC+1lih67giW217fJ8UULUKAKhDn2EBAAA8b1TzNAEBAMCLwA933HJaau1gDjcjKKS/riyGfY8G+360JjVtw1kLgxBTdVro7qU+X4zXVDG5BNn0/92YdkdGRmodoFPhkRL0lIwRp95RAVsE4LaCg0YYm8ED+AoYBYALAHRPGMzz8HQtGIAy33TvSkYOFTuCUkv8u6+AWRU9GVQCVE1MSnv6i08AQCzAhfb5ns2UU96BImYucUP9krTwt4YNAGxLMkh3/e5CA+A5KJbn/nZ5F1X9Se7c3KuBTfziZYMKAGRTFMDz94JNACEBG8Z3WRd3P/YOMMTd284+1Vyl5ZEmWUy2GSZ8WyKge3h/gFIGZQvek5Rl+0UVajb1Ps0NsLGD9Znu/EcA0trkEUkXkSHrl6xd13wamXoGeE45VyCBfRpbnxoA0IQ4CElIIfrsGsVAIMhtIRtztAzVzxopOABAzANmvTLet+Cel+rVlQ5VsZdm5qXRPd8n8PVJDpm18YSByUBUvj4bAINmcHA7IC2jv/PPCYuQycaQGjD/wl4FoE3oZopHgA5ATzoA7FPdAADi0kEBgABMH3UCnioATE9MkX15fn8GgHPheZp0VShwVf1pcpoKwxggnY5EJMMLdFEgwf1xurNGLg88nqoec39zqfuRTXj8adGsx6QjY0gAdE88pfv9OkUA8BLMLW95ahWnWGfI3qzD6xxIwmO2SB6hA2RPlDJn4k8LsoI+HeFqaLrcxdn1nkl+eul0fkYwOB1NRQj8nFj/PlxVDNjz8dEjUACc81zd2IjP7uvIvg0XWuwWvWkMyiTD4z5snZgu9AAy22SA40hr0Vu7E4oUagF5+OxvX/t/bJE/OLxwHwRwNRoAeE8eQQJmCNGwSAAAKUTY4lbHPc6HrOdTM6wD87BuiYiMV6LqH4TGAggDjKpqjPHpVUQXAAAAQzluktQ4pdHpLwjOyhGRSIn6mn2L2EddbWRo7Ibz+T+Xp7hGAPCDAVj9+wQB8rnQAMBJsgD3wAgwARZvhAkAbFOY5P75YjIWAAM5CJqxjnOpFEAJ+OFxhMeC1BcSuNwZHHRRXO5+qHweCUCQACAHwdLmdr9Q1W5FgaLAAaPTbugTDv0kJOhkUXTw/vr00QAGyDnb/U76U4qXCY0LZ7r26wn6HHiUhP0JfE2NEr1TLQAEDUDOkcPxaqiqpl74aaPnd7/bI4kjxqosE+lLAGRTlDq9lc+AkYc5/s1baFIs/O2s92ZDo/NTG/4nNf62RrPWgRE6uuRsRJPJIHiELoIHEBNRnAFGrK1EAIcx6DYA7NADBAQW+zWwdMSx1dIc3QAeLR3jfcF1Ia8ndudmU/X1hXks4lxy+nIFXZw2STOml0ZZP/ipLKpodWv4NHfbeM8LrT7tTyy7soaIGUDi90MLHVTfBhheF/eAFNnp21UDACgAUDEABwAAAwACnsokM4AIA4oVD51WA+HHxuvuZ23GC69JOoArABJMO/wYgBI0JBveEJABoAZcswXvtRG9CZVH0/UpfgHqhhc4BegdANFwO9GNUQAAwGuv6w0IkUwCT3eVxvoEfDmXNtm04AKMjjy3GfXdLTuPsyf5Ec2OSA0A0puIBt0me1oAxNchhNU24AEoAGD7+jTqzkmmPWwB0AG2+lQIRkc6oMr6CMFngOmUX5sbiFOJhQR0n45hgAQEkg0LABg2CEhCqIwsA/DGT3sItwCY6sABPKEAqHr3FYJ4VAAAAIDym4kWty4tP9Jfu9O6bCng/U1OjMbMnz5fIviabLkKeg625jRCa1PwXK2SpYtFlJIMAHS66yR9ue9VYEQAmA4Xt90GMAEogMRWADYfoAGAvQAAXE2UiP3F2IQDm5RI/nNsu3hJ50v0aJJMDd0x2x83S7ePw21wLmYBdFWoSX+teCAoAVAawEEk3PRrs3iKgAOt0EIMhx3v7j/pe22Hx2sTt8V3OspENs+SmZKyX2LDlXm0glA4A0wkXYEEdsiiBoD9FAASWykfAQCkugFIoq+rY72QEnn9+2S00AH8AlaFCwAdAFygSFZR4hUAgAKIpgdy82Xfru5ZHuOQ1taz31fcTXKsEp5jdUkp9fGi43iA5w/0xCZtM4pdhcnMpAH9sZE5jAUA0x+gAtwRYjDABDABjFYNxYOxaSIBCQB7M1KZCX76VAMKJSSy3JNSjLgw0UP2JRfCwR3cFSiBw7SfAqAT/QCgJ/AQAKDwYwQAgAsAmClVbbqKyKH4mx+9v1BWAZYAIH0zKlAQFQCke09/c0QFAFAAvAmAAgAAAEDFQf4m+AlzB5wqtGRNuN7G8cXdEvrXylAn0gbOzg94hE3aUwtVFPsH9KpdLxvAhwcB8JIEBQATAHp+/NbmKkDVlIHp9QIAT2dnUwAAQHwBAAAAAAAAAAAABAAAAJRgVChNoSQmox8fICUnm56QJCWSmpAmJZkgISAlI5aWkyMpmB8hHyUlliEhHyQnmB4gHiAjjR4gIScol5aRmpOKISEnKp0hISAnKJklISQkKYd2yrRIRk9kGLoYQrnMldQFsJ4B5onavewAfS1AAlhwANCnAOjEdgFATyPCAsAGoGDH0vebUxpiv+8K1bsOAF6pon4DJBcAWFZxhXIcACheE9xoQQAAHLBLAACAQtDc0x1f6pev+2lsiOdneJy+tZ00yR675a9x2+YnFDXj2Iq74hsA00HonQBAzX7eACISKACbiZEATQdQoLAAAH0aSWRVAHRTEdSuv+2AZP7bEq1OLSG2UuM/qVd4c3AQdbI5T6pB7jMPcmRbFIX988R0QFZi/secSQzzF5SdbBRk/fdbizXQv1flAPrPu+MCEutUIOO2PqBZlTD7Wvn2DPCucJ4HvcCRXgAAC2oArGd94TEAhJ4CQA82SAqDc/V7dRscc+w57suPAvi9qNurlAJWg6onOgoOSLn26w4A4hEAAEBujK6qTYzH9++5C0ea2su7vuskR5eCcoOLsxNsBl6GnnCUwHPzaTGiNLdCIHWwKu8yIDH49W4AWyeeAmAkaCDDtzBGHACAGgDA7vMAYIwAAFxPVYX2yxZJAuaB80jfi1m+H5GXMezVAhg3UsHrGwB8TR7QRuV1CoB54PjnWH+QYmvfGzgOjQtKOZbiwA0AZEtHoOf34lkLLsFp3b6lHOnMSP0X4VIAvKznKcDdrwBsS5TAPT9RAEAPWJi5ffHNE4cg1UN0W/z7hYthFhUkdH3xX7cAVFMMCtsry4AGbD4sgAWPzaxGltacpmgBfYsdALdP0fD1sjaMhM8E2soMAOYwczS50marnO2czwAPwRZsAFdiQIBSLABs88NB6AaFJBSL/RoY6Jj1qQZhb9IA769SH/AiAOBqQIGCCJ0Y/XhtwOIs/z+9/0R9/f45ZdLMmMOT2BegjGsNVIK7j9YQXcDHexhszFwE7Ej09gKAgDX9X2/2vQScNnb/zoBd4BjAF1QA7HRwfkjZZxMdTpITJpieB8AAQAN+Sg0sjPfWES19dmlUXebzHhuvx/0sPeOFrWAD7FVjAZguJADGEQAg53oMugYAhYUaAKTMlvyryIftlLZNVzJUAGAvATagjAMAhUIlAAAAEACkAOotowIdAG4KACCAP9UmpBoT+yq71WF/XAhT0mkz0ABbea+e5OLwwn5GDlDSEQu00YdZwz7c42viHUDvALc1JFABgDOeDnCbAMcQAJaq5DmeXUUiLbouGlXpwfZwfAY4SVeBAvQRBQCYJloKANiDoKGQBDBflRE60jzl/sLNAvAgHVcIqMBqAAAAIA1Mzr+xmpwQdXPyhdG6uv4afMfxNQNxtLHGg/l1GhI8Xf7fQCMT4PNnzIKuCPb6aOIBq2KP32eO7G4EwIyfDcghwCaAEYxOnCmACAvQfRgAAFxRlOrnR18vBwBm07EdkzyDrGW975qNNst9JodgrNdB0d8gAGRTFdj+vXomMCLntWZ8nr1kUvsw1dDnKww9ALj5xElreL8cEAB66syTklubwJT76g04asRm0eP+/l///J66zcvBKVEVJXBEAAD4PvoYgC4BCgEHws61Tzqf0vOQcL/PyKs+rGopeOzUAoUICj2f7j4AomprEP8Zm+JC0hUEYpy9B3uQGsImvBgYugCWAZxuDHdiy2lgpd8CtyrfMAKT49sDqARDUAFwHhMADgsIgMVXogGYfr8HAJ7qVGxGqQDDFQVf9JwU8VD2JZVagRtbsgPsYdpPgQVA9g3iCHAAhICdixrBP7r8iptcylJ4FahTESgMFQtARYGaBhAgjiQvgx5v8PhdJ6txLRm7WFvAfj7TSbOgKm6L9X8CNOrQfF9L9ze2De2HEkjxy91aS0SOBlUCAoBAzL+UBgNLAuB9PLDDdPSXMQ9IwI8CGfnKVIyMiwCWqrRIxgSLosvZkqjBe+y4P/Ttkdf8JEwGr8EC8RILJSABAHw/9LaBUwCwAUBAXm+9YVXLHo/vQCsd8w64mwBYb4q3gscoAAuNQKQBmwKwVQEQLo75DsZKNJoFY+LIbQNFCv1bbMP8bmyAekn4AZivGdjn5JTDTBW2d5QN6gNVgAT5TQ00+EY1F/hAwSysCgBsTTyaVf3eJZJSjjf5Vw82hprqczdzvOnhNvggcTbNJaGvQTlHAmRTmqL96aM6BAxAydhgUXFUW79sVjS76WKdbJbi3Zyochk2pA6yqlQJwRHSALWjEJP76f7sb0/v72Z/mOVbLBVhAzhBYCHA1BM5BhQI2MGAHQJyX/8r6+/P9WNL/zhfb7ZmW25EJJjtKp66ar4NQCmIdiJMcE7EIY7bsrHFbYW+Hfs4H0myrNn//iiYHXuH38LB3VBAY06ZZ6UARwnsguGvxhMAEqjLEX2KGjSFvSTgT1iK3b9n3QDMABSXpwpcR4ROzv35BrCBTHlrnZJ8lN0htxNf0tzRE/iVSpSvAVxFhE57/LFCAgPIbM2fqCUG1iaQw64R/EXx4GKSM9ckAGRDsgLvjw/3ASCQeciZe4zXtotP5DhaeReM7Eqc+UsAZEmUgH6u+lQgYfrt+Z7lRSgYdSkDfkiLPuHxZVu9mNIBJX8cAExTqgrsuOrEgCwPjWivBKEZzDcfIDolI4F+vovONiEUdzQAerpEHOCxuUTnYQ0okeroDPAQ3Ms26FOJxQKwsDMA9v0Y4ALQELC7QUCxhsP9OiYNYcyWfbYW/ghQLga0YO1uAGBJdxcoBQAU78sAAEi1IWYHH77uK+uKGbXneoaSYuNd8MwAMEfPWyyE2N9nDOKezZ6rmHaTBO7xqM+JoJlLqsq9kQTAb/T3owAA6CCA1q8vAGziAcAEXqrkQ4XuOIJLcOkoKUfDY2Mf+iU8Yw66EgXYawEClGJrAOyHB6gBNQBANygcQjBbun/P/MRONV3oq7RdAPZxAEMBdwGAsGkBILgCCDxXASrqUAEAALAlnaxF37OJyYD9SMO+A/q8OwHuwdjfk62TANC28QDa3SxuoIDiR8HJNqeqBKhvH9VjawAakq0CeodXAgCYAAXwtjrkSJJHGlCsKXgQOjHbwXgG+CbbTkVPg91hwQyA9XY0AgBoNygcAgrzVa2h7sQYr2yfUmcBHMD15g5QwBsdAAdAwCXV680XzefqRn6O1lnnJ3xvjt8JEqtICr7FDfB1wLlWcDeBzRQQ4j0H3fQMfAyZAI7/Fee1OUSpgwIJmADMTQ4tgL/zA1CYkAD6SwAQgAIAbEsUqDN/2yDHJt+w3cI0vejMcXUEFUvxr3K2SrTSga+6SQBcVZSa/bV4AuTdBPICltPGR++S2jyCU04BNGRAzexXcstTxAN1GhmSEHL6DAnKbUJgyjm6UmoSl9xHv37/iZ98yF6P90/EdG7OBRI4lWgIAF9v2zHoBCDkm5CEnDqO9zvnjC7P+vvt8ftWkM0VqKVAdaCDAArI4zFCAFglrpK+NQyeOYTdfWUYEk2iHzPX6wBCcwU4xcyXdgsBuKCqB9iPU7ceuq95kABgAEirgKcKAPr0OSYAEvgKAGB392+9T6cAVEtMJHpUf7cClQDg+PPJ1C59zEQic3ox2NBPFTWBP1xJTIEXlBewTCWAABStZ7wsbBi0424MSvVxegxLfy9KBGRJshD29akKdEDD6aPJcY4qABSiqCC3zNUOdoG/ZQBcSwyC/fHysciT4ySq7okiLKSEPyw7dLvi0o3vEf/uuRmpbYoaTFFMNLr872tQYvMGDbOpW/1Se+9i6m35kbQewi5hSo8hXIa6ApKaVEiOZY0i6mLQRlVS9DC9U399GhP50+al9TQCuBoNAO19Wg0AAx7rBAA2pIStBWu4b+7f09ba8r/21VqpiLTaXnWnu8cMAijAE8G518HrFgAAdPZ96jppgTPEB5458FL1d5+9xOIm2LGogyJM11erBg3Y5riKBfLZaV4vAmABdMBqALAXHxTAit47gioAvjkCgDezFmRFTCB98YcyAgKUeeiNcyTmNdObpqloJw7NCgctXRwfAGRHsoDs69XHAUc26RPP029brzZbEdydHJQ7S1a4J6D3AFRHrGT69c1nAFDD1CSeM8vV5S7afsVrscY40iZ3jgJsS2JYfX3pJZFFWHbdgLtX6EAvCON24nMEdLDkX+g6idvIuQBcVZSK59OHS2CAOFiAv26ziVlLUa9VDp3udP1BHbd7G/TgdKQ75QNymrRJklsiUeQUXXuuQrYHxU/3Z397ev/xPPXNnFkWob7MBvAWACABIEsmMtlwKPQYwAAAxRPHI3ZtduzPc/nT9LevE1VVa0REksIaqgB+cYUIwPoAwGM0XxNAXoFfAV0plZIk3fr8BCLoASLK2Xn+TsEjaXJNBIdSagsJ5PCbQgScp3NJVwBNMwYA8UAHwO7H8ZDAqZAAmGxFTIDdTzzSYBsAnibtTm/KytqLCuv3G3CskyVz30RFbKr329sJApcN9ff3xln7hFRLZNvOkY705k/AlB0aXE1VRPvro2kCsQDAnm1+uVeWjK0Z4FJPR/x6hNEFfE8ocu+UGgDZsFfWdbNsMAb+d4MJL74ei/tzhJALjQVcV5TF/fzoHciVYDhiWRs8SycjoIm2VffPT37CZml143SXAtK6DBHlbV2A2C2erOJsq3jsuD90rzre5inBR7G/320bxAGnhgVAJEAugXoMwAAA/4ivP1X3SBjZh80+rq/HHWQmBQARG1UBACB2BGA+hz+7+z5u6NPlrdlBjeOKJnsLs26qTSvWOfiv3GWjYf+cqen/ooiT0syA80B4mopGAuYD0GigAc8T5wAggQeADlRPTOT7UcVToDIWAICddZgJlGjBpFLOGyuiNwoYAmxPE6vz8bNrwOICAPbdzmtj5t3pOud4tsYntEJFqRgAXE+vKO1PXzNgDQ0AkLZX3ikJd7EOKGi0V7dlTbalJ/wCTEuFCmoCa8mYh5wAPbATa/C95aAYpzwBnCv1sm9O8hxNRXMg618BTFEqhvXE2yQAeI6DBNj+nWVsxCVGoKSZ6hafTWhiv6sSNbLb57waBBrbVDDl9bCyZMkpuXVXWekZ4HqkrKABV4EFYNqPAUgAP0AICwAQQiGDBADIVSptDLC9zU0a8hgBqq8JDpCNAOAIolAFAAAAADSDx9UEAADAWFsX/N48ykHPi+oVU8VchBoZxkYDXn6ZBLDQJVohQJH5cklw8UuAUwyFl6B5VyUSMghT7PS3uiozAQAcNkAAbgAlASABdwSe6iRDjrUQ6CydoEuH6uVM+Um5EzuhNmPE6ipooH4lGgLYBAClWADYxxi6CQtqABCuecMTjk2uRsGTblrGwAWgxwE8QGUEYO040OlAAzALogCKKIjaoQIAYKzZakB/Jj6B7GVYu/9EK/5Uw3CoBGhtPyBMxV+dkHgmwq2aDGAbE9gEFMDgIOanQgaQwECAAAT4JAG+DQB+urQsyGrhVlmtUUtUfdXH6mkvqcBbcE8jQR4RAJD7vk8H4i4cgusrtHMtuomWCl3yZoRVAAxkwwUCAJixI8l4get1A2GHBuOH4GtNR0k3D6KfEtVF0M1x7xdMMHCtUIOb9HbAR60OgLqM6UhgAr36+LWzDgBgFgCSSVAAlcC/GQAof4UxAWAT+BrowxkAd2sAvsrkLchqQlglfc1BlybF9DF4CKUhDLyS+wIJ9jUWAD0DQJTCJADWOzl6TgBAaCkAYG4CSW4qu39v59VuqK+tuIZSAYCNDKBwFwJwBwgoAdgm1L0CDWiU5D1XCQAAAAAAgu/DftgSeBn0jwZwCdz8A2FvRgQ0lQ4EHI3wUDG59w6gG5LhJVQBaALAxA/7JAXAAgRMNejav4sBAJ5qVEOetUIiWSQPhqqk+oTYocJwUGfrqizgLRoCkACQpehpAKzapgMhVuGUDfO6QJMORL/uzeIO4E8u4FMoiwD0pSrQUGA34N+mEAAFTFA4HOwnHA3AYQ4vQO5pMARTCZitAtBHxnJ7bxzYRB8mAPCyCgCAAPAvJcHxt1WyCBU4AsApEwBAz/oUUKASADr+3l0AALaaJEiFWyCRLbGpqUaDxRng0xBRlQXyyALAgk/jyDYAEIIQOAQEUPUtyxD/uZ85ze4A1RNs0gBFgKW6awQQggKFC/tm6du+lFks+YwyOl9EOTg+2IDB2LuBqtFh0Wm5I7TRQNC51aDrRE/6PIqJpABY9xqoAu4CAD4A/awBwGAAmBQAgOEiQABfAFxLTPDn7aI6CIEZn1nmlequTnWG5WlzD5JIlH/qGGmvA2xLeOP++qmQcMzDqem3IbWlx2gi8yDqExKxZdI6ACQ8A1RNdKX9en8aZID59MzwHvhtPdR/uoocnrtbNs/2J5UvvrIAA3LzFVRTekPP+WmDjMFBQIR8hj5UAY1xUugn6SwDMqBguLm4lzA4ljmG032DBFKKVDnAMSiiLpZQsp6E2W4IT8T4+BffVPmoJ98PHrSuoAM4NdBoALLoBcAoBQoAA77BhaQgbDaHo8ecj6FdSKm28zfS/tZaVXxNgOv42wQA0FClAgilUC5tVwCA31JJQhYKqY4QwM0mR7ZlZddsrPRvGwZNVayPQy9L06gALlo9SAB0P3+5PO0uANASsP26BQC2A6AD9NnPYgBMqAJsSQYA7pPqcwSAgDKjNVZaCGnjtiFq6tOhslXhw98FvC1cTYSs+6efT+ciAsipH+vQ8kyRKjoMpKm9Na1qfVMGHgFsTXHM9RXdkDGYa53TxsgL1r7BR5pi4ADHokPfx8LEDFRNdMXdT7wDGSBI4AybJQuUKoCaa0BvLiXbefih7Bi+wpIZqGvmEmxTPON9/SOAQwIAyvmnvw+XrsHJCgpzLVtchHyuY/CXZPs19MsK4Rry6gQAcDIjwBWaK9xrwRg9mfM8NVOL6f3VoC5TXyDAXgsQYKoTgR8TAEDoDiADCIAqOYK5sx9j/7+1JRn7lrvGXgXsxoAYq3guARAUAAAAAP1vAwDs6PqBwcKdUjB5QPfI7kKt0Tb/MxKI2lC716wKrzpAD2df5gXgB3DumMhFrGKGHapejw0AADMTGGigoGH6e2cXAOCvJA1sSZiD86p6a2CAM3vKfV6RcmEw5XaRGbl0iOi9udh/LpIC1VUBbEd4gz7VLy8YkAAQMe+aCS5Awe4yVO6YOh1gL6I8pIkHHElwXpEHIKDMcq2EL+d3hW97u6rbz/5GHDEx3Ct/VN1mp4pWZE+Uwv392wfoyOBPc5cbLog6pdwiqmV8th92YvpoWkHU91w0ZFMkWv11YgYcYhMA49T8mdxxKpgQ8eLEghSpVvYlCF+1L5q2trAXMgHamuRJyiNlQtI7Lr8WRMhPxPQffv70h15+X/sNvjYC2OHrvWERANxJIgGQguQe+zjiZD++453mbjbHmADKRAUAoNo94vzLwCd2dCfEKlLRO4mCi4L8WBsIoC4hSgnCiQJnCPqUcAgOARlwJxz4QuRLNL5aSACjJLC/BRSMA+BvA/BLWzxAewBPZ2dTAABA+gEAAAAAAAAAAAAFAAAAn9gNSCqNk5chIiAgHicpkiclJSMmlZKRl4qQjoeEhYWShpCLhIaFgoV4fHp7fYGeygQ2oiIpgkuQa1UL5fAEqlCp3aizfQ0UwF6KugTAKDnA+xgAdE24ELhdPVlVDOKwQpUfQpwCsAP/AQ0ooQAAALzubY/f8QLX7sRPqkJCMBk55VbBR6JXQXodIlYbWPTMAt6DvgIAiID9cYkNWIIASiWFPQDgc7aqTgfgMK4ngAVAPwHgab4HAOiQAAFeaiQyHK2SQeeKxYMEJ2ug8Jq8XzthvTDwKlCAeAlYgAAA04FcAEDDAgCNxwBAgCoEdyCcYfNMLDwkbXcTNAvgtlvgB9wAwF0E8EKBrgDgbgBwb1cAAEAcAAAA3iFGU9YY0P+5nAZs6sDpEF1MMNDfM0EOi1t70WDbGhLuxiYCKYAD1gSANYGGhE3A/QUTwEIBGAVWSlQ5kmUB5DnCZcQEBaI8A7xibQUCuAKwQCmUANjJAe4kHAoBTPqNDqtb9TMFFwH8NEnBKLiUAFBhCQWglFB1S9MnlgfNuvdq9XIwkSMyGASmwWTaYhjkRXgEKD01ymC7Des8im1uFQDkEIT+fmj6rcMFoAC7NwmgPydbBYBOgD9F/bi5nTMTgAaA/gBM8wD9mMdIADoAbEXgsuOvllg5QJlpDRPz7qKUMd3MLH00T91GckwW+jcEVEl0qP44OZEJdh76zNFaRe+YYCCXqrOZjCJBH4AwTuBsAFxL/ASnp7oXcjkmpDhvkqkPUtUwdKIPTa4OcxnIKuArVEuUoP5+vgFAFjPk7U2x1VriLQM50S5tnOiRDBcFXwZsSy0k+vXFWsCAMssoGVvGedXM4zr1DIRVGV8Kvgw0S4UDnG/eKgMYefh1/rYZqY2fimMxlq0uovp6TatfNPgvGxjOHwQ8UzI4T/EPbwkcgAIAc/6mP1Xm4ksjyuC9dQ7x7rAqenUevxgL7W/V0JJptAHEk0lIeim8F7swkeczwHW2LpMEroGGBLCwDYBpEhZAPyyADtAAgL5Wu0FuMNZ18xvtqKpWYAR4IgAAVPm23B0Ah10hxvia+kqFcpWqmxuXWTi+vfG6H1FQ0KdD88RkccNgGBTvVcgRaMPdZRlmRJP64KXVlRE9AQDKxnhROvCIwQHAn9B8MwWA917dwqAATEuQhPk/P7oTWAAoAEUDHIRFu/34QkQEXBfBtQCAKqibsCp5m0gAPEu1sPlffHgXQAMug/N5on2aeMfQiOgSQ3JB2qfjfKmB9eXQAlRJAshPXcXR4MjgzF/dp9OH/DqJjntEIgH7l2PR+29sAvgxYgFETXSip658DAoG555qxJ7ZuED05KnO7DL+rRyoT7WPbDTyGURRTADnk3cXC1nkfMNYhfHMcnT1HC8+DZ4ALX0kZqThAw34UyUDGnm0OYRI0oqKqkbaqFCOCcOTD9lXqiYu7U+DyPU8mSSIAywoALDBagAALDQAELiQNtio7Xummc+8WU7alvbH/keMALQdpG1RVQBwFAcAgGoBIk0AAKBqSlE9sKcO9OO1Ux2wGOYYxwIwnB0IUOvoSGsvANjExDaRzZG+UgDEL6MTALDhGtAPElzwwYQAgJ1unqrGAAAeqcyEAjElSEJYIrhUujqcH3LH1oYXEq9KNoFDKfoCAAf4gAWgExAhuUEMbo5WWQPCKDC0GVRZhwK+A28CAYCSWgDAndAEv6IYdAXgdJhDQCMKplLct8BeANWVANeiMogpkF/HZ3TSAPP/R33Aca/EKNB9CMCq2s9JADacFoA9Hxlfi5FIAOgyfQIaAIzAt1QvAN6ozNoU04RFk8RI/hkhR+THpsI6btBeU1jAO1gAKAHQYGEbAGM69RwAgMCFBEIJN6z0pE1EK0b4tFQeZVkAr9CBQ8FbAdATIqAA3AnsDhEAhH5OABwAMMJPqKH/DlRkxrQlMh+VdUrZc6oDcDnZLoEMnOOtwEq+CxKAN99voUMCYQCAV2nDRIcHNoEFkHaVOgDeeLQVjCxAkXMXyQcjlaI0I3pio49heKHxPFjAG2gAbAOAUmwBgA1+wSYAISkkN2EBAB3cHPYgKI084LVZzoItAzDdAChULgC4dAEBAVVgWUMBgKs6lHccAAAKAKDE/7jt2AOoYd6Be4tbTLYKRdAAPw7IAB0AHyuCdQvq1FUw3KlwBJ4LAmCJd8A0HY9ME8A28AWYAAEevnrkoqbtUzFZqj9LL5RiBPyEUDpWDdZesICpFHsBgG1sZQIB6QZgKBXW9VCHfBbM3NqRO9GA6J3AfogWAMB/wj+S4VoiYEIUHYAFgJ3iwL5IxqEg5P//CmOT8ew4uV4SbBJXAFjPn9u0l4x7RCOIDhhc0T1bHQBN//SLc0dnAAIPAA2mb1bSK6F5/ni0ISY1IRHFrkXk6veTShtk9ETblhi4sZUssIcjbA2Abd9gmQIAwIVY3QkAAMiATQC4Po+fMfsWp8FvdPqm4AAlwCEOAIDswxUAd2gQR1QAAAAAbgIASubjIJL+ssARc1CDbrZCgE6AKxSGKv17MEcwDrpA90iiKgKaPgX9OkDHNQrwkACgi2AaDSznAHRY/qi0qSBVWWS5TxFtlUQiMD+kCqQXOtarWaBPLUAJHgEA8AaAbTQsBwBQiOMOAABAyhqrRNqBtOrw6l4VwCcAn+5ABpYCAIUA4A4ARCkKAEqfTQAgNHBlXzsAAHixEqor2QNO6HkOZyMDUec1dglmo440Js2a8JGCdicKDV1QATBVOfUBpCHQmAULOoxPAR5Z5AHClINkzSMiD0ItKlAg8ZA9g2uItQWbIPcjeAyAnjZYDgBAdAOQsuq6PnSSVIRdg60klCrAAOQ6DgCuayoAuADgAm6S68uGjzKUHG1DlwJIsIqfWpHyzFOwiqfCh0Um4MYGp3sa2HIqsAnQAPqKPBXgNvceQAPWLX7+XwGATkDiOyagA57YC0iCoVyAK+SIfrOXTgo/MIk1Y0Oq4FWCPsBCVwBg7wHLAADgEBAbIKx5w/tqYGo0MO1mykqtBMAHPD90ACi4EQC8AMjD4IEY1aDvV8SC05iL87dgi+h3oUgiz7iemp+4hoPBNbBbQzXcsM+BDA8kAAA8rQV4j+xqACQ6twmQ/KUCGf64szEmhTqGmGNE/oRKChJPiq1xLbBaF7wa7KEULgCwdcMJcQMElyKk8PH0E2oo3CslHcB3IB4AACBTBdzicQBsRVPC4mzVx5ocbA1fpwKraHUoXMbEeAdz+4pbA+ImAQi/v9dAdmgEQMutzIQUgF8DUIAz3E+vFwKApheGAL7C5ufkqAC+emMdE+WKpNTsGybAik/S07gQqNEzm6AvgE4ACyYAsHXDCYGgUELJGg9BdRkrePfddKjnA6jOBBrwXgCApgAAlHg/6YQBXTTanQtwgzVX8YRyN9T4Caow3AVOPrvVBqAuAQhUzkCUSCTA4E1O+wMIBwIcu+Ff8AGOOnAOAQgATf9XM2w73hjLUEweC0xlFZEPuZAknqQvUJgxgq1kS3CuABigFF4A6GnAYQEAC07WgHDTPt9dLW4D8Mht0SjBKMApVgHgvQAA6gVAgQAQIqUAJYMK0UkKnNok7jBkzbjW2VImKvnhncIjIQHs3EoZ8d0RNOCHXxKYb4BqB3VAENUAgAZIfbCZXQbAGJ7/jPMAdgxP7teKiQD+aFMBwmoF3mQRfSCtSVn4IXegVONlbbIJnEqAAKXYAYBjACANhkMqpBuAc2OJOonD/FB2rLq7wgngog5coFwAgHUoDgDuAALg1qI7HzWyEE1gSuwHs6HKjQ7GuNq1QH/BxwbOlQSA7/8BNklwK7svAG/eA7T6F+1uH0MDgB2UTcCCeA7ABr64sgmSrDooMpF8a6JowjxQ4JgReCULOCIBIGFBAYAxGpYaAIATSO4iN11/Qrg0PQTKPvNGkAOAiZd2AUUABvCUAIDgtKgAEBoAjuAYp5sFs/EQfFLPTeKklqYSj9RqJ2qvkbH5QqLquE6ZAG6hEoDlfQb9Y6SBk/R+AFjml2D7QAcA/EuzMtCgAUAlXSmBez65IjFJxMIiylVE38R54gnRiyFw42sjgAMsSACMHnD4wSHhzrf/h5xh61Hx/wh2u9AEoBLQXxCFAjQvDcbRI8COZI2w+DwZx+JG683mqtGp15reZz5HMxQC9zc+J8f1FQhAfykAJ8AwAFPu9QA8BwD0I2kfAIAhoJYXxVMNATITygIEBAC2xr+NRQYe+QKS4MWxSLpcw76bMVUEFg+pFNbAW7TXBAI4wIIaAPvYYFkAgBCIDYgPTIz+EXmFqrqtXmEVgHcAdxwoKO1aCMAScNj/QwFdAP68IgMaN4UYxwMTvKdatnC9DVKsRGmqA62m5FqywDoDgLMGkH+i2wqc+QrAJkOpAYA+eYAd4qKDRAOe2ELQFgBGqF7UZS7zTgAB4aG3VgqB5+RVAOgjCgAACw4A1lvDEgAAEaIhCE49ba7Hl7xQq/XhQ9gfgAKsAAgC6ACWgAIowFIAcMDBM4o4zcA4fyrQMzzPE4vjNkAKoIt4thi8hX93WJVw4woAvAKQf5LcCQNPDwCPN6QBcFPQALCVTFdCBr7IIjDB7wWS3HE1SwLEAxVbKyXuXFsA2MMRehIA+95w+LABwdVL+rKMtsA/WXVPwQOAB+B5AQCAGEMBfRQ43XUFCfhTAxYg4bkqmTJteDwy6AHDCFSxwHsVRg5xHABw24cWbCV1UgPAuh7AxizAD5MHgAZ8XDD9RlSCW5mCAviaPqltmACe2CIgIQCsLtHkGl0pm0gGhIfsC8e0wAO2wAycSoAER1AA4GDDkgAAEWID4upGx+rPqaX4Zx4NQ/ANwHftAgBvAAB4IyiAAhQAIEZw4SOOKBeLDwskQMNt1HY0yYMFeznYMA4S+1FuNSgfADoWQJWfwDDw+QC4xY4CAJgAMO4vmrgCnohClBMArg6iWoMzWzgKHuykScPAhrRsCZwKAKAUPQNgGzshDbGBCloxvtN0j1fglDDKwFoKYOUqOHAPBwBqQgFA46N0ac7JtgOwkJZqXRaM85GwAmMiI7fGAUCH7wEJ+GLgY2xBPqBdP0luLODHaAO4MVoM3XyUBcBiMocSYEiu4z4wB56Y4g3B33e3SGJNvmNwChQfbCo8tRBtS7aBQym2AdAtZCwAAKkQGyBgaSQxnFcGPFq2o/AClAFnUwAckIAAgCu44CKu2AOgyzpJ0IP9i4XF5t4qYwTJ1+CsRbWDVdtKbOsAbT0SeAVQFgC3eG8CIDHpCTCGvssYF76oAh4JgN2lpSUhND9HZZcohEgPRF94sMho22wAhyM4ANgccAghNkCo6PXEO+blUBhcaT9sTQAXYF8A4ACO4BjKwF6amQS4oktAjwOMo9eBfcJcDJ6tLWod7F8lYiXODhTAfGkCZ2NrYdDF8ION/gDg3zoBgHEACI+fgAKeeIIJ8IVKELGaJkPIB3YfHDUCG0iQ+xGUANgHE0gK0UAKZ2se+NNrofdo2hLuD8ABlAAKALiXfGLPg58woKRkhhLYOhPYhiHLXI7M66wREexrqhXw71aPDZwjAQB7ALwXG3BKAjw6wDIBZKPsdQLcZE4aHWDZk8DgAL6YEo4UAN0DUc1VS04q5wfSwcANwSZwOBzIDidCNBDExaMcEsEAoUQKainAt084h52BLXmAwAZ9AFYR6MrqBADbwV4er/WIRctD0IsPd6d6Ax7Z6BKASscAPPotwImeUQUY7JgQYMOpAEZD8rbqD6v+7ju9AbaeUsMFAN540k4RAEPDENWueIfRHAg9UCvxjLeggxfQpQQAKMUAgK0bMhoAUIgGgjhydQBe1N4vDQoH4MURK1AUUAqkCwAAUgAA3kDgf+DZTwpvGgsYg4/iTOrKYgxuMDmD6+As7Koeq50ACsD5K3jgwwzAaoPkjZXhI81ykoDt3BYk3qhiBQsAvbvSNV3P22yWD4IHzYQ2cNDBC3AqAQJMW29weEPsAA5gXwZMgqXeWfgLWwLgFQUEqADARzotJ9lPO7jgzzMNqUFClqvsgNIxuRxsqHbw6mAvAjADwA0qfw9AkmgTwMAeAcdVDfiJ7gpwrVdys+UAcEr8oQFQ0PlzApgBT2dnUwAEQg0CAAAAAAAAAAAABgAAAO3JcfwFhHp6d3K+WNIN8RIoS1IX3i6RGPPA3G9W4E5uLOBUAwQohQDAtm2wzAAAvCE2QICKunUhtCX4SB6rACNA1RWggNUBgIoBHABAd1UFoRQQli6kvMFZsQkUIIqxW0LBDoNFPxIaBSc5Y0cByDsBQFMAgABZHcAj0W0CRkNyWzkA0GV2EQB11t8YsCfemHJV4dXokiDnlPIVlyKUkB9oQ2uM4E42gL0UZgB0E0hCUogGBMC84937DL+BNy73BssBMMADAABOf8EJPQ5WYlaCodcYuFiVtbzZr0KBER5x7X8ZHDAvmtsgfkSwv5VADcCiBN4ToJCAopMVAW5lM/gA7IDd746oAN44iokUAIZAQOk48xNhHghhJb7ihgDWsKABsG0DToRoAAdc/Glve+5nKEqDA+EKgAWuBQeAIi/FFVtxASuKwrsRDAEjUFWsqVGFBBKnAyh03H46SoTEHQCS02eAPqWABBhdldx3CGw4JcC9wo5muFX0sfIAm+ApAFMC3qgqBfOXNk0Qc/J2oVyw2IOG4SCSO2nADt96J5BAiA0IuL7WRYOKUnjJfOBtAGzzETRuTmBVXfsotl0NQyBeSwISqrCPIcUqAESvxRBw9uuyDRDJH0MD2KQ3fCQCeYGnqIMPdwvAkA//NB4BYCOchwBgLG4HB6PeqLpdHHfVBBnPqALwAOiR+mGkMZkAyvAZixBCMAAAANR32eJ8bdrDsfAzA/heUsWjErEjMiPi8c/iFmB4+dsXc5oAMG4CMs54xmSATVjTZ8xmCLi9QwKjQ6cnAP4O3zxYU8Ad1gDc1owBAL4E4DWFDgA=",
	"lose": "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",
	"nudge": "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",
	"scream": "T2dnUwACAAAAAAAAAAAAAAAAAAAAAD1QmHABHgF2b3JiaXMAAAAAAQB9AAAAAAAAEKQAAAAAAAC4AU9nZ1MAAAAAAAAAAAAAAAAAAAEAAAAEgDadDzD/////////////////MgN2b3JiaXMGAAAAZmZtcGVnAQAAABYAAABlbmNvZGVyPUxhdmMgbGlidm9yYmlzAQV2b3JiaXMfQkNWAQAAAQAYY1QpRplS0kqJGXOUMUaZYpJKiaWEFkJInXMUU6k515xrrLm1IIQQGlNQKQWZUo5SaRljkCkFmVIQS0kldBI6J51jEFtJwdaYa4tBthyEDZpSTCnElFKKQggZU4wpxZRSSkIHJXQOOuYcU45KKEG4nHOrtZaWY4updJJK5yRkTEJIKYWSSgelU05CSDWW1lIpHXNSUmpB6CCEEEK2IIQNgtCQVQAAAQDAQBAasgoAUAAAEIqhGIoChIasAgAyAAAEoCiO4iiOIzmSY0kWEBqyCgAAAgAQAADAcBRJkRTJsSRL0ixL00RRVX3VNlVV9nVd13Vd13UgNGQVAAABAEBIp5mlGiDCDGQYCA1ZBQAgAAAARijCEANCQ1YBAAABAABiKDmIJrTmfHOOg2Y5aCrF5nRwItXmSW4q5uacc845J5tzxjjnnHOKcmYxaCa05pxzEoNmKWgmtOacc57E5kFrqrTmnHPGOaeDcUYY55xzmrTmQWo21uaccxa0pjlqLsXmnHMi5eZJbS7V5pxzzjnnnHPOOeecc6oXp3NwTjjnnHOi9uZabkIX55xzPhmne3NCOOecc84555xzzjnnnHOC0JBVAAAQAABBGDaGcacgSJ+jgRhFiGnIpAfdo8MkaAxyCqlHo6ORUuoglFTGSSmdIDRkFQAACAAAIYQUUkghhRRSSCGFFFKIIYYYYsgpp5yCCiqppKKKMsoss8wyyyyzzDLrsLPOOuwwxBBDDK20EktNtdVYY62555xrDtJaaa211koppZRSSikIDVkFAIAAABAIGWSQQUYhhRRSiCGmnHLKKaigAkJDVgEAgAAAAgAAADzJc0RHdERHdERHdERHdETHczxHlERJlERJtEzL1ExPFVXVlV1b1mXd9m1hF3bd93Xf93Xj14VhWZZlWZZlWZZlWZZlWZZlWYLQkFUAAAgAAIAQQgghhRRSSCGlGGPMMeegk1BCIDRkFQAACAAgAAAAwFEcxXEkR3IkyZIsSZM0S7M8zdM8TfREURRN01RFV3RF3bRF2ZRN13RN2XRVWbVdWbZt2dZtX5Zt3/d93/d93/d93/d93/d1HQgNWQUASAAA6EiOpEiKpEiO4ziSJAGhIasAABkAAAEAKIqjOI7jSJIkSZakSZ7lWaJmaqZneqqoAqEhqwAAQAAAAQAAAAAAKJriKabiKaLiOaIjSqJlWqKmaq4om7Lruq7ruq7ruq7ruq7ruq7ruq7ruq7ruq7ruq7ruq7ruq7rui4QGrIKAJAAANCRHMmRHEmRFEmRHMkBQkNWAQAyAAACAHAMx5AUybEsS9M8zdM8TfRET/RMTxVd0QVCQ1YBAIAAAAIAAAAAADAkw1IsR3M0SZRUS7VUTbVUSxVVT1VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVTVN0zRNIDRkJQAABADAYo3B5SAhJSXl3hDCEJOeMSYhtV4hBJGS3jEGFYOeMqIMct5C4xCDHggNWREARAEAAMYgxxBzyDlHqZMSOeeodJQa5xyljlJnKcWYYs0oldhSrI1zjlJHraOUYiwtdpRSjanGAgAAAhwAAAIshEJDVgQAUQAAhDFIKaQUYow5p5xDjCnnmHOGMeYcc44556B0UirnnHROSsQYc445p5xzUjonlXNOSiehAACAAAcAgAALodCQFQFAnACAQZI8T/I0UZQ0TxRFU3RdUTRd1/I81fRMU1U90VRVU1Vt2VRVWZY8zzQ901RVzzRV1VRVWTZVVZZFVdVt03V123RV3ZZt2/ddWxZ2UVVt3VRd2zdV1/Zd2fZ9WdZ1Y/I8VfVM03U903Rl1XVtW3VdXfdMU5ZN15Vl03Vt25VlXXdl2fc103Rd01Vl2XRd2XZlV7ddWfZ903WF35VlX1dlWRh2XfeFW9eV5XRd3VdlVzdWWfZ9W9eF4dZ1YZk8T1U903RdzzRdV3VdX1dd19Y105Rl03Vt2VRdWXZl2fddV9Z1zzRl2XRd2zZdV5ZdWfZ9V5Z13XRdX1dlWfhVV/Z1WdeV4dZt4Tdd1/dVWfaFV5Z14dZ1Ybl1XRg+VfV9U3aF4XRl39eF31luXTiW0XV9YZVt4VhlWTl+4ViW3feVZXRdX1ht2RhWWRaGX/id5fZ943h1XRlu3efMuu8Mx++k+8rT1W1jmX3dWWZfd47hGDq/8OOpqq+brisMpywLv+3rxrP7vrKMruv7qiwLvyrbwrHrvvP8vrAso+z6wmrLwrDatjHcvm4sv3Acy2vryjHrvlG2dXxfeArD83R1XXlmXcf2dXTjRzh+ygAAgAEHAIAAE8pAoSErAoA4AQCPJImiZFmiKFmWKIqm6LqiaLqupGmmqWmeaVqaZ5qmaaqyKZquLGmaaVqeZpqap5mmaJqua5qmrIqmKcumasqyaZqy7LqybbuubNuiacqyaZqybJqmLLuyq9uu7Oq6pFmmqXmeaWqeZ5qmasqyaZquq3meanqeaKqeKKqqaqqqraqqLFueZ5qa6KmmJ4qqaqqmrZqqKsumqtqyaaq2bKqqbbuq7Pqybeu6aaqybaqmLZuqatuu7OqyLNu6L2maaWqeZ5qa55mmaZqybJqqK1uep5qeKKqq5ommaqqqLJumqsqW55mqJ4qq6omea5qqKsumatqqaZq2bKqqLZumKsuubfu+68qybqqqbJuqauumasqybMu+78qq7oqmKcumqtqyaaqyLduy78uyrPuiacqyaaqybaqqLsuybRuzbPu6aJqybaqmLZuqKtuyLfu6LNu678qub6uqrOuyLfu67vqucOu6MLyybPuqrPq6K9u6b+sy2/Z9RNOUZVM1bdtUVVl2Zdn2Zdv2fdE0bVtVVVs2TdW2ZVn2fVm2bWE0Tdk2VVXWTdW0bVmWbWG2ZeF2Zdm3ZVv2ddeVdV/XfePXZd3murLty7Kt+6qr+rbu+8Jw667wCgAAGHAAAAgwoQwUGrISAIgCAACMYYwxCI1SzjkHoVHKOecgZM5BCCGVzDkIIZSSOQehlJQy5yCUklIIoZSUWgshlJRSawUAABQ4AAAE2KApsThAoSErAYBUAACD41iW55miatqyY0meJ4qqqaq27UiW54miaaqqbVueJ4qmqaqu6+ua54miaaqq6+q6aJqmqaqu67q6Lpqiqaqq67qyrpumqqquK7uy7Oumqqqq68quLPvCqrquK8uybevCsKqu68qybNu2b9y6ruu+7/vCka3rui78wjEMRwEA4AkOAEAFNqyOcFI0FlhoyEoAIAMAgDAGIYMQQgYhhJBSSiGllBIAADDgAAAQYEIZKDRkRQAQJwAAGEMppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkgppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkqppJRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoplVJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSSimllFJKKaWUUkoppZRSCgCQinAAkHowoQwUGrISAEgFAACMUUopxpyDEDHmGGPQSSgpYsw5xhyUklLlHIQQUmktt8o5CCGk1FJtmXNSWosx5hgz56SkFFvNOYdSUoux5ppr7qS0VmuuNedaWqs115xzzbm0FmuuOdecc8sx15xzzjnnGHPOOeecc84FAOA0OACAHtiwOsJJ0VhgoSErAYBUAAACGaUYc8456BBSjDnnHIQQIoUYc845CCFUjDnnHHQQQqgYc8w5CCGEkDnnHIQQQgghcw466CCEEEIHHYQQQgihlM5BCCGEEEooIYQQQgghhBA6CCGEEEIIIYQQQgghhFJKCCGEEEIJoZRQAABggQMAQIANqyOcFI0FFhqyEgAAAgCAHJagUs6EQY5Bjw1BylEzDUJMOdGZYk5qMxVTkDkQnXQSGWpB2V4yCwAAgCAAIMAEEBggKPhCCIgxAABBiMwQCYVVsMCgDBoc5gHAA0SERACQmKBIu7iALgNc0MVdB0IIQhCCWBxAAQk4OOGGJ97whBucoFNU6iAAAAAAAA4A4AEA4KAAIiKaq7C4wMjQ2ODo8AgAAAAAABoA+AAAOD6AiIjmKiwuMDI0Njg6PAIAAAAAAAAAAICAgAAAAAAAQAAAAICAT2dnUwAAwH4AAAAAAAAAAAAAAgAAAEJ6IVciJSTEvKutv7i7vrW7vbC5vrS0sLKxsruvprewra2qrK2tt3xT672wLz0JsCn6W/aoeT++HZ/fio37cEpVqrIZddswyZux8TR0UYTw6mDTYwGh7YlUv8L3u+utGhtGj5YyeP/lXaLkxX015gE6/EQjgdlIBCxEzaPyvB4NY2Tpa7Gxb8XD3Edaxl7HCWJloBekLjRJklS9S8922O09ttTS+O/Rzze18G0Pfe559bKIvnvowcUrGIsz869/7evucYl9921Tz2qVf3HE2gGz2fKaWe498hkS7fe82r0ZlucD5HaV2Cvbb583bPo2p6sdlQwxF5GkiYyGQhmqm3clT3K62iO6QjgVN6Lfd6Bo1j8UOmK+xR3t2AmnUJkHZGL6hDPxUThfPagBtPrjYw99JsEAHjxVR8xoBVJZIXLAcxatu3cWjM17ZD0DJ2IlAFmKJJiEcd0oy15vz+US9TnSQ/63vFBiXByjSqUrtKATL3xKwSLzc/vSPuV7fTybm+s+srsfm3xk7VV+IZFOlm31oP+3IvcU9cFmn9jPftOq2zpxkZxf86R0zM1zqXe44e7lN/CeQ3oX2YqpFJkL6Wa/FIxTv9FdL24wXqKyU2Gp1UZgGzeEM+0dr52ZEEY4Wo1KTurO1G/YNweJ9fclnSG+TYUbxZAcG4OUEbxO1HR2z91qs4ZpSNiKInOOQRGId7xs94txNOeV8EmmN7v925GMMLfI1I7sJkHQPT8lEXk71NaHZTQJGkmwzHkSQKz1JKbSbZ593P9yDx3zibuPRZMAjGxgXcFIaV+a0E/LgNkdHeyv1HLK5JyrUsn3OQLVwWz81mFufy22MTXM4gIOzpPdDlcnxleiHVwQ15SIuudbe0W7fsQwZSoRcxTeXA22ElkNPAycXngfG5ze7q3rdFIP4IRlZKFJRVHqjSJTrBqX+Peh7y5n292Pkr1rgUAMIYJOTtlWvLPl6xmxuI8Rc7PpL32Po9H7RSzDccY821dDlbo7EHsXphgnUl/u8/yOZJCDNRx78yWtkb1dqitEdmcQB+gHQ5oxx9QtcgjDLWXqmydFOl9dB7xuYBHeCON0B5MfOHDUb/mgm6MOgM9u/zEsr7W2lsGMAp58DVeD9sBwKQR2usq8OdBWhxzZcrfr7tCYV82XZEmSMH2Ky5N94/naHdFU3O376r/e0WUrrWkIMm7sbng4ZYcj4Pqe8ictTDppelLwSkX97/l9BuEyiUDabMaBRy02F3ZTR+9C/OwbZcH4GvlJ8EjytwsneWmdeSTz8dG9kOg29HX2k2Z0onRwZDeKOv8j5la8PDTa+Sk4MWmWJldfdVUotzVxtWdHMCZRdEbzP2HnPO71Ws/H1EUMi8Fzv5IAHn21NqqJVphh1QjsAVdVeTUWo43c3pZ1Ex1YqwpeyZKEGet179vK5xPtPc6ur/5vW59957fWHg5HhtTmeTftbttl6BgghPr389ys6sdjOECPzv5ZbaMvIi5AztKmawpamjuKYQXagOLeyJ/mUMgemR3EtttJPqRyANFd0L1WXwpmLFMD7kIhtNaamGYUF7MfdS5ipMDpuxqn+Y9i3L4UVslpCj3geDYUKCPQbjgVeutUutbWToYjDh6OBRsxvDMw4yIQ9JuU8laS223tg5YZYrMbArbykmKeMGK8KlWZ9jb18/8e+4yg5s3H01UI/XHHqyYxH9PTXB8WG9Db7x5YQ0eFoQggHh++88eFe10N5Dib9yVgcz/RU7mJjt3vN2+7ehjxt691UMGCKtq7coUm+U4JVcJ/RkvLNZgmqBdP93jZprg5xxFGkoPsXDDXLvvkL3pnevrLbYmhzxs/5AjsbfzQ1PCHXQQUw0l3GXt2MrfVbDL+fLUPTZ+F20OJAv0uhpU3aDJbjzP35oqcEzXyMJZysQrDSSo6r9Zj7PnV9LClzfavEzz88Z6jUJrm7Bw21bu7PdzEwZKwnaf/btoqvUK0QfizDx87ynI+eWRkMo2Gg+ovO7Rpkf/4VC3xTA75k56LoHmAnKl50HtpWPUc6gGqF/3wNLXUK9vTCxr2y5ig6oeinUFwhPupGcsHSTujR165fuTy8sBmGjQvo+a0Yp6SY5qtqaQdFOUK+FVe55oAnnwNd030wvCCkL7+dbwJ2NN127Rs1yMS0IeV9VIph0VvFxXd17DIqbsb/tFn8koZ8fYeLabcHgbLzs5uTlkeQJLyPh6iQHpwpRIXA+BqqKehuueNvc2WdueOF7p1eFyiKCpNzMvdIRFTsOxvRW3G4biUy/oNu9bk7HenE6982otaNmbSgam3vQ1bDrnuVl/cbktdVETI82B0D8Wk8qKWcnbi+neJbbO2cPxPqWcxK92K0mCeFp6MDXdDn4rbKkSB/zZjzAt6Yx5CnXWM8apN76xBzIt5kRWMkf1vfVi7f/tf8ZDejP/hlGPdQffealdDXYCcqr7WQy/0dJ7tfs1ljn75PATWsH7ua9fKVoWg4pD1zgO/9UFP/kjBIo3PJQ6Y+iYPmX3AlFz/Twl7G/SHc2JKb/q+A6Um91Fjd90YpirjGsg75jHm6H1p+n7tJrwTZXd+0B3wDkErPSsEH5SXcdnX12628xicQrgeTjUZpwF+jM3ujuqK5lKi4N/dceMlnHkz5xR630JKEqyaL2W6IGVk9rm/3s4jKmnTmerckvnk8HN4aKtXKITUYdGnWqRZ8GGAfn8l/VgZAXxmLh41mnOnsP6RWvkpRhCZn7mFvVEOmZT37HPj1McnQxprmhewHS7XcTKfOnvqQy2wmYWV+zn+0GEimn4u+fnUtxtIcioD1Krf/1ybzUk6Bo5ODZQrejFuGshmFph0iIawMDgVtDmJ64LTCLww4dAMcgJefM3Mgvl0jPoBgf0VU8cjnQ6YgxbRQgN5KK9XshtGrVMOGz0Kb34qbKOMLR47B1EJda6azG5IYmzYOJgWMGXfh3edT36konLo2herMUSxrjdu31lDODKf1rql8rmK6fCspoXRDSg1mZ8Lg98CcEDWBox6xRzjpbQi6yy/7S0UGQM7F2UOorDFcLXsaP3mHO8GpQrSwj6V6KZJd6Jhtltz5SvU/08MD6+iY2TbiEqCDj59VTeq+ZaDh1KEfuD9mwJerXU7i3pnq1dtgO3DfCmKFbGyXL8ZVV3O4xn5W93dXeoN72adfLzuZQ8UdsPudarnOsvZAuQkjbXZhEHFSQj3V01PblrtUwFwn2aUV+i5zQ3nolaJWRoji28xbvtpFADQcj7v0708wTjqCfYlpMynsqmDF5UqmnaFVhql7KhLO+7EK1aJvXV++1u+omWouybr7qATuktGsp+WOaAY6Qq9vrdy9vDkfBUAPozNLYb+OGb+EAjoD88er7zALJxAn2xs9AzEYVmv4DoLI7P3N+lhr9u+jhzilCNsav/NPll86kjV0B27YDdOOVeWYvXCDhfv388bgfp6N+Cu18F8U/VnoDDPRRJmdCE7Rvj0+gczxUn3xH2l7EhSGDqObOjj/63HKoNNPf7KfLUpTLkvKu5k3ef0AACrYkziqEkRli3k9R2S3I8GyCDjXhxpJmXNvK75gmqdkkVqEjqQl6WeuikZaxOhMPJ9Ph6NtXbDOxtYJcL+oR1lHmjderY1pxTZG9ALW9YrdcEwo/7fc5eZ49W9yfaHGFP7zbtPqrhHGzcqFDPo0+njesrieGaCIc5sd1kxgxVB3GvEn6byxNaVdQJhM03PjqVCXl5pJ3qnHlxqAz/249rcn+kz6LqRw1rYMsI5Q5oFY55V8DIoncP3hjGyAvgn50LcTDBiCEM7nBWwhLNMVFLHGauOWdqXLxz5WGxDDlwnE/sZsbSdCV6LHaoaXQJ8knng+z9qXoKso7Y02tENene6FLhIE0Q9y77n3br9fPv2JD0cjx16bSjq1funaHbOyN3tPu+dz6GJ27m7Bl6YFK4w8z5nfvM6NWoxhvhr7jMjOTnOa55Dk+ZnWolgUMYIHfvaE67DnrLp+R1OwUmA1Diit2Jg9t2lkhMaVPILj4umDh8eb8VReCmxcenUHEJIsnTkLQCOCiVcpyq6CG6CWDjcVqbeKk1MJlbAAP6LHZwN+x5gVfDHZuh4vVK2Phk5kSPejjolUM+XZcEFY8SqE8Z399/NjN18kiV2cxznI7pmm0yPxn7v0zj240zuc/CiTRNUNLs/J5xwO7cvO9+UIwFyvAw5S2GFqNRd3QRX202TUvhRo+5rDROuKRLy7Hyn7VH0Zqq84RanIOgVtbUZBRUcWJlivJRnDZdP5D560jlYtH6+HfkQYeSVaMgUNzeJPfGDcEm73MYrDkDI3nsdXDS9S9ArSdDf7MLk8wI2OkW9MzXLLINtKwtN1jaz1hXeFbUfJld0m1f5GH6M8bNve8yHxUmRecS0R1gDVK7WTHRDGMD5nK6hB6kv3nFeHfSkq3U1Tz86vxfxLpft9EjCZQ/MM15LaNrp9prEqiav5ULXY8POk6gjOp1tOndjWyvm9VH7D2uCikG10s930GsIyzCmcvoc2outmxiHYC/dkVo7UTimb2UmVySzkroiFx5sze+S725O/TTwx8ua/FZ009kjWNk4FnTvKzS4ZAmivs03D52P1rjxaDK2ec8gm6/oL+8FiZasqXd6slGjrk3TctwFK5JNKOXmXeOMe29oQMacVzqOf4s5VbmQE5Ph415PNqTO860aL1oyT+8sPl1zfybt3tBkXzerDcHatAwqbectvCpGZOSTyyvRszkIJyFfnULj9lczmVDqWbK70tBy8nvp1bVeknqM33Ro7cumBh5a3WRj4AjFagT+hoy++pKtFzlHpiw3ooWAzHWKwGd1kVH9hm85u0levom53573volOEY6hpaU1TIUpp0FxAc1SMEM+OLUcXF+aSd/2z2tyXjto3OFd10yxRGpX99zH10UaZbzHZaKBME99rbfOUnmo8fkp3gOKS9f18bzQB97VO3Y8+8llzA9HltyTWkhD7SsguW8RtNfKjMQjXz7kCpXuRGRYqjDAt87pyjpfsW1O5Qr+Ot1I8/QpQW9E/iYi7nl0BzQy67MFtU5kxHxkKdY0nFgd/+O8EuQI+9h2337ea6/plYbPLMBk4ZURE/J0nT6ZzdOBNpFN7Rfd7es9xzP/BZp8xx+k/+Ry1riApU03BiGXqcjtMrP63FnkzHGmjBE7CAV6bTFii0OOzKHBCMYa6C4REqG/aUk5jG5fs9igaI0Xc31NKaZ2XM5P7RMK2sHV6kRimjND+cnQS3YwKmR2OSo5OeB0mtF1+5oCHirdJG/gUUF6mZFf4RUr07xdgYFU1zo31yZkWJdkgTOGGfmGY562nmn1CzH0+Q7ZgnYjGr8QzWEgUNePnrcHJYzcvObFvYMkFwepNq0sHHYLIUp4vsx+79xVbnANYbdCUZ/Wh4Yi/yd+zXM/swdR5zLEjpx60NpilAx5sQmtdAoC0W+86/M24u1qRHLYocrh29Mn7JEfaJh42x0CzX/ORv96k5Nbsw7YaxCj6MtbdL4K3Wg13MthZC3zD1pRectjbGKOjd48I4KIhWQvklRURbQ4RnFW2ci+MnN6v7WHqCOMp7wQoo9LkUOPE7OPONmk4iqXT6ACth0X8JwF5pp64X+HG6f6lbsyuhqf7lHV5M/iaiIxiqcPCdfAK3/ONj6fPZ2k69vnkMZVBZJH+WsAKmeiBScZHiF7UU5OmCguI6Y5KtBH2kRn8edZDlzjmRQz4dxq1QH++dy4JGhLKGUxQgr4uq3RSp8gh+kmIqPVu1ajC1aKokknSSzVlbKOqHJsUd65FVvS43Z9fis24OMC4Q4/ZeKDhHuzn2+vpmlvFCpniRX1YGlA9TpyJkGU+/FxWLC6re17u36LfkjML718yfJyYIOibHSdtq+tgUE93uIC2QP74M7QDtq3ZlJO1aXuxjSR3W2sOCX6sDgScif8tIuoBtwuIxB/z6I8p91pttwLWqAHSQRaoviTxnb+ydz46qgmAJPAu9R8lScYcu7tsZkC2xadrAtMyZIgM9K75pb3NMZ4Nh+Zb49H6KHJpfdQatTUUV2YBnspnJeXF0I5Z3qrNcft+3tBsIouI31eIedpdFmvv9dGmONNceGcGg617n0hzMOkb+vO+mmIzC0uzPwtC2BKa83LigiLLwchwvk/530Mk1ZsN+zyjAKrNwLt5xcw7DieUwbKjFCYeFGqlB8zHb3+1uRL02YLCt6p3LhoaFNAyja6lN7Y8RgpN6N7db2EtNAjLUWRIhhGGY8G248Unjd7fPfXvq8Mhs1vSToMBBwbnkM2/Qw7plb28+2cYTEJDiundIXmsNbwKT4JRH/FIlfWOur8XJkbsKZbaltCzgOMJocG4ffyur7Ro6DNT8MpHqaUzCuXDK+glV5SHJWRPYGMSedIaJB8Illzhafu52nrdAsiLhL6K9euBEf2kgX6nQ6pUx10HpncBCfABRQaDm8pT9heo957Iztqiejc69i0UpKlBjGqvzO2P9ZQf0iu2i/niJpbmDMM9cMB/DdmazethGG6Mtn6K4mlxmFv9HScj0n2TvWkHjAXQE+q10zsF8ZOIU7P1ZiVG+EaO52JZZNxH9x4BefO4pZ6zMwU/EjO9HOhqLB36yRV5Dyf5h0VFiPs7OThuFFGd4anLoK4K2wD9B84fKTuvmnNgfZPW/MkkwU+idz4KDkuoHBww0Py8XDGyJFFzI4Te2xA5Mw8RRJkViZt2XzfG+78U8p6mrCfodcQzk3EJUB8A7fmwjHYjd9rb17RJUvB4vmdb6lF71KKh7dG1TUVd7FpPl2OedO5tcgOJUydCc8qxs2F5O5P6nXnNo6bnHSY6qOWIW3YzO7r5cN2IftBU4VQoNtr3DgjOokSXwORrs9ULMiTefjzfTHBt6ln8zg+quoKDZ5Z3IgX7MchVAMxSOGRq25zzPKkJGZzIAfrIks5URHRtUL+/5+2+XHOWg9vyEeWuaU7W3VD5u17KAwkUfgJLmq2uaAbR8PululoySBH6bSBEMS/95KFkXs3n1w6FQClvDnR/l6JtUPnYc4son26+FuJDwPnOqh+DNR1yf4xhRPqGq1FDZOsC83PoVowdVJvwxXai1FGtF+P8Vls1b/qKGEp4C9wfUbrUrVO4wBeSdyIF+xNIRUt0D2KJeJ122S245g3jxMR2BwblqQWHA6KjIcznqQztR7jFvL9+zu3fTuOL9hnBQM35/dPQXJwJPPhSjsDRTP7vzobo2fi7tECmJ17xS5Em5nzZ/VzUtYEw+e3pP2JX2yCGtxrV/huimvGE9M3+kiNIQdcmuG8uETH8XuPWzooycwuey3gjqSUhBQ4bV1OxutEMNFMZQ/M9uOYRpPu0AwQEVNeAV453EiS3KVQgon4SFmweeQy5q6N7Dk7Nw9k1L3WKXNqNMjOLt5fX/3Nz0rHEFfZ83ww/f/Cf7YJQ5aKQ6ZM0RyR+qmEH8hSe2ZVpfPMtao+E28spWLDPZMMo1l0rSaJ/CdL10tyB1imCsQuD7V09gn1wQQvFIFn0uHco7FBFnWdR7fZoeHTRhXdxZ/GnOcz0+y9kOd5cXBw7qNAiXe9hjmyB9rHjpgjJ48GBl40/igc8IhdGAhZIqAoyoNnN7bHirlHnSEzNxIbmfYisyIJs+h921fdUb+VG0pPYwZ5H/qfx0zfKA652nTspd155ZlH5Vi73uadFxlHVEnvZX+y5zSFPnb1xDyDtdyxkNpN1io5rVxQT3RVCUu+XhfCPQ1ZTy5lcq7ZRZXhLj5k3wRPB2Lc5+p3cVuTW0Vo+tXJbl8hGiQ2iJVd75DD+ZfATVywVankRvHkH+dIP47HPC50N1c4l+0AT2dnUwAE2sUAAAAAAAAAAAAAAwAAAHPYBS0SsKuss6yoqbGvtLKsqZ+mqKNy/ggcFilLSGjBQJe4wNO9MTZOoMkgBvUirBR0SRJG1mM3RGlqqg/N68uU+T/eX/+wK+YA3LgesNgyUmzsZ4rOXOjCJBax7lDfwHJ1+Bo5EC3IYPy1uPGaJeSMxSzBIFdD9On7ITQx33VL/BlKf3HJsc3hK0svD7Gz2DJ+msNmzA4KJl7UMhhsMQmnkhk5PjknnDy+200zr93vpNZcE6gb07JkkjZjNn1etpihadrO1gH++BuWMLsU0KqCwyPEo/PEioxai2gW25lmKxVThAZVtv0Qj3/ow/MfKv/3b5iV0C3NIAj47vTdX0L9YckMvz/dpoTMG05sfyg4rl7n6iTNzdr9RXTtokBYY/48CuGSdGHK0rpfV8IaHryeEI5ULsxenwEfQj7235c2EpddAE97Tt3s5fS28poNDgfe6IvmmF2ZJQ/h5GWQVeS2BzrFUy5/zswOr4f2rtU7awDe2BtWMY9xmEFBjRAP9T4vGZ1rtCD1HLVMS4oiCcrqwdjoTH+Pv4U2vL+Wt/WH+Pf0lXro5jSkRgst5pRrMli95BhyLOTXa0rjmtXuYAhFZa7g0h1dWT+1Z3pMnHfE67/v5vNqs5+1y8metYiOzmiS1Z/VoRJSuVuylJjSqqrTynB2a6zXp9+bkkIRrkoDpVbTyJ4uU8qFyB6a40/G0YMBcv5y2Ua58WpZhmgd3qgbapBfSpjVLoycePS9B2NkzNtshrk3tq1lJUkS5sSxdx7tnuO42x+E/G3HlcPovlo4mhE6jK76N8gYdh8jDbbCWANbg7R1u8r5PA/zfn7OWfR06ubM9H5q58SMCpr3g93t3DPKZ9NYib4FlzllOoXjUdYOu/moc3+X5E2SbOjFeb9jibnYG5fZ2q0e+1pmVEKPyAmUXTEBb7dJ3SZrTB4eSbLpB7NWELKUOrIxmkA9nRveiBoYkQBQWNjBTrQnLw8ddscgYmeSma2btE5SJBhFoPpjam2jfonnekf1vqUzzz/WE6B3KnhxvniSrnnn7vNkYMIN6CRypBxdc9F5FQZ5O3DRm1CP2eo921k/+Zp8WuOtfoh4VF/mXUj3gpypn8fpVs6rMHL7tEaqQwzqV2fCELniztaPJLusK1Kj3sm3CD3RTA7qmIgypYfROTJj8sMBmtmQtNJpr+QArkXQvmjKdYLPQWqLErkeI1ceOjHaOCfrtJx0iD3mKVITZmXAbwhq9Ss9V1d5ts3XUZmet31RkFJpQz367l3lVVecqUqfPLThBT/sfgf70iJqcOB7XXarWrdxxV34GVL27Z1r+VI2yx7p6RN9e4wZ3D0UVqOUXoZ49pGRMZwih9GaIcy3I7LsXYs7RMaGhtgYOQqOFdfczvoDYDjgYlShlFtPi9aVI8LtnlEDnngaWCCPEG42ZuR6bJkfdHfOnIgRG8K8IoK1LkhiEkaBaJG/jRuO/FNrXpdgu+/nqXuYEXU99GPnk8nxwsiPdnSMQZNMyCYYmb8XYkbIE9wYDJVDeORv6QkI7TmvjmuX/TBiDvLvnXW3j319ivIoudn6iZk1215wyd1LacPDF6mTP7I/k9XG7Xt33KOBiXBLMuiSayaNuMYsF9iCiXfFjOisWCPUhEN9Ad5Yys5AAChFcAczcPgGUh42o7N+jtyQKYDCCGolSZEwcwCWyfW8G5/v0Tw9znvos6YNToy+DudxpkPB9fRLAytu6o5dzRPmNne/JapSEqep2eANxp93EtHLk6IOdS5zveL9Dq24JSl00z+XZzSUDHUBL68w/i+DIpNqXc1pE961XhaNi1leB9GT1lE0xRwe50L3cfmk4BQ1uB6oh2vCLdwR5yQf5XYIZUHdTnBpoeK0A954UhaC18pmDhJi+7E+ELe6D5Ft505kBGspkpoEmRFAVH/7f+Fj5jep6d8r8fi7jGAB3gsl9yO/IJ0ufHknfiFQTk60RHSvyu6X1L3yvQ+Ea3yZNunm9Sc1Nng9MBU1HX3NTWx6m+brnoP3qGgQXnaeO0jgG6waRUkZBTjvEZvSLzDqMG/MaD+psrhgHomZNeqIXQhBDx2jdjSTt4EhJsNmt2m39Kb4Xu28aXeEMALeeLIPzOva7ZG0SP4gzuuDiFX26jlG7grblmBVUZJgksiA+z99fddvIzxthd2u8w6z8fYobe9N71DSMUEQVyfPP+BRaZJwkv7KMjVbzOXhjDJ6NuYNYeQ6bOxSZO0p/pEJPenBPiqmtH9zR0PbWAXxOWNFhN/mMTXWbrfHrTDknpjTF04HKdxePXZNvQ0T76iGeqnRAx/1bcj5mPzk3Bwhl9k++gHXvfejOj7gvFBoJb+1SQLeiCIOxCN1OYOUqZHYDzqXyF3zYQMR82asVUWRJAkjA9Qz3udfsvBzH1/U78Y+43jmJlEkhXkq3K03AqJcjt5aw7K60qxt66q8Qq1ZFYL6scKo/hQns/bp3gqnw+MMy7KYertAnVxPuePaOe/S05NMWWWEKlcHqheO7NsFs9AvqKZrWLXi4tX0w+6Ku69NukB2uRBlRCMh2B7CAl3Ykfu047BBlYF9RVG2ZPREImK8Na0B3phCD8htdKJJldxJofsAQcpXk0mrZcO8pEhokEUBatPqqbe0jphoIt6DWv1zeFlBzw52tsUNI8lz0+c+xOHTS9of1jRePtmUGy0oGGbu5UolzI/F7iU9DK5Qz6X3ZBNe27ubPUoiLpcjPR2p9WYdkd7D3McuhFUotX/qA2S1ejvy88olDrI3Y1LCpABaa8xjXIvaEKvMcYifo5r/0xGzIF05uJAct6r0BjolGt6oolvEa8zNmFIg98ThPkCvIdOpE7qdhXVRZI6YxACU8Dy9XdOOvpU0NTdUPj3nIYOknsd80HYzHZt9mZLEpls2UnwzwwH/qrKZJNHgrotmYVOVAlAp9FvZ3izUSHvcmuiF+NhUaOe3x7NeR0kh5kPVQKjZOChZNYltx8P+hUgHEzI1U+Yms5woUejFPqtNBGXRwsE7JPMqZA5hXZ2YpH4CriymNS+0ElPeqIJPzD34Thtapn9YIt4D2BxjeyBBp8YoKUITWRmgZFUIw9n2W2ruebU0d/1awe6Q8cCYkg1/78nn0DM9VyuQ52EjDpwGHTIk7Am1Z8w2kh3XzKyN8nbjFX7QZOTCKrjCYBfj3m20TtpUosY+kkm/E/JNUIL0YSQ8wtk8a9LSbim9aojS6uisdGCcB7eC565lagUTq+doJTQNeUwR0B7eaJJ3xGO4GUNAfCmFeaCx2qsdYG6lZaSoSWo4AiDX9yaqd7caqiUn7Ed0cwhll+vGp1qiBx9P6wcV6PqpbKzpkx65gw4zTrAUvVfMupGgOHnduSvfLWRmiUa0pmk5993HX4iyU5c8hG5i0u6RgkbL7HXL8LVwHSwTVHNrlRyKYJVFgzh3nPbiyIMJaQoYX44cQv0Q5HW0tiN/jmuh5vQ7/fKahG0A3ngyL8Rt9EUhkPtSmAewvbU5tG3D9qkXK7VIQoOMAkCMugfTvs2+PfjVdoR//YcDhu2XeT6cApAljVqT+4PGXFLj7GXO6VBzhdH4rKaXu+lJ7gyE8MyISJ05syWvpf974Co58kf8yNRi54y5FUfYM7on4yl35ZEoD4gvR4z2fRlmBT/k3CpzwUyygl10q+dQ1oNBqqDeTxX1GNaqXpdCiwGPHevUMBcA3oiKT8At9Mc00S80rsgDYOmEHtY2WFKmNDQiCwD4Xec2/NmtcX0/2mHoo/BqFbqX/2VgCGvj60vG/HGbV7A33x+PVySv4ScOzCcK287h79c1TtocHV0s7UbHA4rl45py0qbqMmkfjUDUk7yxh+aQ11IIXPzOG5Vo2LMMJx9oAsnp3THnV5xpkKLVVMWgI4DR9gEcp7TP1mO0K43rIXNtFWg0AN6oul4Md7FwG8jRDAAkl8CWObMCAACmL68tnJ3PCQGMf05Xx7Buv769vfHIK3jrxQmEZR1oqGlomPxnRNaQO529WpUY0klhXVlbX39WFHpx6ejywpx63Oehn1wx88YC5k3kurMG5w3eAFMVNB9IgAXABA==",
}


const TWEAKS := r"""# Wee Johns Tweaks for Standard Procedures
# https://github.com/ohsafety/weejohns

extends Node

const VERSION := "0.7.0"
const PREFS := "user://wj_tweaks.cfg"
const DEFAULTS := {
	"fov": 85.0, "steady": false,
	"cross": 0, "cross_colour": Color("7dff8c"), "cross_size": 8.0, "cross_thick": 2.0, "cross_gap": 4.0, "cross_dot": 2.0, "cross_turn": 0.0,
	"cross_line": 1.0, "cross_spread": true, "cross_own": {},
	"res": 720, "tex": 0, "sun_cheap": false, "smooth": true, "upscale": 0, "lod": 1.0, "sun": true, "sun_far": 1.0, "sun_atlas": 0, "lamps": 0, "ssao": true, "glow": true,
	"casings": true, "blood": true, "marks": 128, "fps_cap": 0, "idle_fps": 0,
	"keep_up": true, "log_slow": true, "seen10": false,
	"updates": true, "auto_update": false, "click_through": true, "fit_names": true, "dark": false}

var prefs := ConfigFile.new()
var layer: CanvasLayer = null
var win: Win = null
var view: View
var speed: Speed
var textures: Textures
var teams: Teams
var watch: Watch
var tip: Control = null
var cursor: Cursor
var updates: Updates = null

func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	if Engine.has_meta("wjtweaks_loaded"):
		queue_free()
		return
	Engine.set_meta("wjtweaks_loaded", true)
	Engine.set_meta("wjtweaks_node", self)
	if prefs.load(PREFS) != OK:
		var old := ConfigFile.new()
		if old.load("user://wjsp_prefs.cfg") == OK and old.has_section("tools"):
			for k in ["fov", "cross", "cross_colour", "cross_size", "cross_thick", "cross_gap", "cross_spread", "lod", "sun", "idle_fps"]:
				if old.has_section_key("tools", k):
					prefs.set_value("set", k, old.get_value("tools", k))
	if prefs.has_section_key("set", "scale"):
		var was := 720.0 * float(prefs.get_value("set", "scale"))
		var near := 720
		for h in [360, 480, 540, 600]:
			if absf(h - was) < absf(near - was):
				near = h
		prefs.set_value("set", "res", near)
		prefs.erase_section_key("set", "scale")
		prefs.save(PREFS)
	Ui.P = DARK if of("dark") else LIGHT
	view = View.new()
	speed = Speed.new()
	textures = Textures.new()
	teams = Teams.new()
	cursor = Cursor.new()
	cursor.shut = close
	add_child(cursor)
	watch = Watch.new()
	for part in [view, speed, textures, teams, watch]:
		part.m = self
		add_child(part)
	if not get_meta("bundled", false):
		updates = Updates.new()
		updates.key = "tweaks"
		updates.folder = "WeeJohnsTweaks"
		updates.title = "Wee Johns Tweaks"
		updates.version = VERSION
		updates.get_opt = of
		updates.set_opt = put
		add_child(updates)
	print("[WeeJohnsTweaks] v%s Ready" % VERSION)

func of(key: String):
	return prefs.get_value("set", key, DEFAULTS[key])

func put(key: String, value) -> void:
	prefs.set_value("set", key, value)
	prefs.save(PREFS)
	speed.soon()

func put_all(what: Dictionary) -> void:
	for k in what:
		prefs.set_value("set", k, what[k])
	prefs.save(PREFS)
	speed.soon()

func sound(_id: String) -> void:
	pass

func me():
	return Globals.get_player_by_id(Network.steam_id) if Globals.main != null else null

func cross_allowed() -> bool:
	return Network.lobby_id == 0 or Steam.getLobbyData(Network.lobby_id, "wj_crosshair") != "0"

func _process(_delta: float) -> void:
	if Globals.main == null:
		return
	if layer == null:
		layer = CanvasLayer.new()
		layer.layer = 1061
		add_child(layer)
		layer.add_child(view.sheet)
		if not of("seen10"):
			_show_tip()

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_ESCAPE and win != null and win.visible:
		toggle()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F10:
		toggle()

func toggle() -> void:
	if layer == null:
		return
	if win == null:
		win = Win.new()
		win.m = self
		layer.add_child(win)
	win.visible = not win.visible
	if win.visible and not of("seen10"):
		put("seen10", true)
	if tip != null:
		tip.queue_free()
		tip = null
	if win.visible:
		win.go(win.page)
		cursor.opening(win)
	else:
		get_viewport().gui_release_focus()

func _show_tip() -> void:
	tip = PanelContainer.new()
	tip.theme = Ui.make_theme()
	tip.add_theme_stylebox_override("panel", Ui.box(["ffffff", 0.0, "ffffe1", 0.4, "f7f3c8", 1.0], Color("7a7a66"), 7, 12, 8))
	var go := Button.new()
	go.text = "Open"
	go.focus_mode = Control.FOCUS_NONE
	go.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Ui.dress(go, "main")
	go.pressed.connect(toggle)
	tip.add_child(Ui.row([Ui.pic("logo", 26), Ui.stack([Ui.text("View, crosshair and graphics", 13, Color("0a3a96"), true), Ui.text("Press F10 to change them", 12, Color("1a1a1a"))], 1), go], 10))
	tip.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE, 14)
	layer.add_child(tip)

func close() -> void:
	if win != null and win.visible:
		toggle()

func restyle() -> void:
	Ui.P = DARK if of("dark") else LIGHT
	win.queue_free()
	win = null
	toggle()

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
	"heads": "<defs><linearGradient id='g' x1='4' y1='2' x2='19' y2='22' gradientUnits='userSpaceOnUse'><stop offset='0' stop-color='#fff3b8'/><stop offset='.35' stop-color='#f7c93c'/><stop offset='.7' stop-color='#dc9a14'/><stop offset='1' stop-color='#f6d060'/></linearGradient><linearGradient id='h' x1='5' y1='3' x2='18' y2='21' gradientUnits='userSpaceOnUse'><stop offset='0' stop-color='#e0a21c'/><stop offset='1' stop-color='#ffdf78'/></linearGradient></defs><circle cx='12' cy='12' r='11.9' fill='#a86c08'/><circle cx='12' cy='12' r='11.5' fill='url(#g)'/><circle cx='12' cy='12' r='9.7' fill='#a86c08' opacity='.55'/><circle cx='12' cy='12' r='9.4' fill='url(#h)'/><circle cx='22.60' cy='12.00' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.47' cy='13.66' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.08' cy='15.28' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='21.44' cy='16.81' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='20.58' cy='18.23' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='19.50' cy='19.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='18.23' cy='20.58' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='16.81' cy='21.44' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='15.28' cy='22.08' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='13.66' cy='22.47' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='12.00' cy='22.60' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='10.34' cy='22.47' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='8.72' cy='22.08' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='7.19' cy='21.44' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='5.77' cy='20.58' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='4.50' cy='19.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='3.42' cy='18.23' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='2.56' cy='16.81' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.92' cy='15.28' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.53' cy='13.66' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.40' cy='12.00' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.53' cy='10.34' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.92' cy='8.72' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='2.56' cy='7.19' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='3.42' cy='5.77' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='4.50' cy='4.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='5.77' cy='3.42' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='7.19' cy='2.56' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='8.72' cy='1.92' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='10.34' cy='1.53' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='12.00' cy='1.40' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='13.66' cy='1.53' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='15.28' cy='1.92' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='16.81' cy='2.56' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='18.23' cy='3.42' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='19.50' cy='4.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='20.58' cy='5.77' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='21.44' cy='7.19' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.08' cy='8.72' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.47' cy='10.34' r='.27' fill='#8f5c06' opacity='.75'/><g transform='translate(.35 .45)' opacity='.6'><path d='M6.300 8l2.500 8.200L12 9.800l3.200 6.400L17.700 8' fill='none' stroke='#7a4c04' stroke-width='2.100' stroke-linejoin='round' stroke-linecap='round'/></g><g transform='translate(-.2 -.22)'><path d='M6.300 8l2.500 8.200L12 9.800l3.200 6.400L17.700 8' fill='none' stroke='#fff6cc' stroke-width='2.100' stroke-linejoin='round' stroke-linecap='round'/></g><path d='M6.300 8l2.500 8.200L12 9.800l3.200 6.400L17.700 8' fill='none' stroke='#c07f0c' stroke-width='2.100' stroke-linejoin='round' stroke-linecap='round'/>",
	"tails": "<defs><linearGradient id='g' x1='4' y1='2' x2='19' y2='22' gradientUnits='userSpaceOnUse'><stop offset='0' stop-color='#fff3b8'/><stop offset='.35' stop-color='#f7c93c'/><stop offset='.7' stop-color='#dc9a14'/><stop offset='1' stop-color='#f6d060'/></linearGradient><linearGradient id='h' x1='5' y1='3' x2='18' y2='21' gradientUnits='userSpaceOnUse'><stop offset='0' stop-color='#e0a21c'/><stop offset='1' stop-color='#ffdf78'/></linearGradient></defs><circle cx='12' cy='12' r='11.9' fill='#a86c08'/><circle cx='12' cy='12' r='11.5' fill='url(#g)'/><circle cx='12' cy='12' r='9.7' fill='#a86c08' opacity='.55'/><circle cx='12' cy='12' r='9.4' fill='url(#h)'/><circle cx='22.60' cy='12.00' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.47' cy='13.66' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.08' cy='15.28' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='21.44' cy='16.81' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='20.58' cy='18.23' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='19.50' cy='19.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='18.23' cy='20.58' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='16.81' cy='21.44' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='15.28' cy='22.08' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='13.66' cy='22.47' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='12.00' cy='22.60' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='10.34' cy='22.47' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='8.72' cy='22.08' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='7.19' cy='21.44' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='5.77' cy='20.58' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='4.50' cy='19.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='3.42' cy='18.23' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='2.56' cy='16.81' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.92' cy='15.28' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.53' cy='13.66' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.40' cy='12.00' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.53' cy='10.34' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='1.92' cy='8.72' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='2.56' cy='7.19' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='3.42' cy='5.77' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='4.50' cy='4.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='5.77' cy='3.42' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='7.19' cy='2.56' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='8.72' cy='1.92' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='10.34' cy='1.53' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='12.00' cy='1.40' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='13.66' cy='1.53' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='15.28' cy='1.92' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='16.81' cy='2.56' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='18.23' cy='3.42' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='19.50' cy='4.50' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='20.58' cy='5.77' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='21.44' cy='7.19' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.08' cy='8.72' r='.27' fill='#8f5c06' opacity='.75'/><circle cx='22.47' cy='10.34' r='.27' fill='#8f5c06' opacity='.75'/><g transform='translate(.35 .45)' opacity='.6'><polygon points='12.00,5.90 13.53,10.10 17.99,10.25 14.47,13.00 15.70,17.30 12.00,14.80 8.30,17.30 9.53,13.00 6.01,10.25 10.47,10.10' fill='#7a4c04' stroke='#7a4c04' stroke-width='.6' stroke-linejoin='round'/></g><g transform='translate(-.2 -.22)'><polygon points='12.00,5.90 13.53,10.10 17.99,10.25 14.47,13.00 15.70,17.30 12.00,14.80 8.30,17.30 9.53,13.00 6.01,10.25 10.47,10.10' fill='#fff6cc' stroke='#fff6cc' stroke-width='.6' stroke-linejoin='round'/></g><polygon points='12.00,5.90 13.53,10.10 17.99,10.25 14.47,13.00 15.70,17.30 12.00,14.80 8.30,17.30 9.53,13.00 6.01,10.25 10.47,10.10' fill='#c07f0c' stroke='#c07f0c' stroke-width='.6' stroke-linejoin='round'/>",
	"rocket": "<defs><linearGradient id='b' x1='8.500' y1='0' x2='15.500' y2='0' gradientUnits='userSpaceOnUse'><stop offset='0' stop-color='#9aa6c2'/><stop offset='.35' stop-color='#ffffff'/><stop offset='1' stop-color='#8a94b2'/></linearGradient><linearGradient id='r' x1='6' y1='0' x2='18' y2='0' gradientUnits='userSpaceOnUse'><stop offset='0' stop-color='#a01c22'/><stop offset='.4' stop-color='#ff6a55'/><stop offset='1' stop-color='#a01c22'/></linearGradient></defs><path d='M8.700 14.500L5.600 19.600c-.3.6.1 1 .7.8l3.200-1.200zM15.300 14.500l3.100 5.100c.3.6-.1 1-.7.8l-3.200-1.200z' fill='url(#r)'/><path d='M10 20h4l.7 1.800H9.300z' fill='#4a5270'/><path d='M12 1.500c2.700 2.300 3.900 5.700 3.900 9.200 0 3.700-.8 7-1.700 9.600H9.800c-.9-2.600-1.700-5.900-1.700-9.600C8.100 7.200 9.300 3.800 12 1.500z' fill='url(#b)'/><path d='M12 1.500c1.700 1.450 2.800 3.300 3.400 5.300H8.600c.6-2 1.700-3.850 3.400-5.300z' fill='url(#r)'/><circle cx='12' cy='10.600' r='2.200' fill='#59627f'/><circle cx='12' cy='10.600' r='1.650' fill='#2b7de0'/><circle cx='11.400' cy='10' r='.6' fill='#d6ecff'/><path d='M11.600 14.500h.8v6h-.8z' fill='#a01c22'/><path d='M8.500 15.600h7' stroke='#c7cee0' stroke-width='.35'/>",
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
			var body: String = fan(id) if id.begins_with("fan") else PICS[id] if PICS.has(id) and not ICONS.has(id) else ICONS.get(id, "").replace("'C'", "'%s'" % hex)
			var img := Image.new()
			img.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='%s' stroke-width='%s' stroke-linecap='round' stroke-linejoin='round'>%s</svg>" % ["none" if id.begins_with("fan") or PICS.has(id) and not ICONS.has(id) else hex, "2", body], size / 24.0)
			_tex[key] = ImageTexture.create_from_image(img)
		return _tex[key]

	static func fan(id: String) -> String:
		var n := int(id.trim_prefix("fan").trim_suffix("u"))
		var top: String = ["#d8444f", "#3f78d8", "#e8b33a", "#f0efe8", "#7b52c4", "#35a07a", "#d8703a", "#5b6b86", "#c94f8e", "#2f9fc0", "#8a9a3c", "#b8303f"][n]
		var skin: String = ["#f3cfa8", "#e0ac7e", "#8d5a3a", "#f0c49a", "#c68a5e"][n % 5]
		var hair: String = ["#3a2a1e", "#1c1a1c", "#8a5a2a", "#d8b46a", "#5a5a60", "#a8442a", "#2a2230"][n % 7]
		var arms := "<path d='M6.5 15.5L3.600 7.500M17.500 15.500L20.400 7.500' stroke='%s' stroke-width='2.800' stroke-linecap='round'/><circle cx='3.400' cy='6.400' r='1.500' fill='%s'/><circle cx='20.600' cy='6.400' r='1.500' fill='%s'/>" % [top, skin, skin] if id.ends_with("u") else ""
		var hat := "<path d='M7.700 6.800c0-3 1.800-4.600 4.300-4.600s4.300 1.600 4.300 4.600z' fill='%s'/><path d='M6.800 6.800h10.400' stroke='%s' stroke-width='1.200' stroke-linecap='round'/>" % [top, top] if n % 4 == 1 else "<path d='M7.700 7.800C7.200 3.600 9.400 2.200 12 2.200s4.800 1.400 4.300 5.600C15.600 5.800 14.300 5.200 12 5.200s-3.600.6-4.300 2.600z' fill='%s'/>" % hair
		return arms + "<path d='M4.500 24v-5.200c0-3.600 2.800-5.600 7.500-5.600s7.500 2 7.500 5.600V24z' fill='%s'/><path d='M9.700 13.300l2.300 2.900 2.300-2.900z' fill='%s'/><circle cx='12' cy='7.800' r='4.300' fill='%s'/>%s<circle cx='10.400' cy='8.200' r='.6' fill='#2a2220'/><circle cx='13.600' cy='8.200' r='.6' fill='#2a2220'/><path d='M10.400 10.100c1 .8 2.200.8 3.200 0' stroke='#8a4a3a' stroke-width='.6' fill='none'/>" % [top, skin, skin, hat]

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

class View extends Node:
	var m
	var sheet: CrossSheet
	var after: FovStep
	var _touched: Array = []

	func _init() -> void:
		sheet = CrossSheet.new()
		sheet.t = self

	func _ready() -> void:
		for last in [false, true]:
			var step := FovStep.new()
			step.t = self
			step.last = last
			step.process_physics_priority = 1000 if last else -1000
			add_child(step)
			if last:
				after = step

	func _process(_d: float) -> void:
		var held := weapons() if m.cross_allowed() else []
		var mine: Array = []
		for h in held:
			var s := style_for(h[0], h[1])
			if int(s.cross) != 0:
				mine.append([h[0], s])
		var guns := mine.map(func(x): return x[0])
		for old in _touched.duplicate():
			if not is_instance_valid(old) or not guns.has(old):
				if is_instance_valid(old):
					for c in old.crosshair.get_children():
						c.visible = true
				_touched.erase(old)
		for gun in guns:
			if not _touched.has(gun):
				_touched.append(gun)
			for c in gun.crosshair.get_children():
				c.visible = false
		sheet.guns = mine.filter(func(x): return x[0].crosshair.visible and x[0].crosshair.is_inside_tree())
		sheet.queue_redraw()

	func weapons() -> Array:
		var out: Array = []
		var p = m.me()
		if p == null or not (p.avatar is Human):
			return out
		for side in [["right", p.avatar.armR_manager], ["left", p.avatar.armL_manager]]:
			if side[1] == null:
				continue
			var item = side[1].attached_item
			if is_instance_valid(item) and "crosshair" in item and item.crosshair != null:
				out.append([item, side[0]])
		return out

	const LOOK := ["cross", "cross_colour", "cross_size", "cross_thick", "cross_gap", "cross_dot", "cross_turn", "cross_line", "cross_spread"]
	const HANDS := {"right": "Right hand", "left": "Left hand"}
	const GUNS := ["9A-91", "AKMS", "AKS-74", "AKS-74U", "AS VAL", "GROZA", "KEDR", "KIPARIS", "M5904", "MP5", "NAILGUN", "OSA", "PB", "PM", "PP-90", "PPS-43", "REVOLVER", "RG-6", "RPD", "RPG-26", "RPK-74", "SA-26", "SAIGA", "SAWED-OFF", "SHOTGUN", "SNUBNOSE", "STECHKIN", "SVD", "TT-33"]
	var _own = null

	func own() -> Dictionary:
		if _own == null:
			var saved = m.prefs.get_value("set", "cross_own", {})
			_own = saved if saved is Dictionary else {}
		return _own

	func gun_name(gun) -> String:
		var point = gun.get("interaction_point")
		return str(point.title) if point != null and is_instance_valid(point) else ""

	func style_for(gun, hand: String) -> Dictionary:
		var o := own()
		var called := gun_name(gun) if not o.is_empty() else ""
		return style(called if o.has(called) else (hand if o.has(hand) else ""))

	func style(who: String) -> Dictionary:
		var s := {}
		var changed: Dictionary = own().get(who, {}) if who != "" else {}
		for k in LOOK:
			s[k] = changed.get(k, m.of(k))
		return s

	func put_style(who: String, what: Dictionary) -> void:
		if who == "":
			m.put_all(what)
			return
		var s := style(who)
		s.merge(what, true)
		own()[who] = s
		m.put("cross_own", own())

	func drop_style(who: String) -> void:
		own().erase(who)
		m.put("cross_own", own())

	func draw_cross(on: CanvasItem, at: Vector2, open: float, s: Dictionary) -> void:
		var kind := int(s.cross)
		var colour: Color = s.cross_colour
		var thick: float = s.cross_thick
		var long: float = s.cross_size
		var from: float = s.cross_gap + open
		var line: float = s.cross_line
		var arms: Array = []
		if kind in [2, 3, 5]:
			arms = [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN]
			if kind != 5:
				arms.append(Vector2.UP)
		for edge in ([line, 0.0] if line > 0.0 else [0.0]):
			var c := Color(0, 0, 0, colour.a * 0.8) if edge > 0.0 else colour
			for a in arms:
				var dir: Vector2 = a.rotated(deg_to_rad(s.cross_turn))
				on.draw_line(at + dir * (from - edge), at + dir * (from + long + edge), c, thick + edge * 2.0)
			if kind in [4, 6]:
				on.draw_arc(at, long + open, 0.0, TAU, 40, c, thick + edge * 2.0, true)
			if kind in [1, 3, 6]:
				on.draw_circle(at, float(s.cross_dot) + edge, c)

	const SHARED := ["cross", "cross_size", "cross_thick", "cross_gap", "cross_dot", "cross_turn", "cross_line", "cross_spread"]

	func code(who := "") -> String:
		var s := style(who)
		var bits := PackedStringArray()
		for k in SHARED:
			bits.append(str(int(s[k])))
		return "WJ-%s-%s" % ["-".join(bits), (s.cross_colour as Color).to_html(true)]

	func use_code(raw: String, who := "") -> bool:
		var bits := raw.strip_edges().split("-")
		if bits.size() != SHARED.size() + 2 or bits[0] != "WJ" or not Color.html_is_valid(bits[-1]):
			return false
		var top := [7, 24, 6, 16, 6, 45, 3, 1]
		var got := {"cross_colour": Color.html(bits[-1])}
		for i in SHARED.size():
			if not bits[i + 1].is_valid_int():
				return false
			var v := clampi(int(bits[i + 1]), 0, top[i])
			got[SHARED[i]] = v == 1 if SHARED[i] == "cross_spread" else (v if SHARED[i] == "cross" else float(v))
		put_style(who, got)
		return true

class FovStep extends Node:
	var t: View
	var last := false
	var base := 0.0

	func _physics_process(_d: float) -> void:
		var p = t.m.me()
		if p == null or not is_instance_valid(p.camera):
			return
		if not last:
			if t.after.base > 0.0:
				p.camera.fov = t.after.base
				t.after.base = 0.0
			return
		var want := clampf(float(t.m.of("fov")), 85.0, 110.0)
		var steady: bool = t.m.of("steady")
		if want <= 85.5 and not steady or not (p.avatar is Human):
			return
		var now: float = p.camera.fov
		base = now
		var seen := minf(now, 85.0) if steady else now
		p.camera.fov = minf(seen + (want - 85.0) * clampf((now - 60.0) / 25.0, 0.0, 1.0), 118.0)

class CrossSheet extends Control:
	var t: View
	var guns: Array = []

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var p = t.m.me()
		if p == null or not is_instance_valid(p.camera):
			return
		for x in guns:
			var gun = x[0]
			if not is_instance_valid(gun) or p.camera.is_position_behind(gun.crosshair.global_position):
				continue
			var at: Vector2 = p.camera.unproject_position(gun.crosshair.global_position)
			var open := 0.0
			if x[1].cross_spread and gun.crosshair.get_child_count() > 1:
				open = maxf(at.distance_to(p.camera.unproject_position(gun.crosshair.get_child(1).global_position)) - 5.0, 0.0)
			t.draw_cross(self, at, open, x[1])

class Speed extends Node:
	var m
	var _wait := 0.0
	var _changed := false
	var _sun := {}
	var _env := {}
	var _away := false
	var _hidden: Array = []

	func _ready() -> void:
		process_priority = 1000
		Signalbuffer.update_settings.connect(func(): _wait = 0.05)
		Globals.get_tree().node_added.connect(_on_added)

	func soon() -> void:
		_wait = 0.0

	func _process(delta: float) -> void:
		if Globals.main == null:
			return
		_wait -= delta
		if _wait <= 0.0:
			_wait = 1.5
			_apply()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
			_away = true
			_cap()
		elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
			_away = false
			_cap()

	var _cap_ours := false
	func _cap() -> void:
		if m == null:
			return
		var want := int(m.of("fps_cap"))
		if _away and int(m.of("idle_fps")) >= 5:
			want = int(m.of("idle_fps"))
		if want > 0 or _cap_ours:
			Engine.max_fps = want
		_cap_ours = want > 0

	func _apply() -> void:
		_cap()
		_blood()
		_marks()
		var plain := true
		for k in ["res", "sun_cheap", "smooth", "upscale", "lod", "sun", "sun_far", "sun_atlas", "lamps", "ssao", "glow"]:
			if m.of(k) != DEFAULTS[k]:
				plain = false
		if plain and not _changed:
			return
		_changed = not plain
		var g := clampi(int(SaveSystem.settings_graphics), 0, 2)
		var v := get_viewport()
		var sharp := _resolution()
		v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if int(m.of("upscale")) == 1 and sharp < 1.0 else Viewport.SCALING_3D_MODE_BILINEAR
		v.scaling_3d_scale = sharp
		v.anisotropic_filtering_level = _aniso if m.of("smooth") else Viewport.ANISOTROPY_DISABLED
		var edges: int = RenderingServer.SHADOW_QUALITY_HARD if m.of("sun_cheap") else [RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW][g]
		RenderingServer.directional_soft_shadow_filter_set_quality(edges)
		RenderingServer.positional_soft_shadow_filter_set_quality(edges)
		v.mesh_lod_threshold = [2.0, 4.0, 8.0][g] * float(m.of("lod"))
		RenderingServer.directional_shadow_atlas_set_size([[4096, 1024, 1024][g], 1024, 2048, 4096][int(m.of("sun_atlas"))], true)
		v.positional_shadow_atlas_size = [[2048, 0, 0][g], 0, 1024, 2048][int(m.of("lamps"))]
		var level = Globals.get_level()
		if level == null:
			return
		if "sun" in level and is_instance_valid(level.sun):
			var id: int = level.sun.get_instance_id()
			if not _sun.has(id):
				_sun = {id: [level.sun.shadow_enabled, level.sun.directional_shadow_max_distance]}
			level.sun.shadow_enabled = _sun[id][0] and m.of("sun")
			level.sun.directional_shadow_max_distance = _sun[id][1] * float(m.of("sun_far"))
		if "world_environment" in level and is_instance_valid(level.world_environment) and level.world_environment.environment != null:
			var env: Environment = level.world_environment.environment
			var eid: int = env.get_instance_id()
			if not _env.has(eid):
				_env[eid] = [env.ssao_enabled, env.glow_enabled, env.ssil_enabled, env.ssr_enabled]
			env.ssao_enabled = g == 0 and _env[eid][0] and m.of("ssao")
			env.ssil_enabled = _env[eid][2] and m.of("ssao")
			env.glow_enabled = _env[eid][1] and m.of("glow")
			env.ssr_enabled = _env[eid][3] and m.of("glow")

	var _aniso: int = Viewport.ANISOTROPY_4X
	func _resolution() -> float:
		var want := int(m.of("res"))
		var win := get_window()
		win.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS if want > 720 else Window.CONTENT_SCALE_MODE_VIEWPORT
		return clampf(want / (shown_height() if want > 720 else 720.0), 0.25, 1.0)

	func shown_height() -> float:
		var s := get_window().size
		return maxf(minf(s.y, s.x * 9.0 / 16.0), 1.0)

	func _on_added(node: Node) -> void:
		if node is Debris and not m.of("casings") and str(node.name).contains("casing"):
			_drop.call_deferred(node)

	func _drop(node) -> void:
		if is_instance_valid(node):
			node.settled = true
			node.visible = false

	const BLOODY := ["blood_splatter", "blood_drip", "bullet_impact_body", "impact_body_intense", "severed_limb_explosion"]
	var _bled := false
	var _from = null

	func _blood() -> void:
		var from = Globals.main.world.get("effect_spawner") if Globals.main.world != null else null
		if from != null and from != _from and from.has_signal("effect_spawned"):
			_from = from
			from.effect_spawned.connect(_on_effect)
		var on: bool = m.of("blood")
		if on and not _bled or from == null:
			return
		_bled = not on
		for id in from.persistant_effects:
			if BLOODY.has(id):
				for e in from.persistant_effects[id]:
					if is_instance_valid(e) and e.process_mode != Node.PROCESS_MODE_DISABLED:
						_dress(e, on)
		for h in Globals.get_all_humans():
			if is_instance_valid(h):
				for p in h.find_children("severed_limb_bleed_particles", "GPUParticles3D", true, false):
					p.layers = 1 if on else 0

	func _on_effect(e) -> void:
		if (_bled or not m.of("blood")) and is_instance_valid(e) and BLOODY.has(e.id):
			_bled = true
			_dress(e, m.of("blood"))

	func _dress(e, on: bool) -> void:
		for part in e.get_children():
			if part is GPUParticles3D or part is Decal:
				part.visible = on
				if part is GPUParticles3D and not on:
					part.emitting = false

	func _marks() -> void:
		var keep := int(m.of("marks"))
		var from = Globals.main.world.get("effect_spawner") if Globals.main.world != null else null
		if from == null:
			return
		for old in _hidden:
			if is_instance_valid(old) and old.process_mode != Node.PROCESS_MODE_DISABLED:
				old.visible = true
		_hidden.clear()
		if keep >= 128:
			return
		for id in from.persistant_effects:
			var all: Array = from.persistant_effects[id]
			for i in maxi(all.size() - keep, 0):
				if is_instance_valid(all[i]) and all[i].visible:
					all[i].visible = false
					_hidden.append(all[i])

class Textures extends Node:
	const SIZES := [0, 512, 256, 128, 64]
	const KEEP := ["/interface/", "/documents/", "/theme/", "icon", "/menu_art/", "/meta/", "thumbnail", "font", "titlecard", "screenshot", "lut", "crosshair", "scope", "reticle"]
	const PER_FRAME := 60
	var m
	var _files := []
	var _at := 0
	var _big := false
	var _done := {}

	func _process(_delta: float) -> void:
		var most: int = SIZES[clampi(int(m.of("tex")), 0, 4)]
		if (most == 0 and _done.is_empty()) or Globals.main == null:
			return
		if _files.is_empty():
			_list("res://")
			if _files.is_empty():
				set_process(false)
				return
		var room := 4
		for i in PER_FRAME:
			_at = (_at + 1) % _files.size()
			if _check(_files[_at], most):
				room -= 4 if _big else 1
				if room <= 0:
					return

	func _list(at: String) -> void:
		var d := DirAccess.open(at)
		if d == null:
			return
		for f in d.get_files():
			if f.ends_with(".import"):
				var p := at.path_join(f.trim_suffix(".import"))
				var low := p.to_lower()
				if low.get_extension() in ["png", "jpg", "jpeg", "webp", "tga", "exr", "hdr", "dds"] and not KEEP.any(func(k): return low.contains(k)):
					_files.append(p)
		for f in d.get_directories():
			if not f.begins_with("."):
				_list(at.path_join(f))

	func _check(path: String, most: int) -> bool:
		if not ResourceLoader.has_cached(path):
			_done.erase(path)
			return false
		var t = ResourceLoader.get_cached_ref(path)
		if not t is CompressedTexture2D:
			return false
		var want := maxi(most, 256) if most > 0 and path.contains("/foliage/") else most
		if maxi(t.get_width(), t.get_height()) <= want:
			want = 0
		var was: Array = _done.get(path, [0, 0])
		var now: int = was[1] if was[0] == t.get_instance_id() else 0
		if now == want:
			if want == 0:
				_done.erase(path)
			return false
		_big = maxi(t.get_width(), t.get_height()) > 600
		if now != 0:
			t.load(t.load_path)
			_done.erase(path)
		if want != 0:
			_done[path] = [t.get_instance_id(), want]
			_cut(t, want)
		return true

	func _cut(t: CompressedTexture2D, most: int) -> void:
		var full := t.get_image()
		if full == null or full.is_empty():
			return
		var steps := 0
		while maxi(full.get_width() >> steps, full.get_height() >> steps) > most:
			steps += 1
		var small: Image = null
		var w := maxi(full.get_width() >> steps, 1)
		var h := maxi(full.get_height() >> steps, 1)
		if full.has_mipmaps() and steps <= full.get_mipmap_count():
			if not full.is_compressed() or (w % 4 == 0 and h % 4 == 0):
				small = Image.create_from_data(w, h, true, full.get_format(), full.get_data().slice(full.get_mipmap_offset(steps)))
		elif not full.is_compressed():
			full.resize(w, h, Image.INTERPOLATE_BILINEAR)
			small = full
		if small == null or small.is_empty():
			return
		RenderingServer.texture_replace(t.get_rid(), RenderingServer.texture_2d_create(small))
		RenderingServer.texture_set_size_override(t.get_rid(), t.get_width(), t.get_height())

class Watch extends Node:
	const FILE := "user://wj_slow.txt"
	var m
	var ours := false
	var state := ""
	var _slow := 0.0
	var _well := 0.0
	var _low := false
	var _frames := 0
	var _t := 0.0
	var _sum := {}
	var _last_steps := 0
	var _quiet := 0.0
	var _lines := 0

	func _ready() -> void:
		process_priority = -1000

	func in_game() -> bool:
		return Globals.main != null and Network.lobby_id != 0 and Globals.get_level() != null

	func alive() -> bool:
		var p = m.me()
		return p != null and p.avatar is Human and p.avatar.alive

	func _process(delta: float) -> void:
		_guard()
		_t += delta
		_frames += 1
		for k in [["frame", Performance.TIME_PROCESS], ["step", Performance.TIME_PHYSICS_PROCESS]]:
			_sum[k[0]] = float(_sum.get(k[0], 0.0)) + Performance.get_monitor(k[1]) * 1000.0
		_sum["worst"] = maxf(float(_sum.get("worst", 0.0)), delta * 1000.0)
		if _t < 1.0:
			return
		var fps := _frames / _t
		var steps := Engine.get_physics_frames() - _last_steps
		_last_steps = Engine.get_physics_frames()
		var step: float = _sum["step"] / _frames
		var load_part := step * steps / _t / 1000.0
		if in_game():
			_decide(fps, load_part)
			_quiet -= _t
			if fps < 45.0 and _quiet <= 0.0 and m.of("log_slow") and get_window().has_focus():
				_quiet = 15.0
				_note(fps, step, steps / _t)
		_sum = {}
		_frames = 0
		_t = 0.0

	func _decide(fps: float, load_part: float) -> void:
		if fps < 50.0 and load_part > 0.25:
			_slow += _t
			_well = 0.0
		elif fps > 70.0 and load_part < 0.2:
			_well += _t
			_slow = 0.0
		if _slow >= 2.0:
			_low = true
		elif _well >= 6.0:
			_low = false

	func _guard() -> void:
		var want: bool = m.of("keep_up") and in_game() and not Network.is_host
		if not want and not ours:
			return
		ours = want
		var half := want and _low and not alive()
		var rate := 30 if half else 60
		if Engine.physics_ticks_per_second != rate:
			Engine.physics_ticks_per_second = rate
		Engine.max_physics_steps_per_frame = 3 if want else 8

	func _note(fps: float, step: float, rate: float) -> void:
		if _lines >= 400:
			return
		_lines += 1
		var view := get_viewport().get_viewport_rid()
		RenderingServer.viewport_set_measure_render_time(view, true)
		var level = Globals.get_level()
		var bodies: Array = Globals.get_all_humans()
		var things: Array = Globals.get_all_objects()
		var fx = Globals.main.world.get("effect_spawner")
		var d := {
			"time": Time.get_datetime_string_from_system(), "fps": snappedf(fps, 0.1), "worst_ms": roundi(_sum["worst"]),
			"scripts_ms": snappedf(_sum["frame"] / _frames, 0.1), "step_ms": snappedf(step, 0.01), "steps_per_s": roundi(rate),
			"draw_cpu_ms": snappedf(RenderingServer.viewport_get_measured_render_time_cpu(view) + RenderingServer.get_frame_setup_time_cpu(), 0.01),
			"draw_gpu_ms": snappedf(RenderingServer.viewport_get_measured_render_time_gpu(view), 0.01),
			"draw_calls": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), "tris": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
			"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), "orphans": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), "memory_mb": int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0), "video_mb": int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0),
			"active_bodies": int(Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)), "pairs": int(Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS)),
			"players": Network.lobby_members.size(), "bodies": bodies.size(), "dead": bodies.filter(func(h): return not h.alive).size(), "items": things.size(), "effects": fx.get_child_count() if fx != null else 0,
			"retry": Network.try_again_buffer.size(), "alive": alive(), "graphics": SaveSystem.settings_graphics, "screen": str(get_window().size), "sharpness": m.of("res"), "textures": m.of("tex"), "texture_mb": int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0), "renderer": RenderingServer.get_current_rendering_method(),
			"map": str(level.level_reference.name) if level.level_reference != null else "", "mode": Steam.getLobbyData(Network.lobby_id, "mode_name"), "keep_up": ours, "version": VERSION}
		var fresh := not FileAccess.file_exists(FILE)
		var f := FileAccess.open(FILE, FileAccess.WRITE if fresh else FileAccess.READ_WRITE)
		if f == null:
			return
		if f.get_length() > 600000:
			f.close()
			f = FileAccess.open(FILE, FileAccess.WRITE)
		f.seek_end()
		f.store_line(JSON.stringify(d))
		f.close()

class Teams extends Node:
	var m
	var _wait := 0.0

	func buttons() -> Array:
		var level = Globals.get_level() if Globals.main != null else null
		if level == null or not is_instance_valid(level.gamemode) or not "bandit_join_button" in level.gamemode:
			return []
		var gm = level.gamemode
		return [gm.spectator_join_button, gm.bandit_join_button, gm.police_join_button].filter(func(b): return is_instance_valid(b))

	func _process(delta: float) -> void:
		_wait -= delta
		if _wait > 0.0:
			return
		_wait = 0.2
		for b in buttons():
			if not b.is_visible_in_tree():
				continue
			if not b.has_meta("wj_right"):
				b.set_meta("wj_right", true)
				b.gui_input.connect(_on_input.bind(b))
			var through: bool = m.of("click_through")
			var tall := 0.0
			for badge in b.member_list_vbox.get_children():
				if badge is PlayerBadge:
					var parts: Array = [badge, badge.toggle_options_button, badge.decor_panel, badge.pfp_texturerect.get_parent()]
					parts.append_array(badge.pfp_texturerect.get_parent().get_children())
					if not badge.options_open:
						parts.append(badge.options_panel)
					elif badge.options_panel.has_meta("wj_was"):
						badge.options_panel.mouse_filter = badge.options_panel.get_meta("wj_was")
					for c in parts:
						if not c.has_meta("wj_was"):
							c.set_meta("wj_was", c.mouse_filter)
						c.mouse_filter = Control.MOUSE_FILTER_IGNORE if through else c.get_meta("wj_was")
					tall += badge.custom_minimum_size.y + b.member_list_vbox.get_theme_constant("separation")
			_fit(b, tall)

	func _fit(b, tall: float) -> void:
		var list: Control = b.member_list_vbox
		var room: float = b.size.y - 8.0
		var by := 1.0
		if m.of("fit_names") and tall > room and room > 60.0:
			by = clampf(room / tall, 0.45, 1.0)
		list.pivot_offset = Vector2(list.size.x / 2.0, list.size.y)
		list.scale = Vector2(by, by)

	func _on_input(e: InputEvent, b) -> void:
		if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT) or not m.of("click_through"):
			return
		var badge = under(b, b.get_global_transform() * e.position)
		if badge != null:
			badge._on_toggle_options_button_pressed()
			b.accept_event()

	func under(b, at: Vector2):
		for badge in b.member_list_vbox.get_children():
			if badge is PlayerBadge and badge.get_global_rect().has_point(at):
				return badge
		return null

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
	var frame: PanelContainer
	var holder: MarginContainer
	var status: Label
	var tabs := {}
	var page := "view"
	var grab := Vector2.INF
	const PAGES := {"view": ["View", "screen"], "cross": ["Crosshair", "screen"], "speed": ["Graphics", "speed"], "teams": ["Team screen", "people"]}

	func _ready() -> void:
		theme = Ui.make_theme()
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false
		frame = PanelContainer.new()
		var shell := Ui.box(Color("0a54cc") if Ui.P == LIGHT else Color("1b3b63"), Color("0a3a96") if Ui.P == LIGHT else Color("0e2240"), [9, 9, 4, 4], 3, 0)
		shell.content_margin_bottom = 3
		frame.add_theme_stylebox_override("panel", shell)
		frame.custom_minimum_size = Vector2(760, 640)
		frame.position = Vector2(260, 40)
		add_child(frame)
		var all := VBoxContainer.new()
		all.add_theme_constant_override("separation", 0)
		frame.add_child(all)
		var bar := PanelContainer.new()
		bar.add_theme_stylebox_override("panel", Ui.box(Ui.P["title"], Color.TRANSPARENT, [8, 8, 0, 0], 10, 0))
		bar.custom_minimum_size.y = 34
		var shut := Button.new()
		shut.focus_mode = Control.FOCUS_NONE
		shut.icon = Ui.glyph("close", 13, Color.WHITE)
		shut.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		for s in [["normal", "red"], ["hover", "redhov"], ["pressed", "red"]]:
			shut.add_theme_stylebox_override(s[0], Ui.box(Ui.P[s[1]], Color(1, 1, 1, 0.75), 4, 4, 2))
		shut.pressed.connect(m.toggle)
		bar.add_child(Ui.row([Ui.pic("logo", 20), Ui.text("View, crosshair and graphics", 15, Color.WHITE, true), Ui.gap(), shut], 7))
		bar.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
				grab = frame.position - get_global_mouse_position() if e.pressed else Vector2.INF
			elif e is InputEventMouseMotion and grab != Vector2.INF:
				frame.position = (get_global_mouse_position() + grab).clamp(Vector2(-600, 0), size - Vector2(160, 40)))
		all.add_child(bar)
		var strip := HBoxContainer.new()
		strip.add_theme_constant_override("separation", 4)
		var under := PanelContainer.new()
		under.add_theme_stylebox_override("panel", Ui.box(Ui.col("body"), Ui.col("line"), 0, 8, 6))
		under.add_child(strip)
		all.add_child(under)
		for id in PAGES:
			var b := NavButton.new()
			b.m = m
			b.text = PAGES[id][0]
			b.set_meta("pic", PAGES[id][1])
			b.focus_mode = Control.FOCUS_NONE
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.add_theme_constant_override("h_separation", 8)
			b.paint()
			b.pressed.connect(go.bind(id))
			tabs[id] = b
			strip.add_child(b)
		var right := PanelContainer.new()
		right.add_theme_stylebox_override("panel", Ui.box(Ui.col("desk"), Color.TRANSPARENT, 0, 0, 0))
		right.size_flags_vertical = Control.SIZE_EXPAND_FILL
		right.clip_contents = true
		all.add_child(right)
		holder = MarginContainer.new()
		for s in ["left", "right", "top", "bottom"]:
			holder.add_theme_constant_override("margin_" + s, 12)
		right.add_child(holder)
		var foot := PanelContainer.new()
		foot.add_theme_stylebox_override("panel", Ui.box(Ui.col("body"), Ui.col("line"), [0, 0, 2, 2], 10, 3))
		status = Ui.text("", 12, "muted")
		status.clip_text = true
		foot.add_child(status)
		all.add_child(foot)

	func shut() -> void:
		m.close()

	func hint(t: String) -> void:
		status.text = t if t != "" else "F10 opens and closes this. F9 hides a stuck cursor. Drag the title bar to see the game behind it. Changes are live."

	func go(id: String) -> void:
		page = id
		for k in tabs:
			tabs[k].on = k == id
			tabs[k].paint()
		for c in holder.get_children():
			holder.remove_child(c)
			c.queue_free()
		var p: Page = {"view": ViewPage, "cross": CrossPage, "speed": SpeedPage, "teams": TeamsPage}[id].new()
		p.m = m
		p.w = self
		p.size_flags_vertical = Control.SIZE_EXPAND_FILL
		p.add_theme_constant_override("separation", 10)
		holder.add_child(p)
		p.build()
		hint("")

class ViewPage extends Page:
	func build() -> void:
		var f := Ui.panel("Field of view", self)
		f.add_child(slider("Field of view", 85, 110, 1, m.of("fov"), func(v): return "Default" if v <= 85 else "%d°" % int(v), func(v): m.put("fov", float(v)), "How much you see to the sides."))
		f.add_child(check("Don't widen the view when running", m.of("steady"), func(v): m.put("steady", v), "The game goes from 85° to 100° as you run. This keeps it still."))
		f.add_child(Ui.para("Aiming, scopes and security cameras keep the game's own view."))
		var l := Ui.panel("This window", self)
		l.add_child(check("Dark theme", m.of("dark"), func(v):
			m.put("dark", v)
			m.restyle.call_deferred()))
		if m.updates != null:
			var u := Ui.panel("Updates", self)
			m.updates.rows(self, u)

class CrossPage extends Page:
	const PRESETS := {"Green cross": "WJ-3-6-2-4-1-0-1-1-7dff8cff", "White dot": "WJ-1-6-2-4-2-0-1-0-ffffffff", "Cyan T": "WJ-5-8-2-3-2-0-1-1-4fe3ffff", "Red X": "WJ-2-7-2-4-2-45-1-1-ff5050ff", "Ring": "WJ-6-10-2-4-2-0-1-1-ffe14fff"}
	static var who := ""
	var shape: Drop
	var s: Dictionary
	var follows: Label
	var reset: Button

	func build() -> void:
		var c := Ui.panel("Crosshair", self, true)
		if not m.cross_allowed():
			c.add_child(Ui.para("This server only allows the game's own crosshair, so yours is off here.", "bad"))
		var held: Array = m.view.weapons().map(func(x): return m.view.gun_name(x[0])).filter(func(n): return n != "")
		var ids: Array = ["", "right", "left"]
		var guns: Array = (View.GUNS + held + m.view.own().keys()).filter(func(n): return not View.HANDS.has(n))
		guns.sort()
		for n in guns:
			if not ids.has(n):
				ids.append(n)
		if not ids.has(who):
			who = ""
		s = m.view.style(who)
		var pick := choice(ids.map(func(n): return "Every gun" if n == "" else (View.HANDS.get(n, n) + ("  (its own)" if m.view.own().has(n) else ""))), ids.find(who), func(i):
			who = ids[i]
			w.go("cross"), 210)
		var top := Ui.row([_label("Crosshair for"), pick])
		for n in held:
			if n != who and top.get_child_count() < 4:
				top.add_child(button("Holding: " + n, func():
					who = n
					w.go("cross")))
		c.add_child(top)
		follows = Ui.text("", 12, "muted")
		reset = button("Use the shared one", func():
			m.view.drop_style(who)
			w.go("cross"))
		c.add_child(Ui.row([Ui.wide(follows), reset]))
		show_follows()
		var two := HBoxContainer.new()
		two.add_theme_constant_override("separation", 16)
		c.add_child(Ui.tall(two))
		var left := Ui.wide(VBoxContainer.new(), 1.7)
		two.add_child(left)
		var paint := Swatch.new()
		paint.color = s.cross_colour
		paint.custom_minimum_size = Vector2(70, 26)
		paint.color_changed.connect(func(v): style("cross_colour", v))
		shape = choice(["Game default", "Dot", "Cross", "Cross with dot", "Circle", "T shape", "Circle with dot", "None"], int(s.cross), func(i): save({"cross": i}), 160)
		left.add_child(Ui.row([_label("Shape"), shape]))
		left.add_child(Ui.row([_label("Colour and opacity"), paint]))
		var px := func(v): return "%d px" % int(v)
		for x in [["Length or radius", 1, 24, "cross_size"], ["Thickness", 1, 6, "cross_thick"], ["Gap", 0, 16, "cross_gap"], ["Dot size", 1, 6, "cross_dot"], ["Outline", 0, 3, "cross_line"]]:
			left.add_child(slider(x[0], x[1], x[2], 1, s[x[3]], px, func(v): style(x[3], float(v))))
		left.add_child(slider("Turn", 0, 45, 5, s.cross_turn, func(v): return "%d°" % int(v), func(v): style("cross_turn", float(v)), "45° makes the cross an X."))
		left.add_child(check("Open up with weapon spread", s.cross_spread, func(v): style("cross_spread", v), "The gap grows with your accuracy, as the game's crosshair does."))
		var shown := Preview.new()
		shown.t = m.view
		shown.who = who
		two.add_child(Ui.wide(shown))
		var s := Ui.panel("Ready made, or from a friend", self)
		var strip := HBoxContainer.new()
		for n in PRESETS:
			strip.add_child(Ui.wide(button(n, func():
				m.view.use_code(PRESETS[n], who)
				w.go("cross"))))
		s.add_child(strip)
		var paste := field("Paste a crosshair code")
		s.add_child(Ui.row([paste, button("Use it", func():
			if m.view.use_code(paste.text, who):
				w.go("cross")
			else:
				w.hint("That isn't a crosshair code. They start with WJ-.")), button("Copy mine", func():
			DisplayServer.clipboard_set(m.view.code(who))
			w.hint("Copied: " + m.view.code(who)))]))

	func style(key: String, value) -> void:
		if int(s.cross) in [0, 7]:
			shape.select(2)
			save({"cross": 2})
		save({key: value})

	func save(what: Dictionary) -> void:
		m.view.put_style(who, what)
		s = m.view.style(who)
		show_follows()

	func show_follows() -> void:
		var own: bool = m.view.own().has(who)
		reset.visible = own
		if who == "":
			follows.text = "Shows while you aim, where the game's own would. A hand or a gun can have its own: pick it above."
		elif View.HANDS.has(who):
			follows.text = "This hand has its own. A gun with its own still wins." if own else "Same as every gun until you change something here."
		else:
			follows.text = "This gun has its own, in either hand." if own else "Same as the hand it's in until you change something here."

	func _label(t: String) -> Label:
		var l := Ui.text(t)
		l.custom_minimum_size.x = 150
		return l

class Preview extends Control:
	var t: View
	var who := ""

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		draw_texture_rect(Ui.grad(["8fa3b8", 0.0, "5b6470", 0.55, "3c4148", 0.56, "2b2f35", 1.0]), Rect2(Vector2.ZERO, size), false)
		draw_rect(Rect2(size.x * 0.62, size.y * 0.2, size.x * 0.2, size.y * 0.42), Color("d9d4c4"))
		draw_rect(Rect2(size.x * 0.1, size.y * 0.3, size.x * 0.3, size.y * 0.27), Color("6d4a35"))
		if who in ["left", "right"]:
			one("left", Vector2(size.x * 0.3, size.y * 0.5), "Left")
			one("right", Vector2(size.x * 0.7, size.y * 0.5), "Right")
		else:
			one(who, size / 2.0, "")
		draw_rect(Rect2(Vector2.ZERO, size), Ui.col("line"), false, 1.0)

	func one(of_who: String, mid: Vector2, label: String) -> void:
		var s := t.style(of_who)
		if int(s.cross) == 0:
			for v in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				draw_line(mid + v * 7.0, mid + v * 13.0, Color(1, 1, 1, 0.8), 2.0)
		else:
			t.draw_cross(self, mid, 4.0 + 4.0 * sin(Time.get_ticks_msec() / 500.0) if s.cross_spread else 0.0, s)
		if label != "":
			draw_string(Ui.font(true), Vector2(mid.x - 60.0, size.y - 12.0), label, HORIZONTAL_ALIGNMENT_CENTER, 120, 12, Color.WHITE if of_who == who else Color(1, 1, 1, 0.55))

class SpeedPage extends Page:
	const SETS := {
		"Game default": ["Leaves everything as the game set it.", {}],
		"Balanced": ["Hard to notice in play.", {"tex": 1, "lod": 3.0, "sun_atlas": 2, "ssao": false, "marks": 60, "idle_fps": 30}],
		"Fast": ["Shorter shadows, no casings, slightly softer picture.", {"res": 600, "tex": 2, "lod": 5.0, "sun_far": 0.5, "sun_atlas": 1, "sun_cheap": true, "lamps": 2, "ssao": false, "glow": false, "casings": false, "marks": 30, "idle_fps": 20}],
		"Fastest": ["No shadows or blood, and a softer picture.", {"res": 480, "tex": 3, "smooth": false, "lod": 8.0, "sun": false, "sun_cheap": true, "lamps": 1, "ssao": false, "glow": false, "casings": false, "blood": false, "marks": 10, "idle_fps": 15}],
		"Potato": ["As low as it goes. Set the game's own graphics to its lowest as well.", {"res": 360, "tex": 4, "smooth": false, "lod": 10.0, "sun": false, "sun_cheap": true, "lamps": 1, "ssao": false, "glow": false, "casings": false, "blood": false, "marks": 0, "idle_fps": 10}]}
	const HEIGHTS := [270, 360, 480, 540, 600, 720, 900, 1080, 1440, 2160]

	func build() -> void:
		var graph := Graph.new()
		graph.custom_minimum_size.y = 74
		add_child(graph)
		var strip := HBoxContainer.new()
		for n in SETS:
			strip.add_child(Ui.wide(button(n, func():
				var all := {}
				for k in ["res", "tex", "smooth", "sun_cheap", "upscale", "lod", "sun", "sun_far", "sun_atlas", "lamps", "ssao", "glow", "casings", "blood", "marks", "idle_fps"]:
					all[k] = SETS[n][1].get(k, DEFAULTS[k])
				m.put_all(all)
				w.go("speed"), "", SETS[n][0])))
		add_child(strip)
		var inside := VBoxContainer.new()
		inside.add_theme_constant_override("separation", 10)
		inside.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sc := Ui.scroll(inside)
		sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		add_child(sc)
		_screen(Ui.panel("Resolution", inside))
		_textures(Ui.panel("Textures", inside))
		var big := Ui.panel("Big lobbies", inside)
		big.add_child(check("Stop the frame rate collapsing in big fights", m.of("keep_up"), func(v): m.put("keep_up", v), "When the game falls behind, it piles up extra work and gets slower still. This limits that. Below 20 fps you move a little slower instead. Off while you host."))
		big.add_child(check("Write down what's slow", m.of("log_slow"), func(v): m.put("log_slow", v), "Below 45 fps, adds a line to wj_slow.txt in the game's data folder. It stays on this PC."))
		var pct := func(v): return "%d%%" % roundi(v * 100)
		var a := Ui.panel("Graphics card", inside)
		a.add_child(check("Shadows from the sun", m.of("sun"), func(v): m.put("sun", v), "Outdoor shadows. Turning them off helps most on Street and District."))
		a.add_child(slider("Sun shadow distance", 0.25, 1.0, 0.05, m.of("sun_far"), pct, func(v): m.put("sun_far", float(v)), "Shadows further away than this aren't drawn."))
		a.add_child(pick("Sun shadow detail", ["Game setting", "Low", "Medium", "High"], "sun_atlas"))
		a.add_child(check("Hard shadow edges", m.of("sun_cheap"), func(v): m.put("sun_cheap", v), "Skips softening the edges of shadows. A little faster."))
		a.add_child(pick("Shadows from lamps", ["Game setting", "Off", "Medium", "High"], "lamps"))
		a.add_child(check("Soft shading in corners", m.of("ssao"), func(v): m.put("ssao", v), "Ambient occlusion. Only on at the game's highest graphics setting anyway."))
		a.add_child(check("Glow", m.of("glow"), func(v): m.put("glow", v), "Only looks. Fog and smoke always stay, so nobody can see through them."))
		var b := Ui.panel("Detail and clutter", inside)
		b.add_child(slider("Simplify distant things", 1, 10, 0.5, m.of("lod"), func(v): return "Off" if v <= 1.0 else "%sx" % str(v), func(v): m.put("lod", float(v)), "Uses simpler shapes sooner. Helps most on big maps."))
		b.add_child(check("Bullet casings", m.of("casings"), func(v): m.put("casings", v), "Each casing on the floor is simulated and drawn."))
		b.add_child(check("Blood", m.of("blood"), func(v): m.put("blood", v), "Splatter on walls and floors, spray from hits, and bleeding wounds. You still hear hits, and your own screen still reddens when you're hurt."))
		b.add_child(slider("Bullet holes and blood", 0, 128, 4, m.of("marks"), func(v): return "Default" if v >= 128 else str(int(v)), func(v): m.put("marks", int(v)), "How many of each kind stay visible. The oldest are hidden first."))
		var c := Ui.panel("Frame rate limits", inside)
		c.add_child(slider("While playing", 0, 240, 10, m.of("fps_cap"), func(v): return "Off" if v < 30 else "%d fps" % int(v), func(v): m.put("fps_cap", 0 if v < 30 else int(v)), "A limit just under what you usually get feels smoother than one that jumps around."))
		c.add_child(slider("In the background", 0, 60, 5, m.of("idle_fps"), func(v): return "Off" if v < 5 else "%d fps" % int(v), func(v): m.put("idle_fps", int(v)), "When you switch to another window."))
		var o := Ui.panel("Very old graphics cards", inside)
		o.add_child(Ui.para("If it's still too slow, the game can start with a simpler renderer. In Steam, right click the game, then Properties, and paste this into Launch options. Bullet holes, blood on walls and soft shading may not show with it. Remove it to go back."))
		o.add_child(Ui.row([button("Copy the launch option", func():
			DisplayServer.clipboard_set("--rendering-method gl_compatibility")
			w.hint("Copied: --rendering-method gl_compatibility")), Ui.text("Using it now" if RenderingServer.get_current_rendering_method() == "gl_compatibility" else "Not in use", 12, "muted")]))

	func _screen(p) -> void:
		var tall := DisplayServer.screen_get_size(get_window().current_screen).y
		var full := get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
		var heights := HEIGHTS.filter(func(h): return h <= maxi(tall, 720) or h == int(m.of("res")))
		var names := heights.map(func(h): return "%d x %d%s" % [roundi(h * 16 / 9.0), h, " (game's own)" if h == 720 else ""])
		var note := Ui.para("")
		var say := func():
			var h := int(m.of("res"))
			var most := int(m.speed.shown_height())
			note.text = "Blurrier but faster. Text and menus stay the same." if h < 720 else "What the game always uses, stretched to fit your screen." if h == 720 else "Sharper than the game allows, and slower." + (" Your window only shows %d x %d, so that's what is drawn." % [roundi(most * 16 / 9.0), most] if h > most else "")
		p.add_child(Ui.row([_label("Resolution"), choice(names, heights.find(int(m.of("res"))), func(i):
			m.put("res", heights[i])
			say.call(), 190)]))
		say.call()
		p.add_child(note)
		p.add_child(check("Sharpen when it's lower than your screen", int(m.of("upscale")) == 1, func(v): m.put("upscale", 1 if v else 0), "Uses AMD's FSR 1, on any card. Costs a little."))
		p.add_child(check("Full screen", full, func(v):
			SaveSystem.settings_fullscreen = v
			SaveSystem.save_settings()
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if v else DisplayServer.WINDOW_MODE_WINDOWED)
			await get_tree().create_timer(0.4, true, false, true).timeout
			w.go("speed"), "The same as the switch in the game's settings."))
		if not full:
			var fits := [540, 720, 900, 1080, 1440].filter(func(h): return h < tall)
			p.add_child(Ui.row([_label("Window size"), choice(["As it is"] + fits.map(func(h): return "%d x %d" % [roundi(h * 16 / 9.0), h]), 0, func(i):
				if i > 0:
					var win := get_window()
					win.mode = Window.MODE_WINDOWED
					win.size = Vector2i(roundi(fits[i - 1] * 16 / 9.0), fits[i - 1])
					win.move_to_center()
					m.speed.soon(), 190)]))

	func _textures(p) -> void:
		p.add_child(pick("Texture size", ["Game setting", "Medium", "Low", "Very low", "Lowest"], "tex"))
		p.add_child(Ui.para("Lower ones use less video memory, which stops stutter on cards with 2 GB or less. Medium looks the same in play. Menus and documents keep theirs."))
		var used := Ui.para("")
		var tick := Timer.new()
		tick.wait_time = 1.0
		tick.autostart = true
		var show := func(): used.text = "Textures are using %d MB right now." % int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0)
		tick.timeout.connect(show)
		show.call()
		p.add_child(used)
		p.add_child(tick)
		p.add_child(check("Keep floors sharp at an angle", m.of("smooth"), func(v): m.put("smooth", v), "Anisotropic filtering. Off is a little faster on very weak cards."))

	func _label(t: String) -> Control:
		var l := Ui.text(t)
		l.custom_minimum_size.x = 150
		return l

	func pick(label: String, options: Array, key: String) -> Control:
		var l := Ui.text(label)
		l.custom_minimum_size.x = 150
		return Ui.row([l, choice(options, int(m.of(key)), func(i): m.put(key, i), 160)])

class Graph extends Control:
	var past := PackedFloat32Array()

	func _process(d: float) -> void:
		past.append(d * 1000.0)
		if past.size() > 300:
			past = past.slice(past.size() - 300)
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("0b1a10"))
		for i in range(1, 6):
			draw_line(Vector2(0, size.y * i / 6.0), Vector2(size.x, size.y * i / 6.0), Color("1d5a30"), 1.0)
		for i in range(1, 24):
			var x := fposmod(size.x * i / 24.0 - Time.get_ticks_msec() / 40.0, size.x)
			draw_line(Vector2(x, 0), Vector2(x, size.y), Color("1d5a30"), 1.0)
		if past.size() < 3:
			return
		var pts := PackedVector2Array()
		var worst := 0.0
		for i in past.size():
			worst = maxf(worst, past[i])
		var top := maxf(worst * 1.15, 25.0)
		for i in past.size():
			pts.append(Vector2(size.x * i / 299.0, size.y - past[i] / top * size.y))
		draw_polyline(pts, Color("4dff6a"), 1.5, true)
		var sorted := Array(past)
		sorted.sort()
		var f := Ui.font(true)
		draw_string(f, Vector2(10, 20), "%d fps" % roundi(Engine.get_frames_per_second()), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("b8ffc4"))
		draw_string(f, Vector2(size.x - 260, 20), "Slowest frames: %d fps" % roundi(1000.0 / maxf(sorted[int(sorted.size() * 0.99)], 0.1)), HORIZONTAL_ALIGNMENT_RIGHT, 250, 13, Color("b8ffc4"))

class TeamsPage extends Page:
	func build() -> void:
		var p := Ui.panel("Joining a team", self)
		p.add_child(check("Clicking a name joins that team", m.of("click_through"), func(v): m.put("click_through", v), "In the normal game a click on a name opens that player's options instead."))
		p.add_child(check("Shrink long lists of names to fit", m.of("fit_names"), func(v): m.put("fit_names", v)))
		p.add_child(Ui.para("Right click a name for that player's volume, Steam profile, and kick if you host.", "text"))
		p.add_child(Ui.para("On Wee Johns you can also type !join, !z, !smog or !spec in chat."))
"""
