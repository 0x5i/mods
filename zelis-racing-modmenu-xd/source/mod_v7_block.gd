# ===== MOD MENU xD v7 (offline/career saja, karbon premium merah/oranye, 6 tab) =====
const MOD_LOCK_SCENES: = ["res://online_lobby.tscn", "res://online_market.tscn", "res://leaderboard.tscn", "res://account.tscn", "res://premium_market.tscn"]
var mod_cfg: = {"money": false, "nitro": false, "power": false, "damage": false, "reward": false, "career_unlock": false, "grip": false, "light": false, "shift": false, "limiter": false, "cpu_slow": false, "aero": false, "brake_max": false, "topspeed": false, "final_drive": false, "launch": false, "perfect_start": false, "autoshift": false, "tyre_temp": false, "cpu_late": false, "weather": false, "slowmo": false, "xp_reward": false, "streak_keep": false, "lose_full": false, "free_shop": false, "sell_full": false, "consumable": false, "fps_meter": false, "hud_big": false, "auto_repair": false, "auto_nitro": false, "boost_max": false, "gear_close": false, "tyre_soft": false, "susp_stiff": false, "clutch_fast": false, "hud_pro": false, "stats_sesi": false, "dry_track": false, "throttle_fast": false, "idle_race": false, "burnout_max": false, "sand_proof": false, "shift_light": false}
var mod_power_mult: = 2.0
var mod_nitro_kw: = 100.0
var mod_cpu_mult: = 0.55
var mod_time_scale: = 0.6
var mod_grip_mult: = 1.6
var mod_light_mult: = 0.7
var mod_brake_force: = 320.0
var mod_reward_mult: = 5
var mod_boost_mult: = 1.6
var mod_gear_mult: = 1.12
var mod_tyre_press: = 0.85
var mod_idle_add: = 500.0
var _mod_shift_label: Label = null
var _mod_stats: = {"races": 0, "wins": 0, "best_et": 0.0, "top_kmh": 0, "last_et": 0.0, "et_sum": 0.0}
var _mod_react_state: = 0
var _mod_react_at: = 0
var _mod_react_best: = 0
var mod_race_ctx: = false
var _mod_layer: CanvasLayer = null
var _mod_panel: PanelContainer = null
var _mod_fab: Button = null
var _mod_status: Label = null
var _mod_info: Label = null
var _mod_toast: Label = null
var _mod_starter_btn: Button = null
var _mod_pages: Array = []
var _mod_tab_btns: Array = []
var _mod_page_idx: = 0
var _mod_fps_label: Label = null
var _mod_hud_label: Label = null
var _mod_info_detail: Label = null
var _mod_check_text: = {}
var _mod_sliders: = {}
var _mod_last_log: = "-"
var _mod_prev_finished: = false
var _mod_fab_pos: = Vector2(-1.0, -1.0)
var _mod_fab_saved: = false
var _mod_drag: = {}
var _mod_suppress_fab_ms: = 0
var _mod_vp_size: = Vector2.ZERO
var _mod_checks: = {}
var _mod_tick: = 0.0
var _mod_toast_t: = 0.0
var _mod_fab_count: = -1
var _mod_init_done: = false
var _mod_last_tap_ms: = 0
var _mod_tap_targets: Array = []
var _mod_touch_down: = {}
var _mod_manual_ms: = {}
var _mod_player: Object = null
var _mod_cpu: Object = null
var _mod_spec: Dictionary = {}
var _mod_base: = {}
var _mod_cpu_base: = {}

