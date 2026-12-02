extends Node3D

@onready var cam = $Camera3D
@onready var light = $DirectionalLight3D

const GRID_SIZE := 8
const CELL_SIZE := 0.82
const BOARD_OFFSET := -(GRID_SIZE - 1) * CELL_SIZE * 0.5
const BOARD_Z_CENTER := -0.35
const TRAY_Z_CENTER := 5.45
const TRAY_SLOT_SPACING := 2.25
const SAVE_PATH := "user://prism_blast_save.cfg"

const SHAPES = [
	[Vector2i(0, 0)],
	[Vector2i(0, 0), Vector2i(1, 0)],
	[Vector2i(0, 0), Vector2i(0, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(2, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 3)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0),
	 Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1),
	 Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2)]
]

const DAILY_REWARDS = [
	{"day": 1, "xp": 250,  "rerolls": 0, "hammers": 0, "icon": "💎", "short": "+250 XP"},
	{"day": 2, "xp": 400,  "rerolls": 0, "hammers": 0, "icon": "💎", "short": "+400 XP"},
	{"day": 3, "xp": 600,  "rerolls": 1, "hammers": 0, "icon": "🔄", "short": "+600 XP\n+1 Reroll"},
	{"day": 4, "xp": 850,  "rerolls": 0, "hammers": 0, "icon": "💎", "short": "+850 XP"},
	{"day": 5, "xp": 1200, "rerolls": 0, "hammers": 1, "icon": "🔨", "short": "+1200 XP\n+1 Hammer"},
	{"day": 6, "xp": 1600, "rerolls": 0, "hammers": 0, "icon": "💎", "short": "+1600 XP"},
	{"day": 7, "xp": 2500, "rerolls": 2, "hammers": 2, "icon": "🏆", "short": "+2500 XP  •  2x REROLLS  •  2x HAMMERS"}
]

const THEMES = [
	{
		"name": "ARCTIC SLATE",
		"unlock_pts": 0,
		"bg": Color("#0C1322"),
		"table": Color("#131C2E"),
		"accent": Color("#38BDF8"),
		"frame": Color("#28374F"),
		"well_rim": Color("#1D293D"),
		"tile_a": Color("#172236"),
		"tile_b": Color("#121B2B"),
		"palette": [
			Color("#00B4D8"), Color("#E63946"), Color("#10B981"),
			Color("#8B5CF6"), Color("#F59E0B"), Color("#EC4899"), Color("#3B82F6")
		]
	},
	{
		"name": "SUNSET WALNUT",
		"unlock_pts": 0,
		"bg": Color("#180E15"),
		"table": Color("#21141C"),
		"accent": Color("#FB7185"),
		"frame": Color("#452735"),
		"well_rim": Color("#331C27"),
		"tile_a": Color("#29161F"),
		"tile_b": Color("#1F1017"),
		"palette": [
			Color("#E11D48"), Color("#EA580C"), Color("#D97706"),
			Color("#9333EA"), Color("#DB2777"), Color("#059669"), Color("#C026D3")
		]
	},
	{
		"name": "EMERALD JADE",
		"unlock_pts": 2500,
		"bg": Color("#091714"),
		"table": Color("#0F2420"),
		"accent": Color("#34D399"),
		"frame": Color("#1D453E"),
		"well_rim": Color("#15332E"),
		"tile_a": Color("#122B26"),
		"tile_b": Color("#0C1F1B"),
		"palette": [
			Color("#059669"), Color("#0284C7"), Color("#D97706"),
			Color("#0D9488"), Color("#65A30D"), Color("#DB2777"), Color("#2563EB")
		]
	},
	{
		"name": "ROSE MARBLE",
		"unlock_pts": 7500,
		"bg": Color("#1C0E18"),
		"table": Color("#261521"),
		"accent": Color("#F472B6"),
		"frame": Color("#4D2842"),
		"well_rim": Color("#381D30"),
		"tile_a": Color("#2E1727"),
		"tile_b": Color("#21101C"),
		"palette": [
			Color("#E11D48"), Color("#DB2777"), Color("#D97706"),
			Color("#C026D3"), Color("#E11D48"), Color("#0284C7"), Color("#CA8A04")
		]
	},
	{
		"name": "OBSIDIAN GOLD",
		"unlock_pts": 15000,
		"bg": Color("#0A0B10"),
		"table": Color("#13151F"),
		"accent": Color("#FACC15"),
		"frame": Color("#292E40"),
		"well_rim": Color("#1E2230"),
		"tile_a": Color("#171A26"),
		"tile_b": Color("#10121B"),
		"palette": [
			Color("#EAB308"), Color("#06B6D4"), Color("#E11D48"),
			Color("#9333EA"), Color("#16A34A"), Color("#EA580C"), Color("#4F46E5")
		]
	}
]

const MUSIC_PROGRESSION = [
	{"bass": 130.81, "notes": [261.63, 329.63, 392.00, 493.88, 587.33]}, # Cmaj9
	{"bass": 110.00, "notes": [220.00, 261.63, 329.63, 392.00, 493.88]}, # Am9
	{"bass": 87.31,  "notes": [174.61, 220.00, 261.63, 329.63, 392.00]}, # Fmaj9
	{"bass": 98.00,  "notes": [196.00, 246.94, 293.66, 329.63, 392.00]}  # G6
]

var current_theme_idx := 0
var preview_theme_idx := 0
var grid := []
var board_tiles := []
var board_pockets := []
var world_stage: Node3D
var board_frame_mesh: MeshInstance3D
var board_plinth_mesh: MeshInstance3D
var table_mesh: MeshInstance3D
var tray_frame_mesh: MeshInstance3D
var tray_plinth_mesh: MeshInstance3D
var tray_pockets := []
var tray_wells := []
var ghost_cells := []
var highlighted_blocks := []
var tray_pieces := [null, null, null]
var dragging_piece = null
var drag_plane := Plane(Vector3.UP, 0.35)

var target_stage_rot := Vector3.ZERO
var base_cam_pos := Vector3(0.0, 17.5, 11.2)
var shake_strength := 0.0

var tutorial_nodes := []
var tutorial_active := false
var tutorial_time := 0.0

var block_body_mesh: ArrayMesh
var block_cap_mesh: ArrayMesh

var score_3d_node: MeshInstance3D
var score_3d_text_mesh: TextMesh
var best_3d_node: MeshInstance3D
var best_3d_text_mesh: TextMesh
var fever_3d_node: MeshInstance3D
var fever_3d_text_mesh: TextMesh
var progress_bar_fill: MeshInstance3D

var score := 0
var best_score := 0
var lifetime_score := 0
var lines_cleared_run := 0
var music_enabled := true
var sfx_enabled := true
var is_paused := false
var combo := 0
var fever_active := false
var game_over := false
var new_record_achieved := false
var crown_celebrated := false

# Daily Login & Power-Up Inventory
var login_streak := 1
var last_claim_date := ""
var daily_claimed_today := false
var reroll_count := 1
var hammer_count := 1
var hammer_mode := false

var world_env: WorldEnvironment
var fill_light: DirectionalLight3D
var sfx_player: AudioStreamPlayer
var bgm_player: AudioStreamPlayer
var music_time := 0.0

var theme_btn: Button
var daily_btn: Button
var pause_btn: Button
var xp_label: Label
var reroll_btn: Button
var hammer_btn: Button
var daily_panel: Control
var daily_streak_label: Label
var daily_day_boxes := []
var daily_claim_btn: Button
var pause_panel: Control
var music_toggle_btn: Button
var sfx_toggle_btn: Button
var game_over_panel: Control
var final_score_label: Label
var record_badge_label: Label
var unlock_progress_label: Label
var stats_summary_label: Label

func _ready():
	get_viewport().msaa_3d = Viewport.MSAA_4X
	get_viewport().size_changed.connect(update_responsive_camera)
	
	world_stage = Node3D.new()
	add_child(world_stage)
	
	build_3d_meshes()
	load_save_data()
	evaluate_daily_login()
	setup_camera_and_lighting()
	setup_audio()
	setup_3d_hud()
	setup_responsive_overlay_ui()
	build_3d_tabletop()
	build_3d_board()
	build_3d_tray()
	spawn_tray_pieces()
	
	if not daily_claimed_today:
		open_daily_reward_popup()

func _notification(what: int):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if daily_panel != null and daily_panel.visible:
			daily_panel.visible = false
		elif not game_over:
			set_paused(not is_paused)

func _process(delta: float):
	update_procedural_music()
	if is_paused or (daily_panel != null and daily_panel.visible):
		return

	if world_stage != null:
		world_stage.rotation = world_stage.rotation.lerp(target_stage_rot, clamp(delta * 10.0, 0.0, 1.0))
		
	if cam != null:
		if shake_strength > 0.001:
			shake_strength = lerpf(shake_strength, 0.0, clamp(delta * 16.0, 0.0, 1.0))
			cam.position = base_cam_pos + Vector3(
				randf_range(-shake_strength, shake_strength),
				randf_range(-shake_strength * 0.5, shake_strength * 0.5),
				randf_range(-shake_strength, shake_strength)
			)
		else:
			cam.position = cam.position.lerp(base_cam_pos, clamp(delta * 12.0, 0.0, 1.0))
			
	var t = Time.get_ticks_msec() * 0.003
	for i in range(3):
		var p = tray_pieces[i]
		if p != null and p != dragging_piece:
			var home: Vector3 = p.get_meta("home_pos")
			p.position.y = home.y + sin(t + i * 1.4) * 0.035
			
	if tutorial_active and not tutorial_nodes.is_empty():
		tutorial_time += delta * 4.5
		var pulse = 0.88 + sin(tutorial_time) * 0.12
		for tn in tutorial_nodes:
			if is_instance_valid(tn):
				tn.scale = Vector3(pulse, pulse, pulse)

	if fever_active and fever_3d_node != null and fever_3d_node.visible:
		var f_pulse = 1.0 + sin(t * 3.0) * 0.08
		fever_3d_node.scale = Vector3(f_pulse, f_pulse, f_pulse)

	for r in range(GRID_SIZE):
		for c in range(GRID_SIZE):
			var blk = grid[r][c]
			if blk != null and is_instance_valid(blk) and blk.has_meta("special_type"):
				var stype: String = blk.get_meta("special_type")
				if stype == "fuse" and blk.has_meta("cap_mat"):
					var cmat: StandardMaterial3D = blk.get_meta("cap_mat")
					cmat.emission_energy_multiplier = 0.45 + sin(t * 4.5) * 0.35

func trigger_haptic(ms: int = 18):
	if OS.has_feature("mobile") or OS.get_name() in ["Android", "iOS"]:
		Input.vibrate_handheld(ms)

