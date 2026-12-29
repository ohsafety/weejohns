# Wee Johns Tweaks for Standard Procedures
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