func mod_log(t: String) -> void:
	_mod_last_log = t
	var f: = FileAccess.open("user://modmenu_xd.log", FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open("user://modmenu_xd.log", FileAccess.WRITE)
	if f != null:
		f.seek_end()
		f.store_line(str(Time.get_ticks_msec()) + " " + t)
		f.close()

func mod_scene_path() -> String:
	var cs: = get_tree().current_scene
	return str(cs.scene_file_path) if cs != null else ""

func mod_lock_reason() -> String:
	var path: = mod_scene_path()
	if MOD_LOCK_SCENES.has(path):
		return "layar online (" + path.get_file() + ")"
	if path == "res://main.tscn" and not mod_race_ctx:
		return "balapan online/taruhan"
	if path == "res://lobby.tscn":
		var d: = get_node_or_null("/root/Duel")
		if d != null and d.has_method("linked") and bool(d.call("linked")):
			return "duel online terhubung"
	return ""

func mod_offline_ok() -> bool:
	return mod_lock_reason() == ""

func mod_active(key: String) -> bool:
	return bool(mod_cfg.get(key, false)) and mod_offline_ok()

func mod_set_race_ctx(v: bool) -> void:
	mod_race_ctx = v

func mod_ctx_ok() -> bool:
	if mod_race_ctx:
		return true
	return not career_race.is_empty() and mod_scene_path() == "res://main.tscn"

func mod_damage_active() -> bool:
	return mod_active("damage") and mod_ctx_ok()

func mod_nitro_ctx_active() -> bool:
	return mod_active("nitro") and mod_ctx_ok()

func mod_any_race_active() -> bool:
	for k in ["nitro", "power", "damage", "grip", "light", "shift", "limiter", "cpu_slow", "aero", "brake_max", "topspeed", "final_drive", "launch", "perfect_start", "autoshift", "tyre_temp", "cpu_late", "weather", "slowmo", "xp_reward", "streak_keep", "lose_full", "consumable", "auto_repair", "auto_nitro", "boost_max", "gear_close", "tyre_soft", "susp_stiff", "clutch_fast", "dry_track", "throttle_fast", "idle_race", "burnout_max", "sand_proof"]:
		if mod_active(k):
			return true
	return false

func mod_active_count() -> int:
	var n: = 0
	for k in mod_cfg.keys():
		if bool(mod_cfg[k]):
			n += 1
	return n

func mod_load_cfg() -> void:
	var cf: = ConfigFile.new()
	if cf.load("user://modmenu_xd.cfg") == OK:
		for k in mod_cfg.keys():
			mod_cfg[k] = bool(cf.get_value("mod", str(k), false))
		mod_power_mult = clampf(float(cf.get_value("mod", "power_mult", 2.0)), 1.0, 5.0)
		mod_nitro_kw = clampf(float(cf.get_value("mod", "nitro_kw", 100.0)), 65.0, 200.0)
		mod_cpu_mult = clampf(float(cf.get_value("mod", "cpu_mult", 0.55)), 0.2, 1.0)
		mod_time_scale = clampf(float(cf.get_value("mod", "time_scale", 0.6)), 0.3, 1.5)
		mod_grip_mult = clampf(float(cf.get_value("mod", "grip_mult", 1.6)), 1.0, 2.5)
		mod_light_mult = clampf(float(cf.get_value("mod", "light_mult", 0.7)), 0.5, 1.0)
		mod_brake_force = clampf(float(cf.get_value("mod", "brake_force", 320.0)), 100.0, 500.0)
		mod_boost_mult = clampf(float(cf.get_value("mod", "boost_mult", 1.6)), 1.0, 2.5)
		mod_gear_mult = clampf(float(cf.get_value("mod", "gear_mult", 1.12)), 0.85, 1.3)
		mod_tyre_press = clampf(float(cf.get_value("mod", "tyre_press", 0.85)), 0.6, 1.2)
		mod_idle_add = clampf(float(cf.get_value("mod", "idle_add", 500.0)), 0.0, 1500.0)
		mod_reward_mult = int(cf.get_value("mod", "reward_mult", 5))
		if not [2, 5, 10].has(mod_reward_mult):
			mod_reward_mult = 5
		_mod_fab_saved = bool(cf.get_value("ui", "fab_saved", false))
		_mod_fab_pos = Vector2(float(cf.get_value("ui", "fab_x", -1.0)), float(cf.get_value("ui", "fab_y", -1.0)))

func mod_save_cfg() -> void:
	var cf: = ConfigFile.new()
	cf.load("user://modmenu_xd.cfg")
	for k in mod_cfg.keys():
		cf.set_value("mod", str(k), bool(mod_cfg[k]))
	cf.set_value("mod", "power_mult", mod_power_mult)
	cf.set_value("mod", "nitro_kw", mod_nitro_kw)
	cf.set_value("mod", "cpu_mult", mod_cpu_mult)
	cf.set_value("mod", "time_scale", mod_time_scale)
	cf.set_value("mod", "grip_mult", mod_grip_mult)
	cf.set_value("mod", "light_mult", mod_light_mult)
	cf.set_value("mod", "brake_force", mod_brake_force)
	cf.set_value("mod", "reward_mult", mod_reward_mult)
	cf.set_value("mod", "boost_mult", mod_boost_mult)
	cf.set_value("mod", "gear_mult", mod_gear_mult)
	cf.set_value("mod", "tyre_press", mod_tyre_press)
	cf.set_value("mod", "idle_add", mod_idle_add)
	cf.set_value("ui", "fab_saved", _mod_fab_saved)
	cf.set_value("ui", "fab_x", _mod_fab_pos.x)
	cf.set_value("ui", "fab_y", _mod_fab_pos.y)
	cf.save("user://modmenu_xd.cfg")

func mod_car_name(uid: String) -> String:
	if uid == "":
		return "-"
	return str(Cars.get_car(Cars.base_id(uid)).get("name", uid))

func mod_career_uid() -> String:
	var uid: = career_drive_car()
	if is_career_car(uid):
		return uid
	var cc: = career_cars()
	return str(cc[0]) if cc.size() > 0 else ""

func mod_info_text() -> String:
	var started: = Career.is_started()
	var uid: = mod_career_uid()
	var car_txt: = (mod_car_name(uid) + " (" + uid + ")") if uid != "" else "belum ada"
	var lock: = mod_lock_reason()
	var lines: Array = []
	lines.append("Status: " + ("TERKUNCI - " + lock if lock != "" else "OFFLINE - fitur bisa dipakai"))
	lines.append("Career: " + ("sudah dimulai" if started else "BELUM dimulai - ambil starter di halaman Aksi"))
	lines.append("Uang career: " + money_text(career_money) + " (halaman Career, bukan HUD utama)")
	lines.append("Mobil career: " + car_txt + " | Garasi %d/%d | Aktif %d" % [owned_cars.size(), car_slots(), mod_active_count()])
	return "\n".join(lines)

func mod_update_info() -> void:
	if _mod_info != null and is_instance_valid(_mod_info):
		_mod_info.text = mod_info_text()
	if _mod_starter_btn != null and is_instance_valid(_mod_starter_btn):
		_mod_starter_btn.visible = not Career.is_started()
	if _mod_info_detail != null and is_instance_valid(_mod_info_detail):
		_mod_info_detail.text = mod_info_detail_text()

func mod_update_fab() -> void:
	if _mod_fab == null or not is_instance_valid(_mod_fab):
		return
	var n: = mod_active_count()
	var lock: = mod_lock_reason() != ""
	var sig: = n * 2 + (1 if lock else 0)
	if sig == _mod_fab_count:
		return
	_mod_fab_count = sig
	_mod_fab.text = "xD\nKUNCI" if lock else ("xD" if n == 0 else "xD\n%d ON" % n)
	_mod_style_btn(_mod_fab, Color(0.35, 0.35, 0.40, 0.95) if lock else (Color(0.10, 0.55, 0.30, 0.95) if n > 0 else Color(0.85, 0.14, 0.09, 0.95)))

func mod_toast(t: String) -> void:
	if _mod_toast == null or not is_instance_valid(_mod_toast):
		return
	_mod_toast.text = t
	_mod_toast.visible = true
	_mod_toast_t = 3.2

func mod_set_status(t: String, toast: bool = true) -> void:
	if _mod_status != null and is_instance_valid(_mod_status):
		_mod_status.text = t
	mod_update_info()
	mod_update_fab()
	if toast:
		mod_toast(t)
	mod_log(t)

func mod_refresh_scene() -> String:
	var cs: = get_tree().current_scene
	if cs == null:
		return ""
	var path: = mod_scene_path()
	if path == "res://menu.tscn" and cs.has_method("_open_career"):
		var cp: Variant = cs.get("career_page")
		if cp is Control and (cp as Control).visible:
			cs.call("_open_career")
			return " Halaman Career diperbarui."
		return " Buka halaman Career untuk melihatnya (HUD utama = uang utama)."
	if path == "res://garage.tscn" and cs.has_method("_refresh"):
		cs.call("_refresh")
		return " Garasi diperbarui; bila belum tampil, keluar-masuk garasi."
	return ""

func _mod_view_size() -> Vector2:
	return get_viewport().get_visible_rect().size

func _mod_safe_rect() -> Rect2:
	var view: = _mod_view_size()
	var rect: = Rect2(Vector2.ZERO, view)
	var sa: = DisplayServer.get_display_safe_area()
	var win: = DisplayServer.window_get_size()
	if sa.size.x > 0 and sa.size.y > 0 and win.x > 0 and win.y > 0:
		var sc: = Vector2(view.x / float(win.x), view.y / float(win.y))
		var safe: = Rect2(Vector2(sa.position) * sc, Vector2(sa.size) * sc)
		var inter: = rect.intersection(safe)
		if inter.size.x >= 240.0 and inter.size.y >= 240.0:
			return inter
	return rect

func _mod_clamp_fab_pos(p: Vector2) -> Vector2:
	var r: = _mod_safe_rect()
	var mx: = maxf(r.position.x + 4.0, r.end.x - 100.0)
	var my: = maxf(r.position.y + 4.0, r.end.y - 100.0)
	return Vector2(clampf(p.x, r.position.x + 4.0, mx), clampf(p.y, r.position.y + 4.0, my))

func _mod_default_fab_pos() -> Vector2:
	var r: = _mod_safe_rect()
	return _mod_clamp_fab_pos(Vector2(r.position.x + 12.0, r.position.y + (r.size.y - 96.0) * 0.5))

func _mod_layout_panel() -> void:
	if _mod_panel == null or not is_instance_valid(_mod_panel):
		return
	var view: = _mod_view_size()
	var pw: = minf(700.0, maxf(view.x - 16.0, 320.0))
	var ph: = minf(712.0, maxf(view.y - 8.0, 420.0))
	var px: = _mod_fab_pos.x + 106.0
	if px + pw > view.x - 6.0:
		px = _mod_fab_pos.x - pw - 10.0
	px = clampf(px, 6.0, maxf(view.x - pw - 6.0, 6.0))
	var py: = clampf(_mod_fab_pos.y + 48.0 - ph * 0.5, 6.0, maxf(view.y - ph - 6.0, 6.0))
	_mod_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_mod_panel.offset_left = px
	_mod_panel.offset_top = py
	_mod_panel.offset_right = px + pw
	_mod_panel.offset_bottom = py + ph

func _mod_apply_fab_pos() -> void:
	if _mod_fab_pos.x < 0.0:
		_mod_fab_pos = _mod_default_fab_pos()
	_mod_fab_pos = _mod_clamp_fab_pos(_mod_fab_pos)
	_mod_vp_size = _mod_view_size()
	if _mod_fab != null and is_instance_valid(_mod_fab):
		_mod_fab.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_mod_fab.offset_left = _mod_fab_pos.x
		_mod_fab.offset_top = _mod_fab_pos.y
		_mod_fab.offset_right = _mod_fab_pos.x + 96.0
		_mod_fab.offset_bottom = _mod_fab_pos.y + 96.0
	_mod_layout_panel()

func mod_reset_fab_pos() -> void:
	_mod_fab_saved = false
	_mod_fab_pos = _mod_default_fab_pos()
	_mod_apply_fab_pos()
	mod_save_cfg()
	mod_set_status("Posisi tombol xD direset ke kiri tengah. Tahan dan geser tombol xD untuk memindahkannya, ketuk singkat untuk buka/tutup panel.")

func _mod_on_resize() -> void:
	_mod_apply_fab_pos()

func _mod_fab_press(id: int, pos: Vector2) -> bool:
	if _mod_drag.has(id):
		return true
	if _mod_fab.get_global_rect().grow(10.0).has_point(pos):
		_mod_drag[id] = {"start": pos, "fab": _mod_fab_pos, "moved": false}
		return true
	return false

func _mod_fab_move(id: int, pos: Vector2) -> bool:
	if not _mod_drag.has(id):
		return false
	var d: Dictionary = _mod_drag[id]
	var delta: Vector2 = pos - (d["start"] as Vector2)
	if delta.length() > 14.0:
		d["moved"] = true
	if bool(d["moved"]):
		_mod_fab_pos = _mod_clamp_fab_pos((d["fab"] as Vector2) + delta)
		_mod_apply_fab_pos()
	return true

func _mod_fab_release(id: int, pos: Vector2) -> bool:
	if not _mod_drag.has(id):
		return false
	var d: Dictionary = _mod_drag[id]
	_mod_drag.erase(id)
	if Time.get_ticks_msec() < _mod_suppress_fab_ms:
		return true
	_mod_suppress_fab_ms = Time.get_ticks_msec() + 300
	if bool(d["moved"]):
		_mod_fab_saved = true
		_mod_apply_fab_pos()
		mod_save_cfg()
		mod_log("fab drag pos=" + str(_mod_fab_pos))
		mod_toast("Tombol xD dipindah dan posisinya disimpan. Ketuk singkat untuk buka/tutup panel.")
	else:
		mod_toggle_panel()
	return true

func _mod_fab_pressed() -> void:
	if Time.get_ticks_msec() < _mod_suppress_fab_ms:
		return
	mod_toggle_panel()


func mod_toggle_panel() -> void:
	var now: = Time.get_ticks_msec()
	if now - _mod_last_tap_ms < 200:
		return
	_mod_last_tap_ms = now
	if _mod_panel == null or not is_instance_valid(_mod_panel):
		mod_init()
		return
	_mod_panel.visible = not _mod_panel.visible
	if _mod_panel.visible:
		mod_update_info()
		mod_update_fab()
		var lock: = mod_lock_reason()
		mod_toast("Mod Menu xD v7 terbuka. Tahan-geser tombol xD untuk memindah. " + ("TERKUNCI: " + lock if lock != "" else "Offline: semua fitur bisa dipakai."))
	mod_log("panel=" + str(_mod_panel.visible) + " scene=" + mod_scene_path())

func _mod_register_tap(b: Button, fn: Callable) -> void:
	b.set_meta("mod_ui", true)
	_mod_tap_targets.append({"btn": b, "fn": fn})
	b.pressed.connect(func() -> void:
		var id: = b.get_instance_id()
		if Time.get_ticks_msec() - int(_mod_manual_ms.get(id, -1000)) < 400:
			return
		fn.call())

func _input(event: InputEvent) -> void:
	if _mod_fab == null or not is_instance_valid(_mod_fab) or not _mod_fab.visible:
		return
	if event is InputEventScreenTouch:
		var t: = event as InputEventScreenTouch
		if t.pressed:
			if _mod_fab_press(t.index, t.position):
				get_viewport().set_input_as_handled()
				return
			if _mod_panel != null and is_instance_valid(_mod_panel) and _mod_panel.visible:
				for e in _mod_tap_targets:
					var b: Button = e["btn"]
					if is_instance_valid(b) and b.is_visible_in_tree() and b.get_global_rect().has_point(t.position):
						_mod_touch_down[t.index] = {"btn": b, "fn": e["fn"], "pos": t.position}
						get_viewport().set_input_as_handled()
						return
		else:
			if _mod_fab_release(t.index, t.position):
				get_viewport().set_input_as_handled()
				return
			if _mod_touch_down.has(t.index):
				var d: Dictionary = _mod_touch_down[t.index]
				_mod_touch_down.erase(t.index)
				var b2: Button = d["btn"]
				if is_instance_valid(b2) and b2.get_global_rect().grow(16.0).has_point(t.position) and t.position.distance_to(d["pos"]) < 48.0:
					_mod_manual_ms[b2.get_instance_id()] = Time.get_ticks_msec()
					(d["fn"] as Callable).call()
				get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var dr: = event as InputEventScreenDrag
		if _mod_fab_move(dr.index, dr.position):
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb: = event as InputEventMouseButton
		if mb.pressed:
			if _mod_fab_press(-1, mb.position):
				get_viewport().set_input_as_handled()
		else:
			if _mod_fab_release(-1, mb.position):
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var mm: = event as InputEventMouseMotion
		if (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0 and _mod_fab_move(-1, mm.position):
			get_viewport().set_input_as_handled()

func mod_init() -> void:
	if _mod_layer != null and is_instance_valid(_mod_layer) and _mod_fab != null and is_instance_valid(_mod_fab):
		return
	mod_load_cfg()
	_mod_tap_targets.clear()
	_mod_checks.clear()
	_mod_check_text.clear()
	_mod_sliders.clear()
	_mod_drag.clear()
	_mod_touch_down.clear()
	if not get_tree().root.size_changed.is_connected(_mod_on_resize):
		get_tree().root.size_changed.connect(_mod_on_resize)
	_mod_layer = CanvasLayer.new()
	_mod_layer.layer = 129
	_mod_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_mod_layer)
	_mod_fab = Button.new()
	_mod_fab.text = "xD"
	_mod_fab.custom_minimum_size = Vector2(96, 96)
	_mod_fab.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_mod_fab.mouse_filter = Control.MOUSE_FILTER_STOP
	_mod_fab.focus_mode = Control.FOCUS_NONE
	_mod_fab.add_theme_font_size_override("font_size", 26)
	_mod_style_btn(_mod_fab, Color(0.85, 0.14, 0.09, 0.95))
	_mod_fab.set_meta("mod_ui", true)
	_mod_fab.pressed.connect(_mod_fab_pressed)
	_mod_layer.add_child(_mod_fab)
	_mod_toast = Label.new()
	_mod_toast.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_mod_toast.offset_left = -360
	_mod_toast.offset_top = 18
	_mod_toast.offset_right = 360
	_mod_toast.offset_bottom = 86
	_mod_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mod_toast.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mod_toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mod_toast.add_theme_font_size_override("font_size", 20)
	_mod_toast.add_theme_color_override("font_color", Color(1, 1, 1))
	var tsb: = StyleBoxFlat.new()
	tsb.bg_color = Color(0.07, 0.07, 0.08, 0.95)
	tsb.border_color = Color(1.0, 0.45, 0.08)
	tsb.set_border_width_all(2)
	tsb.set_corner_radius_all(14)
	tsb.set_content_margin_all(10)
	_mod_toast.add_theme_stylebox_override("normal", tsb)
	_mod_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mod_toast.visible = false
	_mod_layer.add_child(_mod_toast)
	_mod_fps_label = Label.new()
	_mod_fps_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_mod_fps_label.offset_left = -200
	_mod_fps_label.offset_top = 14
	_mod_fps_label.offset_right = -14
	_mod_fps_label.offset_bottom = 60
	_mod_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mod_fps_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mod_fps_label.add_theme_font_size_override("font_size", 24)
	_mod_fps_label.add_theme_color_override("font_color", Color(1, 1, 1))
	var fsb: = StyleBoxFlat.new()
	fsb.bg_color = Color(0.07, 0.07, 0.08, 0.85)
	fsb.border_color = Color(1.0, 0.45, 0.08)
	fsb.set_border_width_all(2)
	fsb.set_corner_radius_all(10)
	_mod_fps_label.add_theme_stylebox_override("normal", fsb)
	_mod_fps_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mod_fps_label.visible = false
	_mod_layer.add_child(_mod_fps_label)
	_mod_hud_label = Label.new()
	_mod_hud_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_mod_hud_label.offset_left = -360
	_mod_hud_label.offset_top = -124
	_mod_hud_label.offset_right = 360
	_mod_hud_label.offset_bottom = -64
	_mod_hud_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mod_hud_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mod_hud_label.add_theme_font_size_override("font_size", 34)
	_mod_hud_label.add_theme_color_override("font_color", Color(1, 1, 1))
	var hsb: = StyleBoxFlat.new()
	hsb.bg_color = Color(0.07, 0.07, 0.08, 0.80)
	hsb.border_color = Color(0.90, 0.16, 0.10)
	hsb.set_border_width_all(2)
	hsb.set_corner_radius_all(12)
	_mod_hud_label.add_theme_stylebox_override("normal", hsb)
	_mod_hud_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mod_hud_label.visible = false
	_mod_layer.add_child(_mod_hud_label)
	_mod_shift_label = Label.new()
	_mod_shift_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_mod_shift_label.offset_left = -160
	_mod_shift_label.offset_top = 92
	_mod_shift_label.offset_right = 160
	_mod_shift_label.offset_bottom = 142
	_mod_shift_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mod_shift_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mod_shift_label.text = "SHIFT!"
	_mod_shift_label.add_theme_font_size_override("font_size", 36)
	_mod_shift_label.add_theme_color_override("font_color", Color(1, 1, 1))
	var slsb: = StyleBoxFlat.new()
	slsb.bg_color = Color(0.85, 0.14, 0.09, 0.92)
	slsb.border_color = Color(1.0, 0.55, 0.15)
	slsb.set_border_width_all(2)
	slsb.set_corner_radius_all(12)
	_mod_shift_label.add_theme_stylebox_override("normal", slsb)
	_mod_shift_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mod_shift_label.visible = false
	_mod_layer.add_child(_mod_shift_label)
	_mod_panel = PanelContainer.new()
	_mod_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_mod_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_mod_panel.clip_contents = true
	_mod_panel.visible = false
	var psb: = StyleBoxFlat.new()
	psb.bg_color = Color(0.055, 0.055, 0.065, 0.985)
	psb.border_color = Color(1.0, 0.38, 0.06)
	psb.set_border_width_all(2)
	psb.set_corner_radius_all(22)
	psb.shadow_color = Color(0, 0, 0, 0.65)
	psb.shadow_size = 14
	psb.shadow_offset = Vector2(0, 5)
	psb.set_content_margin_all(12)
	_mod_panel.add_theme_stylebox_override("panel", psb)
	_mod_layer.add_child(_mod_panel)
	var vb: = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	_mod_panel.add_child(vb)
	var title: = Label.new()
	title.text = "MOD MENU xD v7  |  OFFLINE / CAREER"
	title.add_theme_font_size_override("font_size", 20)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1.0, 0.55, 0.15))
	vb.add_child(title)
	var stripe: = ColorRect.new()
	stripe.color = Color(0.92, 0.20, 0.06)
	stripe.custom_minimum_size = Vector2(0, 4)
	stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(stripe)
	_mod_info = Label.new()
	_mod_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mod_info.custom_minimum_size = Vector2(640, 0)
	_mod_info.add_theme_font_size_override("font_size", 12)
	_mod_info.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92))
	vb.add_child(_mod_info)
	var tabs: = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	vb.add_child(tabs)
	_mod_pages.clear()
	_mod_tab_btns.clear()
	var tab_names: Array = ["Performa", "Balapan", "Career", "Garasi", "Aksi", "Info"]
	for ti in range(tab_names.size()):
		var tb: = _mod_make_btn(str(tab_names[ti]), Color(0.85, 0.14, 0.09, 1.0) if ti == 0 else Color(0.16, 0.16, 0.18, 1.0))
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0, 36)
		tb.add_theme_font_size_override("font_size", 16)
		tabs.add_child(tb)
		_mod_tab_btns.append(tb)
		var page: = VBoxContainer.new()
		page.add_theme_constant_override("separation", 2)
		page.visible = ti == 0
		vb.add_child(page)
		_mod_pages.append(page)
		var idx: = ti
		_mod_register_tap(tb, func() -> void: mod_show_tab(idx))
	var pf: VBoxContainer = _mod_pages[0]
	var grid: = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 3)
	pf.add_child(grid)
	_mod_add_toggle(grid, "power", "Tenaga Mesin Ditingkatkan")
	_mod_add_toggle(grid, "grip", "Grip Ban Maksimal")
	_mod_add_toggle(grid, "light", "Mobil Ringan")
	_mod_add_toggle(grid, "shift", "Shift Gigi Kilat")
	_mod_add_toggle(grid, "limiter", "Limiter RPM Naik +800")
	_mod_add_toggle(grid, "aero", "Aero & Efisiensi Maks")
	_mod_add_toggle(grid, "brake_max", "Pengereman Maksimal")
	_mod_add_toggle(grid, "topspeed", "Top Speed Naik")
	_mod_add_toggle(grid, "final_drive", "Final Drive Pendek Akselerasi")
	_mod_add_toggle(grid, "nitro", "Nitro Tak Terbatas")
	_mod_add_toggle(grid, "boost_max", "Boost Turbo Maksimal")
	_mod_add_toggle(grid, "gear_close", "Rasio Gigi Rapat")
	_mod_add_toggle(grid, "tyre_soft", "Tekanan Ban Drag Lembut")
	_mod_add_toggle(grid, "susp_stiff", "Suspensi Kaku Stabil")
	_mod_add_toggle(grid, "clutch_fast", "Kopling Kilat Anti Slip")
	_mod_add_toggle(grid, "dry_track", "Lintasan Kering Total")
	_mod_add_toggle(grid, "throttle_fast", "Respons Gas Instan")
	_mod_add_toggle(grid, "idle_race", "Idle Balap Tinggi")
	_mod_add_toggle(grid, "burnout_max", "Burnout Bonus Maksimal")
	_mod_add_toggle(grid, "sand_proof", "Anti Pasir & Lumpur")
	_mod_add_slider(pf, "Pengali tenaga", 1.0, 5.0, 0.25, mod_power_mult, func(v: float) -> String:
		mod_power_mult = v
		return "x%.2f" % v, "power_mult")
	_mod_add_slider(pf, "Pengali grip ban", 1.0, 2.5, 0.1, mod_grip_mult, func(v: float) -> String:
		mod_grip_mult = v
		return "x%.1f" % v, "grip_mult")
	_mod_add_slider(pf, "Pengali bobot mobil", 0.5, 1.0, 0.05, mod_light_mult, func(v: float) -> String:
		mod_light_mult = v
		return "x%.2f" % v, "light_mult")
	_mod_add_slider(pf, "Kekuatan pengereman", 100.0, 500.0, 20.0, mod_brake_force, func(v: float) -> String:
		mod_brake_force = v
		return "%.0f" % v, "brake_force")
	_mod_add_slider(pf, "Tenaga nitro", 65.0, 200.0, 5.0, mod_nitro_kw, func(v: float) -> String:
		mod_nitro_kw = v
		return "%.0f kW" % v, "nitro_kw")
	_mod_add_slider(pf, "Pengali boost turbo", 1.0, 2.5, 0.1, mod_boost_mult, func(v: float) -> String:
		mod_boost_mult = v
		return "x%.1f" % v, "boost_mult")
	_mod_add_slider(pf, "Rasio gigi (rapat-panjang)", 0.85, 1.3, 0.01, mod_gear_mult, func(v: float) -> String:
		mod_gear_mult = v
		return "x%.2f" % v, "gear_mult")
	_mod_add_slider(pf, "Tambahan idle balap", 0.0, 1500.0, 100.0, mod_idle_add, func(v: float) -> String:
		mod_idle_add = v
		return "+%.0f RPM" % v, "idle_add")
	var pb: VBoxContainer = _mod_pages[1]
	var grid2: = GridContainer.new()
	grid2.columns = 2
	grid2.add_theme_constant_override("h_separation", 8)
	grid2.add_theme_constant_override("v_separation", 3)
	pb.add_child(grid2)
	_mod_add_toggle(grid2, "cpu_slow", "Lawan CPU Diperlambat")
	_mod_add_toggle(grid2, "cpu_late", "CPU Start Telat & Shift Awal")
	_mod_add_toggle(grid2, "launch", "Launch Anti-Wheelspin")
	_mod_add_toggle(grid2, "perfect_start", "Start Sempurna Launch Control")
	_mod_add_toggle(grid2, "autoshift", "Auto Shift Sempurna")
	_mod_add_toggle(grid2, "tyre_temp", "Suhu Ban Ideal Burnout Maks")
	_mod_add_toggle(grid2, "weather", "Cuaca Cerah Tanpa Hujan")
	_mod_add_toggle(grid2, "slowmo", "Slow Motion / Kecepatan Game")
	_mod_add_toggle(grid2, "streak_keep", "Streak Street Tidak Putus")
	_mod_add_toggle(grid2, "lose_full", "Kalah Street Hadiah Penuh")
	_mod_add_toggle(grid2, "damage", "Tanpa Kerusakan")
	_mod_add_toggle(grid2, "fps_meter", "FPS Meter Overlay")
	_mod_add_toggle(grid2, "hud_big", "HUD Kecepatan/RPM Besar")
	_mod_add_toggle(grid2, "hud_pro", "HUD Pro Boost/Jarak CPU")
	_mod_add_toggle(grid2, "stats_sesi", "Statistik Balapan Sesi")
	_mod_add_toggle(grid2, "shift_light", "Lampu Shift RPM")
	_mod_add_slider(pb, "Torsi CPU (bila CPU Diperlambat ON)", 0.2, 1.0, 0.05, mod_cpu_mult, func(v: float) -> String:
		mod_cpu_mult = v
		return "x%.2f" % v, "cpu_mult")
	_mod_add_slider(pb, "Kecepatan game (bila Slow Motion ON)", 0.3, 1.5, 0.1, mod_time_scale, func(v: float) -> String:
		mod_time_scale = v
		return "x%.1f" % v, "time_scale")
	var pc: VBoxContainer = _mod_pages[2]
	var gridc: = GridContainer.new()
	gridc.columns = 2
	gridc.add_theme_constant_override("h_separation", 8)
	gridc.add_theme_constant_override("v_separation", 3)
	pc.add_child(gridc)
	_mod_add_toggle(gridc, "money", "Uang Career Tak Terbatas")
	_mod_add_toggle(gridc, "reward", "Hadiah Career Berlipat")
	_mod_add_toggle(gridc, "xp_reward", "Hadiah & XP Balapan Biasa Berlipat")
	_mod_add_toggle(gridc, "career_unlock", "Buka Semua Kota & Lawan Career")
	_mod_add_toggle(gridc, "free_shop", "Belanja Career Gratis Cat/Part")
	_mod_add_toggle(gridc, "sell_full", "Jual Mobil Career Harga Penuh")
	_mod_add_toggle(gridc, "consumable", "Methanol/Nitro Tak Habis")
	_mod_add_toggle(gridc, "auto_repair", "Auto Repair Setelah Balapan")
	_mod_add_toggle(gridc, "auto_nitro", "Auto Isi Nitro Setelah Balapan")
	_mod_add_slider(pc, "Pengali hadiah (career/biasa/XP)", 0.0, 2.0, 1.0, float([2, 5, 10].find(mod_reward_mult)), func(v: float) -> String:
		mod_reward_mult = [2, 5, 10][clampi(int(roundf(v)), 0, 2)]
		return "x%d" % mod_reward_mult, "reward_mult")
	var gridc2: = GridContainer.new()
	gridc2.columns = 2
	gridc2.add_theme_constant_override("h_separation", 8)
	pc.add_child(gridc2)
	_mod_add_action(gridc2, "Klaim Bonus Harian Career", func() -> void: mod_daily_bonus())
	_mod_add_action(gridc2, "Latihan Reaksi Start", func() -> void: mod_reaction_tap())
	_mod_add_action(gridc2, "Klaim Bonus Mingguan Career", func() -> void: mod_weekly_bonus())
	_mod_add_action(gridc2, "Reset Statistik Sesi", func() -> void: mod_reset_stats())
	var pg: VBoxContainer = _mod_pages[3]
	var gridg: = GridContainer.new()
	gridg.columns = 2
	gridg.add_theme_constant_override("h_separation", 8)
	gridg.add_theme_constant_override("v_separation", 6)
	pg.add_child(gridg)
	_mod_starter_btn = _mod_add_action(gridg, "Mulai Career: Ambil Starter Pertama", func() -> void: mod_choose_starter())
	_mod_add_action(gridg, "Tambah Uang Career +5.000.000", func() -> void: mod_add_career_money())
	_mod_add_action(gridg, "Buka Semua Mobil Career", func() -> void: mod_unlock_cars())
	_mod_add_action(gridg, "Upgrade Maks Mobil Career Aktif", func() -> void: mod_max_upgrade())
	_mod_add_action(gridg, "Isi Nitro, Methanol & Perbaiki Mobil Career", func() -> void: mod_refill_repair())
	_mod_add_action(gridg, "Buka Semua Velg (gratis)", func() -> void: mod_unlock_rims())
	_mod_add_action(gridg, "Tambah XP +10.000 (naik level)", func() -> void: mod_add_xp())
	_mod_add_action(gridg, "Swap Mesin Terbaik Gratis (mobil career)", func() -> void: mod_free_swap())
	_mod_add_action(gridg, "Streak Street Maks (+25% bayaran)", func() -> void: mod_max_streak())
	_mod_add_action(gridg, "Perbaiki Semua Mobil (mesin/gearbox 100%)", func() -> void: mod_repair_all())
	_mod_add_action(gridg, "Isi Semua Nitro & Methanol", func() -> void: mod_refill_all())
	_mod_add_action(gridg, "Upgrade Maks Semua Mobil Career", func() -> void: mod_max_upgrade_all())
	_mod_add_action(gridg, "Cat Gratis Semua Mobil Career", func() -> void: mod_paint_all())
	_mod_add_action(gridg, "Buka Semua Exhaust (gratis)", func() -> void: mod_unlock_exhausts())
	_mod_add_action(gridg, "Buka Trailer/Pod/Throttle/Trumpet", func() -> void: mod_unlock_extras())
	_mod_add_action(gridg, "Ban Drag Semua Mobil Career", func() -> void: mod_drag_tyres_all())
	_mod_add_action(gridg, "Perbaiki & Isi Semua Mobil", func() -> void: mod_service_all())
	var pa: VBoxContainer = _mod_pages[4]
	var grida: = GridContainer.new()
	grida.columns = 2
	grida.add_theme_constant_override("h_separation", 8)
	grida.add_theme_constant_override("v_separation", 6)
	pa.add_child(grida)
	_mod_add_action(grida, "Preset Mode Santai", func() -> void: mod_apply_preset("santai"))
	_mod_add_action(grida, "Preset Mode Balap", func() -> void: mod_apply_preset("balap"))
	_mod_add_action(grida, "Preset Mode Maksimal", func() -> void: mod_apply_preset("maksimal"))
	_mod_add_action(grida, "Preset Mode Drag", func() -> void: mod_apply_preset("drag"))
	_mod_add_action(grida, "Preset Mode Hemat", func() -> void: mod_apply_preset("hemat"))
	_mod_add_action(grida, "Preset Mode Hujan", func() -> void: mod_apply_preset("hujan"))
	_mod_add_action(grida, "Preset Mode Street", func() -> void: mod_apply_preset("street"))
	_mod_add_action(grida, "Simpan Profil Toggle", func() -> void: mod_save_profile())
	_mod_add_action(grida, "Muat Profil Toggle", func() -> void: mod_load_profile())
	_mod_add_action(grida, "Matikan Semua Fitur", func() -> void: mod_all_off())
	_mod_add_action(grida, "Simpan Profil 1 / 2 / 3", func() -> void: mod_save_profile_slot(1))
	_mod_add_action(grida, "Muat Profil 1", func() -> void: mod_load_profile_slot(1))
	_mod_add_action(grida, "Simpan Profil 2", func() -> void: mod_save_profile_slot(2))
	_mod_add_action(grida, "Muat Profil 2", func() -> void: mod_load_profile_slot(2))
	_mod_add_action(grida, "Simpan Profil 3", func() -> void: mod_save_profile_slot(3))
	_mod_add_action(grida, "Muat Profil 3", func() -> void: mod_load_profile_slot(3))
	_mod_add_action(grida, "Ekspor Profil ke File", func() -> void: mod_export_profile())
	_mod_add_action(grida, "Impor Profil dari File", func() -> void: mod_import_profile())
	_mod_add_action(grida, "Reset Posisi Tombol xD", func() -> void: mod_reset_fab_pos())
	var pi: VBoxContainer = _mod_pages[5]
	_mod_info_detail = Label.new()
	_mod_info_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mod_info_detail.custom_minimum_size = Vector2(640, 0)
	_mod_info_detail.add_theme_font_size_override("font_size", 17)
	_mod_info_detail.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92))
	pi.add_child(_mod_info_detail)
	var gridi: = GridContainer.new()
	gridi.columns = 2
	gridi.add_theme_constant_override("h_separation", 8)
	gridi.add_theme_constant_override("v_separation", 6)
	pi.add_child(gridi)
	_mod_add_action(gridi, "Reset Posisi Tombol xD", func() -> void: mod_reset_fab_pos())
	_mod_add_action(gridi, "Matikan Semua Fitur", func() -> void: mod_all_off())
	_mod_status = Label.new()
	_mod_status.text = "Semua fitur default OFF. Ketuk toggle/aksi. Tombol xD: ketuk singkat buka panel, tahan-geser untuk pindah."
	_mod_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mod_status.custom_minimum_size = Vector2(640, 0)
	_mod_status.add_theme_font_size_override("font_size", 12)
	_mod_status.add_theme_color_override("font_color", Color(1.0, 0.75, 0.45))
	vb.add_child(_mod_status)
	var close_btn: = _mod_make_btn("Tutup Panel", Color(0.16, 0.16, 0.18, 1.0))
	close_btn.custom_minimum_size = Vector2(0, 32)
	_mod_register_tap(close_btn, func() -> void:
		_mod_panel.visible = false
		mod_toast("Panel ditutup. Fitur aktif: %d" % mod_active_count()))
	vb.add_child(close_btn)
	_mod_init_done = true
	_mod_apply_fab_pos()
	mod_update_info()
	mod_update_fab()
	mod_log("init v7 scene=" + mod_scene_path() + " lock=" + mod_lock_reason())