func build_3d_meshes():
	block_body_mesh = make_chamfered_prism(0.46, 0.43, 0.0, 0.44)
	block_cap_mesh = make_chamfered_prism(0.40, 0.31, 0.44, 0.58)

func make_chamfered_prism(bottom_hw: float, top_hw: float, y_bottom: float, y_top: float) -> ArrayMesh:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	var b0 = Vector3(-bottom_hw, y_bottom, -bottom_hw)
	var b1 = Vector3(bottom_hw, y_bottom, -bottom_hw)
	var b2 = Vector3(bottom_hw, y_bottom, bottom_hw)
	var b3 = Vector3(-bottom_hw, y_bottom, bottom_hw)
	
	var t0 = Vector3(-top_hw, y_top, -top_hw)
	var t1 = Vector3(top_hw, y_top, -top_hw)
	var t2 = Vector3(top_hw, y_top, top_hw)
	var t3 = Vector3(-top_hw, y_top, top_hw)
	
	add_quad(st, t0, t1, t2, t3)
	add_quad(st, t3, t2, b2, b3)
	add_quad(st, t1, t0, b0, b1)
	add_quad(st, t0, t3, b3, b0)
	add_quad(st, t2, t1, b1, b2)
	
	st.generate_normals()
	return st.commit()

func add_quad(st: SurfaceTool, v0: Vector3, v1: Vector3, v2: Vector3, v3: Vector3):
	st.add_vertex(v0)
	st.add_vertex(v1)
	st.add_vertex(v2)
	st.add_vertex(v0)
	st.add_vertex(v2)
	st.add_vertex(v3)

func get_today_date_str() -> String:
	var dt = Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [dt["year"], dt["month"], dt["day"]]

func get_yesterday_date_str() -> String:
	var unix_yesterday = Time.get_unix_time_from_system() - 86400
	var dt = Time.get_date_dict_from_unix_time(int(unix_yesterday))
	return "%04d-%02d-%02d" % [dt["year"], dt["month"], dt["day"]]

func evaluate_daily_login():
	var today := get_today_date_str()
	if last_claim_date == today:
		daily_claimed_today = true
	else:
		daily_claimed_today = false
		if last_claim_date == get_yesterday_date_str():
			login_streak = (login_streak % 7) + 1
		elif not last_claim_date.is_empty():
			login_streak = 1

func load_save_data():
	var cfg = ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		best_score = cfg.get_value("stats", "best_score", 0)
		lifetime_score = cfg.get_value("stats", "lifetime_score", 0)
		login_streak = cfg.get_value("daily", "login_streak", 1)
		last_claim_date = cfg.get_value("daily", "last_claim_date", "")
		reroll_count = cfg.get_value("boosts", "reroll_count", 1)
		hammer_count = cfg.get_value("boosts", "hammer_count", 1)
		music_enabled = cfg.get_value("settings", "music_enabled", true)
		sfx_enabled = cfg.get_value("settings", "sfx_enabled", true)
		current_theme_idx = cfg.get_value("settings", "theme_idx", 0) % THEMES.size()
		if lifetime_score < THEMES[current_theme_idx]["unlock_pts"]:
			current_theme_idx = 0
		preview_theme_idx = current_theme_idx

func save_data():
	var cfg = ConfigFile.new()
	cfg.set_value("stats", "best_score", best_score)
	cfg.set_value("stats", "lifetime_score", lifetime_score)
	cfg.set_value("daily", "login_streak", login_streak)
	cfg.set_value("daily", "last_claim_date", last_claim_date)
	cfg.set_value("boosts", "reroll_count", reroll_count)
	cfg.set_value("boosts", "hammer_count", hammer_count)
	cfg.set_value("settings", "music_enabled", music_enabled)
	cfg.set_value("settings", "sfx_enabled", sfx_enabled)
	cfg.set_value("settings", "theme_idx", current_theme_idx)
	cfg.save(SAVE_PATH)

func get_theme() -> Dictionary:
	return THEMES[current_theme_idx]

func setup_camera_and_lighting():
	rotation = Vector3.ZERO
	cam.transform = Transform3D.IDENTITY
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = 38.0
	update_responsive_camera()
	
	light.transform = Transform3D.IDENTITY
	light.shadow_enabled = true
	light.shadow_bias = 0.02
	light.shadow_blur = 1.8
	light.rotation_degrees = Vector3(-45, 34, 0)
	light.light_color = Color("#FFFBF2")
	light.light_energy = 1.32
	
	fill_light = DirectionalLight3D.new()
	fill_light.shadow_enabled = false
	fill_light.rotation_degrees = Vector3(-35, -140, 0)
	fill_light.light_color = Color("#93C5FD")
	fill_light.light_energy = 0.48
	add_child(fill_light)
	
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = get_theme()["bg"]
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#94A3B8")
	env.ambient_light_energy = 0.38
	world_env = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

func update_responsive_camera():
	if cam == null:
		return
	var vp_size = get_viewport().get_visible_rect().size
	if vp_size.y <= 0.0:
		return
	var aspect = vp_size.x / vp_size.y
	var zoom_scale = max(1.0, 0.565 / max(0.35, aspect))
	base_cam_pos = Vector3(0.0, 17.5 * zoom_scale, 11.2 * zoom_scale)
	cam.position = base_cam_pos
	cam.look_at(Vector3(0.0, 0.0, 1.15), Vector3.UP)

func setup_audio():
	sfx_player = AudioStreamPlayer.new()
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = 22050
	gen.buffer_length = 0.4
	sfx_player.stream = gen
	add_child(sfx_player)
	
	bgm_player = AudioStreamPlayer.new()
	var bgm_gen = AudioStreamGenerator.new()
	bgm_gen.mix_rate = 22050
	bgm_gen.buffer_length = 0.25
	bgm_player.stream = bgm_gen
	add_child(bgm_player)
	if music_enabled:
		bgm_player.play()

func update_procedural_music():
	if not music_enabled or is_paused or bgm_player == null:
		return
	if not bgm_player.playing:
		bgm_player.play()
	var pb = bgm_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var frames = pb.get_frames_available()
	if frames <= 0:
		return
		
	var step_len := 0.34 if fever_active else 0.44
	var bar_len := step_len * 8.0
	var prog_size := MUSIC_PROGRESSION.size()
	
	for i in range(frames):
		music_time += 1.0 / 22050.0
		var bar_idx := int(floor(music_time / bar_len)) % prog_size
		var bar_t := fmod(music_time, bar_len)
		var step_idx := int(floor(bar_t / step_len))
		var step_t := fmod(bar_t, step_len)
		
		var chord: Dictionary = MUSIC_PROGRESSION[bar_idx]
		var notes: Array = chord["notes"]
		var note_freq: float = notes[step_idx % notes.size()]
		if fever_active and step_idx % 2 == 1:
			note_freq *= 2.0
			
		var pluck_env := exp(-step_t * 5.2)
		var arp := (sin(TAU * note_freq * music_time) + 0.18 * sin(TAU * note_freq * 2.0 * music_time)) * pluck_env * 0.055
		
		var bass_freq: float = chord["bass"]
		var bass_env := sin(PI * clamp(bar_t / bar_len, 0.0, 1.0)) * 0.85 + 0.15
		var bass := sin(TAU * bass_freq * music_time) * bass_env * 0.075
		
		var pad_freq: float = notes[2] * 0.5
		var pad := sin(TAU * pad_freq * music_time) * bass_env * 0.032
		
		var sample := clampf(arp + bass + pad, -0.35, 0.35)
		pb.push_frame(Vector2(sample, sample))

func play_synth_chord(freqs: Array, decay: float = 13.0):
	if not sfx_enabled or sfx_player == null:
		return
	sfx_player.play()
	var pb = sfx_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var frames = pb.get_frames_available()
	var count = float(max(1, freqs.size()))
	for i in range(frames):
		var t = float(i) / 22050.0
		var env = exp(-t * decay)
		var mix := 0.0
		for idx in range(freqs.size()):
			var delay = idx * 0.024
			if t >= delay:
				var local_t = t - delay
				var f = freqs[idx]
				mix += (sin(TAU * f * local_t) + 0.25 * sin(TAU * f * 2.0 * local_t)) * exp(-local_t * decay)
		var sample = (mix / count) * 0.28 * env
		pb.push_frame(Vector2(sample, sample))

func setup_3d_hud():
	score_3d_node = MeshInstance3D.new()
	score_3d_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	score_3d_text_mesh = TextMesh.new()
	score_3d_text_mesh.text = "0"
	score_3d_text_mesh.pixel_size = 0.015
	score_3d_text_mesh.depth = 0.24
	score_3d_text_mesh.font_size = 76
	score_3d_text_mesh.curve_step = 4.0
	score_3d_node.mesh = score_3d_text_mesh
	
	var s_mat = StandardMaterial3D.new()
	s_mat.albedo_color = Color("#F8FAFC")
	s_mat.roughness = 0.22
	s_mat.metallic = 0.18
	s_mat.emission_enabled = true
	s_mat.emission = Color("#CBD5E1")
	s_mat.emission_energy_multiplier = 0.12
	score_3d_node.material_override = s_mat
	score_3d_node.position = Vector3(0.0, 0.55, -5.05)
	score_3d_node.rotation_degrees = Vector3(-52.0, 0.0, 0.0)
	add_child(score_3d_node)
	
	best_3d_node = MeshInstance3D.new()
	best_3d_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	best_3d_text_mesh = TextMesh.new()
	best_3d_text_mesh.text = "♛ BEST  " + str(best_score)
	best_3d_text_mesh.pixel_size = 0.012
	best_3d_text_mesh.depth = 0.12
	best_3d_text_mesh.font_size = 30
	best_3d_node.mesh = best_3d_text_mesh
	
	var b_mat = StandardMaterial3D.new()
	b_mat.albedo_color = get_theme()["accent"]
	b_mat.roughness = 0.24
	b_mat.emission_enabled = true
	b_mat.emission = get_theme()["accent"]
	b_mat.emission_energy_multiplier = 0.22
	best_3d_node.material_override = b_mat
	best_3d_node.position = Vector3(0.0, 0.85, -5.92)
	best_3d_node.rotation_degrees = Vector3(-52.0, 0.0, 0.0)
	add_child(best_3d_node)
	
	fever_3d_node = MeshInstance3D.new()
	fever_3d_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fever_3d_text_mesh = TextMesh.new()
	fever_3d_text_mesh.text = "🔥 FEVER 1.5x 🔥"
	fever_3d_text_mesh.pixel_size = 0.011
	fever_3d_text_mesh.depth = 0.12
	fever_3d_text_mesh.font_size = 28
	fever_3d_node.mesh = fever_3d_text_mesh
	var f_mat = StandardMaterial3D.new()
	f_mat.albedo_color = Color("#FBBF24")
	f_mat.emission_enabled = true
	f_mat.emission = Color("#F59E0B")
	f_mat.emission_energy_multiplier = 0.55
	fever_3d_node.material_override = f_mat
	fever_3d_node.position = Vector3(0.0, 0.30, -3.95)
	fever_3d_node.rotation_degrees = Vector3(-52.0, 0.0, 0.0)
	fever_3d_node.visible = false
	add_child(fever_3d_node)
	
	var bar_track = MeshInstance3D.new()
	bar_track.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var track_box = BoxMesh.new()
	track_box.size = Vector3(3.6, 0.05, 0.10)
	bar_track.mesh = track_box
	var track_mat = StandardMaterial3D.new()
	track_mat.albedo_color = Color("#1E293B")
	bar_track.material_override = track_mat
	bar_track.position = Vector3(0.0, 0.12, -4.35)
	add_child(bar_track)
	
	progress_bar_fill = MeshInstance3D.new()
	progress_bar_fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fill_box = BoxMesh.new()
	fill_box.size = Vector3(3.6, 0.06, 0.11)
	progress_bar_fill.mesh = fill_box
	var fill_mat = StandardMaterial3D.new()
	fill_mat.albedo_color = get_theme()["accent"]
	fill_mat.emission_enabled = true
	fill_mat.emission = get_theme()["accent"]
	fill_mat.emission_energy_multiplier = 0.35
	progress_bar_fill.material_override = fill_mat
	progress_bar_fill.position = Vector3(0.0, 0.125, -4.35)
	progress_bar_fill.scale.x = 0.02
	add_child(progress_bar_fill)

func set_fever_state(active: bool):
	if fever_active == active:
		return
	fever_active = active
	if fever_3d_node != null:
		fever_3d_node.visible = active
	var th = get_theme()
	if active:
		world_env.environment.background_color = th["bg"].lerp(Color("#2A120A"), 0.55)
		if board_frame_mesh != null:
			board_frame_mesh.material_override.emission_enabled = true
			board_frame_mesh.material_override.emission = Color("#F59E0B")
			board_frame_mesh.material_override.emission_energy_multiplier = 0.32
		spawn_3d_word_popup("FEVER MODE 1.5x!", Vector3(0, 0.65, BOARD_Z_CENTER - 0.6), Color("#FBBF24"), 1.2)
	else:
		world_env.environment.background_color = th["bg"]
		if board_frame_mesh != null:
			board_frame_mesh.material_override.emission_enabled = false

func update_crown_progress():
	if progress_bar_fill == null:
		return
	var target = max(500, best_score)
	var ratio = clamp(float(score) / float(target), 0.02, 1.0)
	var tw = create_tween()
	tw.tween_property(progress_bar_fill, "scale:x", ratio, 0.25).set_ease(Tween.EASE_OUT)
	if score > best_score and best_score > 0 and not crown_celebrated:
		crown_celebrated = true
		progress_bar_fill.material_override.albedo_color = Color("#FBBF24")
		progress_bar_fill.material_override.emission = Color("#FBBF24")
		spawn_3d_word_popup("NEW RECORD!", Vector3(0.0, 0.7, BOARD_Z_CENTER - 0.8), Color("#FBBF24"), 1.2)
		play_synth_chord([523.25, 659.25, 783.99, 1046.50], 9.0)

func spawn_3d_word_popup(word: String, world_pos: Vector3, color: Color, scale_mult: float = 1.0):
	var holder = Node3D.new()
	holder.position = world_pos + Vector3(0.0, 0.65, 0.0)
	holder.rotation_degrees = Vector3(-52.0, randf_range(-8.0, 8.0), 0.0)
	holder.scale = Vector3(0.1, 0.1, 0.1)
	add_child(holder)
	
	var mi = MeshInstance3D.new()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tm = TextMesh.new()
	tm.text = word
	tm.pixel_size = 0.012 * scale_mult
	tm.depth = 0.16 * scale_mult
	tm.font_size = int(44 * scale_mult)
	mi.mesh = tm
	
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color.lightened(0.15)
	mat.roughness = 0.22
	mat.metallic = 0.15
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 0.28
	mi.material_override = mat
	holder.add_child(mi)
	
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(holder, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(holder, "position", holder.position + Vector3(0.0, 1.35, -0.55), 0.95).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(holder, "scale", Vector3.ZERO, 0.16)
	tw.chain().tween_callback(holder.queue_free)

func make_frosted_style(alpha: float = 0.12, radius: int = 20, border_alpha: float = 0.28) -> StyleBoxFlat:
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.85, 0.92, 1.0, alpha)
	sb.border_color = Color(1.0, 1.0, 1.0, border_alpha)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.0, 0.03, 0.1, 0.35)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 4)
	return sb

func make_day_box_style(state: String) -> StyleBoxFlat:
	var sb = StyleBoxFlat.new()
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(18)
	if state == "claimed":
		sb.bg_color = Color(0.06, 0.45, 0.32, 0.42)
		sb.border_color = Color("#34D399")
	elif state == "today":
		sb.bg_color = Color(0.95, 0.72, 0.12, 0.26)
		sb.border_color = Color("#FBBF24")
		sb.set_border_width_all(3)
	else:
		sb.bg_color = Color(0.85, 0.92, 1.0, 0.08)
		sb.border_color = Color(1.0, 1.0, 1.0, 0.18)
	return sb