func _mod_make_btn(text: String, col: Color) -> Button:
	var b: = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 48)
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.focus_mode = Control.FOCUS_NONE
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.add_theme_font_size_override("font_size", 18)
	_mod_style_btn(b, col)
	return b

func _mod_style_btn(b: Button, col: Color) -> void:
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb: = StyleBoxFlat.new()
		sb.bg_color = col.lightened(0.14) if st == "hover" else (col.darkened(0.12) if st == "pressed" else col)
		sb.border_color = Color(1.0, 0.42, 0.08) if st != "normal" else Color(0.55, 0.18, 0.10)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(16)
		sb.shadow_color = Color(0, 0, 0, 0.45)
		sb.shadow_size = 4
		sb.shadow_offset = Vector2(0, 2)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 3
		sb.content_margin_bottom = 3
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_color_override("font_color", Color(1, 1, 1))
	b.add_theme_color_override("font_hover_color", Color(1, 0.92, 0.85))

func _mod_add_toggle(parent: Container, key: String, text: String) -> void:
	var b: = _mod_make_btn("", Color(0.16, 0.16, 0.18, 1.0))
	b.custom_minimum_size = Vector2(0, 24)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 14)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_mod_register_tap(b, func() -> void: mod_flip(key, text))
	parent.add_child(b)
	_mod_checks[key] = b
	_mod_check_text[key] = text
	_mod_paint_toggle(key, text)