func setup_responsive_overlay_ui():
	var canvas = CanvasLayer.new()
	canvas.layer = 1
	add_child(canvas)
	
	var safe_top := 22.0
	var safe_rect = DisplayServer.get_display_safe_area()
	if safe_rect.position.y > 0:
		safe_top = max(22.0, float(safe_rect.position.y) * 0.5)
	
	# Top Bar: Theme Button + Daily Gift Button + XP + Pause Button
	var top_bar = Control.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_top = safe_top
	top_bar.offset_bottom = safe_top + 44.0
	top_bar.offset_left = 18.0
	top_bar.offset_right = -18.0
	top_bar.mouse_filter = Control.MOUSE_FILTER_PASS
	canvas.add_child(top_bar)
	
	theme_btn = Button.new()
	theme_btn.text = "✦ " + get_theme()["name"]
	theme_btn.add_theme_stylebox_override("normal", make_frosted_style(0.12, 16, 0.28))
	theme_btn.add_theme_stylebox_override("hover", make_frosted_style(0.20, 16, 0.42))
	theme_btn.add_theme_font_size_override("font_size", 14)
	theme_btn.add_theme_color_override("font_color", get_theme()["accent"])
	theme_btn.size = Vector2(185, 38)
	theme_btn.pressed.connect(cycle_theme)
	top_bar.add_child(theme_btn)
	
	daily_btn = Button.new()
	daily_btn.text = "🎁 DAY " + str(login_streak) if daily_claimed_today else "🎁 CLAIM!"
	daily_btn.add_theme_stylebox_override("normal", make_frosted_style(0.22 if not daily_claimed_today else 0.12, 16, 0.45))
	daily_btn.add_theme_font_size_override("font_size", 14)
	daily_btn.add_theme_color_override("font_color", Color("#FBBF24") if not daily_claimed_today else Color("#CBD5E1"))
	daily_btn.position = Vector2(193, 0)
	daily_btn.size = Vector2(105, 38)
	daily_btn.pressed.connect(open_daily_reward_popup)
	top_bar.add_child(daily_btn)
	
	pause_btn = Button.new()
	pause_btn.text = "⏸"
	pause_btn.add_theme_stylebox_override("normal", make_frosted_style(0.12, 14, 0.28))
	pause_btn.add_theme_stylebox_override("hover", make_frosted_style(0.22, 14, 0.45))
	pause_btn.add_theme_font_size_override("font_size", 17)
	pause_btn.add_theme_color_override("font_color", Color("#F8FAFC"))
	pause_btn.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	pause_btn.offset_left = -42.0
	pause_btn.offset_right = 0.0
	pause_btn.offset_top = -19.0
	pause_btn.offset_bottom = 19.0
	pause_btn.pressed.connect(func(): set_paused(true))
	top_bar.add_child(pause_btn)
	
	xp_label = Label.new()
	xp_label.text = "XP " + str(lifetime_score)
	xp_label.add_theme_font_size_override("font_size", 15)
	xp_label.add_theme_color_override("font_color", Color("#CBD5E1"))
	xp_label.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	xp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	xp_label.offset_left = -185.0
	xp_label.offset_right = -52.0
	xp_label.offset_top = -15.0
	xp_label.offset_bottom = 15.0
	top_bar.add_child(xp_label)
	
	# Bottom Boosters Bar
	var bottom_bar = Control.new()
	bottom_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_bar.offset_top = -68.0
	bottom_bar.offset_bottom = -18.0
	bottom_bar.offset_left = 24.0
	bottom_bar.offset_right = -24.0
	bottom_bar.mouse_filter = Control.MOUSE_FILTER_PASS
	canvas.add_child(bottom_bar)
	
	reroll_btn = Button.new()
	reroll_btn.add_theme_stylebox_override("normal", make_frosted_style(0.14, 18, 0.30))
	reroll_btn.add_theme_font_size_override("font_size", 15)
	reroll_btn.add_theme_color_override("font_color", Color("#F8FAFC"))
	reroll_btn.set_anchors_preset(Control.PRESET_CENTER)
	reroll_btn.offset_left = -175.0
	reroll_btn.offset_right = -10.0
	reroll_btn.offset_top = -21.0
	reroll_btn.offset_bottom = 21.0
	reroll_btn.pressed.connect(use_reroll_boost)
	bottom_bar.add_child(reroll_btn)
	
	hammer_btn = Button.new()
	hammer_btn.add_theme_stylebox_override("normal", make_frosted_style(0.14, 18, 0.30))
	hammer_btn.add_theme_font_size_override("font_size", 15)
	hammer_btn.add_theme_color_override("font_color", Color("#F8FAFC"))
	hammer_btn.set_anchors_preset(Control.PRESET_CENTER)
	hammer_btn.offset_left = 10.0
	hammer_btn.offset_right = 175.0
	hammer_btn.offset_top = -21.0
	hammer_btn.offset_bottom = 21.0
	hammer_btn.pressed.connect(toggle_hammer_mode)
	bottom_bar.add_child(hammer_btn)
	update_boost_buttons()
	
	# 7-Day Tickable Grid Boxes Modal
	daily_panel = Control.new()
	daily_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	daily_panel.visible = false
	canvas.add_child(daily_panel)
	
	var d_dim = ColorRect.new()
	d_dim.color = Color(0.04, 0.07, 0.14, 0.84)
	d_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	daily_panel.add_child(d_dim)
	
	var d_modal = Panel.new()
	d_modal.add_theme_stylebox_override("panel", make_frosted_style(0.16, 32, 0.38))
	d_modal.set_anchors_preset(Control.PRESET_CENTER)
	d_modal.offset_left = -255.0
	d_modal.offset_right = 255.0
	d_modal.offset_top = -325.0
	d_modal.offset_bottom = 325.0
	daily_panel.add_child(d_modal)
	
	var d_title = Label.new()
	d_title.text = "7-DAY CHECK-IN"
	d_title.add_theme_font_size_override("font_size", 30)
	d_title.add_theme_color_override("font_color", Color("#F8FAFC"))
	d_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d_title.position = Vector2(0, 22)
	d_title.size = Vector2(510, 38)
	d_modal.add_child(d_title)
	
	daily_streak_label = Label.new()
	daily_streak_label.add_theme_font_size_override("font_size", 17)
	daily_streak_label.add_theme_color_override("font_color", Color("#FBBF24"))
	daily_streak_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	daily_streak_label.position = Vector2(0, 62)
	daily_streak_label.size = Vector2(510, 26)
	d_modal.add_child(daily_streak_label)
	
	# Build 7 Individual Tickable Day Boxes (Days 1-6 in 3x2 grid, Day 7 wide jackpot box)
	daily_day_boxes.clear()
	for idx in range(7):
		var item: Dictionary = DAILY_REWARDS[idx]
		var box_btn = Button.new()
		box_btn.flat = false
		if idx < 6:
			var col := idx % 3
			var row := idx / 3
			box_btn.position = Vector2(28 + col * 154, 102 + row * 144)
			box_btn.size = Vector2(144, 134)
		else:
			box_btn.position = Vector2(28, 392)
			box_btn.size = Vector2(452, 118)
			
		var day_header = Label.new()
		day_header.text = "DAY " + str(item["day"])
		day_header.add_theme_font_size_override("font_size", 14)
		day_header.add_theme_color_override("font_color", Color("#94A3B8"))
		day_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		day_header.position = Vector2(0, 10)
		day_header.size = Vector2(box_btn.size.x, 22)
		box_btn.add_child(day_header)
		
		var icon_lbl = Label.new()
		icon_lbl.text = str(item["icon"])
		icon_lbl.add_theme_font_size_override("font_size", 32 if idx < 6 else 36)
		icon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		icon_lbl.position = Vector2(0, 34 if idx < 6 else 32)
		icon_lbl.size = Vector2(box_btn.size.x, 42)
		box_btn.add_child(icon_lbl)
		
		var reward_lbl = Label.new()
		reward_lbl.text = str(item["short"])
		reward_lbl.add_theme_font_size_override("font_size", 13 if idx < 6 else 16)
		reward_lbl.add_theme_color_override("font_color", Color("#F8FAFC"))
		reward_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		reward_lbl.position = Vector2(4, 78 if idx < 6 else 78)
		reward_lbl.size = Vector2(box_btn.size.x - 8, 44)
		box_btn.add_child(reward_lbl)
		
		# Big Green Checkmark Stamp when ticked
		var check_badge = Label.new()
		check_badge.text = "✓"
		check_badge.add_theme_font_size_override("font_size", 28)
		check_badge.add_theme_color_override("font_color", Color("#34D399"))
		check_badge.position = Vector2(box_btn.size.x - 36, 4)
		check_badge.size = Vector2(30, 32)
		check_badge.visible = false
		box_btn.add_child(check_badge)
		
		var captured_day: int = item["day"]
		box_btn.pressed.connect(func():
			if captured_day == login_streak and not daily_claimed_today:
				claim_daily_reward()
		)
		
		d_modal.add_child(box_btn)
		daily_day_boxes.append({
			"btn": box_btn,
			"header": day_header,
			"check": check_badge
		})
	
	daily_claim_btn = Button.new()
	daily_claim_btn.add_theme_stylebox_override("normal", make_frosted_style(0.26, 22, 0.52))
	daily_claim_btn.add_theme_font_size_override("font_size", 21)
	daily_claim_btn.add_theme_color_override("font_color", Color("#FFFFFF"))
	daily_claim_btn.position = Vector2(85, 534)
	daily_claim_btn.size = Vector2(340, 62)
	daily_claim_btn.pressed.connect(claim_daily_reward)
	d_modal.add_child(daily_claim_btn)
	
	var d_close = Button.new()
	d_close.text = "✕"
	d_close.add_theme_stylebox_override("normal", make_frosted_style(0.12, 14, 0.25))
	d_close.add_theme_font_size_override("font_size", 16)
	d_close.position = Vector2(452, 18)
	d_close.size = Vector2(38, 38)
	d_close.pressed.connect(func(): daily_panel.visible = false)
	d_modal.add_child(d_close)
	
	# Pause Menu
	pause_panel = Control.new()
	pause_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_panel.visible = false
	canvas.add_child(pause_panel)
	
	var pause_dim = ColorRect.new()
	pause_dim.color = Color(0.04, 0.07, 0.14, 0.80)
	pause_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_panel.add_child(pause_dim)
	
	var p_modal = Panel.new()
	p_modal.add_theme_stylebox_override("panel", make_frosted_style(0.16, 32, 0.35))
	p_modal.set_anchors_preset(Control.PRESET_CENTER)
	p_modal.offset_left = -220.0
	p_modal.offset_right = 220.0
	p_modal.offset_top = -230.0
	p_modal.offset_bottom = 230.0
	pause_panel.add_child(p_modal)
	
	var p_title = Label.new()
	p_title.text = "PAUSED"
	p_title.add_theme_font_size_override("font_size", 34)
	p_title.add_theme_color_override("font_color", Color("#F8FAFC"))
	p_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_title.position = Vector2(0, 26)
	p_title.size = Vector2(440, 44)
	p_modal.add_child(p_title)
	
	var resume_btn = Button.new()
	resume_btn.text = "▶  RESUME"
	resume_btn.add_theme_stylebox_override("normal", make_frosted_style(0.26, 20, 0.50))
	resume_btn.add_theme_stylebox_override("hover", make_frosted_style(0.35, 20, 0.65))
	resume_btn.add_theme_font_size_override("font_size", 22)
	resume_btn.add_theme_color_override("font_color", Color("#FFFFFF"))
	resume_btn.position = Vector2(50, 96)
	resume_btn.size = Vector2(340, 58)
	resume_btn.pressed.connect(func(): set_paused(false))
	p_modal.add_child(resume_btn)
	
	music_toggle_btn = Button.new()
	music_toggle_btn.text = "🎵  MUSIC: ON" if music_enabled else "🎵  MUSIC: OFF"
	music_toggle_btn.add_theme_stylebox_override("normal", make_frosted_style(0.14, 18, 0.30))
	music_toggle_btn.add_theme_font_size_override("font_size", 19)
	music_toggle_btn.add_theme_color_override("font_color", Color("#38BDF8") if music_enabled else Color("#94A3B8"))
	music_toggle_btn.position = Vector2(50, 172)
	music_toggle_btn.size = Vector2(340, 52)
	music_toggle_btn.pressed.connect(toggle_music)
	p_modal.add_child(music_toggle_btn)
	
	sfx_toggle_btn = Button.new()
	sfx_toggle_btn.text = "🔊  SOUND FX: ON" if sfx_enabled else "🔇  SOUND FX: OFF"
	sfx_toggle_btn.add_theme_stylebox_override("normal", make_frosted_style(0.14, 18, 0.30))
	sfx_toggle_btn.add_theme_font_size_override("font_size", 19)
	sfx_toggle_btn.add_theme_color_override("font_color", Color("#38BDF8") if sfx_enabled else Color("#94A3B8"))
	sfx_toggle_btn.position = Vector2(50, 238)
	sfx_toggle_btn.size = Vector2(340, 52)
	sfx_toggle_btn.pressed.connect(toggle_sfx)
	p_modal.add_child(sfx_toggle_btn)
	
	var p_restart_btn = Button.new()
	p_restart_btn.text = "↻  RESTART RUN"
	p_restart_btn.add_theme_stylebox_override("normal", make_frosted_style(0.12, 18, 0.25))
	p_restart_btn.add_theme_font_size_override("font_size", 18)
	p_restart_btn.add_theme_color_override("font_color", Color("#FDA4AF"))
	p_restart_btn.position = Vector2(50, 314)
	p_restart_btn.size = Vector2(340, 48)
	p_restart_btn.pressed.connect(func():
		set_paused(false)
		reset_game()
	)
	p_modal.add_child(p_restart_btn)
	
	# Clean Offline Game Over Card
	game_over_panel = Control.new()
	game_over_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	game_over_panel.visible = false
	canvas.add_child(game_over_panel)
	
	var dim = ColorRect.new()
	dim.color = Color(0.04, 0.07, 0.14, 0.84)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	game_over_panel.add_child(dim)
	
	var modal = Panel.new()
	modal.add_theme_stylebox_override("panel", make_frosted_style(0.16, 36, 0.35))
	modal.set_anchors_preset(Control.PRESET_CENTER)
	modal.offset_left = -250.0
	modal.offset_right = 250.0
	modal.offset_top = -275.0
	modal.offset_bottom = 275.0
	game_over_panel.add_child(modal)
	
	var go_title = Label.new()
	go_title.text = "OUT OF MOVES"
	go_title.add_theme_font_size_override("font_size", 36)
	go_title.add_theme_color_override("font_color", Color("#F8FAFC"))
	go_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	go_title.position = Vector2(0, 28)
	go_title.size = Vector2(500, 46)
	modal.add_child(go_title)
	
	record_badge_label = Label.new()
	record_badge_label.text = "★ NEW HIGH SCORE! ★"
	record_badge_label.add_theme_font_size_override("font_size", 20)
	record_badge_label.add_theme_color_override("font_color", Color("#FBBF24"))
	record_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	record_badge_label.position = Vector2(0, 78)
	record_badge_label.size = Vector2(500, 30)
	record_badge_label.visible = false
	modal.add_child(record_badge_label)
	
	final_score_label = Label.new()
	final_score_label.text = "0"
	final_score_label.add_theme_font_size_override("font_size", 74)
	final_score_label.add_theme_color_override("font_color", Color("#38BDF8"))
	final_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	final_score_label.position = Vector2(0, 108)
	final_score_label.size = Vector2(500, 88)
	modal.add_child(final_score_label)
	
	unlock_progress_label = Label.new()
	unlock_progress_label.text = ""
	unlock_progress_label.add_theme_font_size_override("font_size", 17)
	unlock_progress_label.add_theme_color_override("font_color", Color("#CBD5E1"))
	unlock_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	unlock_progress_label.position = Vector2(20, 202)
	unlock_progress_label.size = Vector2(460, 28)
	modal.add_child(unlock_progress_label)
	
	var stats_box = Panel.new()
	stats_box.add_theme_stylebox_override("panel", make_frosted_style(0.10, 20, 0.22))
	stats_box.position = Vector2(50, 246)
	stats_box.size = Vector2(400, 168)
	modal.add_child(stats_box)
	
	stats_summary_label = Label.new()
	stats_summary_label.add_theme_font_size_override("font_size", 19)
	stats_summary_label.add_theme_color_override("font_color", Color("#F1F5F9"))
	stats_summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_summary_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stats_summary_label.position = Vector2(16, 12)
	stats_summary_label.size = Vector2(368, 144)
	stats_box.add_child(stats_summary_label)
	
	var restart_btn = Button.new()
	restart_btn.text = "PLAY AGAIN"
	restart_btn.add_theme_stylebox_override("normal", make_frosted_style(0.24, 24, 0.48))
	restart_btn.add_theme_stylebox_override("hover", make_frosted_style(0.32, 24, 0.60))
	restart_btn.add_theme_font_size_override("font_size", 25)
	restart_btn.add_theme_color_override("font_color", Color("#FFFFFF"))
	restart_btn.size = Vector2(360, 68)
	restart_btn.position = Vector2(70, 444)
	restart_btn.pressed.connect(reset_game)
	modal.add_child(restart_btn)

func open_daily_reward_popup():
	if daily_panel == null:
		return
	daily_streak_label.text = "Tap Day " + str(login_streak) + " box below to check in!" if not daily_claimed_today else "Checked in! Day " + str(login_streak) + " of 7 complete"
	
	for idx in range(daily_day_boxes.size()):
		var day_num := idx + 1
		var entry: Dictionary = daily_day_boxes[idx]
		var box_btn: Button = entry["btn"]
		var header: Label = entry["header"]
		var check: Label = entry["check"]
		
		var is_ticked := (day_num < login_streak) or (day_num == login_streak and daily_claimed_today)
		var is_today := (day_num == login_streak and not daily_claimed_today)
		
		check.visible = is_ticked
		if is_ticked:
			var st = make_day_box_style("claimed")
			box_btn.add_theme_stylebox_override("normal", st)
			box_btn.add_theme_stylebox_override("hover", st)
			header.add_theme_color_override("font_color", Color("#34D399"))
		elif is_today:
			var st = make_day_box_style("today")
			box_btn.add_theme_stylebox_override("normal", st)
			box_btn.add_theme_stylebox_override("hover", st)
			header.add_theme_color_override("font_color", Color("#FBBF24"))
		else:
			var st = make_day_box_style("locked")
			box_btn.add_theme_stylebox_override("normal", st)
			box_btn.add_theme_stylebox_override("hover", st)
			header.add_theme_color_override("font_color", Color("#94A3B8"))
			
	if daily_claimed_today:
		daily_claim_btn.text = "✓ CHECKED IN TODAY"
		daily_claim_btn.disabled = true
	else:
		daily_claim_btn.text = "✓ TICK DAY " + str(login_streak) + " & CLAIM"
		daily_claim_btn.disabled = false
	daily_panel.visible = true

func claim_daily_reward():
	if daily_claimed_today:
		return
	var reward: Dictionary = DAILY_REWARDS[login_streak - 1]
	daily_claimed_today = true
	last_claim_date = get_today_date_str()
	
	reroll_count += int(reward["rerolls"])
	hammer_count += int(reward["hammers"])
	add_points(int(reward["xp"]))
	
	daily_btn.text = "🎁 DAY " + str(login_streak)
	daily_btn.add_theme_color_override("font_color", Color("#34D399"))
	update_boost_buttons()
	save_data()
	
	play_synth_chord([523.25, 659.25, 783.99, 1046.50, 1318.51], 9.0)
	trigger_haptic(45)
	spawn_3d_word_popup("DAY " + str(login_streak) + " CLAIMED!", Vector3(0, 0.7, BOARD_Z_CENTER - 0.5), Color("#34D399"), 1.2)
	open_daily_reward_popup()

func update_boost_buttons():
	if reroll_btn != null:
		reroll_btn.text = "🔄 REROLL (" + str(reroll_count) + ")"
		reroll_btn.disabled = (reroll_count <= 0)
	if hammer_btn != null:
		if hammer_mode:
			hammer_btn.text = "🔨 TAP A BLOCK!"
			hammer_btn.add_theme_color_override("font_color", Color("#FBBF24"))
		else:
			hammer_btn.text = "🔨 HAMMER (" + str(hammer_count) + ")"
			hammer_btn.add_theme_color_override("font_color", Color("#F8FAFC"))
			hammer_btn.disabled = (hammer_count <= 0)

func use_reroll_boost():
	if game_over or is_paused or reroll_count <= 0:
		return
	reroll_count -= 1
	hammer_mode = false
	update_boost_buttons()
	save_data()
	spawn_tray_pieces()
	spawn_3d_word_popup("TRAY REROLLED!", Vector3(0, 0.5, TRAY_Z_CENTER - 0.8), Color("#38BDF8"), 1.0)
	play_synth_chord([587.33, 783.99, 987.77], 14.0)
	trigger_haptic(28)

func toggle_hammer_mode():
	if game_over or is_paused or hammer_count <= 0:
		return
	hammer_mode = not hammer_mode
	update_boost_buttons()
	play_synth_chord([659.25], 20.0)

func set_paused(paused: bool):
	if game_over:
		return
	is_paused = paused
	if pause_panel != null:
		pause_panel.visible = paused
	if paused:
		if dragging_piece != null:
			clear_ghosts()
			rebuild_piece_scale(dragging_piece, 0.56)
			dragging_piece.position = dragging_piece.get_meta("home_pos")
			dragging_piece = null
			target_stage_rot = Vector3.ZERO
		if bgm_player != null:
			bgm_player.stop()
	else:
		if music_enabled and bgm_player != null:
			bgm_player.play()
		play_synth_chord([523.25, 659.25], 20.0)

func toggle_music():
	music_enabled = not music_enabled
	music_toggle_btn.text = "🎵  MUSIC: ON" if music_enabled else "🎵  MUSIC: OFF"
	music_toggle_btn.add_theme_color_override("font_color", Color("#38BDF8") if music_enabled else Color("#94A3B8"))
	save_data()
	if bgm_player != null:
		if music_enabled and not is_paused:
			bgm_player.play()
		else:
			bgm_player.stop()
	play_synth_chord([659.25], 20.0)

func toggle_sfx():
	sfx_enabled = not sfx_enabled
	sfx_toggle_btn.text = "🔊  SOUND FX: ON" if sfx_enabled else "🔇  SOUND FX: OFF"
	sfx_toggle_btn.add_theme_color_override("font_color", Color("#38BDF8") if sfx_enabled else Color("#94A3B8"))
	save_data()
	if sfx_enabled:
		play_synth_chord([659.25, 880.0], 18.0)

func cycle_theme():
	if is_paused:
		return
	preview_theme_idx = (preview_theme_idx + 1) % THEMES.size()
	var candidate = THEMES[preview_theme_idx]
	var req_pts: int = candidate["unlock_pts"]
	
	if lifetime_score >= req_pts:
		current_theme_idx = preview_theme_idx
		save_data()
		apply_theme_visuals(candidate)
		play_synth_chord([659.25, 880.0], 18.0)
	else:
		theme_btn.text = "🔒 " + candidate["name"] + " (" + str(req_pts) + " XP)"
		theme_btn.add_theme_color_override("font_color", Color("#94A3B8"))
		play_synth_chord([330.0, 293.66], 18.0)

func apply_theme_visuals(th: Dictionary):
	if not fever_active:
		world_env.environment.background_color = th["bg"]
	if table_mesh != null:
		table_mesh.material_override.albedo_color = th["table"]
	theme_btn.text = "✦ " + th["name"]
	theme_btn.add_theme_color_override("font_color", th["accent"])
	final_score_label.add_theme_color_override("font_color", th["accent"])
	
	if best_3d_node != null:
		best_3d_node.material_override.albedo_color = th["accent"]
		best_3d_node.material_override.emission = th["accent"]
	if progress_bar_fill != null and not crown_celebrated:
		progress_bar_fill.material_override.albedo_color = th["accent"]
		progress_bar_fill.material_override.emission = th["accent"]
	if board_frame_mesh != null:
		board_frame_mesh.material_override.albedo_color = th["frame"]
	if board_plinth_mesh != null:
		board_plinth_mesh.material_override.albedo_color = th["frame"].darkened(0.32)
	if tray_frame_mesh != null:
		tray_frame_mesh.material_override.albedo_color = th["frame"]
	if tray_plinth_mesh != null:
		tray_plinth_mesh.material_override.albedo_color = th["frame"].darkened(0.32)
		
	for pkt in board_pockets:
		pkt.material_override.albedo_color = th["well_rim"]
	for pkt in tray_pockets:
		pkt.material_override.albedo_color = th["well_rim"]
	for well in tray_wells:
		well.material_override.albedo_color = th["tile_b"]
		
	for r in range(GRID_SIZE):
		for c in range(GRID_SIZE):
			var tile: MeshInstance3D = board_tiles[r][c]
			var mat: StandardMaterial3D = tile.material_override
			mat.albedo_color = th["tile_a"] if (r + c) % 2 == 0 else th["tile_b"]

func get_next_unlock_status() -> String:
	for th in THEMES:
		if lifetime_score < th["unlock_pts"]:
			var remaining = th["unlock_pts"] - lifetime_score
			return str(remaining) + " XP to unlock " + th["name"]
	return "All Frosted Themes Unlocked!"

func build_3d_tabletop():
	var th = get_theme()
	table_mesh = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(44.0, 60.0)
	table_mesh.mesh = plane
	var t_mat = StandardMaterial3D.new()
	t_mat.albedo_color = th["table"]
	t_mat.roughness = 0.72
	table_mesh.material_override = t_mat
	table_mesh.position = Vector3(0.0, -0.58, 1.5)
	world_stage.add_child(table_mesh)