func _mod_paint_toggle(key: String, text: String) -> void:
	var b: Button = _mod_checks.get(key, null)
	if b == null or not is_instance_valid(b):
		return
	var on: = bool(mod_cfg.get(key, false))
	b.text = ("[ON]  " if on else "[OFF] ") + text
	_mod_style_btn(b, Color(0.10, 0.50, 0.28, 1.0) if on else Color(0.16, 0.16, 0.18, 1.0))

func mod_flip(key: String, text: String) -> void:
	var on: = not bool(mod_cfg.get(key, false))
	if on and not mod_offline_ok():
		mod_set_status("TERKUNCI (" + mod_lock_reason() + "): " + text + " tidak bisa diaktifkan di mode online/taruhan.")
		return
	mod_cfg[key] = on
	mod_save_cfg()
	_mod_paint_toggle(key, text)
	var extra: = ""
	if key == "money" and on:
		career_money = MAX_CAREER_MONEY
		save()
		extra = " Uang career: " + money_text(career_money) + "." + mod_refresh_scene()
	elif key == "career_unlock":
		extra = mod_refresh_scene()
	elif key in ["nitro", "power", "grip", "light", "shift", "limiter", "aero", "cpu_slow", "damage", "brake_max", "topspeed", "final_drive", "launch", "perfect_start", "autoshift", "tyre_temp", "cpu_late", "weather", "boost_max", "gear_close", "tyre_soft", "susp_stiff", "clutch_fast", "dry_track", "throttle_fast", "idle_race", "burnout_max", "sand_proof"]:
		extra = " Berlaku di balapan offline vs CPU/career/free, langsung bila sedang balapan."
	elif key == "slowmo":
		extra = " Kecepatan game x%.1f; OFF mengembalikan normal. Terkunci di online." % mod_time_scale
	elif key == "free_shop":
		extra = " Pembelian di garasi career (cat/part/swap) tidak mengurangi uang career. Mobil berbayar/DLC tidak dibuka."
	elif key == "sell_full":
		extra = " Mobil career terjual seharga penuh katalog (bukan fraksi harga)."
	elif key == "consumable":
		extra = " Paket nitro dan methanol tidak berkurang setelah balapan offline."
	elif key == "fps_meter":
		extra = " FPS tampil di pojok kanan atas."
	elif key == "hud_big":
		extra = " Kecepatan/RPM/gigi besar tampil saat balapan offline."
	elif key == "shift_light":
		extra = " Tulisan SHIFT tampil saat RPM mendekati limiter di balapan offline."
	elif key == "hud_pro":
		extra = " HUD menampilkan boost, jarak ke CPU, dan kecepatan puncak."
	elif key == "stats_sesi":
		extra = " Statistik sesi tampil di tab Info setelah balapan offline selesai."
	elif key in ["auto_repair", "auto_nitro"]:
		extra = " Berjalan sekali tiap balapan offline selesai, untuk mobil career aktif."
	elif key in ["xp_reward", "streak_keep", "lose_full"]:
		extra = " Berlaku di balapan offline vs CPU/street career."
	_mod_update_overlays()
	mod_set_status(text + (": ON" if on else ": OFF") + extra)

func _mod_add_slider(parent: Container, label: String, mn: float, mx: float, step: float, val: float, fn: Callable, key: String = "") -> void:
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var lab: = Label.new()
	lab.text = label + ": " + str(fn.call(val))
	lab.add_theme_font_size_override("font_size", 13)
	lab.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92))
	lab.custom_minimum_size = Vector2(320, 0)
	lab.clip_text = true
	row.add_child(lab)
	var slider: = HSlider.new()
	slider.min_value = mn
	slider.max_value = mx
	slider.step = step
	slider.value = val
	slider.custom_minimum_size = Vector2(220, 20)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.mouse_filter = Control.MOUSE_FILTER_STOP
	slider.focus_mode = Control.FOCUS_NONE
	var ssb: = StyleBoxFlat.new()
	ssb.bg_color = Color(0.16, 0.16, 0.18, 1.0)
	ssb.set_corner_radius_all(6)
	ssb.content_margin_top = 6
	ssb.content_margin_bottom = 6
	slider.add_theme_stylebox_override("slider", ssb)
	var gsb: = StyleBoxFlat.new()
	gsb.bg_color = Color(0.85, 0.14, 0.09, 1.0)
	gsb.set_corner_radius_all(6)
	gsb.content_margin_top = 6
	gsb.content_margin_bottom = 6
	slider.add_theme_stylebox_override("grabber_area", gsb)
	slider.add_theme_stylebox_override("grabber_area_highlight", gsb)
	slider.value_changed.connect(func(v: float) -> void:
		lab.text = label + ": " + str(fn.call(v))
		mod_save_cfg()
		mod_set_status(label + ": " + lab.text.get_slice(": ", 1) + " (berlaku langsung di balapan offline)", false))
	row.add_child(slider)
	parent.add_child(row)
	if key != "":
		_mod_sliders[key] = {"slider": slider, "lab": lab, "label": label, "fn": fn}

func _mod_add_action(parent: Container, text: String, fn: Callable) -> Button:
	var b: = _mod_make_btn(text, Color(0.42, 0.13, 0.08, 1.0))
	b.custom_minimum_size = Vector2(0, 40)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 16)
	_mod_register_tap(b, fn)
	parent.add_child(b)
	return b

func _process(delta: float) -> void:
	if _mod_layer == null or not is_instance_valid(_mod_layer) or _mod_fab == null or not is_instance_valid(_mod_fab):
		mod_init()
		return
	_mod_update_overlays()
	var want_ts: = mod_time_scale if mod_active("slowmo") else 1.0
	if absf(Engine.time_scale - want_ts) > 0.001:
		Engine.time_scale = want_ts
	if _mod_view_size() != _mod_vp_size and _mod_drag.is_empty():
		_mod_apply_fab_pos()
	if _mod_react_state == 1 and Time.get_ticks_msec() >= _mod_react_at:
		_mod_react_state = 2
		_mod_react_at = Time.get_ticks_msec()
		mod_set_status("HIJAU! Ketuk Latihan Reaksi Start SEKARANG.")
	if _mod_toast_t > 0.0:
		_mod_toast_t -= delta
		if _mod_toast_t <= 0.0 and _mod_toast != null and is_instance_valid(_mod_toast):
			_mod_toast.visible = false
	_mod_tick += delta
	if _mod_tick < 0.4:
		return
	_mod_tick = 0.0
	_mod_layer.layer = 129
	_mod_fab.visible = true
	_mod_fab.mouse_filter = Control.MOUSE_FILTER_STOP
	if _mod_panel != null and is_instance_valid(_mod_panel):
		_mod_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	if mod_offline_ok() and bool(mod_cfg.get("money", false)) and career_money < MAX_CAREER_MONEY:
		career_money = MAX_CAREER_MONEY
		save()
	mod_update_fab()
	if _mod_panel != null and is_instance_valid(_mod_panel) and _mod_panel.visible:
		mod_update_info()

func mod_guard_action() -> bool:
	if mod_offline_ok():
		return true
	mod_set_status("TERKUNCI (" + mod_lock_reason() + "): aksi mod hanya untuk offline/career.")
	return false

func mod_choose_starter() -> void:
	if not mod_guard_action():
		return
	if Career.is_started():
		mod_set_status("Career sudah dimulai. Uang career: " + money_text(career_money) + "." + mod_refresh_scene())
		return
	var offers: = Career.starter_offers()
	if offers.is_empty():
		mod_set_status("GAGAL: tidak ada tawaran starter. Buka halaman Career untuk memilih mobil pertama.")
		return
	var pick: = str(offers[0])
	Career.choose_starter(pick)
	save()
	mod_set_status("Career dimulai, starter diambil: " + mod_car_name(pick) + ". Uang career: " + money_text(career_money) + "." + mod_refresh_scene())

func mod_add_career_money() -> void:
	if not mod_guard_action():
		return
	if career_money >= MAX_CAREER_MONEY:
		mod_set_status("Uang career sudah maksimum: " + money_text(career_money) + "." + mod_refresh_scene())
		return
	career_money = clampi(career_money + 5000000, 0, MAX_CAREER_MONEY)
	save()
	mod_set_status("Uang career sekarang: " + money_text(career_money) + "." + mod_refresh_scene())

func mod_unlock_cars() -> void:
	if not mod_guard_action():
		return
	var added: = 0
	var already: = 0
	var skipped: = 0
	for id in Cars.CARS.keys():
		var cid: = str(id)
		var spec: Dictionary = Cars.CARS[cid]
		if bool(spec.get("engine_only", false)) or Cars.is_paid(cid) or Cars.is_dlc(cid):
			skipped += 1
			continue
		if career_cars().any(func(o): return Cars.base_id(str(o)) == cid):
			already += 1
			continue
		var key: = next_instance_key(cid)
		owned_cars.append(key)
		tag_career_car(key)
		lock_sale(key)
		added += 1
	save()
	var slot_warn: = ""
	if owned_cars.size() > car_slots():
		slot_warn = " PERINGATAN SLOT: garasi %d/%d melebihi slot." % [owned_cars.size(), car_slots()]
	mod_set_status("Mobil career baru: %d. Sudah punya: %d. Dilewati (mesin/berbayar/DLC): %d. Garasi %d/%d.%s%s" % [added, already, skipped, owned_cars.size(), car_slots(), slot_warn, mod_refresh_scene()])

func mod_max_upgrade() -> void:
	if not mod_guard_action():
		return
	var uid: = mod_career_uid()
	if uid == "":
		mod_set_status("GAGAL: belum ada mobil career. Ambil starter atau Buka Semua Mobil Career dulu.")
		return
	var lv: Dictionary = (upgrades.get(uid, {}) as Dictionary).duplicate()
	var pd: Dictionary = (paid.get(uid, {}) as Dictionary).duplicate()
	for u in Cars.UPGRADES:
		var k: = str((u as Dictionary)["key"])
		var mx: = Cars.max_level(Cars.base_id(uid), k, get_swap(uid))
		lv[k] = maxi(int(lv.get(k, 0)), mx)
		pd[k] = maxi(int(pd.get(k, 0)), mx)
	upgrades[uid] = lv
	paid[uid] = pd
	var tyre_i: = Cars.TYRE_SETS.size() - 1
	tyre_sets[uid] = "%d:0%s" % [tyre_i, _axle_tail(str(tyre_sets.get(uid, "")))]
	mod_refill_repair(true)
	save()
	mod_set_status("Upgrade maks + ban %s diterapkan ke %s (%s).%s" % [str(Cars.TYRE_SETS[tyre_i]["name"]), mod_car_name(uid), uid, mod_refresh_scene()])

func mod_refill_repair(silent: bool = false) -> void:
	if not mod_offline_ok():
		if not silent:
			mod_set_status("TERKUNCI (" + mod_lock_reason() + "): hanya offline/career.")
		return
	var uid: = mod_career_uid()
	if uid == "":
		if not silent:
			mod_set_status("GAGAL: belum ada mobil career. Ambil starter atau Buka Semua Mobil Career dulu.")
		return
	nos[uid] = "heavy:%d" % int(Cars.NOS_PKGS["heavy"]["races_hi"])
	meth[uid] = Cars.METH_RACES_HI
	engine_health[uid] = 100.0
	gb_health[uid] = 100.0
	save()
	if not silent:
		mod_set_status("Nitro & methanol penuh, mesin dan gearbox 100%%: %s (%s).%s" % [mod_car_name(uid), uid, mod_refresh_scene()])

func mod_unlock_rims() -> void:
	if not mod_guard_action():
		return
	var added: = 0
	for r in Cars.RIMS:
		var rid: = str((r as Dictionary).get("id", ""))
		if rid != "" and not owned_rims.has(rid):
			owned_rims.append(rid)
			added += 1
	save()
	mod_set_status("Velg dibuka: %d baru, total %d velg dimiliki. Pasang di garasi/paintshop." % [added, owned_rims.size()] + mod_refresh_scene())

func mod_add_xp() -> void:
	if not mod_guard_action():
		return
	var before: = player_level()
	add_xp(10000)
	save()
	mod_set_status("XP ditambah 10.000. Level %d -> %d. Total XP %d." % [before, player_level(), xp] + mod_refresh_scene())

func mod_free_swap() -> void:
	if not mod_guard_action():
		return
	var uid: = mod_career_uid()
	if uid == "":
		mod_set_status("GAGAL: belum ada mobil career. Ambil starter atau Buka Semua Mobil Career dulu.")
		return
	var donors: = Cars.swap_donors(Cars.base_id(uid))
	if donors.is_empty():
		mod_set_status("GAGAL: %s tidak punya donor swap mesin." % mod_car_name(uid))
		return
	var best: = ""
	var best_kw: = -1.0
	for d in donors:
		var did: = str(d)
		if Cars.is_paid(did) or Cars.is_dlc(did):
			continue
		var kw: = float(Cars.get_car(did).get("kw", 0.0))
		if kw > best_kw:
			best_kw = kw
			best = did
	if best == "":
		mod_set_status("GAGAL: donor swap hanya mobil berbayar/DLC, tidak dibuka.")
		return
	var price: = Cars.swap_price(best)
	var old_money: = career_money
	var old_gc: = garage_career
	garage_career = true
	if career_money < price:
		career_money = clampi(price, 0, MAX_CAREER_MONEY)
	var res: = swap_engine(uid, best, 0)
	garage_career = old_gc
	career_money = old_money
	save()
	if res == "":
		mod_set_status("Swap gratis berhasil: %s sekarang bermesin %s (%.0f kW). Uang career tidak berkurang." % [mod_car_name(uid), mod_car_name(best), best_kw] + mod_refresh_scene())
	else:
		mod_set_status("GAGAL swap mesin %s: kode '%s' (full=slot mesin penuh, fit=tidak cocok, same=sudah mesin itu, money=uang kurang)." % [mod_car_name(best), res])

func mod_max_streak() -> void:
	if not mod_guard_action():
		return
	Career.set_streak(5)
	save()
	mod_set_status("Streak street diset 5: bayaran street +25% sampai kalah street." + mod_refresh_scene())

func mod_repair_all() -> void:
	if not mod_guard_action():
		return
	var n: = 0
	for uid_v in owned_cars:
		var uid: = str(uid_v)
		engine_health[uid] = 100.0
		gb_health[uid] = 100.0
		n += 1
	save()
	mod_set_status("Semua mobil diperbaiki: %d mobil, mesin dan gearbox 100%%." % n + mod_refresh_scene())

func mod_refill_all() -> void:
	if not mod_guard_action():
		return
	var n: = 0
	for uid_v in owned_cars:
		var uid: = str(uid_v)
		nos[uid] = "heavy:%d" % int(Cars.NOS_PKGS["heavy"]["races_hi"])
		meth[uid] = Cars.METH_RACES_HI
		n += 1
	save()
	mod_set_status("Nitro dan methanol diisi penuh untuk %d mobil." % n + mod_refresh_scene())

func mod_weather(raining_in: bool, rain_k_in: float) -> Array:
	if mod_active("weather"):
		return [false, 0.0]
	return [raining_in, rain_k_in]

func mod_cpu_late(delay_in: float, shift_rpm_in: float, cpu_limit: float) -> Array:
	if mod_active("cpu_late"):
		return [maxf(delay_in, 1.1), minf(shift_rpm_in, cpu_limit * 0.78)]
	return [delay_in, shift_rpm_in]

func mod_xp_amount(amount: int) -> int:
	return amount * mod_reward_mult if mod_active("xp_reward") else amount

func mod_normal_reward_bonus(payout: int) -> int:
	if not mod_active("xp_reward") or payout <= 0:
		return 0
	var bonus: = payout * (mod_reward_mult - 1)
	money = clampi(money + bonus, 0, MAX_MONEY)
	save()
	return bonus

func mod_streak_after_loss(current: int) -> int:
	return current if mod_active("streak_keep") else 0