func build_3d_board():
	var th = get_theme()
	var board_span = GRID_SIZE * CELL_SIZE
	
	board_plinth_mesh = MeshInstance3D.new()
	board_plinth_mesh.mesh = make_chamfered_prism(0.50, 0.475, -0.58, -0.18)
	board_plinth_mesh.scale = Vector3(board_span + 0.96, 1.0, board_span + 0.96)
	var plinth_mat = StandardMaterial3D.new()
	plinth_mat.albedo_color = th["frame"].darkened(0.32)
	plinth_mat.roughness = 0.45
	board_plinth_mesh.material_override = plinth_mat
	board_plinth_mesh.position = Vector3(0, 0.0, BOARD_Z_CENTER)
	world_stage.add_child(board_plinth_mesh)
	
	board_frame_mesh = MeshInstance3D.new()
	board_frame_mesh.mesh = make_chamfered_prism(0.50, 0.48, -0.18, 0.04)
	board_frame_mesh.scale = Vector3(board_span + 0.80, 1.0, board_span + 0.80)
	var frame_mat = StandardMaterial3D.new()
	frame_mat.albedo_color = th["frame"]
	frame_mat.roughness = 0.34
	board_frame_mesh.material_override = frame_mat
	board_frame_mesh.position = Vector3(0, 0.0, BOARD_Z_CENTER)
	world_stage.add_child(board_frame_mesh)
	
	grid.clear()
	board_tiles.clear()
	board_pockets.clear()
	for r in range(GRID_SIZE):
		var row_arr = []
		var tile_row = []
		for c in range(GRID_SIZE):
			row_arr.append(null)
			
			var pocket = MeshInstance3D.new()
			var p_box = BoxMesh.new()
			p_box.size = Vector3(CELL_SIZE * 0.95, 0.04, CELL_SIZE * 0.95)
			pocket.mesh = p_box
			var p_mat = StandardMaterial3D.new()
			p_mat.albedo_color = th["well_rim"]
			p_mat.roughness = 0.42
			pocket.material_override = p_mat
			pocket.position = grid_to_world(c, r, 0.045)
			world_stage.add_child(pocket)
			board_pockets.append(pocket)
			
			var tile = MeshInstance3D.new()
			var box = BoxMesh.new()
			box.size = Vector3(CELL_SIZE * 0.85, 0.045, CELL_SIZE * 0.85)
			tile.mesh = box
			var mat = StandardMaterial3D.new()
			mat.albedo_color = th["tile_a"] if (r + c) % 2 == 0 else th["tile_b"]
			mat.roughness = 0.36
			tile.material_override = mat
			tile.position = grid_to_world(c, r, 0.052)
			world_stage.add_child(tile)
			tile_row.append(tile)
			
		grid.append(row_arr)
		board_tiles.append(tile_row)

func build_3d_tray():
	var th = get_theme()
	var tray_w = GRID_SIZE * CELL_SIZE + 0.80
	var tray_d = 2.42
	
	tray_plinth_mesh = MeshInstance3D.new()
	tray_plinth_mesh.mesh = make_chamfered_prism(0.50, 0.475, -0.58, -0.18)
	tray_plinth_mesh.scale = Vector3(tray_w + 0.16, 1.0, tray_d + 0.16)
	var p_mat = StandardMaterial3D.new()
	p_mat.albedo_color = th["frame"].darkened(0.32)
	p_mat.roughness = 0.45
	tray_plinth_mesh.material_override = p_mat
	tray_plinth_mesh.position = Vector3(0, 0.0, TRAY_Z_CENTER)
	world_stage.add_child(tray_plinth_mesh)
	
	tray_frame_mesh = MeshInstance3D.new()
	tray_frame_mesh.mesh = make_chamfered_prism(0.50, 0.48, -0.18, 0.04)
	tray_frame_mesh.scale = Vector3(tray_w, 1.0, tray_d)
	var frame_mat = StandardMaterial3D.new()
	frame_mat.albedo_color = th["frame"]
	frame_mat.roughness = 0.34
	tray_frame_mesh.material_override = frame_mat
	tray_frame_mesh.position = Vector3(0, 0.0, TRAY_Z_CENTER)
	world_stage.add_child(tray_frame_mesh)
	
	tray_pockets.clear()
	tray_wells.clear()
	for i in range(3):
		var slot_x = (i - 1) * TRAY_SLOT_SPACING
		
		var pocket = MeshInstance3D.new()
		var p_box = BoxMesh.new()
		p_box.size = Vector3(1.94, 0.04, 1.94)
		pocket.mesh = p_box
		var pkt_mat = StandardMaterial3D.new()
		pkt_mat.albedo_color = th["well_rim"]
		pkt_mat.roughness = 0.42
		pocket.material_override = pkt_mat
		pocket.position = Vector3(slot_x, 0.045, TRAY_Z_CENTER)
		world_stage.add_child(pocket)
		tray_pockets.append(pocket)
		
		var well = MeshInstance3D.new()
		var w_box = BoxMesh.new()
		w_box.size = Vector3(1.80, 0.045, 1.80)
		well.mesh = w_box
		var w_mat = StandardMaterial3D.new()
		w_mat.albedo_color = th["tile_b"]
		w_mat.roughness = 0.36
		well.material_override = w_mat
		well.position = Vector3(slot_x, 0.052, TRAY_Z_CENTER)
		world_stage.add_child(well)
		tray_wells.append(well)

func grid_to_world(col: int, row: int, y: float = 0.075) -> Vector3:
	return Vector3(BOARD_OFFSET + col * CELL_SIZE, y, BOARD_OFFSET + row * CELL_SIZE + BOARD_Z_CENTER)

func world_to_grid(pos: Vector3) -> Vector2i:
	var col = int(round((pos.x - BOARD_OFFSET) / CELL_SIZE))
	var row = int(round((pos.z - BOARD_Z_CENTER - BOARD_OFFSET) / CELL_SIZE))
	return Vector2i(col, row)

func create_block_mesh(color: Color, scale_factor: float = 1.0, is_ghost: bool = false, special_type: String = "normal", counter_val: int = 0) -> Node3D:
	var root = Node3D.new()
	var unit = CELL_SIZE * scale_factor
	var display_col = color
	if special_type == "prism_2x":
		display_col = Color("#FACC15")
	elif special_type == "fuse":
		display_col = Color("#EF4444")
	elif special_type == "stone":
		display_col = Color("#334155")
	
	var body = MeshInstance3D.new()
	body.mesh = block_body_mesh
	body.scale = Vector3(unit, unit, unit)
	
	var body_mat = StandardMaterial3D.new()
	if is_ghost:
		body_mat.albedo_color = Color(display_col.r, display_col.g, display_col.b, 0.38)
		body_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		body_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	else:
		body_mat.albedo_color = display_col.darkened(0.28)
		body_mat.roughness = 0.32
	body.material_override = body_mat
	root.add_child(body)
	root.set_meta("gem_mat", body_mat)
	
	if not is_ghost:
		var cap = MeshInstance3D.new()
		cap.mesh = block_cap_mesh
		cap.scale = Vector3(unit, unit, unit)
		var cap_mat = StandardMaterial3D.new()
		cap_mat.albedo_color = display_col.lightened(0.10)
		cap_mat.roughness = 0.20 if special_type == "prism_2x" else 0.25
		cap_mat.metallic = 0.45 if special_type == "prism_2x" else 0.06
		if special_type == "prism_2x":
			cap_mat.emission_enabled = true
			cap_mat.emission = Color("#F59E0B")
			cap_mat.emission_energy_multiplier = 0.42
		elif special_type == "fuse":
			cap_mat.emission_enabled = true
			cap_mat.emission = Color("#DC2626")
			cap_mat.emission_energy_multiplier = 0.55
		cap.material_override = cap_mat
		root.add_child(cap)
		root.set_meta("cap_mat", cap_mat)
		
		if special_type != "normal":
			var badge = MeshInstance3D.new()
			badge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var tm = TextMesh.new()
			if special_type == "prism_2x":
				tm.text = "2X"
			elif special_type == "fuse":
				tm.text = str(counter_val)
			elif special_type == "stone":
				tm.text = "🔒"
			tm.pixel_size = 0.008 * scale_factor
			tm.depth = 0.06 * scale_factor
			tm.font_size = 34
			badge.mesh = tm
			var bmat = StandardMaterial3D.new()
			bmat.albedo_color = Color("#FFFFFF")
			bmat.emission_enabled = true
			bmat.emission = Color("#FFFFFF")
			bmat.emission_energy_multiplier = 0.35
			badge.material_override = bmat
			badge.position = Vector3(0.0, 0.52 * unit, 0.05 * unit)
			badge.rotation_degrees = Vector3(-55.0, 0.0, 0.0)
			root.add_child(badge)
			root.set_meta("badge_mesh", tm)
		
	return root

func spawn_tray_pieces():
	var pal: Array = get_theme()["palette"]
	for i in range(3):
		if tray_pieces[i] != null:
			tray_pieces[i].queue_free()
		var shape = SHAPES[randi() % SHAPES.size()]
		var color_idx = randi() % pal.size()
		var color: Color = pal[color_idx]
		
		var special_cell_idx := -1
		var special_type := "normal"
		var special_counter := 0
		var roll = randf()
		if score >= 1500 and roll < 0.14:
			special_cell_idx = randi() % shape.size()
			special_type = "fuse"
			special_counter = 5
		elif roll < 0.24:
			special_cell_idx = randi() % shape.size()
			special_type = "prism_2x"
			
		var holder = Node3D.new()
		holder.set_meta("shape", shape)
		holder.set_meta("color", color)
		holder.set_meta("color_idx", color_idx)
		holder.set_meta("slot", i)
		holder.set_meta("special_cell_idx", special_cell_idx)
		holder.set_meta("special_type", special_type)
		holder.set_meta("special_counter", special_counter)
		
		var center = Vector2.ZERO
		for cell in shape:
			center += Vector2(cell)
		center /= float(shape.size())
		holder.set_meta("center_offset", center)
		
		for idx in range(shape.size()):
			var cell = shape[idx]
			var cell_stype = special_type if idx == special_cell_idx else "normal"
			var b = create_block_mesh(color, 0.56, false, cell_stype, special_counter)
			b.position = Vector3((cell.x - center.x) * CELL_SIZE * 0.56, 0.08, (cell.y - center.y) * CELL_SIZE * 0.56)
			holder.add_child(b)
		
		var slot_x = (i - 1) * TRAY_SLOT_SPACING
		var home_pos = Vector3(slot_x, 0.08, TRAY_Z_CENTER)
		holder.position = home_pos
		holder.scale = Vector3(0.2, 0.2, 0.2)
		holder.set_meta("home_pos", home_pos)
		world_stage.add_child(holder)
		tray_pieces[i] = holder
		
		var pop = create_tween()
		pop.tween_property(holder, "scale", Vector3.ONE, 0.22 + i * 0.06).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	if score == 0:
		show_first_move_tutorial()
	check_game_over()

func clear_tutorial():
	tutorial_active = false
	for tn in tutorial_nodes:
		if is_instance_valid(tn):
			tn.queue_free()
	tutorial_nodes.clear()