func mod_lose_payout(consolation: int, full_pay: int) -> int:
	return full_pay if mod_active("lose_full") else consolation


func mod_snapshot(car: Object) -> Dictionary:
	var tq: Array = []
	for v in car.get("TQ_PTS"):
		tq.append(float(v))
	return {"ratios": (car.get("RATIOS") as Array).duplicate(), "boost_full": float(car.get("BOOST_FULL")), "boost_hi": float(car.get("BOOST_HI")), "boost_lo": float(car.get("BOOST_LO")), "wheel_r": float(car.get("WHEEL_R")), "sus_w": float(car.get("sus_w")), "sus_z": float(car.get("sus_z")), "clutch_t": float(car.get("clutch_t")), "tq": tq, "cd": float(car.get("CD")), "mu": float(car.get("MU")), "mass": float(car.get("MASS")), "shift": float(car.get("SHIFT_TIME")), "limit": float(car.get("LIMIT")), "roll": float(car.get("ROLL")), "eff": float(car.get("EFF")), "load": float(car.get("DRIVEN_LOAD")), "nos_kw": float(car.get("nos_kw")), "nos_dur": float(car.get("nos_dur")), "nos_rpm": float(car.get("nos_rpm")), "nos_gear": int(car.get("nos_gear")), "final": float(car.get("FINAL")), "area": float(car.get("AREA")), "engine_brake": float(car.get("ENGINE_BRAKE")), "spin_rpm": float(car.get("SPIN_RPM")), "slip_rpm": float(car.get("SLIP_RPM")), "rev_target": float(car.get("rev_target")), "lc_rpm": float(car.get("lc_rpm")), "wet": float(car.get("wet")), "idle": float(car.get("IDLE"))}

func mod_apply_race(player: Object, spec: Dictionary) -> void:
	_mod_prev_finished = false
	_mod_player = player
	_mod_spec = spec
	_mod_base = mod_snapshot(player)
	_mod_base["kw0"] = float(spec.get("kw", 0.0))
	mod_log("apply_race ctx=" + str(mod_race_ctx) + " aktif=" + str(mod_active_count()))
	mod_race_tick(player)

func mod_apply_cpu(cpu: Object) -> void:
	_mod_cpu = cpu
	_mod_cpu_base = mod_snapshot(cpu)

func mod_race_tick(player: Object) -> void:
	if player == null or not is_instance_valid(player):
		return
	if player != _mod_player or _mod_base.is_empty():
		mod_apply_race(player, _mod_spec)
		return
	var fin_now: = bool(player.get("finished"))
	if fin_now and not _mod_prev_finished and mod_offline_ok() and mod_ctx_ok():
		_mod_stats["races"] = int(_mod_stats["races"]) + 1
		var et_now: = float(player.get("et"))
		if et_now > 0.0:
			_mod_stats["last_et"] = et_now
			_mod_stats["et_sum"] = float(_mod_stats["et_sum"]) + et_now
			if float(_mod_stats["best_et"]) <= 0.0 or et_now < float(_mod_stats["best_et"]):
				_mod_stats["best_et"] = et_now
		_mod_stats["top_kmh"] = maxi(int(_mod_stats["top_kmh"]), int(float(player.get("top_speed")) * 3.6))
		if _mod_cpu != null and is_instance_valid(_mod_cpu) and float(player.get("x")) >= float(_mod_cpu.get("x")):
			_mod_stats["wins"] = int(_mod_stats["wins"]) + 1
		if mod_active("auto_repair") or mod_active("auto_nitro"):
			mod_auto_after_race()
	_mod_prev_finished = fin_now
	var b: = _mod_base
	var want: = mod_power_mult if mod_active("power") else 1.0
	var tq: Array = []
	for v in b["tq"]:
		tq.append(float(v) * want)
	player.set("TQ_PTS", tq)
	player.set("CD", float(b["cd"]) / want)
	if not _mod_spec.is_empty():
		_mod_spec["kw"] = float(_mod_spec.get("kw", 0.0)) if want == 1.0 else float(b.get("kw0", _mod_spec.get("kw", 0.0))) * want
	var mu: = minf(float(b["mu"]) * mod_grip_mult, 2.6) if mod_active("grip") else float(b["mu"])
	player.set("MU", mu)
	player.set("mu_base", mu)
	player.set("MASS", maxf(float(b["mass"]) * mod_light_mult, 500.0) if mod_active("light") else float(b["mass"]))
	player.set("SHIFT_TIME", 0.03 if mod_active("shift") else float(b["shift"]))
	player.set("LIMIT", float(b["limit"]) + 800.0 if mod_active("limiter") else float(b["limit"]))
	player.set("ROLL", 0.0 if mod_active("aero") else float(b["roll"]))
	player.set("EFF", 0.99 if mod_active("aero") else float(b["eff"]))
	player.set("DRIVEN_LOAD", 1.0 if mod_active("aero") else float(b["load"]))
	if mod_active("nitro"):
		player.set("nos_kw", maxf(float(b["nos_kw"]), mod_nitro_kw))
		player.set("nos_dur", 999.0)
		player.set("nos_rpm", 0.0)
		player.set("nos_gear", 1)
		if bool(player.get("launched")) and not bool(player.get("finished")):
			player.set("nos_t", maxf(float(player.get("nos_t")), 2.0))
			player.set("nos_used", true)
	else:
		player.set("nos_kw", float(b["nos_kw"]))
		player.set("nos_dur", float(b["nos_dur"]))
		player.set("nos_rpm", float(b["nos_rpm"]))
		player.set("nos_gear", int(b["nos_gear"]))
	var final_mult: = 1.0
	if mod_active("topspeed"):
		final_mult *= 0.8
	if mod_active("final_drive"):
		final_mult *= 1.25
	player.set("FINAL", float(b["final"]) * final_mult)
	player.set("AREA", float(b["area"]) * 0.65 if mod_active("topspeed") else float(b["area"]))
	player.set("ENGINE_BRAKE", mod_brake_force if mod_active("brake_max") else float(b["engine_brake"]))
	if mod_active("brake_max") and bool(player.get("braking")) and float(player.get("v")) > 0.0:
		player.set("v", maxf(0.0, float(player.get("v")) - 14.0 * (mod_brake_force / 320.0) * get_process_delta_time()))
	if mod_active("boost_max") and float(b.get("boost_full", 0.0)) > 0.0:
		player.set("BOOST_FULL", float(b["boost_full"]) * mod_boost_mult)
		player.set("BOOST_HI", float(b["boost_hi"]) * 0.82)
		player.set("BOOST_LO", float(b["boost_lo"]) * 0.82)
	else:
		player.set("BOOST_FULL", float(b.get("boost_full", 0.0)))
		player.set("BOOST_HI", float(b.get("boost_hi", 0.0)))
		player.set("BOOST_LO", float(b.get("boost_lo", 0.0)))
	if mod_active("gear_close"):
		var rr: Array = []
		for rv in b.get("ratios", []):
			rr.append(float(rv) * mod_gear_mult)
		player.set("RATIOS", rr)
	else:
		player.set("RATIOS", (b.get("ratios", []) as Array).duplicate())
	player.set("WHEEL_R", float(b.get("wheel_r", 0.285)) * mod_tyre_press if mod_active("tyre_soft") else float(b.get("wheel_r", 0.285)))
	if mod_active("tyre_soft"):
		player.set("MU", minf(float(player.get("MU")) * 1.15, 2.6))
		player.set("mu_base", float(player.get("MU")))
	player.set("sus_w", float(b.get("sus_w", 9.4)) * 1.45 if mod_active("susp_stiff") else float(b.get("sus_w", 9.4)))
	player.set("sus_z", 0.55 if mod_active("susp_stiff") else float(b.get("sus_z", 0.32)))
	player.set("clutch_t", 0.01 if mod_active("clutch_fast") else float(b.get("clutch_t", 0.08)))
	if mod_active("clutch_fast"):
		player.set("shift_slip", 0.0)
	var launched_now: = bool(player.get("launched"))
	player.set("SPIN_RPM", 99999.0 if (mod_active("launch") and launched_now) else float(b["spin_rpm"]))
	if mod_active("launch") and launched_now:
		player.set("slip", 0.0)
		player.set("shift_slip", 0.0)
		player.set("spin", false)
	if mod_active("perfect_start"):
		var best: = float(_mod_spec.get("best_launch", 0.0))
		if best <= 0.0:
			best = float(b["spin_rpm"]) * 0.92
		player.set("rev_target", best)
		player.set("lc_rpm", best)
	else:
		player.set("rev_target", float(b["rev_target"]))
		player.set("lc_rpm", float(b["lc_rpm"]))
	if mod_active("tyre_temp") and not launched_now:
		player.set("bo_temp", 1.0)
	if mod_active("autoshift") and launched_now and bool(player.get("throttle")) and not bool(player.get("finished")) and float(player.get("shift_t")) <= 0.0:
		var ratios: Array = player.get("RATIOS")
		if int(player.get("gear")) < ratios.size() and float(player.get("rpm")) >= float(player.get("LIMIT")) - 90.0 and player.has_method("try_shift"):
			player.call("try_shift", 1)
	player.set("wet", 0.0 if (mod_active("dry_track") or mod_active("sand_proof")) else float(b.get("wet", 0.0)))
	player.set("IDLE", float(b.get("idle", 900.0)) + mod_idle_add if mod_active("idle_race") else float(b.get("idle", 900.0)))
	if mod_active("throttle_fast") and bool(player.get("throttle")) and not bool(player.get("finished")):
		player.set("thr_pos", 1.0)
	if mod_active("burnout_max"):
		player.set("bo_temp", 1.0)
	if mod_active("sand_proof"):
		player.set("sand_dmg", 0.0)
		player.set("sand_imp", 0.0)
	if _mod_cpu != null and is_instance_valid(_mod_cpu) and not _mod_cpu_base.is_empty():
		var cb: = _mod_cpu_base
		if mod_active("cpu_slow"):
			var ctq: Array = []
			for v in cb["tq"]:
				ctq.append(float(v) * mod_cpu_mult)
			_mod_cpu.set("TQ_PTS", ctq)
			_mod_cpu.set("SHIFT_TIME", maxf(float(cb["shift"]), 0.55))
			_mod_cpu.set("MU", float(cb["mu"]) * 0.7)
			_mod_cpu.set("mu_base", float(cb["mu"]) * 0.7)
		else:
			_mod_cpu.set("TQ_PTS", (cb["tq"] as Array).duplicate())
			_mod_cpu.set("SHIFT_TIME", float(cb["shift"]))
			_mod_cpu.set("MU", float(cb["mu"]))
			_mod_cpu.set("mu_base", float(cb["mu"]))

func mod_reward_bonus(payout: int) -> int:
	if not mod_active("reward") or payout <= 0:
		return 0
	var bonus: = payout * (mod_reward_mult - 1)
	career_money = clampi(career_money + bonus, 0, MAX_CAREER_MONEY)
	save()
	return bonus


func mod_show_tab(idx: int) -> void:
	_mod_page_idx = idx
	for i in range(_mod_pages.size()):
		(_mod_pages[i] as Control).visible = i == idx
		_mod_style_btn(_mod_tab_btns[i], Color(0.85, 0.14, 0.09, 1.0) if i == idx else Color(0.16, 0.16, 0.18, 1.0))
	mod_update_info()
	mod_toast("Tab " + str((_mod_tab_btns[idx] as Button).text) + ": ketuk toggle/aksi, semua offline saja.")