func show_first_move_tutorial():
	clear_tutorial()
	var first_piece = tray_pieces[1] if tray_pieces[1] != null else tray_pieces[0]
	if first_piece == null:
		return
	var shape = first_piece.get_meta("shape")
	var color: Color = first_piece.get_meta("color")
	var anchor = Vector2i(3, 3)
	if not can_place_shape(shape, anchor):
		return
	tutorial_active = true
	for cell in shape:
		var g = create_block_mesh(color, 0.92, true)
		g.position = grid_to_world(anchor.x + cell.x, anchor.y + cell.y, 0.075)
		world_stage.add_child(g)
		tutorial_nodes.append(g)

func trigger_board_wave(center_col: float, center_row: float):
	for r in range(GRID_SIZE):
		for c in range(GRID_SIZE):
			var dist = Vector2(c - center_col, r - center_row).length()
			var delay = dist * 0.032
			var tile: MeshInstance3D = board_tiles[r][c]
			var blk: Node3D = grid[r][c]
			var tw = create_tween()
			tw.tween_interval(delay)
			tw.tween_property(tile, "position:y", 0.14, 0.09).set_ease(Tween.EASE_OUT)
			tw.tween_property(tile, "position:y", 0.052, 0.14).set_ease(Tween.EASE_IN_OUT)
			if blk != null and is_instance_valid(blk):
				var btw = create_tween()
				btw.tween_interval(delay)
				btw.tween_property(blk, "position:y", 0.22, 0.09).set_ease(Tween.EASE_OUT)
				btw.tween_property(blk, "position:y", 0.075, 0.14).set_ease(Tween.EASE_IN_OUT)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if daily_panel != null and daily_panel.visible:
			daily_panel.visible = false
		elif not game_over:
			set_paused(not is_paused)
		return

	if game_over or is_paused or (daily_panel != null and daily_panel.visible):
		return
			
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if hammer_mode:
				try_hammer_cell(event.position)
			else:
				try_pick_piece(event.position)
		else:
			try_drop_piece()
	elif event is InputEventScreenTouch:
		if event.pressed:
			if hammer_mode:
				try_hammer_cell(event.position)
			else:
				try_pick_piece(event.position)
		else:
			try_drop_piece()
	elif (event is InputEventMouseMotion or event is InputEventScreenDrag) and dragging_piece != null:
		move_dragged_piece(event.position)

func screen_to_board_plane(screen_pos: Vector2) -> Vector3:
	var from = cam.project_ray_origin(screen_pos)
	var dir = cam.project_ray_normal(screen_pos)
	var hit = drag_plane.intersects_ray(from, dir)
	return hit if hit != null else Vector3.ZERO

func try_hammer_cell(screen_pos: Vector2):
	var world_pos = screen_to_board_plane(screen_pos)
	var cell = world_to_grid(world_pos)
	if cell.x >= 0 and cell.x < GRID_SIZE and cell.y >= 0 and cell.y < GRID_SIZE:
		var blk = grid[cell.y][cell.x]
		if blk != null and is_instance_valid(blk):
			var pos = blk.position
			var col_val: Color = blk.get_meta("color") if blk.has_meta("color") else Color.WHITE
			spawn_shatter_shards(pos + Vector3(0, 0.25, 0), col_val)
			blk.queue_free()
			grid[cell.y][cell.x] = null
			hammer_count -= 1
			hammer_mode = false
			update_boost_buttons()
			save_data()
			shake_strength = 0.20
			trigger_haptic(40)
			spawn_3d_word_popup("SMASHED!", pos, Color("#FBBF24"), 1.0)
			play_synth_chord([392.0, 523.25, 659.25], 14.0)
			check_game_over()

func try_pick_piece(screen_pos: Vector2):
	var world_pos = screen_to_board_plane(screen_pos)
	var best_dist := 2.1
	var chosen = null
	for p in tray_pieces:
		if p != null:
			var d = Vector2(world_pos.x, world_pos.z).distance_to(Vector2(p.position.x, p.position.z))
			if d < best_dist:
				best_dist = d
				chosen = p
	
	if chosen != null:
		clear_tutorial()
		dragging_piece = chosen
		rebuild_piece_scale(dragging_piece, 1.0)
		move_dragged_piece(screen_pos)
		trigger_haptic(14)
		play_synth_chord([523.25], 22.0)

func rebuild_piece_scale(piece: Node3D, scale_val: float):
	for c in piece.get_children():
		c.queue_free()
	var shape = piece.get_meta("shape")
	var color = piece.get_meta("color")
	var center: Vector2 = piece.get_meta("center_offset")
	var special_idx: int = piece.get_meta("special_cell_idx")
	var special_type: String = piece.get_meta("special_type")
	var special_counter: int = piece.get_meta("special_counter")
	for idx in range(shape.size()):
		var cell = shape[idx]
		var stype = special_type if idx == special_idx else "normal"
		var b = create_block_mesh(color, scale_val, false, stype, special_counter)
		b.position = Vector3((cell.x - center.x) * CELL_SIZE * scale_val, 0.08, (cell.y - center.y) * CELL_SIZE * scale_val)
		piece.add_child(b)

func move_dragged_piece(screen_pos: Vector2):
	var world_pos = screen_to_board_plane(screen_pos)
	dragging_piece.position = Vector3(world_pos.x, 0.65, world_pos.z - 1.15)
	target_stage_rot = Vector3(
		clamp((dragging_piece.position.z - 1.0) * 0.008, -0.045, 0.045),
		0.0,
		clamp(-dragging_piece.position.x * 0.012, -0.055, 0.055)
	)
	update_ghost_preview()

func clear_ghosts():
	for g in ghost_cells:
		g.queue_free()
	ghost_cells.clear()
	
	for blk in highlighted_blocks:
		if is_instance_valid(blk) and blk.has_meta("cap_mat"):
			var mat: StandardMaterial3D = blk.get_meta("cap_mat")
			var stype: String = blk.get_meta("special_type") if blk.has_meta("special_type") else "normal"
			if stype == "normal":
				mat.emission_enabled = false
	highlighted_blocks.clear()

func get_anchor_grid_cell(piece: Node3D) -> Vector2i:
	var center: Vector2 = piece.get_meta("center_offset")
	var origin_world = piece.position - Vector3(center.x * CELL_SIZE, 0, center.y * CELL_SIZE)
	return world_to_grid(origin_world)

func can_place_shape(shape: Array, anchor: Vector2i) -> bool:
	for cell in shape:
		var gx = anchor.x + cell.x
		var gy = anchor.y + cell.y
		if gx < 0 or gx >= GRID_SIZE or gy < 0 or gy >= GRID_SIZE:
			return false
		if grid[gy][gx] != null:
			return false
	return true

func update_ghost_preview():
	clear_ghosts()
	if dragging_piece == null:
		return
	var shape = dragging_piece.get_meta("shape")
	var color: Color = dragging_piece.get_meta("color")
	var anchor = get_anchor_grid_cell(dragging_piece)
	if not can_place_shape(shape, anchor):
		return
		
	var ghost_coords := {}
	for cell in shape:
		var gx = anchor.x + cell.x
		var gy = anchor.y + cell.y
		ghost_coords[Vector2i(gx, gy)] = true
		var g = create_block_mesh(color, 0.96, true)
		g.position = grid_to_world(gx, gy, 0.075)
		world_stage.add_child(g)
		ghost_cells.append(g)
		
	for r in range(GRID_SIZE):
		var will_clear = true
		for c in range(GRID_SIZE):
			if grid[r][c] == null and not ghost_coords.has(Vector2i(c, r)):
				will_clear = false
				break
		if will_clear:
			for c in range(GRID_SIZE):
				highlight_block_for_clear(grid[r][c], color)
				
	for c in range(GRID_SIZE):
		var will_clear = true
		for r in range(GRID_SIZE):
			if grid[r][c] == null and not ghost_coords.has(Vector2i(c, r)):
				will_clear = false
				break
		if will_clear:
			for r in range(GRID_SIZE):
				highlight_block_for_clear(grid[r][c], color)

func highlight_block_for_clear(blk: Node3D, glow_color: Color):
	if blk == null or not blk.has_meta("cap_mat"):
		return
	var mat: StandardMaterial3D = blk.get_meta("cap_mat")
	mat.emission_enabled = true
	mat.emission = glow_color.lightened(0.2)
	mat.emission_energy_multiplier = 0.65
	highlighted_blocks.append(blk)

func try_drop_piece():
	if dragging_piece == null:
		return
	target_stage_rot = Vector3.ZERO
	clear_ghosts()
	var shape = dragging_piece.get_meta("shape")
	var color: Color = dragging_piece.get_meta("color")
	var color_idx: int = dragging_piece.get_meta("color_idx")
	var special_idx: int = dragging_piece.get_meta("special_cell_idx")
	var special_type: String = dragging_piece.get_meta("special_type")
	var special_counter: int = dragging_piece.get_meta("special_counter")
	var anchor = get_anchor_grid_cell(dragging_piece)
	
	if can_place_shape(shape, anchor):
		var avg_pos := Vector3.ZERO
		var avg_cell := Vector2.ZERO
		var newly_placed := []
		for idx in range(shape.size()):
			var cell = shape[idx]
			var gx = anchor.x + cell.x
			var gy = anchor.y + cell.y
			avg_cell += Vector2(gx, gy)
			var w_pos = grid_to_world(gx, gy, 0.075)
			avg_pos += w_pos
			var stype = special_type if idx == special_idx else "normal"
			var block = create_block_mesh(color, 0.96, false, stype, special_counter)
			block.set_meta("color", color)
			block.set_meta("color_idx", color_idx)
			block.set_meta("special_type", stype)
			block.set_meta("counter", special_counter)
			block.position = w_pos
			block.scale = Vector3(0.55, 0.55, 0.55)
			world_stage.add_child(block)
			var pop = create_tween()
			pop.tween_property(block, "scale", Vector3.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			grid[gy][gx] = block
			newly_placed.append(block)
		
		avg_pos /= float(shape.size())
		avg_cell /= float(shape.size())
		var drop_pts = shape.size() * 10
		spawn_3d_word_popup("+" + str(drop_pts), avg_pos, color, 0.78)
		add_points(drop_pts)
		trigger_haptic(22)
		
		var slot = dragging_piece.get_meta("slot")
		tray_pieces[slot] = null
		dragging_piece.queue_free()
		dragging_piece = null
		
		play_synth_chord([440.0, 659.25], 18.0)
		clear_completed_lines(avg_pos, avg_cell, color)
		tick_board_special_blocks(newly_placed)
		
		if tray_pieces[0] == null and tray_pieces[1] == null and tray_pieces[2] == null:
			spawn_tray_pieces()
		else:
			check_game_over()
	else:
		rebuild_piece_scale(dragging_piece, 0.56)
		dragging_piece.position = dragging_piece.get_meta("home_pos")
		dragging_piece = null

func tick_board_special_blocks(ignore_blocks: Array):
	for r in range(GRID_SIZE):
		for c in range(GRID_SIZE):
			var blk = grid[r][c]
			if blk == null or not is_instance_valid(blk) or blk in ignore_blocks:
				continue
			var stype: String = blk.get_meta("special_type") if blk.has_meta("special_type") else "normal"
			if stype == "fuse":
				var cnt: int = blk.get_meta("counter") - 1
				blk.set_meta("counter", cnt)
				if blk.has_meta("badge_mesh"):
					blk.get_meta("badge_mesh").text = str(max(0, cnt))
				if cnt <= 0:
					var pos = blk.position
					spawn_shatter_shards(pos + Vector3(0, 0.25, 0), Color("#EF4444"))
					blk.queue_free()
					var stone = create_block_mesh(Color("#334155"), 0.96, false, "stone", 3)
					stone.set_meta("color", Color("#334155"))
					stone.set_meta("color_idx", -1)
					stone.set_meta("special_type", "stone")
					stone.set_meta("counter", 3)
					stone.position = pos
					world_stage.add_child(stone)
					grid[r][c] = stone
					shake_strength = 0.22
					trigger_haptic(55)
					spawn_3d_word_popup("TILE LOCKED!", pos, Color("#EF4444"), 0.95)
					play_synth_chord([196.0, 146.83], 9.0)
			elif stype == "stone":
				var turns: int = blk.get_meta("counter") - 1
				blk.set_meta("counter", turns)
				if turns <= 0:
					var pos = blk.position
					spawn_shatter_shards(pos + Vector3(0, 0.2, 0), Color("#64748B"))
					blk.queue_free()
					grid[r][c] = null

func spawn_shatter_shards(origin: Vector3, color: Color):
	for i in range(4):
		var shard = MeshInstance3D.new()
		shard.mesh = block_cap_mesh
		shard.scale = Vector3(0.28, 0.28, 0.28)
		var mat = StandardMaterial3D.new()
		mat.albedo_color = color.lightened(0.15)
		mat.roughness = 0.2
		shard.material_override = mat
		world_stage.add_child(shard)
		shard.position = origin
		
		var target = origin + Vector3(randf_range(-1.5, 1.5), randf_range(0.7, 2.0), randf_range(-1.5, 1.5))
		var tw = create_tween()
		tw.set_parallel(true)
		tw.tween_property(shard, "position", target, 0.36).set_ease(Tween.EASE_OUT)
		tw.tween_property(shard, "rotation", Vector3(randf() * 6.0, randf() * 6.0, randf() * 6.0), 0.36)
		tw.tween_property(shard, "scale", Vector3.ZERO, 0.36)
		tw.chain().tween_callback(shard.queue_free)

func line_has_prism_resonance(cells: Array) -> bool:
	var counts := {}
	for blk in cells:
		if blk != null and blk.has_meta("color_idx"):
			var idx: int = blk.get_meta("color_idx")
			if idx >= 0:
				counts[idx] = counts.get(idx, 0) + 1
				if counts[idx] >= 4:
					return true
	return false

func clear_completed_lines(pop_origin: Vector3, pop_cell: Vector2, accent_col: Color):
	var full_rows := []
	var full_cols := []
	var resonance_triggers := 0
	
	for r in range(GRID_SIZE):
		var row_cells := []
		var full = true
		for c in range(GRID_SIZE):
			var blk = grid[r][c]
			if blk == null or (blk.has_meta("special_type") and blk.get_meta("special_type") == "stone"):
				full = false
				break
			row_cells.append(blk)
		if full:
			full_rows.append(r)
			if line_has_prism_resonance(row_cells):
				resonance_triggers += 1
			
	for c in range(GRID_SIZE):
		var col_cells := []
		var full = true
		for r in range(GRID_SIZE):
			var blk = grid[r][c]
			if blk == null or (blk.has_meta("special_type") and blk.get_meta("special_type") == "stone"):
				full = false
				break
			col_cells.append(blk)
		if full:
			full_cols.append(c)
			if line_has_prism_resonance(col_cells):
				resonance_triggers += 1
	
	var total_lines = full_rows.size() + full_cols.size()
	if total_lines == 0:
		combo = 0
		set_fever_state(false)
		return
		
	lines_cleared_run += total_lines
	combo += 1
	if combo >= 3:
		set_fever_state(true)
		
	shake_strength = min(0.30, 0.11 * total_lines + 0.04 * combo)
	trigger_haptic(45)
	trigger_board_wave(pop_cell.x, pop_cell.y)
	
	var to_clear := {}
	for r in full_rows:
		for c in range(GRID_SIZE):
			to_clear[Vector2i(c, r)] = true
	for c in full_cols:
		for r in range(GRID_SIZE):
			to_clear[Vector2i(c, r)] = true
			
	var prism_2x_hits := 0
	var defused_hits := 0
	for coord in to_clear.keys():
		var block: Node3D = grid[coord.y][coord.x]
		if block != null:
			var stype: String = block.get_meta("special_type") if block.has_meta("special_type") else "normal"
			if stype == "prism_2x":
				prism_2x_hits += 1
			elif stype == "fuse":
				defused_hits += 1
			grid[coord.y][coord.x] = null
			var col_val: Color = block.get_meta("color") if block.has_meta("color") else Color.WHITE
			spawn_shatter_shards(block.position + Vector3(0, 0.25, 0), col_val)
			var tw = create_tween()
			tw.tween_property(block, "scale", Vector3(1.22, 1.22, 1.22), 0.08)
			tw.tween_property(block, "scale", Vector3.ZERO, 0.16)
			tw.tween_callback(block.queue_free)
			
	var base_bonus = total_lines * 100 * combo
	var resonance_bonus = resonance_triggers * 150
	var defuse_bonus = defused_hits * 150
	var total_bonus = base_bonus + resonance_bonus + defuse_bonus
	if prism_2x_hits > 0:
		total_bonus *= int(pow(2, prism_2x_hits))
	if fever_active:
		total_bonus = int(round(total_bonus * 1.5))
		
	add_points(total_bonus)
	
	var praise := "EXCELLENT!"
	if total_lines >= 3 or combo >= 4:
		praise = "UNBELIEVABLE!"
	elif total_lines == 2 or combo == 3:
		praise = "AMAZING!"
	elif combo == 2:
		praise = "COMBO x2!"
		
	spawn_3d_word_popup(praise, pop_origin + Vector3(0, 0.25, -0.55), Color("#FDE047"), 1.15)
	spawn_3d_word_popup("+" + str(total_bonus), pop_origin + Vector3(0, 0.0, 0.35), accent_col, 1.05)
	
	if prism_2x_hits > 0:
		spawn_3d_word_popup("2X PRISM GEM!", Vector3(0, 0.65, BOARD_Z_CENTER + 0.6), Color("#FACC15"), 1.05)
	if defused_hits > 0:
		spawn_3d_word_popup("FUSE DEFUSED +150!", Vector3(0, 0.65, BOARD_Z_CENTER + 1.2), Color("#34D399"), 0.95)
	
	var mult = pow(1.059463, min((combo - 1) * 2, 12))
	if resonance_triggers > 0 or prism_2x_hits > 0:
		play_synth_chord([523.25 * mult, 659.25 * mult, 783.99 * mult, 1046.50 * mult, 1318.51 * mult], 10.0)
		if resonance_triggers > 0:
			spawn_3d_word_popup("PRISM RESONANCE!", Vector3(0, 0.5, BOARD_Z_CENTER - 1.3), Color("#38BDF8"), 1.0)
	else:
		play_synth_chord([523.25 * mult, 659.25 * mult, 783.99 * mult, 1046.50 * mult], 11.0)

func add_points(pts: int):
	var prev_lifetime = lifetime_score
	score += pts
	lifetime_score += pts
	
	if score_3d_text_mesh != null:
		score_3d_text_mesh.text = str(score)
	if score_3d_node != null:
		var pulse = create_tween()
		pulse.tween_property(score_3d_node, "scale", Vector3(1.22, 1.22, 1.22), 0.08)
		pulse.tween_property(score_3d_node, "scale", Vector3.ONE, 0.14)
		
	if xp_label != null:
		xp_label.text = "XP " + str(lifetime_score)
	
	update_crown_progress()
	
	if score > best_score:
		best_score = score
		new_record_achieved = true
		if best_3d_text_mesh != null:
			best_3d_text_mesh.text = "♛ BEST  " + str(best_score)
		
	for th in THEMES:
		if prev_lifetime < th["unlock_pts"] and lifetime_score >= th["unlock_pts"]:
			spawn_3d_word_popup("UNLOCKED " + th["name"] + "!", Vector3(0, 0.6, BOARD_Z_CENTER), Color("#FBBF24"), 0.95)
			
	save_data()

func check_game_over():
	for p in tray_pieces:
		if p == null:
			continue
		var shape = p.get_meta("shape")
		for r in range(GRID_SIZE):
			for c in range(GRID_SIZE):
				if can_place_shape(shape, Vector2i(c, r)):
					return
	game_over = true
	hammer_mode = false
	update_boost_buttons()
	set_fever_state(false)
	clear_tutorial()
	if final_score_label != null:
		final_score_label.text = str(score)
	if record_badge_label != null:
		record_badge_label.visible = new_record_achieved
	if unlock_progress_label != null:
		unlock_progress_label.text = get_next_unlock_status()
	if stats_summary_label != null:
		stats_summary_label.text = (
			"BEST SCORE:  " + str(best_score) + "\n" +
			"LINES CLEARED:  " + str(lines_cleared_run) + "\n" +
			"LOGIN STREAK:  Day " + str(login_streak) + " / 7\n" +
			"LIFETIME XP:  " + str(lifetime_score)
		)
	if game_over_panel != null:
		game_over_panel.visible = true
	play_synth_chord([392.0, 311.13, 261.63], 8.0)

func reset_game():
	clear_tutorial()
	set_fever_state(false)
	hammer_mode = false
	update_boost_buttons()
	for r in range(GRID_SIZE):
		for c in range(GRID_SIZE):
			if grid[r][c] != null:
				grid[r][c].queue_free()
				grid[r][c] = null
	for i in range(3):
		if tray_pieces[i] != null:
			tray_pieces[i].queue_free()
			tray_pieces[i] = null
	score = 0
	lines_cleared_run = 0
	combo = 0
	game_over = false
	new_record_achieved = false
	crown_celebrated = false
	if score_3d_text_mesh != null:
		score_3d_text_mesh.text = "0"
	if progress_bar_fill != null:
		progress_bar_fill.scale.x = 0.02
		progress_bar_fill.material_override.albedo_color = get_theme()["accent"]
		progress_bar_fill.material_override.emission = get_theme()["accent"]
	if game_over_panel != null:
		game_over_panel.visible = false
	spawn_tray_pieces()