func mod_info_detail_text() -> String:
	var uid: = mod_career_uid()
	var lock: = mod_lock_reason()
	var lines: Array = []
	lines.append("Versi: Mod Menu xD v7 (karbon premium merah/oranye)")
	lines.append("Status: " + ("TERKUNCI - " + lock if lock != "" else "OFFLINE - fitur bisa dipakai"))
	lines.append("Fitur aktif: %d dari %d toggle" % [mod_active_count(), mod_cfg.size()])
	lines.append("Saldo career: " + money_text(career_money) + " | Uang utama: " + money_text(money))
	lines.append("Mobil career aktif: " + ((mod_car_name(uid) + " (" + uid + ")") if uid != "" else "belum ada"))
	lines.append("Pengali hadiah: x%d | Tenaga x%.2f | Grip x%.1f | Bobot x%.2f" % [mod_reward_mult, mod_power_mult, mod_grip_mult, mod_light_mult])
	if mod_active("stats_sesi") or int(_mod_stats["races"]) > 0:
		var races_n: = int(_mod_stats["races"])
		lines.append("Statistik sesi: %d balapan, %d menang (%d%%), ET terbaik %s, ET terakhir %s, rata-rata %s, puncak %d km/jam" % [races_n, int(_mod_stats["wins"]), int(roundf(100.0 * float(_mod_stats["wins"]) / float(maxi(races_n, 1)))), ("%.3f dtk" % float(_mod_stats["best_et"])) if float(_mod_stats["best_et"]) > 0.0 else "-", ("%.3f dtk" % float(_mod_stats["last_et"])) if float(_mod_stats["last_et"]) > 0.0 else "-", ("%.3f dtk" % (float(_mod_stats["et_sum"]) / float(maxi(races_n, 1)))) if float(_mod_stats["et_sum"]) > 0.0 else "-", int(_mod_stats["top_kmh"])])
	lines.append("Reaksi start terbaik: " + (str(_mod_react_best) + " ms" if _mod_react_best > 0 else "belum latihan (tab Career)"))
	lines.append("Log terakhir: " + _mod_last_log)
	lines.append("Online/duel/pasar/leaderboard/taruhan terkunci. DLC tidak dibuka.")
	return "\n".join(lines)

func _mod_repaint_all() -> void:
	for k in _mod_checks.keys():
		_mod_paint_toggle(str(k), str(_mod_check_text.get(k, k)))
	_mod_refresh_sliders()
	_mod_update_overlays()
	mod_update_fab()
	mod_update_info()

func _mod_refresh_sliders() -> void:
	var vals: = {"power_mult": mod_power_mult, "grip_mult": mod_grip_mult, "light_mult": mod_light_mult, "brake_force": mod_brake_force, "nitro_kw": mod_nitro_kw, "cpu_mult": mod_cpu_mult, "time_scale": mod_time_scale, "reward_mult": float([2, 5, 10].find(mod_reward_mult)), "boost_mult": mod_boost_mult, "gear_mult": mod_gear_mult, "tyre_press": mod_tyre_press, "idle_add": mod_idle_add}
	for k in _mod_sliders.keys():
		var e: Dictionary = _mod_sliders[k]
		var sl: HSlider = e["slider"]
		if is_instance_valid(sl) and vals.has(k):
			sl.set_value_no_signal(float(vals[k]))
			(e["lab"] as Label).text = str(e["label"]) + ": " + str((e["fn"] as Callable).call(float(vals[k])))

func mod_all_off() -> void:
	for k in mod_cfg.keys():
		mod_cfg[k] = false
	Engine.time_scale = 1.0
	mod_save_cfg()
	_mod_repaint_all()
	mod_set_status("Semua fitur dimatikan. Kecepatan game kembali normal.")

func mod_apply_preset(name: String) -> void:
	if not mod_guard_action():
		return
	var sets: = {
		"santai": ["grip", "autoshift", "launch", "perfect_start", "damage", "weather", "fps_meter"],
		"balap": ["power", "grip", "light", "shift", "limiter", "aero", "brake_max", "launch", "perfect_start", "autoshift", "tyre_temp", "nitro", "hud_big"],
		"drag": ["power", "grip", "light", "shift", "limiter", "launch", "perfect_start", "autoshift", "tyre_temp", "nitro", "boost_max", "gear_close", "tyre_soft", "clutch_fast", "hud_big", "hud_pro", "stats_sesi"],
		"hemat": ["grip", "autoshift", "launch", "weather", "fps_meter", "auto_repair", "auto_nitro"],
		"hujan": ["grip", "weather", "dry_track", "sand_proof", "launch", "autoshift", "damage", "fps_meter", "hud_big"],
		"street": ["power", "grip", "shift", "launch", "perfect_start", "autoshift", "nitro", "throttle_fast", "shift_light", "streak_keep", "lose_full", "hud_big", "stats_sesi"],
		"maksimal": ["power", "grip", "light", "shift", "limiter", "aero", "brake_max", "topspeed", "final_drive", "nitro", "cpu_slow", "cpu_late", "launch", "perfect_start", "autoshift", "tyre_temp", "weather", "streak_keep", "lose_full", "damage", "fps_meter", "hud_big", "money", "reward", "xp_reward", "career_unlock", "free_shop", "sell_full", "consumable", "auto_repair", "auto_nitro", "boost_max", "gear_close", "tyre_soft", "susp_stiff", "clutch_fast", "hud_pro", "stats_sesi", "dry_track", "throttle_fast", "idle_race", "burnout_max", "sand_proof", "shift_light"],
	}
	if not sets.has(name):
		return
	for k in mod_cfg.keys():
		mod_cfg[k] = (sets[name] as Array).has(k)
	if bool(mod_cfg.get("money", false)):
		career_money = MAX_CAREER_MONEY
		save()
	mod_save_cfg()
	_mod_repaint_all()
	mod_set_status("Preset Mode " + name.capitalize() + " aktif: %d fitur ON, sisanya OFF. Semua offline saja." % mod_active_count())

func mod_save_profile() -> void:
	var cf: = ConfigFile.new()
	cf.load("user://modmenu_xd.cfg")
	for k in mod_cfg.keys():
		cf.set_value("profile", str(k), bool(mod_cfg[k]))
	cf.set_value("profile", "power_mult", mod_power_mult)
	cf.set_value("profile", "nitro_kw", mod_nitro_kw)
	cf.set_value("profile", "cpu_mult", mod_cpu_mult)
	cf.set_value("profile", "time_scale", mod_time_scale)
	cf.set_value("profile", "grip_mult", mod_grip_mult)
	cf.set_value("profile", "light_mult", mod_light_mult)
	cf.set_value("profile", "brake_force", mod_brake_force)
	cf.set_value("profile", "reward_mult", mod_reward_mult)
	cf.set_value("profile", "boost_mult", mod_boost_mult)
	cf.set_value("profile", "gear_mult", mod_gear_mult)
	cf.set_value("profile", "tyre_press", mod_tyre_press)
	cf.set_value("profile", "idle_add", mod_idle_add)
	cf.save("user://modmenu_xd.cfg")
	mod_set_status("Profil toggle tersimpan: %d fitur ON beserta nilai slider." % mod_active_count())

func mod_load_profile() -> void:
	if not mod_guard_action():
		return
	var cf: = ConfigFile.new()
	if cf.load("user://modmenu_xd.cfg") != OK or not cf.has_section("profile"):
		mod_set_status("GAGAL muat profil: belum ada profil tersimpan. Atur toggle lalu ketuk Simpan Profil Toggle.")
		return
	for k in mod_cfg.keys():
		mod_cfg[k] = bool(cf.get_value("profile", str(k), false))
	mod_power_mult = clampf(float(cf.get_value("profile", "power_mult", mod_power_mult)), 1.0, 5.0)
	mod_nitro_kw = clampf(float(cf.get_value("profile", "nitro_kw", mod_nitro_kw)), 65.0, 200.0)
	mod_cpu_mult = clampf(float(cf.get_value("profile", "cpu_mult", mod_cpu_mult)), 0.2, 1.0)
	mod_time_scale = clampf(float(cf.get_value("profile", "time_scale", mod_time_scale)), 0.3, 1.5)
	mod_grip_mult = clampf(float(cf.get_value("profile", "grip_mult", mod_grip_mult)), 1.0, 2.5)
	mod_light_mult = clampf(float(cf.get_value("profile", "light_mult", mod_light_mult)), 0.5, 1.0)
	mod_brake_force = clampf(float(cf.get_value("profile", "brake_force", mod_brake_force)), 100.0, 500.0)
	mod_reward_mult = int(cf.get_value("profile", "reward_mult", mod_reward_mult))
	if not [2, 5, 10].has(mod_reward_mult):
		mod_reward_mult = 5
	mod_boost_mult = clampf(float(cf.get_value("profile", "boost_mult", mod_boost_mult)), 1.0, 2.5)
	mod_gear_mult = clampf(float(cf.get_value("profile", "gear_mult", mod_gear_mult)), 0.85, 1.3)
	mod_tyre_press = clampf(float(cf.get_value("profile", "tyre_press", mod_tyre_press)), 0.6, 1.2)
	mod_idle_add = clampf(float(cf.get_value("profile", "idle_add", mod_idle_add)), 0.0, 1500.0)
	if bool(mod_cfg.get("money", false)):
		career_money = MAX_CAREER_MONEY
		save()
	mod_save_cfg()
	_mod_repaint_all()
	mod_set_status("Profil toggle dimuat: %d fitur ON, slider dipulihkan." % mod_active_count())

func mod_auto_after_race() -> void:
	var uid: = mod_career_uid()
	if uid == "":
		mod_log("auto setelah balapan: belum ada mobil career")
		return
	var done: Array = []
	if mod_active("auto_repair"):
		engine_health[uid] = 100.0
		gb_health[uid] = 100.0
		done.append("mesin/gearbox 100%")
	if mod_active("auto_nitro"):
		nos[uid] = "heavy:%d" % int(Cars.NOS_PKGS["heavy"]["races_hi"])
		meth[uid] = Cars.METH_RACES_HI
		done.append("nitro/methanol penuh")
	save()
	var msg: = "Auto setelah balapan (" + mod_car_name(uid) + "): " + ", ".join(done) + "."
	mod_log(msg)
	mod_toast(msg)

func _mod_update_overlays() -> void:
	if _mod_fps_label != null and is_instance_valid(_mod_fps_label):
		_mod_fps_label.visible = mod_active("fps_meter")
		if _mod_fps_label.visible:
			_mod_fps_label.text = "FPS %d" % Engine.get_frames_per_second()
	if _mod_hud_label != null and is_instance_valid(_mod_hud_label):
		_mod_hud_label.visible = mod_active("hud_big") or mod_active("hud_pro")
		if _mod_hud_label.visible:
			if _mod_player != null and is_instance_valid(_mod_player):
				var hud_txt: = "%d km/jam   RPM %d   Gigi %d" % [int(float(_mod_player.get("v")) * 3.6), int(float(_mod_player.get("rpm"))), int(_mod_player.get("gear"))]
				if mod_active("hud_pro"):
					var gap_m: = 0.0
					if _mod_cpu != null and is_instance_valid(_mod_cpu):
						gap_m = float(_mod_player.get("x")) - float(_mod_cpu.get("x"))
					hud_txt += "   Boost %.1f psi   CPU %+.1f m   Puncak %d" % [float(_mod_player.get("boost")), gap_m, int(float(_mod_player.get("top_speed")) * 3.6)]
				_mod_hud_label.text = hud_txt
			else:
				_mod_hud_label.text = "HUD: menunggu balapan offline"
	if _mod_shift_label != null and is_instance_valid(_mod_shift_label):
		_mod_shift_label.visible = mod_active("shift_light") and _mod_player != null and is_instance_valid(_mod_player) and bool(_mod_player.get("launched")) and not bool(_mod_player.get("finished")) and float(_mod_player.get("rpm")) >= float(_mod_player.get("LIMIT")) - 350.0


func mod_daily_bonus() -> void:
	if not mod_guard_action():
		return
	var today: = Time.get_date_string_from_system()
	var cf: = ConfigFile.new()
	cf.load("user://modmenu_xd.cfg")
	if str(cf.get_value("daily", "last", "")) == today:
		mod_set_status("Bonus harian sudah diklaim hari ini (" + today + "). Kembali besok.")
		return
	cf.set_value("daily", "last", today)
	cf.save("user://modmenu_xd.cfg")
	career_money = clampi(career_money + 1000000, 0, MAX_CAREER_MONEY)
	add_xp(2000)
	save()
	mod_set_status("Bonus harian diklaim: +1.000.000 uang career, +2.000 XP. Saldo: " + money_text(career_money) + "." + mod_refresh_scene())

func mod_reaction_tap() -> void:
	if _mod_react_state == 0:
		_mod_react_state = 1
		_mod_react_at = Time.get_ticks_msec() + randi_range(1200, 3200)
		mod_set_status("Latihan reaksi: tunggu tulisan HIJAU, lalu ketuk tombol ini secepatnya.")
	elif _mod_react_state == 1:
		_mod_react_state = 0
		mod_set_status("Terlalu cepat, itu false start. Ketuk lagi untuk mulai ulang.")
	else:
		var ms: = Time.get_ticks_msec() - _mod_react_at
		_mod_react_state = 0
		if _mod_react_best <= 0 or ms < _mod_react_best:
			_mod_react_best = ms
		mod_set_status("Reaksi kamu: %d ms. Terbaik sesi ini: %d ms." % [ms, _mod_react_best])

func mod_max_upgrade_all() -> void:
	if not mod_guard_action():
		return
	var n: = 0
	for uid_v in owned_cars:
		var uid: = str(uid_v)
		if not is_career_car(uid):
			continue
		var lv: Dictionary = (upgrades.get(uid, {}) as Dictionary).duplicate()
		var pd: Dictionary = (paid.get(uid, {}) as Dictionary).duplicate()
		for u in Cars.UPGRADES:
			var k: = str((u as Dictionary)["key"])
			var mx: = Cars.max_level(Cars.base_id(uid), k, get_swap(uid))
			lv[k] = maxi(int(lv.get(k, 0)), mx)
			pd[k] = maxi(int(pd.get(k, 0)), mx)
		upgrades[uid] = lv
		paid[uid] = pd
		engine_health[uid] = 100.0
		gb_health[uid] = 100.0
		n += 1
	save()
	mod_set_status("Upgrade maks diterapkan ke %d mobil career." % n + mod_refresh_scene())

func mod_paint_all() -> void:
	if not mod_guard_action():
		return
	var n: = 0
	var skip: = 0
	for uid_v in owned_cars:
		var uid: = str(uid_v)
		if not is_career_car(uid):
			continue
		var lst: Array = Cars.paint_list(Cars.base_id(uid))
		if lst.is_empty():
			skip += 1
			continue
		set_paint(uid, str((lst[0] as Dictionary).get("id", lst[0])) if lst[0] is Dictionary else str(lst[0]))
		n += 1
	save()
	mod_set_status("Cat gratis diterapkan ke %d mobil career (%d tanpa pilihan cat)." % [n, skip] + mod_refresh_scene())

func mod_save_profile_slot(slot: int) -> void:
	var cf: = ConfigFile.new()
	cf.load("user://modmenu_xd.cfg")
	var sec: = "profile" + str(slot)
	for k in mod_cfg.keys():
		cf.set_value(sec, str(k), bool(mod_cfg[k]))
	cf.set_value(sec, "power_mult", mod_power_mult)
	cf.set_value(sec, "grip_mult", mod_grip_mult)
	cf.set_value(sec, "light_mult", mod_light_mult)
	cf.set_value(sec, "brake_force", mod_brake_force)
	cf.set_value(sec, "nitro_kw", mod_nitro_kw)
	cf.set_value(sec, "cpu_mult", mod_cpu_mult)
	cf.set_value(sec, "time_scale", mod_time_scale)
	cf.set_value(sec, "reward_mult", mod_reward_mult)
	cf.set_value(sec, "boost_mult", mod_boost_mult)
	cf.set_value(sec, "gear_mult", mod_gear_mult)
	cf.save("user://modmenu_xd.cfg")
	mod_set_status("Profil %d tersimpan: %d fitur ON beserta slider." % [slot, mod_active_count()])

func mod_load_profile_slot(slot: int) -> void:
	if not mod_guard_action():
		return
	var cf: = ConfigFile.new()
	var sec: = "profile" + str(slot)
	if cf.load("user://modmenu_xd.cfg") != OK or not cf.has_section(sec):
		mod_set_status("GAGAL muat Profil %d: slot kosong. Simpan dulu dari tab Aksi." % slot)
		return
	for k in mod_cfg.keys():
		mod_cfg[k] = bool(cf.get_value(sec, str(k), false))
	mod_power_mult = clampf(float(cf.get_value(sec, "power_mult", mod_power_mult)), 1.0, 5.0)
	mod_grip_mult = clampf(float(cf.get_value(sec, "grip_mult", mod_grip_mult)), 1.0, 2.5)
	mod_light_mult = clampf(float(cf.get_value(sec, "light_mult", mod_light_mult)), 0.5, 1.0)
	mod_brake_force = clampf(float(cf.get_value(sec, "brake_force", mod_brake_force)), 100.0, 500.0)
	mod_nitro_kw = clampf(float(cf.get_value(sec, "nitro_kw", mod_nitro_kw)), 65.0, 200.0)
	mod_cpu_mult = clampf(float(cf.get_value(sec, "cpu_mult", mod_cpu_mult)), 0.2, 1.0)
	mod_time_scale = clampf(float(cf.get_value(sec, "time_scale", mod_time_scale)), 0.3, 1.5)
	mod_reward_mult = int(cf.get_value(sec, "reward_mult", mod_reward_mult))
	if not [2, 5, 10].has(mod_reward_mult):
		mod_reward_mult = 5
	mod_boost_mult = clampf(float(cf.get_value(sec, "boost_mult", mod_boost_mult)), 1.0, 2.5)
	mod_gear_mult = clampf(float(cf.get_value(sec, "gear_mult", mod_gear_mult)), 0.85, 1.3)
	if bool(mod_cfg.get("money", false)):
		career_money = MAX_CAREER_MONEY
		save()
	mod_save_cfg()
	_mod_repaint_all()
	mod_set_status("Profil %d dimuat: %d fitur ON." % [slot, mod_active_count()])

func mod_export_profile() -> void:
	var data: = {"versi": 7, "toggle": mod_cfg.duplicate(), "power_mult": mod_power_mult, "grip_mult": mod_grip_mult, "light_mult": mod_light_mult, "brake_force": mod_brake_force, "nitro_kw": mod_nitro_kw, "cpu_mult": mod_cpu_mult, "time_scale": mod_time_scale, "reward_mult": mod_reward_mult, "boost_mult": mod_boost_mult, "gear_mult": mod_gear_mult, "idle_add": mod_idle_add, "tyre_press": mod_tyre_press}
	var f: = FileAccess.open("user://modmenu_profil_xd.json", FileAccess.WRITE)
	if f == null:
		mod_set_status("GAGAL ekspor profil: file tidak bisa ditulis.")
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	mod_set_status("Profil diekspor ke user://modmenu_profil_xd.json (%d fitur ON)." % mod_active_count())

func mod_import_profile() -> void:
	if not mod_guard_action():
		return
	if not FileAccess.file_exists("user://modmenu_profil_xd.json"):
		mod_set_status("GAGAL impor: file user://modmenu_profil_xd.json tidak ada. Ekspor dulu.")
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://modmenu_profil_xd.json"))
	if not (parsed is Dictionary):
		mod_set_status("GAGAL impor: isi file profil tidak valid.")
		return
	var tog: Dictionary = (parsed as Dictionary).get("toggle", {})
	for k in mod_cfg.keys():
		mod_cfg[k] = bool(tog.get(k, false))
	mod_power_mult = clampf(float((parsed as Dictionary).get("power_mult", mod_power_mult)), 1.0, 5.0)
	mod_boost_mult = clampf(float((parsed as Dictionary).get("boost_mult", mod_boost_mult)), 1.0, 2.5)
	mod_gear_mult = clampf(float((parsed as Dictionary).get("gear_mult", mod_gear_mult)), 0.85, 1.3)
	mod_idle_add = clampf(float((parsed as Dictionary).get("idle_add", mod_idle_add)), 0.0, 1500.0)
	mod_tyre_press = clampf(float((parsed as Dictionary).get("tyre_press", mod_tyre_press)), 0.6, 1.2)
	mod_save_cfg()
	_mod_repaint_all()
	mod_set_status("Profil diimpor dari file: %d fitur ON." % mod_active_count())

func mod_weekly_bonus() -> void:
	if not mod_guard_action():
		return
	var d: = Time.get_date_dict_from_system()
	var week_key: = "%d-W%02d" % [int(d["year"]), int(d["weekday"])]
	var stamp: = Time.get_unix_time_from_system()
	var cf: = ConfigFile.new()
	cf.load("user://modmenu_xd.cfg")
	var last: = int(cf.get_value("weekly", "last_unix", 0))
	if last > 0 and stamp - last < 7 * 24 * 3600:
		var sisa_hari: = int(ceilf(float(7 * 24 * 3600 - (stamp - last)) / 86400.0))
		mod_set_status("Bonus mingguan sudah diklaim. Coba lagi dalam %d hari." % sisa_hari)
		return
	cf.set_value("weekly", "last_unix", stamp)
	cf.set_value("weekly", "week", week_key)
	cf.save("user://modmenu_xd.cfg")
	career_money = clampi(career_money + 5000000, 0, MAX_CAREER_MONEY)
	add_xp(10000)
	save()
	mod_set_status("Bonus mingguan diklaim: +5.000.000 uang career, +10.000 XP. Saldo: " + money_text(career_money) + "." + mod_refresh_scene())

func mod_reset_stats() -> void:
	_mod_stats = {"races": 0, "wins": 0, "best_et": 0.0, "top_kmh": 0, "last_et": 0.0, "et_sum": 0.0}
	mod_set_status("Statistik balapan sesi direset ke nol.")

func mod_unlock_exhausts() -> void:
	if not mod_guard_action():
		return
	var added: = 0
	for e in Cars.EXHAUSTS:
		var eid: = str((e as Dictionary).get("id", ""))
		if eid != "" and not owned_exhausts.has(eid):
			owned_exhausts.append(eid)
			added += 1
	save()
	mod_set_status("Exhaust dibuka: %d baru, total %d exhaust dimiliki. Pasang di garasi." % [added, owned_exhausts.size()] + mod_refresh_scene())

func mod_unlock_extras() -> void:
	if not mod_guard_action():
		return
	owned_trailer = true
	owned_pod = true
	owned_throttles = true
	owned_trumpets = true
	save()
	mod_set_status("Trailer, pod, throttle, dan trumpet dibuka gratis. Pasang di garasi/paintshop." + mod_refresh_scene())

func mod_drag_tyres_all() -> void:
	if not mod_guard_action():
		return
	var tyre_i: = Cars.TYRE_SETS.size() - 1
	var n: = 0
	for uid_v in owned_cars:
		var uid: = str(uid_v)
		if not is_career_car(uid):
			continue
		tyre_sets[uid] = "%d:0%s" % [tyre_i, _axle_tail(str(tyre_sets.get(uid, "")))]
		n += 1
	save()
	mod_set_status("Ban %s dipasang ke %d mobil career." % [str(Cars.TYRE_SETS[tyre_i]["name"]), n] + mod_refresh_scene())

func mod_service_all() -> void:
	if not mod_guard_action():
		return
	var n: = 0
	for uid_v in owned_cars:
		var uid: = str(uid_v)
		engine_health[uid] = 100.0
		gb_health[uid] = 100.0
		nos[uid] = "heavy:%d" % int(Cars.NOS_PKGS["heavy"]["races_hi"])
		meth[uid] = Cars.METH_RACES_HI
		n += 1
	save()
	mod_set_status("Servis penuh: %d mobil diperbaiki 100%% dan nitro/methanol diisi penuh." % n + mod_refresh_scene())
