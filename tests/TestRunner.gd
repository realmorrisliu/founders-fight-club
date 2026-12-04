extends SceneTree

const GameSettingsStore := preload("res://scripts/GameSettings.gd")
const LoadoutCatalogStore := preload("res://scripts/config/LoadoutCatalog.gd")
const SessionKeysStore := preload("res://scripts/config/SessionKeys.gd")
const SessionStateStore := preload("res://scripts/SessionState.gd")
const CharacterCatalogStore := preload("res://scripts/config/CharacterCatalog.gd")
const LoadoutValidatorStore := preload("res://scripts/loadout/LoadoutValidator.gd")
const LoadoutResolverStore := preload("res://scripts/loadout/LoadoutResolver.gd")
const EvolutionEngineStore := preload("res://scripts/loadout/EvolutionEngine.gd")
const AttackTableStore := preload("res://scripts/resources/AttackTable.gd")
const GeneratedSkillProfilesStore := preload("res://scripts/player/GeneratedSkillProfiles.gd")
const PlayerDataStore := preload("res://scripts/player/PlayerData.gd")
const PlayerSignatureAttackBuilderStore := preload("res://scripts/player/PlayerSignatureAttackBuilder.gd")
const REQUIRED_BASE_ATTACKS := ["light", "heavy", "special", "throw"]
const SUITE_SMOKE := "smoke"
const SUITE_FULL := "full"

var _failures: Array[String] = []
var _passes := 0
var _suite := SUITE_SMOKE

func _initialize() -> void:
	_suite = _resolve_suite_from_args(OS.get_cmdline_user_args())
	call_deferred("_run")

func _run() -> void:
	_assert_true(_resolve_suite_from_args(["--suite", "smoke"]) == SUITE_SMOKE, "suite parser reads --suite smoke")
	_assert_true(_resolve_suite_from_args(["--suite=full"]) == SUITE_FULL, "suite parser reads --suite=full")
	_assert_true(_resolve_suite_from_args(["unknown"]) == SUITE_SMOKE, "suite parser falls back to smoke for unknown values")
	print("Running suite: %s" % _suite)
	if _suite == SUITE_FULL:
		await _run_full_suite()
	else:
		await _run_smoke_suite()
	_finish()

func _run_smoke_suite() -> void:
	await _test_character_attack_tables_are_valid()
	await _test_core_scenes_boot()
	await _test_main_scene_prototype_signature_coverage()
	await _test_main_scene_runtime_match_flow()
	await _test_main_scene_stock_ring_out_flow()
	await _test_menu_selection_session_flow()
	await _test_menu_default_p2_is_steve_jobz()
	await _test_character_profile_surface_in_menu_and_hud()
	await _test_main_scene_vs_mode_local_control_flow()
	await _test_main_scene_cpu_mode_menu_difficulty()
	await _test_story_mode_sets_ai_opponent()
	await _test_story_mode_round_progression_override()
	await _test_story_mode_smash_rules_surface()
	await _test_story_mode_camera_profile_surface()
	await _test_main_scene_stage_bounds_sync()
	await _test_arena_extra_platform_colliders()
	await _test_main_scene_ledge_recovery_flow()
	await _test_platform_drop_through_collision_mask()
	await _test_ledge_slot_occupancy_arbitration()
	await _test_pause_panel_menu_route()
	await _test_pause_freezes_fighters()
	await _test_pause_holds_impact_burst()
	await _test_training_timer_visibility()
	await _test_training_quick_start_hint_renders()
	await _test_onboarding_settings_and_guided_start_surface()
	await _test_story_mode_skips_first_run_onboarding_overlay()
	await _test_onboarding_progress_tracks_actual_player_state()
	await _test_onboarding_suspends_active_training_drills()
	await _test_menu_focus_path_and_summary_cards()
	await _test_control_preset_profiles()
	await _test_video_settings_profiles()
	await _test_loadout_system_foundation()
	await _test_loadout_session_flow_runtime_apply()
	await _test_menu_loadout_fallback_surface()
	await _test_loadout_item_trigger_and_cooldown_runtime()
	await _test_loadout_item_evolution_boundaries()
	await _test_loadout_wave1_tuning_profiles_present()
	await _test_generated_signature_profiles_are_normalized()
	await _test_generated_signature_profiles_stay_within_balance_bands()
	await _test_generated_signature_builder_uses_role_skeletons()
	await _test_match_metrics_telemetry_schema()
	await _test_training_and_onboarding_metrics_emit_funnel_events()
	await _test_training_drill_switch_resets_telemetry_rep_index()
	await _test_directional_attack_variants()
	await _test_local_dual_gamepad_input_actions()
	await _test_forward_tap_triggers_ground_dash()
	await _test_jump_leniency_and_fast_fall()
	await _test_short_hop_jump_cut()
	await _test_aerial_landing_lag_and_auto_cancel()
	await _test_shield_resource_and_break_flow()
	await _test_defensive_dodge_layer()
	await _test_double_jump_and_ledge_getup_options()
	await _test_hitstop_overlap_recovery()
	await _test_camera_zoom_response()
	await _test_camera_vertical_framing_response()
	await _test_training_toggle_keeps_dummy_non_ai()
	await _test_training_sandbox_resets_on_ko_and_ring_out()
	await _test_air_edge_drills_have_rep_behaviors()
	await _test_character_visual_readability_tinting()
	await _test_player_visual_fx_pipeline()
	await _test_signature_visual_identity_pipeline()
	await _test_signature_showcase_autoplay_scene()
	await _test_double_ko_resolution()
	await _test_player_damage_and_block_flow()
	await _test_throw_tech_and_ai_defense_windows()
	await _test_knockback_growth_and_di_response()
	await _test_hitstop_tier_resolution()
	await _test_result_banner_clears_stat_rows()
	await _test_versus_result_offers_rematch_and_menu()
	await _test_hud_corners_fit_the_viewport()
	_test_driver_examples_are_valid_replays_or_inputs()
	await _test_pixel_character_look()
	await _test_flat_pixel_stage()
	await _test_picture_contract()

func _run_full_suite() -> void:
	await _run_smoke_suite()
	await _test_skill_runtime_primitives()
	await _test_motion_feel_primitives()
	await _test_ai_behavior_profiles()
	await _test_wave1_vertical_slice_skills()
	await _test_full_roster_signature_coverage()
	await _test_match_driver_replay_is_deterministic()
	await _test_cpu_fight_bars()
	await _test_look_b_seed_hashes()

func _resolve_suite_from_args(args: PackedStringArray) -> String:
	var requested := ""
	for index in range(args.size()):
		var arg := str(args[index]).strip_edges()
		if arg == "--suite" and index + 1 < args.size():
			requested = str(args[index + 1]).strip_edges().to_lower()
			break
		if arg.begins_with("--suite="):
			requested = arg.substr(8).strip_edges().to_lower()
			break
	if requested == "" and args.size() > 0:
		var fallback_arg := str(args[0]).strip_edges().to_lower()
		if not fallback_arg.begins_with("--"):
			requested = fallback_arg
	if requested == SUITE_FULL or requested == "all":
		return SUITE_FULL
	if requested == SUITE_SMOKE:
		return SUITE_SMOKE
	return SUITE_SMOKE

func _assert_true(condition: bool, message: String) -> void:
	if condition:
		_passes += 1
		print("[PASS] %s" % message)
	else:
		_failures.append(message)
		push_error("[FAIL] %s" % message)

func _finish() -> void:
	print("\n=== Test Summary ===")
	print("Passed: %d" % _passes)
	print("Failed: %d" % _failures.size())
	if _failures.is_empty():
		print("Result: PASS")
		quit(0)
		return
	for item in _failures:
		print(" - %s" % item)
	quit(1)

func _read_latest_metrics_record(metrics_path: String) -> Dictionary:
	if not FileAccess.file_exists(metrics_path):
		return {}
	var text := FileAccess.get_file_as_string(metrics_path)
	var lines := text.split("\n", false)
	if lines.is_empty():
		return {}
	var parsed: Variant = JSON.parse_string(lines[lines.size() - 1])
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return (parsed as Dictionary).duplicate(true)

func _test_character_attack_tables_are_valid() -> void:
	var dir := DirAccess.open("res://assets/data/characters")
	_assert_true(dir != null, "can open character attack table directory")
	if dir == null:
		return

	var table_count := 0
	dir.list_dir_begin()
	while true:
		var file_name := dir.get_next()
		if file_name == "":
			break
		if dir.current_is_dir():
			continue
		if not file_name.ends_with("AttackTable.tres"):
			continue
		table_count += 1
		var path := "res://assets/data/characters/%s" % file_name
		var resource := load(path)
		_assert_true(resource != null, "load attack table %s" % file_name)
		if resource == null:
			continue
		var attacks := _resolve_attacks_dictionary(resource)
		_assert_true(not attacks.is_empty(), "%s has attack entries" % file_name)
		for key in REQUIRED_BASE_ATTACKS:
			_assert_true(attacks.has(key), "%s includes %s" % [file_name, key])
			if not attacks.has(key):
				continue
			var entry: Variant = attacks[key]
			_assert_true(typeof(entry) == TYPE_DICTIONARY, "%s.%s entry is dictionary" % [file_name, key])
			if typeof(entry) != TYPE_DICTIONARY:
				continue
			var entry_dict := entry as Dictionary
			_assert_true(entry_dict.has("startup"), "%s.%s has startup" % [file_name, key])
			_assert_true(entry_dict.has("active"), "%s.%s has active" % [file_name, key])
			_assert_true(entry_dict.has("recovery"), "%s.%s has recovery" % [file_name, key])
			_assert_attack_entry_shape(file_name, key, entry_dict)
	dir.list_dir_end()
	_assert_true(table_count >= 16, "character roster has at least 16 attack tables")

func _resolve_attacks_dictionary(resource: Resource) -> Dictionary:
	if resource == null:
		return {}
	if resource.has_method("get_runtime_attacks"):
		var runtime_value: Variant = resource.call("get_runtime_attacks")
		if typeof(runtime_value) == TYPE_DICTIONARY:
			return (runtime_value as Dictionary).duplicate(true)
	var raw: Variant = resource.get("attacks")
	if typeof(raw) == TYPE_DICTIONARY:
		return (raw as Dictionary).duplicate(true)
	return {}

func _assert_attack_entry_shape(file_name: String, key: String, entry: Dictionary) -> void:
	for number_key in ["startup", "active", "recovery", "damage", "hitstun", "blockstun"]:
		var value: Variant = entry.get(number_key, null)
		_assert_true(value is int or value is float, "%s.%s.%s is numeric" % [file_name, key, number_key])
	for vector_key in [
		"hitbox_size_ground",
		"hitbox_size_air",
		"hitbox_offset_ground",
		"hitbox_offset_air",
		"knockback_ground",
		"knockback_air"
	]:
		var vector_value: Variant = entry.get(vector_key, null)
		_assert_true(vector_value is Vector2, "%s.%s.%s is Vector2" % [file_name, key, vector_key])

func _test_core_scenes_boot() -> void:
	await _assert_scene_boot("res://scenes/Menu.tscn")
	await _assert_scene_boot("res://scenes/Main.tscn")
	await _assert_scene_boot("res://scenes/Story.tscn")
	await _assert_scene_boot("res://scenes/Training.tscn")

func _assert_scene_boot(path: String) -> void:
	var packed := load(path)
	_assert_true(packed is PackedScene, "%s is loadable PackedScene" % path)
	if packed is not PackedScene:
		return
	var instance := (packed as PackedScene).instantiate()
	get_root().add_child(instance)
	await process_frame
	await process_frame
	_assert_true(is_instance_valid(instance), "%s booted for 2 frames" % path)
	if is_instance_valid(instance):
		instance.queue_free()
	await process_frame

func _test_main_scene_prototype_signature_coverage() -> void:
	var packed := load("res://scenes/Main.tscn")
	_assert_true(packed is PackedScene, "main scene loads for prototype signature coverage test")
	if packed is not PackedScene:
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var p1 := match_node.get_node_or_null("Player1")
	var p2 := match_node.get_node_or_null("Player2")
	_assert_true(p1 != null and p2 != null, "prototype signature coverage resolves both players")
	if p1 != null and p2 != null:
		for key in ["signature_a", "signature_b", "signature_c", "ultimate"]:
			_assert_true(bool(p1.call("_has_attack_kind", key)), "Main Player1 runtime has %s" % key)
			_assert_true(bool(p2.call("_has_attack_kind", key)), "Main Player2 runtime has %s" % key)
		p1.set("attack_state", "")
		p1.set("skill_cooldowns", {})
		p1.call("_start_attack", "signature_a")
		_assert_true(str(p1.get("attack_state")) == "signature_a", "Main Player1 can start signature_a")
		p2.set("attack_state", "")
		p2.set("skill_cooldowns", {})
		p2.set("hype_meter", 100.0)
		p2.call("_start_attack", "ultimate")
		_assert_true(str(p2.get("attack_state")) == "ultimate", "Main Player2 can start ultimate")
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_main_scene_runtime_match_flow() -> void:
	var packed := load("res://scenes/Main.tscn")
	_assert_true(packed is PackedScene, "main scene loads for runtime match flow test")
	if packed is not PackedScene:
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var p1 := match_node.get_node_or_null("Player1")
	var p2 := match_node.get_node_or_null("Player2")
	var result_label := match_node.get_node_or_null("Hud/ResultLabel")
	_assert_true(p1 != null and p2 != null, "runtime match flow test resolves both fighters")
	_assert_true(result_label is Label, "runtime match flow test resolves HUD result label")
	_assert_true(match_node.get_node_or_null("BoundaryWalls") == null, "smash matches do not spawn side walls")
	var arena_node := match_node.get_node_or_null("Arena")
	_assert_true(arena_node != null and bool(arena_node.get("side_platforms_enabled")), "main scene enables side platforms")
	var stocks_before := match_node.get("stocks") as Dictionary
	var p2_stocks_before := int(stocks_before.get("p2", 0)) if typeof(stocks_before) == TYPE_DICTIONARY else 0
	_assert_true(p2_stocks_before >= 2, "main scene starts with multiple stocks")
	if p2 != null:
		p2.set("is_ai", false)
		p2.call("apply_damage", 999, Vector2(180, -24), 0.14, "heavy", {})
		await process_frame
		await process_frame
		var stocks_after := match_node.get("stocks") as Dictionary
		_assert_true(not bool(match_node.get("match_over")), "one stock loss does not end a smash match")
		_assert_true(int(stocks_after.get("p2", 0)) == p2_stocks_before - 1, "running out of health consumes one stock")
		p2.set("wake_invuln_time", 0.0)
		p2.set("current_hp", 40)
		match_node.set("stocks", {"p1": int(stocks_after.get("p1", 0)), "p2": 1})
		p2.call("apply_damage", 999, Vector2(180, -24), 0.14, "heavy", {})
		await process_frame
		await process_frame
		_assert_true(bool(match_node.get("match_over")), "losing the last stock ends the smash match")
		_assert_true(str(match_node.get("match_result_key")) == "p1_win", "last stock loss resolves the winner as p1")
	var hud := match_node.get_node_or_null("Hud")
	if hud != null:
		var percent_label := hud.get_node_or_null("CornerHud/P1Percent") as Label
		_assert_true(percent_label != null and percent_label.text.find("%") != -1, "smash HUD shows damage percent")
	if result_label is Label:
		_assert_true((result_label as Label).text.strip_edges() != "", "runtime match flow shows result text on HUD")
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_main_scene_stock_ring_out_flow() -> void:
	var packed := load("res://scenes/Main.tscn")
	_assert_true(packed is PackedScene, "main scene loads for stock ring-out test")
	if packed is not PackedScene:
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var p2 := match_node.get_node_or_null("Player2")
	_assert_true(p2 != null, "stock ring-out test resolves player2")
	if p2 != null:
		p2.set("is_ai", false)
		var before := int((match_node.get("stocks") as Dictionary).get("p2", 0))
		p2.position = Vector2(1300.0, p2.position.y)
		await process_frame
		await process_frame
		var after := int((match_node.get("stocks") as Dictionary).get("p2", 0))
		_assert_true(after == before - 1, "exiting blast zone consumes one stock")
		var spawn_points := match_node.get("spawn_points") as Dictionary
		var expected_spawn_value: Variant = spawn_points.get("p2", Vector2(600.0, 300.0))
		var expected_spawn: Vector2 = expected_spawn_value if expected_spawn_value is Vector2 else Vector2(600.0, 300.0)
		_assert_true(p2.global_position.distance_to(expected_spawn) <= 1.0, "ring-out respawns fighter at spawn point")
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_pause_freezes_fighters() -> void:
	var out_path := ProjectSettings.globalize_path("user://pause-freeze.jsonl")
	var input_path := ProjectSettings.globalize_path("res://scripts/driver/examples/pause-hold.json")
	var result := _run_ffc_cli([
		"run", "--seed", "11", "--mode", "local", "--frames", "30",
		"--input", input_path,
		"--out", out_path
	])
	_assert_true(int(result.get("code", 1)) == 0, "pause freeze replay exits 0: %s" % str(result.get("text", "")))
	if int(result.get("code", 1)) != 0:
		return
	var paused_rows: Array[Dictionary] = []
	for row in _read_state_rows(out_path):
		if bool(row.get("paused", false)):
			paused_rows.append(row)
	_assert_true(paused_rows.size() >= 2, "pause freeze replay stays paused for more than one frame")
	if paused_rows.size() < 2:
		return
	var first_paused: Dictionary = paused_rows[0]
	var last_paused: Dictionary = paused_rows[paused_rows.size() - 1]
	var stable := true
	for row in paused_rows:
		if not _same_pause_snapshot(first_paused, row):
			stable = false
	var first_p1 := _state_row_player(first_paused, "p1")
	var last_p1 := _state_row_player(last_paused, "p1")
	var frozen_x := float(first_p1.get("x", 0.0))
	_assert_true(
		stable,
		"paused fighters stay put with move_right held, p1 x %s then %s" % [first_p1.get("x", 0.0), last_p1.get("x", 0.0)]
	)
	_assert_true(float(first_p1.get("vx", 0.0)) > 0.0, "pause begins while p1 is moving right")
	var resumed_x := frozen_x
	var seen_pause := false
	for row in _read_state_rows(out_path):
		if bool(row.get("paused", false)):
			seen_pause = true
			continue
		if not seen_pause:
			continue
		var p1 := _state_row_player(row, "p1")
		resumed_x = float(p1.get("x", 0.0))
	_assert_true(resumed_x > frozen_x + 0.5, "unpause with move_right held walks p1 forward from x %s" % frozen_x)

func _test_pause_holds_impact_burst() -> void:
	var packed := load("res://scenes/Main.tscn")
	_assert_true(packed is PackedScene, "main scene loads for impact pause test")
	if packed is not PackedScene:
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	var effects := match_node.get_node_or_null("Effects")
	_assert_true(effects != null, "impact pause test finds the effects layer")
	if effects == null:
		get_root().get_tree().paused = false
		match_node.queue_free()
		await process_frame
		return
	get_root().get_tree().paused = true
	match_node.call(
		"_spawn_impact_animation",
		Vector2(420.0, 280.0),
		StringName("hit"),
		"heavy",
		Color.WHITE,
		1.2
	)
	var spawned := _effect_positions(effects)
	_assert_true(spawned.size() >= 3, "impact pause test spawns the spark, bloom, and ring")
	for _step in 8:
		await process_frame
	var held := _effect_positions(effects)
	_assert_true(held.size() == spawned.size(), "paused impact sprites stay in the effects layer")
	_assert_true(held == spawned, "paused impact sprites stay at the spawn pose")
	get_root().get_tree().paused = false
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _effect_positions(effects: Node) -> Array:
	var rows: Array = []
	for child in effects.get_children():
		if child is Node2D:
			rows.append((child as Node2D).position)
	return rows

func _same_pause_snapshot(left: Dictionary, right: Dictionary) -> bool:
	if not is_equal_approx(float(left.get("time_left", 0.0)), float(right.get("time_left", 0.0))):
		return false
	for side in ["p1", "p2"]:
		var a := _state_row_player(left, side)
		var b := _state_row_player(right, side)
		for key in ["x", "y", "vx", "vy", "hitstun"]:
			if not is_equal_approx(float(a.get(key, 0.0)), float(b.get(key, 0.0))):
				return false
	return true

func _read_state_rows(path: String) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for line in FileAccess.get_file_as_string(path).split("\n", false):
		var parsed: Variant = JSON.parse_string(line)
		if typeof(parsed) == TYPE_DICTIONARY:
			rows.append(parsed as Dictionary)
	return rows

func _state_row_player(row: Dictionary, side: String) -> Dictionary:
	var players_value: Variant = row.get("players", [])
	if typeof(players_value) != TYPE_ARRAY:
		return {}
	for player_value in players_value as Array:
		if typeof(player_value) != TYPE_DICTIONARY:
			continue
		var player := player_value as Dictionary
		if str(player.get("id", "")) == side:
			return player
	return {}

func _test_pause_panel_menu_route() -> void:
	var packed := load("res://scenes/ui/Hud.tscn")
	_assert_true(packed is PackedScene, "hud scene loads for pause menu route test")
	if packed is not PackedScene:
		return
	var hud_node := (packed as PackedScene).instantiate()
	get_root().add_child(hud_node)
	await process_frame
	_assert_true(hud_node.has_signal("menu_requested"), "hud exposes menu_requested signal")
	_assert_true(hud_node.get_node_or_null("PausePanel/BackMenuButton") != null, "pause panel has BackMenuButton")
	if is_instance_valid(hud_node):
		hud_node.queue_free()
	await process_frame

func _test_menu_selection_session_flow() -> void:
	var menu_packed := load("res://scenes/Menu.tscn")
	_assert_true(menu_packed is PackedScene, "menu scene loads for session flow test")
	if menu_packed is not PackedScene:
		return
	var menu_node := (menu_packed as PackedScene).instantiate()
	get_root().add_child(menu_node)
	await process_frame
	await process_frame
	menu_node.call("_store_character_selection", "vs")
	if is_instance_valid(menu_node):
		menu_node.queue_free()
	await process_frame

	var match_packed := load("res://scenes/Main.tscn")
	_assert_true(match_packed is PackedScene, "main scene loads for session flow test")
	if match_packed is not PackedScene:
		return
	var match_node := (match_packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var selected_ids_value: Variant = match_node.get("selected_character_ids")
	var selected_names_value: Variant = match_node.get("selected_character_names")
	_assert_true(typeof(selected_ids_value) == TYPE_DICTIONARY, "session flow exposes selected character ids")
	_assert_true(typeof(selected_names_value) == TYPE_DICTIONARY, "session flow exposes selected character names")
	if typeof(selected_ids_value) == TYPE_DICTIONARY:
		var selected_ids := selected_ids_value as Dictionary
		_assert_true(str(selected_ids.get("p1", "")) != "", "session flow resolves p1 id")
		_assert_true(str(selected_ids.get("p2", "")) != "", "session flow resolves p2 id")
	if typeof(selected_names_value) == TYPE_DICTIONARY:
		var selected_names := selected_names_value as Dictionary
		_assert_true(str(selected_names.get("p1", "")) != "", "session flow resolves p1 name")
		_assert_true(str(selected_names.get("p2", "")) != "", "session flow resolves p2 name")
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_menu_default_p2_is_steve_jobz() -> void:
	var session_keys := PackedStringArray([
		SessionKeysStore.MATCH_MODE,
		SessionKeysStore.P2_CPU_DIFFICULTY,
		SessionKeysStore.PLAYER_1_ID,
		SessionKeysStore.PLAYER_2_ID,
		SessionKeysStore.PLAYER_1_TABLE_PATH,
		SessionKeysStore.PLAYER_2_TABLE_PATH,
		SessionKeysStore.PLAYER_1_NAME,
		SessionKeysStore.PLAYER_2_NAME,
		SessionKeysStore.PLAYER_1_LOADOUT,
		SessionKeysStore.PLAYER_2_LOADOUT,
		SessionKeysStore.STORY_ROUND_INDEX
	])
	var menu_packed := load("res://scenes/Menu.tscn")
	_assert_true(menu_packed is PackedScene, "menu scene loads for default p2 test")
	if menu_packed is not PackedScene:
		SessionStateStore.clear_keys(session_keys)
		return
	var menu_node := (menu_packed as PackedScene).instantiate()
	get_root().add_child(menu_node)
	await process_frame
	await process_frame
	_assert_true(str(menu_node.call("_get_selected_character_id", "p1")) == "elon_mvsk", "default menu keeps p1 on elon_mvsk")
	_assert_true(str(menu_node.call("_get_selected_character_id", "p2")) == "steve_jobz", "default menu sets p2 to steve_jobz")
	var p2_option := menu_node.get_node_or_null("CenterPanel/P2CharacterOption")
	var options_value: Variant = menu_node.get("character_options")
	var roster: Array = []
	if typeof(options_value) == TYPE_ARRAY:
		roster.assign(options_value)
	var item_count := -1
	if p2_option is OptionButton:
		item_count = (p2_option as OptionButton).item_count
	_assert_true(p2_option is OptionButton and item_count == roster.size(), "p2 character option lists the full catalog")
	var steve_index := -1
	if p2_option is OptionButton:
		for index in roster.size():
			var entry: Variant = roster[index]
			var character_id := ""
			if typeof(entry) == TYPE_DICTIONARY:
				character_id = str((entry as Dictionary).get("id", "")).strip_edges()
			if character_id == "steve_jobz":
				steve_index = index
			(p2_option as OptionButton).select(index)
			menu_node.call("_on_p2_character_option_selected", index)
			menu_node.call("_store_character_selection", "vs")
			var stored_id := str(SessionStateStore.get_value(SessionKeysStore.PLAYER_2_ID, "")).strip_edges()
			_assert_true(stored_id == character_id, "p2 dropdown stores %s" % character_id)
		_assert_true(steve_index >= 0, "catalog includes steve_jobz")
		if steve_index >= 0:
			(p2_option as OptionButton).select(steve_index)
			menu_node.call("_on_p2_character_option_selected", steve_index)
			menu_node.call("_store_character_selection", "vs")
	if is_instance_valid(menu_node):
		menu_node.queue_free()
	await process_frame

	var match_packed := load("res://scenes/Main.tscn")
	_assert_true(match_packed is PackedScene, "main scene loads for default local versus")
	if match_packed is PackedScene:
		var match_node := (match_packed as PackedScene).instantiate()
		get_root().add_child(match_node)
		await process_frame
		await process_frame
		var selected_ids_value: Variant = match_node.get("selected_character_ids")
		_assert_true(typeof(selected_ids_value) == TYPE_DICTIONARY, "default versus exposes selected character ids")
		if typeof(selected_ids_value) == TYPE_DICTIONARY:
			var selected_ids := selected_ids_value as Dictionary
			_assert_true(str(selected_ids.get("p1", "")).strip_edges() == "elon_mvsk", "default versus spawns p1 elon_mvsk")
			_assert_true(str(selected_ids.get("p2", "")).strip_edges() == "steve_jobz", "default versus spawns p2 steve_jobz")
		var versus_p1 := match_node.get_node_or_null("Player1")
		var versus_p2 := match_node.get_node_or_null("Player2")
		_assert_true(versus_p1 != null and versus_p2 != null, "default versus resolves both fighters")
		if versus_p1 != null:
			_assert_true(not bool(versus_p1.get("is_ai")), "default versus keeps p1 human")
		if versus_p2 != null:
			_assert_true(not bool(versus_p2.get("is_ai")), "default versus keeps p2 human")
		if is_instance_valid(match_node):
			match_node.queue_free()
		await process_frame

	var difficulties: Array[String] = ["easy", "normal", "hard"]
	for difficulty in difficulties:
		var cpu_menu_packed := load("res://scenes/Menu.tscn")
		_assert_true(cpu_menu_packed is PackedScene, "menu scene loads for cpu difficulty %s" % difficulty)
		if cpu_menu_packed is not PackedScene:
			continue
		var cpu_menu := (cpu_menu_packed as PackedScene).instantiate()
		get_root().add_child(cpu_menu)
		await process_frame
		await process_frame
		cpu_menu.set("cpu_difficulty_id", difficulty)
		cpu_menu.call("_store_character_selection", "cpu")
		if is_instance_valid(cpu_menu):
			cpu_menu.queue_free()
		await process_frame
		var cpu_packed := load("res://scenes/Main.tscn")
		_assert_true(cpu_packed is PackedScene, "main scene loads for default cpu %s" % difficulty)
		if cpu_packed is not PackedScene:
			continue
		var cpu_match := (cpu_packed as PackedScene).instantiate()
		get_root().add_child(cpu_match)
		await process_frame
		await process_frame
		var cpu_ids_value: Variant = cpu_match.get("selected_character_ids")
		_assert_true(typeof(cpu_ids_value) == TYPE_DICTIONARY, "cpu match exposes selected ids for %s" % difficulty)
		if typeof(cpu_ids_value) == TYPE_DICTIONARY:
			var cpu_ids := cpu_ids_value as Dictionary
			_assert_true(str(cpu_ids.get("p2", "")).strip_edges() == "steve_jobz", "cpu match spawns steve_jobz for %s" % difficulty)
		var cpu_p2 := cpu_match.get_node_or_null("Player2")
		_assert_true(cpu_p2 != null, "cpu match resolves p2 for %s" % difficulty)
		if cpu_p2 != null:
			_assert_true(bool(cpu_p2.get("is_ai")), "cpu match sets p2 ai for %s" % difficulty)
			_assert_true(str(cpu_p2.get("cpu_difficulty_id")) == difficulty, "cpu match uses %s difficulty" % difficulty)
		if is_instance_valid(cpu_match):
			cpu_match.queue_free()
		await process_frame

	var override_menu_packed := load("res://scenes/Menu.tscn")
	_assert_true(override_menu_packed is PackedScene, "menu scene loads for p2 override")
	if override_menu_packed is PackedScene:
		var override_menu := (override_menu_packed as PackedScene).instantiate()
		get_root().add_child(override_menu)
		await process_frame
		await process_frame
		var override_option := override_menu.get_node_or_null("CenterPanel/P2CharacterOption")
		var override_options_value: Variant = override_menu.get("character_options")
		var mark_index := -1
		if typeof(override_options_value) == TYPE_ARRAY:
			var override_roster: Array = []
			override_roster.assign(override_options_value)
			for index in override_roster.size():
				var entry: Variant = override_roster[index]
				if typeof(entry) != TYPE_DICTIONARY:
					continue
				if str((entry as Dictionary).get("id", "")).strip_edges() == "mark_zuck":
					mark_index = index
					break
		_assert_true(override_option is OptionButton and mark_index >= 0, "p2 override finds mark_zuck in the catalog")
		if override_option is OptionButton and mark_index >= 0:
			(override_option as OptionButton).select(mark_index)
			override_menu.call("_on_p2_character_option_selected", mark_index)
			override_menu.call("_store_character_selection", "vs")
		if is_instance_valid(override_menu):
			override_menu.queue_free()
		await process_frame
		var override_packed := load("res://scenes/Main.tscn")
		_assert_true(override_packed is PackedScene, "main scene loads for chosen p2")
		if override_packed is PackedScene:
			var override_match := (override_packed as PackedScene).instantiate()
			get_root().add_child(override_match)
			await process_frame
			await process_frame
			var override_ids_value: Variant = override_match.get("selected_character_ids")
			_assert_true(typeof(override_ids_value) == TYPE_DICTIONARY, "chosen p2 match exposes selected character ids")
			if typeof(override_ids_value) == TYPE_DICTIONARY:
				var override_ids := override_ids_value as Dictionary
				_assert_true(str(override_ids.get("p2", "")).strip_edges() == "mark_zuck", "chosen p2 spawns mark_zuck")
			var override_p2 := override_match.get_node_or_null("Player2")
			_assert_true(override_p2 != null, "chosen p2 match resolves player2")
			if override_p2 != null:
				_assert_true(not bool(override_p2.get("is_ai")), "chosen p2 stays human in local versus")
			if is_instance_valid(override_match):
				override_match.queue_free()
			await process_frame

	var story_menu_packed := load("res://scenes/Menu.tscn")
	_assert_true(story_menu_packed is PackedScene, "menu scene loads for story rival")
	if story_menu_packed is PackedScene:
		var story_menu := (story_menu_packed as PackedScene).instantiate()
		get_root().add_child(story_menu)
		await process_frame
		await process_frame
		story_menu.call("_store_character_selection", "story")
		if is_instance_valid(story_menu):
			story_menu.queue_free()
		await process_frame
		var story_packed := load("res://scenes/Story.tscn")
		_assert_true(story_packed is PackedScene, "story scene loads for default rival")
		if story_packed is PackedScene:
			var story_node := (story_packed as PackedScene).instantiate()
			get_root().add_child(story_node)
			await process_frame
			await process_frame
			var story_ids_value: Variant = story_node.get("selected_character_ids")
			_assert_true(typeof(story_ids_value) == TYPE_DICTIONARY, "story match exposes selected character ids")
			var story_p1_id := ""
			var story_p2_id := ""
			if typeof(story_ids_value) == TYPE_DICTIONARY:
				var story_ids := story_ids_value as Dictionary
				story_p1_id = str(story_ids.get("p1", "")).strip_edges()
				story_p2_id = str(story_ids.get("p2", "")).strip_edges()
			_assert_true(story_p1_id == "elon_mvsk", "story keeps p1 on elon_mvsk")
			var expected_rival := ""
			for opponent_id in CharacterCatalogStore.STORY_OPPONENT_IDS:
				var rival_id := str(opponent_id).strip_edges()
				if rival_id != "" and rival_id != story_p1_id:
					expected_rival = rival_id
					break
			_assert_true(expected_rival == "mark_zuck", "story ladder first rival is mark_zuck")
			_assert_true(story_p2_id == expected_rival, "story spawns the ladder rival")
			var story_p1 := story_node.get_node_or_null("Player1")
			var story_p2 := story_node.get_node_or_null("Player2")
			_assert_true(story_p1 != null and story_p2 != null, "story match resolves both fighters")
			if story_p1 != null:
				_assert_true(not bool(story_p1.get("is_ai")), "story keeps p1 human")
			if story_p2 != null:
				_assert_true(bool(story_p2.get("is_ai")), "story sets the rival as ai")
			var default_story_kit := _story_rival_attack_damage(story_node)
			_assert_true(
				int(default_story_kit.get("signature_a", -1)) == 2
				and int(default_story_kit.get("signature_b", -1)) == 3
				and int(default_story_kit.get("ultimate", -1)) == 11,
				"story rival kit stays the ladder loadout"
			)
			if is_instance_valid(story_node):
				story_node.queue_free()
			await process_frame
			for rival_choice in ["mark_zuck", "steve_jobz"]:
				var rival_menu_packed := load("res://scenes/Menu.tscn")
				if rival_menu_packed is not PackedScene:
					_assert_true(false, "menu scene loads for story kit %s" % rival_choice)
					continue
				var rival_menu := (rival_menu_packed as PackedScene).instantiate()
				get_root().add_child(rival_menu)
				await process_frame
				await process_frame
				var rival_option := rival_menu.get_node_or_null("CenterPanel/P2CharacterOption") as OptionButton
				var rival_index := -1
				var rival_options_value: Variant = rival_menu.get("character_options")
				if typeof(rival_options_value) == TYPE_ARRAY and rival_option != null:
					var rival_roster: Array = rival_options_value
					for index in rival_roster.size():
						var entry: Variant = rival_roster[index]
						if typeof(entry) == TYPE_DICTIONARY and str((entry as Dictionary).get("id", "")) == rival_choice:
							rival_index = index
							break
				_assert_true(rival_index >= 0, "story kit menu finds %s" % rival_choice)
				if rival_index >= 0 and rival_option != null:
					rival_option.select(rival_index)
					rival_menu.call("_on_p2_character_option_selected", rival_index)
					rival_menu.call("_store_character_selection", "story")
				if is_instance_valid(rival_menu):
					rival_menu.queue_free()
				await process_frame
				var rival_story_packed := load("res://scenes/Story.tscn")
				if rival_story_packed is not PackedScene:
					continue
				var rival_story := (rival_story_packed as PackedScene).instantiate()
				get_root().add_child(rival_story)
				await process_frame
				await process_frame
				var rival_kit := _story_rival_attack_damage(rival_story)
				_assert_true(
					rival_kit == default_story_kit and not default_story_kit.is_empty(),
					"story rival kit ignores menu p2 %s" % rival_choice
				)
				if is_instance_valid(rival_story):
					rival_story.queue_free()
				await process_frame
	SessionStateStore.clear_keys(session_keys)

func _story_rival_attack_damage(story_node: Node) -> Dictionary:
	var player_2 := story_node.get_node_or_null("Player2")
	if player_2 == null or not player_2.has_method("_get_attack_data"):
		return {}
	var damage := {}
	for kind in ["signature_a", "signature_b", "ultimate"]:
		var data: Dictionary = player_2.call("_get_attack_data", kind)
		damage[kind] = int(data.get("damage", 0))
	return damage

func _test_character_profile_surface_in_menu_and_hud() -> void:
	var menu_packed := load("res://scenes/Menu.tscn")
	_assert_true(menu_packed is PackedScene, "menu scene loads for character profile surface test")
	if menu_packed is not PackedScene:
		return
	var menu_node := (menu_packed as PackedScene).instantiate()
	get_root().add_child(menu_node)
	await process_frame
	await process_frame
	var p1_profile_label := menu_node.get_node_or_null("CenterPanel/P1ProfileLabel")
	var p2_profile_label := menu_node.get_node_or_null("CenterPanel/P2ProfileLabel")
	_assert_true(p1_profile_label is Label and p2_profile_label is Label, "menu profile labels resolve for both players")
	if p1_profile_label is Label:
		_assert_true((p1_profile_label as Label).text.strip_edges() != "", "menu p1 profile preview text is populated")
		_assert_true((p1_profile_label as Label).tooltip_text.strip_edges() != "", "menu p1 archetype hint is exposed")
	if p2_profile_label is Label:
		_assert_true((p2_profile_label as Label).text.strip_edges() != "", "menu p2 profile preview text is populated")
		_assert_true((p2_profile_label as Label).tooltip_text.strip_edges() != "", "menu p2 archetype hint is exposed")
	menu_node.call("_store_character_selection", "vs")
	if is_instance_valid(menu_node):
		menu_node.queue_free()
	await process_frame

	var main_packed := load("res://scenes/Main.tscn")
	_assert_true(main_packed is PackedScene, "main scene loads for character profile hud surface test")
	if main_packed is not PackedScene:
		return
	var match_node := (main_packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var hud_node := match_node.get_node_or_null("Hud")
	_assert_true(hud_node != null, "profile surface test resolves HUD instance")
	if hud_node != null:
		var hud_p1_name := hud_node.get_node_or_null("CornerHud/P1Name") as Label
		var hud_p2_name := hud_node.get_node_or_null("CornerHud/P2Name") as Label
		_assert_true(hud_p1_name is Label and hud_p2_name is Label, "hud name labels resolve for both players")
		if hud_p1_name is Label:
			_assert_true((hud_p1_name as Label).text.strip_edges() != "", "hud displays the p1 fighter name")
		if hud_p2_name is Label:
			_assert_true((hud_p2_name as Label).text.strip_edges() != "", "hud displays the p2 fighter name")
		var profiles_value: Variant = match_node.get("selected_character_profiles")
		if typeof(profiles_value) == TYPE_DICTIONARY:
			var profiles := profiles_value as Dictionary
			var p1_profile := profiles.get("p1", {}) as Dictionary
			var signature_names := p1_profile.get("signature_names", {}) as Dictionary
			var expected_name := str(signature_names.get("signature_a", ""))
			var resolved_name := str(hud_node.call("_resolve_training_attack_label", "signature_a", "p1"))
			_assert_true(resolved_name == expected_name, "training move label resolves to selected fighter signature name")
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_main_scene_vs_mode_local_control_flow() -> void:
	SessionStateStore.set_value(SessionKeysStore.MATCH_MODE, "vs")
	var packed := load("res://scenes/Main.tscn")
	_assert_true(packed is PackedScene, "main scene loads for vs mode local control test")
	if packed is not PackedScene:
		SessionStateStore.clear_keys(PackedStringArray([SessionKeysStore.MATCH_MODE]))
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var p1 := match_node.get_node_or_null("Player1")
	var p2 := match_node.get_node_or_null("Player2")
	_assert_true(p1 != null and p2 != null, "vs mode local control test resolves both fighters")
	if p1 != null:
		_assert_true(not bool(p1.get("is_ai")), "vs mode keeps player1 as local fighter")
	if p2 != null:
		_assert_true(not bool(p2.get("is_ai")), "vs mode disables player2 ai for local versus")
	SessionStateStore.clear_keys(PackedStringArray([SessionKeysStore.MATCH_MODE]))
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_main_scene_cpu_mode_menu_difficulty() -> void:
	var cases: Array[Dictionary] = [
		{"difficulty": "hard", "set_key": true},
		{"difficulty": "easy", "set_key": true},
		{"difficulty": "normal", "set_key": false}
	]
	for case_value in cases:
		var difficulty := str(case_value.get("difficulty", ""))
		var set_key := bool(case_value.get("set_key", false))
		SessionStateStore.set_value(SessionKeysStore.MATCH_MODE, "cpu")
		if set_key:
			SessionStateStore.set_value(SessionKeysStore.P2_CPU_DIFFICULTY, difficulty)
		else:
			SessionStateStore.clear_keys(PackedStringArray([SessionKeysStore.P2_CPU_DIFFICULTY]))
		var packed := load("res://scenes/Main.tscn")
		_assert_true(packed is PackedScene, "main scene loads for cpu menu difficulty %s" % difficulty)
		if packed is not PackedScene:
			continue
		var cpu_match := (packed as PackedScene).instantiate()
		get_root().add_child(cpu_match)
		await process_frame
		await process_frame
		var cpu_p1 := cpu_match.get_node_or_null("Player1")
		var cpu_p2 := cpu_match.get_node_or_null("Player2")
		_assert_true(cpu_p1 != null and cpu_p2 != null, "cpu menu match resolves both fighters for %s" % difficulty)
		if cpu_p1 != null:
			_assert_true(not bool(cpu_p1.get("is_ai")), "cpu menu match keeps player1 human for %s" % difficulty)
		if cpu_p2 != null:
			_assert_true(bool(cpu_p2.get("is_ai")), "cpu menu match sets player2 ai for %s" % difficulty)
			_assert_true(str(cpu_p2.get("cpu_difficulty_id")) == difficulty, "cpu menu match uses %s difficulty" % difficulty)
		if set_key:
			_assert_true(int(cpu_match.get("stock_count")) == 3, "cpu menu match uses 3 stocks for %s" % difficulty)
			_assert_true(bool(cpu_match.get("round_timer_enabled")), "cpu menu match enables the round timer for %s" % difficulty)
		if is_instance_valid(cpu_match):
			cpu_match.queue_free()
		await process_frame
	SessionStateStore.clear_keys(PackedStringArray([
		SessionKeysStore.MATCH_MODE,
		SessionKeysStore.P2_CPU_DIFFICULTY
	]))

func _test_story_mode_sets_ai_opponent() -> void:
	SessionStateStore.set_value(SessionKeysStore.MATCH_MODE, "story")
	var packed := load("res://scenes/Story.tscn")
	_assert_true(packed is PackedScene, "story scene loads for single-player ai mode test")
	if packed is not PackedScene:
		SessionStateStore.clear_keys(PackedStringArray([SessionKeysStore.MATCH_MODE]))
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var p1 := match_node.get_node_or_null("Player1")
	var p2 := match_node.get_node_or_null("Player2")
	_assert_true(p1 != null and p2 != null, "story mode test resolves both fighters")
	if p1 != null:
		_assert_true(not bool(p1.get("is_ai")), "story mode keeps player1 local")
	if p2 != null:
		_assert_true(bool(p2.get("is_ai")), "story mode enables player2 ai")
	SessionStateStore.clear_keys(PackedStringArray([SessionKeysStore.MATCH_MODE]))

func _test_story_mode_round_progression_override() -> void:
	SessionStateStore.set_value(SessionKeysStore.MATCH_MODE, "story")
	SessionStateStore.set_value(SessionKeysStore.PLAYER_1_ID, "mark_zuck")
	SessionStateStore.set_value(SessionKeysStore.PLAYER_1_NAME, "Mark Zuck")
	SessionStateStore.set_value(SessionKeysStore.PLAYER_1_TABLE_PATH, "res://assets/data/characters/MarkZuckAttackTable.tres")
	SessionStateStore.set_value(SessionKeysStore.STORY_ROUND_INDEX, 1)
	var packed := load("res://scenes/Story.tscn")
	_assert_true(packed is PackedScene, "story scene loads for round progression override test")
	if packed is not PackedScene:
		SessionStateStore.clear_keys(PackedStringArray([
			SessionKeysStore.MATCH_MODE,
			SessionKeysStore.PLAYER_1_ID,
			SessionKeysStore.PLAYER_1_NAME,
			SessionKeysStore.PLAYER_1_TABLE_PATH,
			SessionKeysStore.STORY_ROUND_INDEX
		]))
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var selected_ids_value: Variant = match_node.get("selected_character_ids")
	_assert_true(typeof(selected_ids_value) == TYPE_DICTIONARY, "story round override exposes selected ids")
	if typeof(selected_ids_value) == TYPE_DICTIONARY:
		var selected_ids := selected_ids_value as Dictionary
		_assert_true(str(selected_ids.get("p2", "")) != str(selected_ids.get("p1", "")), "story round override picks AI opponent distinct from p1")
	_assert_true(int(match_node.get("story_round_index")) >= 0, "story round override resolves a valid story round index")
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame
	SessionStateStore.clear_keys(PackedStringArray([
		SessionKeysStore.MATCH_MODE,
		SessionKeysStore.PLAYER_1_ID,
		SessionKeysStore.PLAYER_1_NAME,
		SessionKeysStore.PLAYER_1_TABLE_PATH,
		SessionKeysStore.STORY_ROUND_INDEX
	]))
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_story_mode_smash_rules_surface() -> void:
	SessionStateStore.set_value(SessionKeysStore.MATCH_MODE, "story")
	var packed := load("res://scenes/Story.tscn")
	_assert_true(packed is PackedScene, "story scene loads for smash rules surface test")
	if packed is not PackedScene:
		SessionStateStore.clear_keys(PackedStringArray([SessionKeysStore.MATCH_MODE]))
		return
	var story_node := (packed as PackedScene).instantiate()
	get_root().add_child(story_node)
	await process_frame
	await process_frame
	var stocks := story_node.get("stocks") as Dictionary
	_assert_true(typeof(stocks) == TYPE_DICTIONARY, "story mode exposes stock counts")
	if typeof(stocks) == TYPE_DICTIONARY:
		_assert_true(int(stocks.get("p1", 0)) == int(story_node.get("stock_count")), "story mode uses stock rules")
		_assert_true(int(stocks.get("p2", 0)) == int(story_node.get("stock_count")), "story mode gives the opponent the same stock count")
	_assert_true(story_node.get_node_or_null("BoundaryWalls") == null, "story mode does not spawn side walls")
	var arena_node := story_node.get_node_or_null("Arena")
	_assert_true(arena_node != null, "story smash rules test resolves arena")
	if arena_node != null:
		_assert_true(bool(arena_node.get("side_platforms_enabled")), "story mode enables side platforms")
		for platform_name in ["PlatformLeft", "PlatformRight"]:
			var platform_node := arena_node.get_node_or_null(platform_name) as StaticBody2D
			_assert_true(platform_node != null, "story arena resolves %s" % platform_name)
			if platform_node != null:
				_assert_true(platform_node.collision_layer != 0, "story arena keeps %s collision enabled" % platform_name)
	if is_instance_valid(story_node):
		story_node.queue_free()
	await process_frame
	SessionStateStore.clear_keys(PackedStringArray([SessionKeysStore.MATCH_MODE]))

func _test_story_mode_camera_profile_surface() -> void:
	var packed := load("res://scenes/Story.tscn")
	_assert_true(packed is PackedScene, "story scene loads for camera profile surface test")
	if packed is not PackedScene:
		return
	var story_node := (packed as PackedScene).instantiate()
	get_root().add_child(story_node)
	await process_frame
	await process_frame
	_assert_true(float(story_node.get("camera_zoom_near")) >= 1.30, "story mode starts from a tighter close-range camera")
	_assert_true(float(story_node.get("camera_zoom_far")) >= 1.10, "story mode keeps the authored close camera when fighters separate")
	_assert_true(float(story_node.get("camera_horizontal_far_distance")) <= 280.0, "story mode uses tighter horizontal camera framing")
	var arena_node := story_node.get_node_or_null("Arena")
	_assert_true(arena_node != null and arena_node.has_method("set_presentation_state"), "story arena exposes camera-synced presentation shell")
	var camera_value: Variant = story_node.get("camera")
	_assert_true(camera_value is Camera2D, "story mode resolves runtime camera instance")
	if camera_value is Camera2D:
		_assert_true((camera_value as Camera2D).enabled, "story mode keeps the framing camera enabled")
	var picture_camera := story_node.get_node_or_null("StagePicture/Camera") as Camera3D
	_assert_true(picture_camera != null and story_node.get_viewport().get_camera_3d() == picture_camera, "story mode viewport uses the stage camera")
	if is_instance_valid(story_node):
		story_node.queue_free()
	await process_frame

func _test_main_scene_stage_bounds_sync() -> void:
	var packed := load("res://scenes/Main.tscn")
	_assert_true(packed is PackedScene, "main scene loads for stage bounds sync test")
	if packed is not PackedScene:
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var p1 := match_node.get_node_or_null("Player1")
	var p2 := match_node.get_node_or_null("Player2")
	_assert_true(p1 != null and p2 != null, "stage bounds sync test resolves both fighters")
	var stage_left := float(match_node.get("stage_left_x"))
	var stage_right := float(match_node.get("stage_right_x"))
	var stage_floor := float(match_node.get("stage_floor_y"))
	_assert_true(stage_right > stage_left, "match stage bounds resolve valid range")
	_assert_true(stage_floor > -200.0 and stage_floor < 800.0, "match stage floor resolves plausible value")
	if p1 != null:
		_assert_true(is_equal_approx(float(p1.get("stage_left_x")), stage_left), "player1 receives stage left bound from match")
		_assert_true(is_equal_approx(float(p1.get("stage_right_x")), stage_right), "player1 receives stage right bound from match")
		_assert_true(is_equal_approx(float(p1.get("stage_floor_y")), stage_floor), "player1 receives stage floor from match")
	if p2 != null:
		_assert_true(is_equal_approx(float(p2.get("stage_left_x")), stage_left), "player2 receives stage left bound from match")
		_assert_true(is_equal_approx(float(p2.get("stage_right_x")), stage_right), "player2 receives stage right bound from match")
		_assert_true(is_equal_approx(float(p2.get("stage_floor_y")), stage_floor), "player2 receives stage floor from match")
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_arena_extra_platform_colliders() -> void:
	var packed := load("res://scenes/Arena.tscn")
	_assert_true(packed is PackedScene, "arena scene loads for extra platform collider test")
	if packed is not PackedScene:
		return
	var arena_node := (packed as PackedScene).instantiate()
	get_root().add_child(arena_node)
	await process_frame
	var ground_shape := arena_node.get_node_or_null("Ground/CollisionShape2D")
	_assert_true(ground_shape is CollisionShape2D, "arena test resolves ground collision shape")
	var ground_y := 360.0
	if ground_shape is CollisionShape2D:
		ground_y = float((ground_shape as CollisionShape2D).global_position.y)
	for platform_name in ["PlatformLeft", "PlatformRight"]:
		var platform_node := arena_node.get_node_or_null(platform_name)
		_assert_true(platform_node is StaticBody2D, "arena exposes %s platform body" % platform_name)
		if platform_node is not StaticBody2D:
			continue
		var platform_shape_node := (platform_node as StaticBody2D).get_node_or_null("CollisionShape2D")
		_assert_true(platform_shape_node is CollisionShape2D, "%s exposes collision shape" % platform_name)
		if platform_shape_node is not CollisionShape2D:
			continue
		var platform_shape := platform_shape_node as CollisionShape2D
		_assert_true(platform_shape.shape is RectangleShape2D, "%s collider uses rectangle shape" % platform_name)
		if platform_shape.shape is RectangleShape2D:
			var rect := platform_shape.shape as RectangleShape2D
			_assert_true(rect.size.x >= 120.0 and rect.size.y >= 10.0, "%s collider has platform-sized dimensions" % platform_name)
		_assert_true(platform_shape.one_way_collision, "%s collider uses one-way collision" % platform_name)
		_assert_true(float(platform_shape.global_position.y) < ground_y - 20.0, "%s collider is elevated above floor" % platform_name)
	if is_instance_valid(arena_node):
		arena_node.queue_free()
	await process_frame

func _test_main_scene_ledge_recovery_flow() -> void:
	var packed := load("res://scenes/Main.tscn")
	_assert_true(packed is PackedScene, "main scene loads for ledge recovery test")
	if packed is not PackedScene:
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var p1 := match_node.get_node_or_null("Player1")
	_assert_true(p1 != null, "ledge recovery test resolves player1")
	if p1 != null:
		p1.set("is_ai", false)
		p1.set("attack_state", "")
		p1.set("is_dashing", false)
		p1.set("is_blocking", false)
		p1.set("dodge_time", 0.0)
		p1.set("is_knocked_down", false)
		p1.set("getup_time", 0.0)
		p1.set("hitstun_time", 0.0)
		p1.set("blockstun_time", 0.0)
		p1.set("ledge_regrab_lock_time", 0.0)
		var stage_right := float(match_node.get("stage_right_x"))
		var stage_floor := float(match_node.get("stage_floor_y"))
		p1.global_position = Vector2(stage_right + 200.0, stage_floor + 30.0)
		p1.velocity = Vector2.ZERO
		p1.move_and_slide()
		p1.global_position = Vector2(stage_right + 10.0, stage_floor + 30.0)
		p1.velocity = Vector2(0.0, 120.0)
		p1.call("_physics_process", 1.0 / 60.0)
		_assert_true(bool(p1.get("is_ledge_hanging")), "off-stage descent near edge enters ledge hang")
		if bool(p1.get("is_ledge_hanging")):
			p1.call("_launch_from_ledge")
			_assert_true(not bool(p1.get("is_ledge_hanging")), "ledge launch exits ledge hang state")
			var velocity_value: Variant = p1.get("velocity")
			_assert_true(velocity_value is Vector2, "ledge launch exposes velocity vector")
			if velocity_value is Vector2:
				var launch_velocity := velocity_value as Vector2
				_assert_true(launch_velocity.y < -20.0, "ledge launch gives upward recovery velocity")
				_assert_true(launch_velocity.x < -20.0, "right-side ledge launch pushes fighter toward stage")
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_platform_drop_through_collision_mask() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return
	p1.call("set_stage_geometry", 0.0, 900.0, 340.0)
	p1.global_position = Vector2(270.0, 250.0)
	_assert_true(bool(p1.call("_is_on_drop_through_platform")), "platform drop-through helper detects elevated one-way platform height")
	p1.set("platform_drop_through_time", 0.12)
	p1.call("_update_platform_collision_mask")
	_assert_true(not p1.get_collision_mask_value(2), "platform drop-through disables platform collision layer")
	p1.set("platform_drop_through_time", 0.0)
	p1.call("_update_platform_collision_mask")
	_assert_true(p1.get_collision_mask_value(2), "platform collision layer is restored after drop-through timer")
	host.queue_free()
	await process_frame

func _test_ledge_slot_occupancy_arbitration() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var p2 := setup.get("p2") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or p2 == null or host == null:
		return
	p1.call("_start_ledge_hang", 1)
	_assert_true(bool(p1.get("is_ledge_hanging")), "ledge occupancy test enters hang for first fighter")
	_assert_true(not bool(p2.call("_is_ledge_slot_available", 1)), "occupied ledge slot blocks second fighter from grabbing same edge")
	p1.call("_end_ledge_hang")
	_assert_true(bool(p2.call("_is_ledge_slot_available", 1)), "ledge slot becomes available after first fighter releases edge")
	host.queue_free()
	await process_frame

func _test_training_timer_visibility() -> void:
	var training_packed := load("res://scenes/Training.tscn")
	_assert_true(training_packed is PackedScene, "training scene loads for timer visibility test")
	if training_packed is not PackedScene:
		return
	var training_node := (training_packed as PackedScene).instantiate()
	get_root().add_child(training_node)
	await process_frame
	await process_frame
	var training_hud := training_node.get_node_or_null("Hud")
	_assert_true(training_hud != null, "training timer visibility test resolves hud")
	if training_hud != null:
		var training_timer_label := training_hud.get_node_or_null("TimerLabel")
		var training_timer_chip := training_hud.get_node_or_null("TimerChip")
		_assert_true(training_timer_label is CanvasItem and not (training_timer_label as CanvasItem).visible, "training scene hides timer label when round timer is disabled")
		_assert_true(training_timer_chip is CanvasItem and not (training_timer_chip as CanvasItem).visible, "training scene hides timer chip when round timer is disabled")
	if is_instance_valid(training_node):
		training_node.queue_free()
	await process_frame

	var main_packed := load("res://scenes/Main.tscn")
	_assert_true(main_packed is PackedScene, "main scene loads for timer visibility test")
	if main_packed is not PackedScene:
		return
	var main_node := (main_packed as PackedScene).instantiate()
	get_root().add_child(main_node)
	await process_frame
	await process_frame
	var main_hud := main_node.get_node_or_null("Hud")
	_assert_true(main_hud != null, "main timer visibility test resolves hud")
	if main_hud != null:
		var main_timer_label := main_hud.get_node_or_null("TimerLabel")
		_assert_true(main_timer_label is CanvasItem and (main_timer_label as CanvasItem).visible, "main scene keeps timer label visible when stock timer is enabled")
	if is_instance_valid(main_node):
		main_node.queue_free()
	await process_frame

func _test_training_quick_start_hint_renders() -> void:
	var previous_locale := TranslationServer.get_locale()
	var previous_preset := GameSettingsStore.get_control_preset()
	GameSettingsStore.apply_control_preset(GameSettingsStore.CONTROL_PRESET_MODERN)
	var training_packed := load("res://scenes/Training.tscn")
	_assert_true(training_packed is PackedScene, "training scene loads for quick-start hint test")
	if training_packed is not PackedScene:
		return
	var training_node := (training_packed as PackedScene).instantiate()
	get_root().add_child(training_node)
	await process_frame
	await process_frame
	var training_hud := training_node.get_node_or_null("Hud")
	_assert_true(training_hud != null, "training quick-start hint test resolves hud")
	if training_hud != null:
		var hint_label := training_hud.get_node_or_null("TrainingPanel/TrainingQuickHintLabel")
		_assert_true(hint_label is Label, "training panel exposes quick-start hint label")
		if hint_label is Label:
			TranslationServer.set_locale("en")
			await process_frame
			var en_hint := (hint_label as Label).text.strip_edges()
			TranslationServer.set_locale("zh")
			await process_frame
			var zh_hint := (hint_label as Label).text.strip_edges()
			_assert_true(en_hint != "" and en_hint != "HUD_TRAINING_QUICK_HINT", "quick-start hint renders English localized text")
			_assert_true(zh_hint != "" and zh_hint != "HUD_TRAINING_QUICK_HINT", "quick-start hint renders Chinese localized text")
			_assert_true(en_hint != zh_hint, "quick-start hint changes with locale switch")
			_assert_true(en_hint.find("U Throw") != -1, "quick-start hint surfaces the throw input")
			_assert_true(en_hint.find("Dodge:") != -1, "quick-start hint surfaces dodge input alongside throw")
	if is_instance_valid(training_node):
		training_node.queue_free()
	await process_frame
	if previous_preset != "":
		GameSettingsStore.apply_control_preset(previous_preset)
	TranslationServer.set_locale(previous_locale)
	await process_frame

func _test_onboarding_settings_and_guided_start_surface() -> void:
	var previous_settings := GameSettingsStore.get_onboarding_settings()
	var previous_completed := bool(previous_settings.get("completed", false))
	var previous_hints_enabled := bool(previous_settings.get("hints_enabled", true))
	GameSettingsStore.set_onboarding_completed(false)
	GameSettingsStore.set_onboarding_hints_enabled(true)
	var latest_settings := GameSettingsStore.get_onboarding_settings()
	_assert_true(
		not bool(latest_settings.get("completed", true)) and bool(latest_settings.get("hints_enabled", false)),
		"onboarding settings can persist completion and hint toggles"
	)

	var menu_packed := load("res://scenes/Menu.tscn")
	_assert_true(menu_packed is PackedScene, "menu scene loads for guided-start surface test")
	if menu_packed is PackedScene:
		var menu_node := (menu_packed as PackedScene).instantiate()
		get_root().add_child(menu_node)
		await process_frame
		await process_frame
		var guided_button := menu_node.get_node_or_null("CenterPanel/GuidedStartButton")
		_assert_true(guided_button is Button, "menu exposes guided onboarding start button")
		if guided_button is Button:
			_assert_true(
				(guided_button as Button).text.strip_edges() != "",
				"guided onboarding start button renders readable text"
			)
		if is_instance_valid(menu_node):
			menu_node.queue_free()
		await process_frame

	SessionStateStore.set_value(SessionKeysStore.MATCH_MODE, "training")
	SessionStateStore.set_value(SessionKeysStore.ONBOARDING_FORCE_REPLAY, true)
	SessionStateStore.set_value(SessionKeysStore.ONBOARDING_ENTRY_POINT, "guided_start")
	var training_packed := load("res://scenes/Training.tscn")
	_assert_true(training_packed is PackedScene, "training scene loads for forced onboarding replay test")
	if training_packed is PackedScene:
		var training_node := (training_packed as PackedScene).instantiate()
		get_root().add_child(training_node)
		await process_frame
		await process_frame
		var onboarding_panel := training_node.get_node_or_null("Hud/OnboardingPanel")
		_assert_true(onboarding_panel is CanvasItem, "training HUD exposes onboarding panel")
		if onboarding_panel is CanvasItem:
			_assert_true((onboarding_panel as CanvasItem).visible, "forced onboarding replay shows onboarding panel on match start")
		var step_label := training_node.get_node_or_null("Hud/OnboardingPanel/StepLabel")
		_assert_true(step_label is Label, "onboarding panel exposes step label")
		if step_label is Label:
			_assert_true((step_label as Label).text.strip_edges() != "", "onboarding panel renders active step text")
		if is_instance_valid(training_node):
			training_node.queue_free()
		await process_frame

	GameSettingsStore.set_onboarding_completed(previous_completed)
	GameSettingsStore.set_onboarding_hints_enabled(previous_hints_enabled)
	SessionStateStore.clear_keys(
		PackedStringArray([
			SessionKeysStore.MATCH_MODE,
			SessionKeysStore.ONBOARDING_FORCE_REPLAY,
			SessionKeysStore.ONBOARDING_ENTRY_POINT
		])
	)

func _test_story_mode_skips_first_run_onboarding_overlay() -> void:
	var previous_settings := GameSettingsStore.get_onboarding_settings()
	var previous_completed := bool(previous_settings.get("completed", false))
	var previous_hints_enabled := bool(previous_settings.get("hints_enabled", true))
	GameSettingsStore.set_onboarding_completed(false)
	GameSettingsStore.set_onboarding_hints_enabled(true)
	SessionStateStore.set_value(SessionKeysStore.MATCH_MODE, "story")
	SessionStateStore.set_value(SessionKeysStore.ONBOARDING_ENTRY_POINT, "story")
	var story_packed := load("res://scenes/Story.tscn")
	_assert_true(story_packed is PackedScene, "story scene loads for first-run onboarding gate test")
	if story_packed is PackedScene:
		var story_node := (story_packed as PackedScene).instantiate()
		get_root().add_child(story_node)
		await process_frame
		await process_frame
		var onboarding_panel := story_node.get_node_or_null("Hud/OnboardingPanel")
		_assert_true(onboarding_panel is CanvasItem, "story onboarding gate test resolves onboarding panel")
		if onboarding_panel is CanvasItem:
			_assert_true(not (onboarding_panel as CanvasItem).visible, "story mode skips quick onboarding overlay on first run")
		if is_instance_valid(story_node):
			story_node.queue_free()
		await process_frame
	GameSettingsStore.set_onboarding_completed(previous_completed)
	GameSettingsStore.set_onboarding_hints_enabled(previous_hints_enabled)
	SessionStateStore.clear_keys(PackedStringArray([
		SessionKeysStore.MATCH_MODE,
		SessionKeysStore.ONBOARDING_ENTRY_POINT
	]))

func _test_onboarding_progress_tracks_actual_player_state() -> void:
	var previous_preset := GameSettingsStore.get_control_preset()
	var previous_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	GameSettingsStore.apply_control_preset(GameSettingsStore.CONTROL_PRESET_CLASSIC)

	var training_packed := load("res://scenes/Training.tscn")
	_assert_true(training_packed is PackedScene, "training scene loads for onboarding runtime state test")
	if training_packed is PackedScene:
		var training_node := (training_packed as PackedScene).instantiate()
		get_root().add_child(training_node)
		await process_frame
		await process_frame
		var player_1 := training_node.get_node_or_null("Player1")
		var player_2 := training_node.get_node_or_null("Player2")
		var step_label := training_node.get_node_or_null("Hud/OnboardingPanel/StepLabel")
		var status_label := training_node.get_node_or_null("Hud/OnboardingPanel/StatusLabel")
		_assert_true(player_1 != null, "onboarding runtime state test resolves player1")
		_assert_true(player_2 != null, "onboarding runtime state test resolves player2")
		_assert_true(step_label is Label, "onboarding runtime state test resolves step label")
		_assert_true(status_label is Label, "onboarding runtime state test resolves status label")
		if player_1 != null and player_2 != null and step_label is Label and status_label is Label:
			training_node.call("_start_onboarding_sequence")
			training_node.set("onboarding_step_index", 2)
			training_node.call("_prepare_onboarding_lesson", training_node.call("_resolve_onboarding_step", 2))
			await process_frame
			_assert_true(
				(step_label as Label).text.findn("back") != -1,
				"classic onboarding guard copy explains back-to-block"
			)
			var guard_distance := absf(player_1.global_position.x - player_2.global_position.x)
			var strike_contact_distance := _resolve_test_attack_contact_distance(player_2, player_1, "heavy")
			_assert_true(
				guard_distance < strike_contact_distance,
				"guard onboarding respawns fighters inside dummy heavy range"
			)
			_assert_true(
				(strike_contact_distance - guard_distance) >= 16.0,
				"guard onboarding keeps enough inside-range buffer for the dummy heavy to stay threatening"
			)
			var guard_runtime_value: Variant = training_node.get("onboarding_lesson_runtime")
			if typeof(guard_runtime_value) == TYPE_DICTIONARY:
				_assert_true(
					float((guard_runtime_value as Dictionary).get("attack_delay_seconds", 0.0)) <= 0.18,
					"guard onboarding starts the dummy heavy quickly enough for classic retreat to stay in range"
				)
			_assert_true(
				(status_label as Label).text.findn("Guard") != -1 or (status_label as Label).text.findn("strikes") != -1,
				"onboarding status copy explains the guard lesson goal"
			)
			TranslationServer.set_locale("zh")
			training_node.call("_on_locale_changed", "zh")
			await process_frame
			_assert_true(
				(status_label as Label).text.findn("防御") != -1 or (status_label as Label).text.findn("打击") != -1,
				"onboarding status copy refreshes when locale changes mid-lesson"
			)
			TranslationServer.set_locale("en")
			training_node.call("_on_locale_changed", "en")
			await process_frame
			_assert_true(not _action_has_any_keyboard_key("block"), "classic preset still removes keyboard block action during onboarding")

			player_1.set("is_blocking", true)
			training_node.call("_update_onboarding_progress", 0.05)
			_assert_true(
				int(training_node.get("onboarding_step_index")) == 2,
				"guard onboarding no longer advances from holding block alone"
			)

			player_1.set("is_blocking", false)
			training_node.call("_on_hit_landed", player_2, player_1, "heavy", false, 1)
			training_node.call("_update_onboarding_progress", 0.05)
			_assert_true(
				(status_label as Label).text.findn("clipped") != -1,
				"guard onboarding surfaces fail feedback when the dummy strike lands"
			)
			TranslationServer.set_locale("zh")
			training_node.call("_on_locale_changed", "zh")
			await process_frame
			_assert_true(
				(status_label as Label).text.findn("被打中") != -1 or (status_label as Label).text.findn("攻击落下") != -1,
				"onboarding feedback copy refreshes when locale changes during lesson feedback"
			)
			TranslationServer.set_locale("en")
			training_node.call("_on_locale_changed", "en")
			await process_frame
			training_node.call("_update_onboarding_progress", 1.0)
			_assert_true(
				int(training_node.get("onboarding_step_index")) == 2,
				"guard onboarding retries the same lesson after a failed rep"
			)

			training_node.call("_on_block_landed", player_2, player_1, "heavy")
			training_node.call("_update_onboarding_progress", 0.05)
			training_node.call("_update_onboarding_progress", 1.0)
			_assert_true(
				int(training_node.get("onboarding_step_index")) == 3,
				"guard onboarding advances only after the dummy strike is actually blocked"
			)

			await process_frame
			_assert_true(
				(step_label as Label).text.findn("throw") != -1,
				"onboarding throw lesson now follows the defense lesson"
			)
			var throw_distance := absf(player_1.global_position.x - player_2.global_position.x)
			var throw_contact_distance := _resolve_test_attack_contact_distance(player_1, player_2, "throw")
			_assert_true(
				throw_distance < throw_contact_distance,
				"throw onboarding respawns fighters inside throw range"
			)
			_assert_true(
				(throw_contact_distance - throw_distance) >= 8.0,
				"throw onboarding keeps enough inside-range buffer for a clean guard-break lesson"
			)

			player_1.set("attack_state", "throw")
			training_node.call("_update_onboarding_progress", 0.05)
			_assert_true(
				int(training_node.get("onboarding_step_index")) == 3,
				"throw onboarding no longer advances from input state alone"
			)

			player_1.set("attack_state", "")
			training_node.call("_on_hit_landed", player_1, player_2, "throw", false, 1)
			training_node.call("_update_onboarding_progress", 0.05)
			training_node.call("_update_onboarding_progress", 1.0)
			_assert_true(
				int(training_node.get("onboarding_step_index")) == 4,
				"throw onboarding advances only after a real throw lands on guard"
			)

			await process_frame
			_assert_true(
				(step_label as Label).text.findn("dash") != -1,
				"classic onboarding dodge copy explains back-plus-dash"
			)
			var dodge_distance := absf(player_1.global_position.x - player_2.global_position.x)
			_assert_true(
				dodge_distance < strike_contact_distance,
				"dodge onboarding respawns fighters inside dummy heavy range"
			)
			var dodge_runtime_value: Variant = training_node.get("onboarding_lesson_runtime")
			if typeof(dodge_runtime_value) == TYPE_DICTIONARY:
				_assert_true(
					float((dodge_runtime_value as Dictionary).get("attack_delay_seconds", 0.0)) <= 0.18,
					"dodge onboarding starts the dummy heavy quickly enough for classic retreat to stay in range"
				)
				_assert_true(
					float((dodge_runtime_value as Dictionary).get("punish_window_duration", 0.0)) >= 0.70,
					"dodge onboarding keeps a readable punish window after the heavy whiffs"
				)

			player_1.set("dodge_state", "roll")
			player_1.set("dodge_time", 0.12)
			training_node.call("_update_onboarding_progress", 0.05)
			_assert_true(
				int(training_node.get("onboarding_step_index")) == 4,
				"dodge onboarding no longer advances from dodge state alone"
			)

			if typeof(dodge_runtime_value) == TYPE_DICTIONARY:
				var dodge_runtime := (dodge_runtime_value as Dictionary).duplicate(true)
				dodge_runtime["dummy_attack_started"] = true
				training_node.set("onboarding_lesson_runtime", dodge_runtime)
			training_node.call("_on_hit_landed", player_1, player_2, "light", false, 1)
			player_2.set("attack_state", "heavy")
			player_2.set("attack_phase", "active")
			training_node.call("_update_onboarding_progress", 0.05)
			player_2.set("attack_phase", "recovery")
			training_node.call("_update_onboarding_progress", 0.05)
			_assert_true(
				int(training_node.get("onboarding_step_index")) == 4,
				"dodge onboarding ignores hits that happened before the punish opening"
			)
			training_node.call("_on_hit_landed", player_1, player_2, "light", false, 1)
			training_node.call("_update_onboarding_progress", 0.05)
			training_node.call("_update_onboarding_progress", 1.0)
			_assert_true(
				int(training_node.get("onboarding_step_index")) == 5,
				"dodge onboarding requires the dodge into punish sequence"
			)

			player_1.set("attack_state", "special")
			training_node.call("_update_onboarding_progress", 0.05)
			_assert_true(
				int(training_node.get("onboarding_step_index")) == 5,
				"special onboarding no longer advances from special input alone"
			)

			player_1.set("attack_state", "")
			var special_runtime_value: Variant = training_node.get("onboarding_lesson_runtime")
			if typeof(special_runtime_value) == TYPE_DICTIONARY:
				var special_runtime := (special_runtime_value as Dictionary).duplicate(true)
				_assert_true(
					float(special_runtime.get("punish_window_duration", 0.0)) >= 0.84,
					"special onboarding keeps a longer punish window for the cash-out lesson"
				)
				special_runtime["dummy_attack_started"] = true
				training_node.set("onboarding_lesson_runtime", special_runtime)
			var special_distance := absf(player_1.global_position.x - player_2.global_position.x)
			_assert_true(
				special_distance < strike_contact_distance,
				"special onboarding respawns fighters inside dummy heavy range"
			)
			training_node.call("_on_hit_landed", player_1, player_2, "special", false, 1)
			player_2.set("attack_state", "heavy")
			player_2.set("attack_phase", "recovery")
			training_node.call("_update_onboarding_progress", 0.05)
			_assert_true(
				not bool(training_node.get("onboarding_completed")),
				"special onboarding ignores special hits that happened before the punish opening"
			)
			training_node.call("_on_hit_landed", player_1, player_2, "special", false, 1)
			training_node.call("_update_onboarding_progress", 0.05)
			training_node.call("_update_onboarding_progress", 1.0)
			_assert_true(
				bool(training_node.get("onboarding_completed")),
				"special onboarding completes after a real opening is punished with a special"
			)
			_assert_true(
				not bool(training_node.get("onboarding_active")),
				"onboarding deactivates after the situational lesson sequence completes"
			)
		if is_instance_valid(training_node):
			training_node.queue_free()
		await process_frame

	GameSettingsStore.apply_control_preset(previous_preset)
	TranslationServer.set_locale(previous_locale)
	await process_frame

func _test_onboarding_suspends_active_training_drills() -> void:
	var previous_preset := GameSettingsStore.get_control_preset()
	var previous_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	GameSettingsStore.apply_control_preset(GameSettingsStore.CONTROL_PRESET_CLASSIC)

	var training_packed := load("res://scenes/Training.tscn")
	_assert_true(training_packed is PackedScene, "training scene loads for onboarding drill-suspension test")
	if training_packed is PackedScene:
		var training_node := (training_packed as PackedScene).instantiate()
		get_root().add_child(training_node)
		await process_frame
		await process_frame
		var player_1 := training_node.get_node_or_null("Player1") as CharacterBody2D
		var player_2 := training_node.get_node_or_null("Player2") as CharacterBody2D
		var hud := training_node.get_node_or_null("Hud")
		_assert_true(player_1 != null, "onboarding drill-suspension test resolves player1")
		_assert_true(player_2 != null, "onboarding drill-suspension test resolves player2")
		_assert_true(hud != null, "onboarding drill-suspension test resolves hud")
		if player_1 != null and player_2 != null and hud != null:
			training_node.call("_on_hud_training_options_changed", {
				"enabled": true,
				"dummy_mode": "stand",
				"show_detail": false,
				"ruleset_profile": "platform",
				"drill_id": "di_survival",
				"throw_tech_assist_mode": "throw_only"
			})
			await process_frame
			training_node.set("training_drill_runtime", {
				"drill_id": "di_survival",
				"elapsed_seconds": 0.41,
				"launch_attempted": true,
				"launch_triggered": true,
				"launch_delay_seconds": 0.24,
				"success_armed": true
			})
			hud.call("set_training_data", {
				"event_type": "hit",
				"attack_kind": "heavy",
				"advantage_frames": 6,
				"damage_total": 12,
				"combo_damage": 12,
				"hp_before": 100,
				"hp_after": 88
			})
			hud.call("add_training_log_entry", {
				"event_type": "hit",
				"attack_kind": "heavy",
				"advantage_frames": 6,
				"damage_total": 12,
				"combo_damage": 12,
				"hp_before": 100,
				"hp_after": 88
			})
			training_node.call("_start_onboarding_sequence")
			training_node.set("onboarding_step_index", 2)
			training_node.call("_prepare_onboarding_lesson", training_node.call("_resolve_onboarding_step", 2))
			await process_frame
			var runtime_after_start := training_node.get("training_drill_runtime") as Dictionary
			var cached_training_info := hud.get("cached_training_info") as Dictionary
			var training_log_entries := hud.get("training_log_entries") as Array
			_assert_true(runtime_after_start.is_empty(), "starting onboarding clears stale Air & Edge drill runtime")
			_assert_true(cached_training_info.is_empty(), "starting onboarding clears stale training HUD payloads")
			_assert_true(training_log_entries.is_empty(), "starting onboarding clears stale training log entries")
			player_2.set("last_training_info", {
				"event_type": "hit",
				"attack_kind": "heavy",
				"advantage_frames": 6,
				"damage_total": 12,
				"combo_damage": 12,
				"hp_before": 100,
				"hp_after": 88
			})
			var suppressed_info_value: Variant = training_node.call("_push_training_info", player_2)
			var suppressed_info := suppressed_info_value as Dictionary if typeof(suppressed_info_value) == TYPE_DICTIONARY else {}
			_assert_true(suppressed_info.is_empty(), "onboarding suppresses training HUD writes during active lessons")
			var guard_p1_position: Vector2 = player_1.global_position
			var guard_p2_position: Vector2 = player_2.global_position
			training_node.call("_process", 0.25)
			var runtime_after_tick := training_node.get("training_drill_runtime") as Dictionary
			_assert_true(runtime_after_tick.is_empty(), "onboarding keeps non-core drill runtime suspended across process ticks")
			_assert_true(
				player_1.global_position.distance_to(guard_p1_position) < 0.01 and player_2.global_position.distance_to(guard_p2_position) < 0.01,
				"onboarding lesson spacing is not overridden by suspended Air & Edge drill respawns"
			)
		if is_instance_valid(training_node):
			training_node.queue_free()
		await process_frame

	GameSettingsStore.apply_control_preset(previous_preset)
	TranslationServer.set_locale(previous_locale)
	await process_frame

func _test_control_preset_profiles() -> void:
	_replace_action_keyboard_keys("jump", [KEY_Z])
	_replace_action_keyboard_keys("block", [KEY_X])
	var settings_path := ProjectSettings.globalize_path(GameSettingsStore.SETTINGS_PATH)
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(settings_path)
	if Engine.has_meta(GameSettingsStore.ENGINE_META_KEY):
		Engine.remove_meta(GameSettingsStore.ENGINE_META_KEY)
	var menu_packed := load("res://scenes/Menu.tscn")
	_assert_true(menu_packed is PackedScene, "menu scene loads for first-launch control selection test")
	if menu_packed is PackedScene:
		var menu_node := (menu_packed as PackedScene).instantiate()
		get_root().add_child(menu_node)
		await process_frame
		await process_frame
		_assert_true(_action_has_keyboard_key("jump", KEY_Z), "first-launch flow does not auto-apply modern jump mapping")
		_assert_true(_action_has_keyboard_key("block", KEY_X), "first-launch flow does not auto-apply modern block mapping")
		_assert_true(
			str(menu_node.get("current_control_preset")) == GameSettingsStore.CONTROL_PRESET_MODERN,
			"first-launch flow recommends modern controls by default"
		)
		if is_instance_valid(menu_node):
			menu_node.queue_free()
		await process_frame

	GameSettingsStore.apply_control_preset(GameSettingsStore.CONTROL_PRESET_MODERN)
	_assert_true(_action_has_keyboard_key("jump", KEY_SPACE), "modern preset keeps jump on Space")
	_assert_true(_action_has_keyboard_key("block", KEY_H), "modern preset keeps dedicated block key")

	GameSettingsStore.apply_control_preset(GameSettingsStore.CONTROL_PRESET_CLASSIC)
	_assert_true(_action_has_keyboard_key("jump", KEY_W), "classic preset maps jump to W")
	_assert_true(_action_has_keyboard_key("jump", KEY_UP), "classic preset maps jump to Up")
	_assert_true(not _action_has_any_keyboard_key("block"), "classic preset removes keyboard block key")

	GameSettingsStore.set_control_preset(GameSettingsStore.CONTROL_PRESET_CLASSIC)
	_assert_true(GameSettingsStore.get_control_preset() == GameSettingsStore.CONTROL_PRESET_CLASSIC, "control preset persists to user settings")
	GameSettingsStore.set_control_preset(GameSettingsStore.CONTROL_PRESET_MODERN)
	_assert_true(GameSettingsStore.get_control_preset() == GameSettingsStore.CONTROL_PRESET_MODERN, "control preset can switch back to modern")

func _test_menu_focus_path_and_summary_cards() -> void:
	var previous_settings := GameSettingsStore.get_onboarding_settings()
	var previous_completed := bool(previous_settings.get("completed", false))
	var previous_hints_enabled := bool(previous_settings.get("hints_enabled", true))
	var previous_preset := GameSettingsStore.get_control_preset()
	var previous_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	GameSettingsStore.set_control_preset(GameSettingsStore.CONTROL_PRESET_MODERN)
	GameSettingsStore.set_onboarding_completed(false)
	GameSettingsStore.set_onboarding_hints_enabled(true)

	var menu_packed := load("res://scenes/Menu.tscn")
	_assert_true(menu_packed is PackedScene, "menu scene loads for focused path summary test")
	if menu_packed is PackedScene:
		var menu_node := (menu_packed as PackedScene).instantiate()
		get_root().add_child(menu_node)
		await process_frame
		await process_frame
		var advanced_button := menu_node.get_node_or_null("AdvancedToggleButton")
		var quick_start_label := menu_node.get_node_or_null("CenterPanel/QuickStartLabel")
		var mode_step_label := menu_node.get_node_or_null("CenterPanel/ModeStepLabel")
		var guided_button := menu_node.get_node_or_null("CenterPanel/GuidedStartButton")
		var guided_hint_label := menu_node.get_node_or_null("CenterPanel/GuidedHintLabel")
		var p1_summary := menu_node.get_node_or_null("P1SummaryPanel/BodyLabel")
		var p2_summary := menu_node.get_node_or_null("P2SummaryPanel/BodyLabel")
		var route_preview_mode := menu_node.get_node_or_null("P2SummaryPanel/RoutePreviewModeLabel")
		var route_preview_footer := menu_node.get_node_or_null("P2SummaryPanel/RoutePreviewFooterLabel")
		var p2_option := menu_node.get_node_or_null("CenterPanel/P2CharacterOption")
		var control_button := menu_node.get_node_or_null("CenterPanel/ControlStyleButton")
		_assert_true(
			advanced_button is Button and quick_start_label is Label and mode_step_label is Label and guided_button is Button and guided_hint_label is Label and p1_summary is Label and p2_summary is Label and route_preview_mode is Label and route_preview_footer is Label,
			"focused path summary test resolves helper labels, guided CTA, summary cards, and route preview labels"
		)
		if quick_start_label is CanvasItem:
			_assert_true((quick_start_label as CanvasItem).visible, "focused menu path surfaces recommended first-run helper copy")
		if mode_step_label is CanvasItem:
			_assert_true((mode_step_label as CanvasItem).visible, "focused menu path surfaces explicit mode step copy")
		if guided_button is Button:
			_assert_true((guided_button as Button).text.find("Recommended") != -1, "focused menu path marks guided start as recommended before onboarding is completed")
		if guided_hint_label is Label:
			_assert_true((guided_hint_label as Label).text.find("Step 1") != -1, "focused menu path adds a fixed helper line under guided start")
		if p1_summary is Label:
			var p1_text := (p1_summary as Label).text
			_assert_true(p1_text.find("Core Loop") != -1, "p1 summary card surfaces the compact gameplan line")
			_assert_true(p1_text.find("Budget:") != -1, "p1 summary card surfaces budget state")
		if p2_summary is Label:
			_assert_true((p2_summary as Label).text.find("Replays move") != -1, "collapsed menu swaps the right summary body into a guided mode preview")
		if route_preview_mode is Label:
			_assert_true((route_preview_mode as Label).text.find("Guided") != -1, "collapsed menu defaults the right preview card to guided start")
		if route_preview_footer is Label:
			_assert_true((route_preview_footer as Label).text.find("Training") != -1, "collapsed menu preview explains where the selected route goes next")
		menu_node.call("_set_route_preview", "story")
		await process_frame
		if route_preview_mode is Label:
			_assert_true((route_preview_mode as Label).text.find("Story") != -1, "mode preview follows route hover and focus state")
		if p2_option is CanvasItem:
			_assert_true(not (p2_option as CanvasItem).visible, "focused menu path hides opponent picker until advanced setup is expanded")
		if control_button is CanvasItem:
			_assert_true(not (control_button as CanvasItem).visible, "focused menu path hides system settings until advanced setup is expanded")
		menu_node.call("_on_advanced_toggle_pressed")
		await process_frame
		if quick_start_label is CanvasItem:
			_assert_true(not (quick_start_label as CanvasItem).visible, "advanced setup hides first-run helper copy")
		if mode_step_label is CanvasItem:
			_assert_true(not (mode_step_label as CanvasItem).visible, "advanced setup hides simplified mode step copy")
		if guided_hint_label is CanvasItem:
			_assert_true(not (guided_hint_label as CanvasItem).visible, "advanced setup hides the guided replay helper line")
		if route_preview_mode is CanvasItem:
			_assert_true(not (route_preview_mode as CanvasItem).visible, "advanced setup hides the route preview headline so the rival preview can return")
		if route_preview_footer is CanvasItem:
			_assert_true(not (route_preview_footer as CanvasItem).visible, "advanced setup hides the route preview footer so the rival preview can return")
		if p2_option is CanvasItem:
			_assert_true((p2_option as CanvasItem).visible, "advanced toggle reveals opponent setup controls")
		if control_button is CanvasItem:
			_assert_true((control_button as CanvasItem).visible, "advanced toggle reveals system settings controls")
		if p2_summary is Label:
			var p2_text := (p2_summary as Label).text
			_assert_true(p2_text.find("Budget:") != -1, "advanced setup restores opponent summary details on the right card")
			_assert_true(p2_text.find("Story auto-rivals") != -1, "advanced setup keeps the story override note visible in rival preview")
		if is_instance_valid(menu_node):
			menu_node.queue_free()
		await process_frame

	GameSettingsStore.set_onboarding_completed(previous_completed)
	GameSettingsStore.set_onboarding_hints_enabled(previous_hints_enabled)
	if previous_preset != "":
		GameSettingsStore.set_control_preset(previous_preset)
	TranslationServer.set_locale(previous_locale)
	await process_frame

func _test_video_settings_profiles() -> void:
	var original_settings := GameSettingsStore.get_video_settings()
	var original_mode := GameSettingsStore.normalize_window_mode(str(original_settings.get("window_mode", GameSettingsStore.WINDOW_MODE_WINDOWED)))
	var original_resolution := GameSettingsStore.DEFAULT_RESOLUTION
	var original_resolution_value: Variant = original_settings.get("resolution", GameSettingsStore.DEFAULT_RESOLUTION)
	if original_resolution_value is Vector2i:
		original_resolution = GameSettingsStore.normalize_resolution(original_resolution_value as Vector2i)

	GameSettingsStore.set_video_settings(GameSettingsStore.WINDOW_MODE_WINDOWED, Vector2i(1600, 900))
	var updated_windowed := GameSettingsStore.get_video_settings()
	_assert_true(
		str(updated_windowed.get("window_mode", "")) == GameSettingsStore.WINDOW_MODE_WINDOWED,
		"video settings persist selected windowed mode"
	)
	var windowed_resolution_value: Variant = updated_windowed.get("resolution", Vector2i.ZERO)
	_assert_true(
		windowed_resolution_value is Vector2i and (windowed_resolution_value as Vector2i) == Vector2i(1600, 900),
		"video settings persist selected windowed resolution"
	)

	GameSettingsStore.set_video_settings(GameSettingsStore.WINDOW_MODE_FULLSCREEN, Vector2i(1920, 1080))
	var updated_fullscreen := GameSettingsStore.get_video_settings()
	_assert_true(
		str(updated_fullscreen.get("window_mode", "")) == GameSettingsStore.WINDOW_MODE_FULLSCREEN,
		"video settings persist selected fullscreen mode"
	)
	var fullscreen_resolution_value: Variant = updated_fullscreen.get("resolution", Vector2i.ZERO)
	_assert_true(
		fullscreen_resolution_value is Vector2i and (fullscreen_resolution_value as Vector2i) == Vector2i(1920, 1080),
		"video settings keep preferred resolution while fullscreen"
	)

	GameSettingsStore.set_video_settings(original_mode, original_resolution)

func _test_loadout_system_foundation() -> void:
	var character_id := "sam_altmyn"
	var pool := LoadoutCatalogStore.get_character_pool(character_id)
	var skills := pool.get("skills", []) as Array
	var items := pool.get("items", []) as Array
	var passives := pool.get("passives", []) as Array
	var presets := pool.get("presets", []) as Array
	_assert_true(not skills.is_empty(), "loadout foundation exposes skill pool entries")
	_assert_true(not items.is_empty(), "loadout foundation exposes item pool entries")
	_assert_true(not passives.is_empty(), "loadout foundation exposes passive pool entries")
	_assert_true(not presets.is_empty(), "loadout foundation exposes preset options")

	var default_loadout := LoadoutCatalogStore.get_default_loadout(character_id)
	var default_validation := LoadoutValidatorStore.validate_loadout(character_id, default_loadout)
	_assert_true(bool(default_validation.get("is_valid", false)), "default loadout passes validator gate")
	_assert_true(
		int(default_validation.get("total_cost", 0)) <= int(default_validation.get("budget_cap", 0)),
		"default loadout stays within budget cap"
	)

	var mismatched_owner_loadout := LoadoutCatalogStore.get_default_loadout("mark_zuck")
	var owner_mismatch_validation := LoadoutValidatorStore.validate_loadout(character_id, mismatched_owner_loadout)
	_assert_true(not bool(owner_mismatch_validation.get("is_valid", true)), "validator rejects owner-mismatched loadout")

	var overflow_loadout := default_loadout.duplicate(true)
	overflow_loadout["ultimate"] = "%s_ultimate_overclock" % character_id
	overflow_loadout["item"] = "%s_item_hype_loop" % character_id
	overflow_loadout["passive"] = "%s_passive_pressure_stack" % character_id
	var overflow_validation := LoadoutValidatorStore.validate_loadout(character_id, overflow_loadout)
	_assert_true(not bool(overflow_validation.get("is_valid", true)), "validator rejects budget-overflow loadout")

	var tag_overflow_loadout := default_loadout.duplicate(true)
	tag_overflow_loadout["signature_b"] = "%s_signature_b_mobility" % character_id
	tag_overflow_loadout["item"] = "%s_item_hype_loop" % character_id
	var tag_overflow_validation := LoadoutValidatorStore.validate_loadout(character_id, tag_overflow_loadout)
	_assert_true(not bool(tag_overflow_validation.get("is_valid", true)), "validator rejects tag-limit overflow loadout")

	var resolved := LoadoutResolverStore.resolve_character_loadout(character_id, mismatched_owner_loadout)
	var resolved_validation := resolved.get("validation", {}) as Dictionary
	_assert_true(bool(resolved.get("used_fallback", false)), "resolver falls back to default for invalid loadout")
	_assert_true(bool(resolved_validation.get("is_valid", false)), "resolver fallback result is validator-clean")
	var skill_by_id := pool.get("skill_by_id", {}) as Dictionary
	var signature_a_core := skill_by_id.get("%s_signature_a_core" % character_id, {}) as Dictionary
	_assert_true(
		str(signature_a_core.get("display_name_fallback", "")).find("GPT Burst") != -1,
		"loadout skills inherit character-specific signature names instead of generic slot labels"
	)
	_assert_true(
		str(signature_a_core.get("generated_role", "")) == str(GeneratedSkillProfilesStore.get_profile(character_id).get("signature_a", {}).get("role", "")),
		"loadout skills carry generated role metadata from normalized signature profiles"
	)
	var ultimate_core := skill_by_id.get("%s_ultimate_core" % character_id, {}) as Dictionary
	_assert_true(
		str(ultimate_core.get("display_name_fallback", "")).find("(Install)") != -1,
		"install-style ultimate loadout skills surface role-aware variant labels"
	)

func _test_loadout_session_flow_runtime_apply() -> void:
	var menu_packed := load("res://scenes/Menu.tscn")
	_assert_true(menu_packed is PackedScene, "menu scene loads for loadout session flow test")
	if menu_packed is not PackedScene:
		return
	var menu_node := (menu_packed as PackedScene).instantiate()
	get_root().add_child(menu_node)
	await process_frame
	await process_frame

	var p1_option := menu_node.get_node_or_null("CenterPanel/P1LoadoutOption")
	var p2_option := menu_node.get_node_or_null("CenterPanel/P2LoadoutOption")
	_assert_true(p1_option is OptionButton and p2_option is OptionButton, "menu exposes loadout preset selectors for both players")
	if p1_option is OptionButton and (p1_option as OptionButton).item_count > 1:
		(p1_option as OptionButton).select(1)
		menu_node.call("_on_p1_loadout_option_selected", 1)
	if p2_option is OptionButton and (p2_option as OptionButton).item_count > 1:
		(p2_option as OptionButton).select(1)
		menu_node.call("_on_p2_loadout_option_selected", 1)
	menu_node.call("_store_character_selection", "vs")
	var p1_loadout_value: Variant = SessionStateStore.get_value(SessionKeysStore.PLAYER_1_LOADOUT, {})
	var p2_loadout_value: Variant = SessionStateStore.get_value(SessionKeysStore.PLAYER_2_LOADOUT, {})
	_assert_true(typeof(p1_loadout_value) == TYPE_DICTIONARY and not (p1_loadout_value as Dictionary).is_empty(), "session flow stores p1 loadout payload")
	_assert_true(typeof(p2_loadout_value) == TYPE_DICTIONARY and not (p2_loadout_value as Dictionary).is_empty(), "session flow stores p2 loadout payload")
	if is_instance_valid(menu_node):
		menu_node.queue_free()
	await process_frame

	var main_packed := load("res://scenes/Main.tscn")
	_assert_true(main_packed is PackedScene, "main scene loads for runtime loadout apply test")
	if main_packed is not PackedScene:
		SessionStateStore.clear_keys(PackedStringArray([
			SessionKeysStore.MATCH_MODE,
			SessionKeysStore.PLAYER_1_LOADOUT,
			SessionKeysStore.PLAYER_2_LOADOUT
		]))
		return
	var match_node := (main_packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var player_1 := match_node.get_node_or_null("Player1")
	_assert_true(player_1 != null, "runtime loadout apply test resolves player1")
	if player_1 != null and player_1.has_method("get_loadout_runtime_snapshot"):
		var snapshot_value: Variant = player_1.call("get_loadout_runtime_snapshot")
		_assert_true(typeof(snapshot_value) == TYPE_DICTIONARY, "player exposes loadout runtime snapshot")
		if typeof(snapshot_value) == TYPE_DICTIONARY:
			var snapshot := snapshot_value as Dictionary
			var attack_overrides := snapshot.get("attack_overrides", {}) as Dictionary
			var item_runtime := snapshot.get("item_runtime", {}) as Dictionary
			_assert_true(not attack_overrides.is_empty(), "runtime loadout applies attack overrides to player")
			_assert_true(not item_runtime.is_empty(), "runtime loadout applies item runtime state to player")
	var selected_loadouts_value: Variant = match_node.get("selected_character_loadouts")
	_assert_true(typeof(selected_loadouts_value) == TYPE_DICTIONARY, "match exposes selected character loadouts")
	if typeof(selected_loadouts_value) == TYPE_DICTIONARY:
		var selected_loadouts := selected_loadouts_value as Dictionary
		var p1_loadout := selected_loadouts.get("p1", {}) as Dictionary
		_assert_true(not p1_loadout.is_empty(), "match stores resolved p1 loadout")
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame
	SessionStateStore.clear_keys(PackedStringArray([
		SessionKeysStore.MATCH_MODE,
		SessionKeysStore.PLAYER_1_ID,
		SessionKeysStore.PLAYER_2_ID,
		SessionKeysStore.PLAYER_1_TABLE_PATH,
		SessionKeysStore.PLAYER_2_TABLE_PATH,
		SessionKeysStore.PLAYER_1_NAME,
		SessionKeysStore.PLAYER_2_NAME,
		SessionKeysStore.PLAYER_1_LOADOUT,
		SessionKeysStore.PLAYER_2_LOADOUT,
		SessionKeysStore.STORY_ROUND_INDEX
	]))

func _test_menu_loadout_fallback_surface() -> void:
	var menu_packed := load("res://scenes/Menu.tscn")
	_assert_true(menu_packed is PackedScene, "menu scene loads for loadout fallback surface test")
	if menu_packed is not PackedScene:
		return
	var menu_node := (menu_packed as PackedScene).instantiate()
	get_root().add_child(menu_node)
	await process_frame
	await process_frame
	var p1_option := menu_node.get_node_or_null("CenterPanel/P1LoadoutOption")
	var p1_profile_label := menu_node.get_node_or_null("CenterPanel/P1ProfileLabel")
	var story_button := menu_node.get_node_or_null("CenterPanel/StoryButton")
	var p2_character_label := menu_node.get_node_or_null("CenterPanel/P2CharacterLabel")
	_assert_true(
		p1_option is OptionButton and p1_profile_label is Label and story_button is Button and p2_character_label is Label,
		"menu fallback surface test resolves key menu controls"
	)
	if story_button is Button:
		var story_text := str(menu_node.call("_resolve_menu_text", "MENU_STORY_AUTO_RIVAL_BUTTON", "Story (Auto Rival)"))
		_assert_true((story_button as Button).text == story_text, "story button surfaces automatic rival guidance in visible text")
	if p2_character_label is Label:
		var opponent_label_text := str(menu_node.call("_resolve_menu_text", "MENU_P2_CHARACTER_VS_ONLY", "Opponent (VS/Training)"))
		_assert_true((p2_character_label as Label).text == opponent_label_text, "menu surfaces opponent scope guidance without tooltip dependency")
	if p1_option is OptionButton and p1_profile_label is Label:
		var invalid_loadout := LoadoutCatalogStore.get_default_loadout("mark_zuck")
		menu_node.set("current_p1_loadout", invalid_loadout.duplicate(true))
		menu_node.call("_refresh_loadout_tooltip_for_player", "p1")
		menu_node.call("_refresh_character_profile_preview")
		var fallback_hint := str(menu_node.call(
			"_resolve_menu_text",
			"MENU_LOADOUT_FALLBACK_HINT",
			"Invalid loadout detected. Default preset applied."
		))
		var fallback_inline := str(menu_node.call("_resolve_menu_text", "MENU_LOADOUT_FALLBACK_INLINE", "Default Applied"))
		var cost_label := str(menu_node.call("_resolve_menu_text", "MENU_LOADOUT_INLINE_COST_LABEL", "Loadout"))
		_assert_true(
			(p1_option as OptionButton).tooltip_text.find(fallback_hint) != -1,
			"menu tooltip surfaces fallback warning when selected loadout is invalid"
		)
		_assert_true(
			(p1_profile_label as Label).text.find(cost_label) != -1,
			"menu profile row surfaces a clear loadout cost label"
		)
		_assert_true(
			(p1_profile_label as Label).text.find(fallback_inline) != -1,
			"menu profile row marks fallback-applied loadout with readable inline wording"
		)
	if is_instance_valid(menu_node):
		menu_node.queue_free()
	await process_frame

func _test_loadout_item_trigger_and_cooldown_runtime() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return
	var character_id := "sam_altmyn"
	var loadout := LoadoutCatalogStore.get_default_loadout(character_id)
	var resolved := LoadoutResolverStore.resolve_character_loadout(character_id, loadout)
	p1.call("apply_loadout_runtime", resolved)
	await process_frame
	var before_snapshot_value: Variant = p1.call("get_loadout_runtime_snapshot")
	_assert_true(typeof(before_snapshot_value) == TYPE_DICTIONARY, "loadout item trigger test can read runtime snapshot before events")
	if typeof(before_snapshot_value) != TYPE_DICTIONARY:
		host.queue_free()
		await process_frame
		return
	var before_snapshot := (before_snapshot_value as Dictionary).duplicate(true)
	var before_item := before_snapshot.get("item_runtime", {}) as Dictionary
	_assert_true(not before_item.is_empty(), "loadout item trigger test has runtime item payload")
	if before_item.is_empty():
		host.queue_free()
		await process_frame
		return
	var trigger_steps := int(ceil(float(before_item.get("trigger_value", 1.0))))
	for _index in range(maxi(1, trigger_steps)):
		p1.call("_notify_loadout_item_event", "hit_landed")
	var status_snapshot_value: Variant = p1.call("get_runtime_status_snapshot")
	_assert_true(typeof(status_snapshot_value) == TYPE_DICTIONARY, "loadout item trigger test can read HUD-facing status snapshot")
	if typeof(status_snapshot_value) == TYPE_DICTIONARY:
		var status_snapshot := status_snapshot_value as Dictionary
		_assert_true(str(status_snapshot.get("loadout_item_name", "")).strip_edges() != "", "HUD-facing status snapshot exposes item name")
		_assert_true(
			float(status_snapshot.get("loadout_item_trigger_value", 0.0)) >= 1.0,
			"HUD-facing status snapshot exposes item trigger threshold"
		)
	var after_snapshot_value: Variant = p1.call("get_loadout_runtime_snapshot")
	_assert_true(typeof(after_snapshot_value) == TYPE_DICTIONARY, "loadout item trigger test can read runtime snapshot after activation")
	if typeof(after_snapshot_value) == TYPE_DICTIONARY:
		var after_snapshot := (after_snapshot_value as Dictionary).duplicate(true)
		var after_item := after_snapshot.get("item_runtime", {}) as Dictionary
		_assert_true(
			int(after_item.get("activation_count", 0)) == int(before_item.get("activation_count", 0)) + 1,
			"loadout item trigger threshold increments activation counter"
		)
		_assert_true(float(after_item.get("cooldown_remaining", 0.0)) > 0.0, "loadout item activation starts cooldown timer")
		_assert_true(
			int(after_item.get("charges_remaining", 0)) == int(before_item.get("charges_remaining", 0)) - 1,
			"loadout item activation consumes one charge"
		)
		var locked_activation_count := int(after_item.get("activation_count", 0))
		for _index in range(maxi(2, trigger_steps * 2)):
			p1.call("_notify_loadout_item_event", "hit_landed")
		var cooldown_snapshot_value: Variant = p1.call("get_loadout_runtime_snapshot")
		if typeof(cooldown_snapshot_value) == TYPE_DICTIONARY:
			var cooldown_snapshot := cooldown_snapshot_value as Dictionary
			var cooldown_item := cooldown_snapshot.get("item_runtime", {}) as Dictionary
			_assert_true(
				int(cooldown_item.get("activation_count", 0)) == locked_activation_count,
				"loadout item does not re-activate while cooldown is active"
			)
	host.queue_free()
	await process_frame

func _test_loadout_item_evolution_boundaries() -> void:
	var character_id := "sam_altmyn"
	var item_id := "%s_item_brand_core" % character_id
	var runtime := LoadoutResolverStore.build_item_runtime_from_definition(character_id, item_id)
	_assert_true(not runtime.is_empty(), "loadout evolution boundary test resolves item runtime definition")
	if runtime.is_empty():
		return
	var evolution_id := str(runtime.get("evolution_id", "")).strip_edges()
	_assert_true(evolution_id != "", "loadout evolution boundary test has evolution target")
	if evolution_id == "":
		return
	var required_activations := maxi(1, int(runtime.get("evolution_after_activations", 2)))
	var before_threshold := runtime.duplicate(true)
	before_threshold["activation_count"] = required_activations - 1
	var before_result := EvolutionEngineStore.maybe_evolve_item(character_id, before_threshold)
	_assert_true(
		not bool(before_result.get("evolved", true)),
		"evolution does not trigger before required activation count"
	)
	var on_threshold := runtime.duplicate(true)
	on_threshold["activation_count"] = required_activations
	var threshold_result := EvolutionEngineStore.maybe_evolve_item(character_id, on_threshold)
	_assert_true(bool(threshold_result.get("evolved", false)), "evolution triggers once activation threshold is reached")
	var evolved_runtime_value: Variant = threshold_result.get("item_runtime", {})
	_assert_true(typeof(evolved_runtime_value) == TYPE_DICTIONARY, "evolution boundary test returns evolved runtime payload")
	if typeof(evolved_runtime_value) == TYPE_DICTIONARY:
		var evolved_runtime := evolved_runtime_value as Dictionary
		_assert_true(str(evolved_runtime.get("id", "")) == evolution_id, "evolution resolves expected target item id")

func _test_loadout_wave1_tuning_profiles_present() -> void:
	var wave1_ids := ["elon_mvsk", "mark_zuck", "sam_altmyn", "peter_thyell"]
	for character_id in wave1_ids:
		var runtime_profile := GeneratedSkillProfilesStore.get_profile(character_id)
		_assert_true(not runtime_profile.is_empty(), "generated skill profile exists for %s" % character_id)
	var elon_pool := LoadoutCatalogStore.get_character_pool("elon_mvsk")
	var elon_items := elon_pool.get("item_by_id", {}) as Dictionary
	var elon_hype := elon_items.get("elon_mvsk_item_hype_loop", {}) as Dictionary
	_assert_true(
		is_equal_approx(float(elon_hype.get("trigger_value", 2.0)), 1.0),
		"wave1 tuning applies Elon hype trigger reduction"
	)
	var sam_pool := LoadoutCatalogStore.get_character_pool("sam_altmyn")
	var sam_items := sam_pool.get("item_by_id", {}) as Dictionary
	var sam_core := sam_items.get("sam_altmyn_item_brand_core", {}) as Dictionary
	_assert_true(
		is_equal_approx(float(sam_core.get("cooldown_seconds", 6.0)), 5.5),
		"wave1 tuning applies Sam core cooldown adjustment"
	)

func _test_generated_signature_profiles_are_normalized() -> void:
	for character_id_variant in GeneratedSkillProfilesStore.PROFILE_BY_CHARACTER.keys():
		var character_id := str(character_id_variant)
		var profile := GeneratedSkillProfilesStore.get_profile(character_id)
		_assert_true(not profile.is_empty(), "normalized generated profile loads for %s" % character_id)
		var generated_archetype := str(profile.get("generated_archetype", ""))
		_assert_true(generated_archetype != "", "normalized generated profile exposes archetype for %s" % character_id)
		_assert_true(
			generated_archetype == PlayerDataStore.resolve_character_archetype(character_id),
			"normalized generated profile archetype matches shared resolver for %s" % character_id
		)
		var slot_contracts_value: Variant = profile.get("slot_contracts", {})
		_assert_true(typeof(slot_contracts_value) == TYPE_DICTIONARY, "normalized generated profile exposes slot contracts for %s" % character_id)
		var slot_contracts := {}
		if typeof(slot_contracts_value) == TYPE_DICTIONARY:
			slot_contracts = slot_contracts_value as Dictionary
		for slot_key in ["signature_a", "signature_b", "signature_c", "ultimate"]:
			var entry_value: Variant = profile.get(slot_key, {})
			_assert_true(typeof(entry_value) == TYPE_DICTIONARY, "%s profile keeps %s entry as dictionary" % [character_id, slot_key])
			if typeof(entry_value) != TYPE_DICTIONARY:
				continue
			var entry := entry_value as Dictionary
			var contract := GeneratedSkillProfilesStore.get_slot_contract(profile, slot_key)
			_assert_true(str(entry.get("slot_key", "")) == slot_key, "%s profile annotates slot key for %s" % [character_id, slot_key])
			_assert_true(str(entry.get("generated_archetype", "")) == generated_archetype, "%s profile entry inherits archetype for %s" % [character_id, slot_key])
			_assert_true(str(entry.get("role", "")) != "", "%s profile entry exposes role for %s" % [character_id, slot_key])
			_assert_true(str(entry.get("skeleton", "")) != "", "%s profile entry exposes skeleton for %s" % [character_id, slot_key])
			_assert_true(not slot_contracts.is_empty() and slot_contracts.has(slot_key), "%s slot contract map includes %s" % [character_id, slot_key])
			_assert_true(str(contract.get("role", "")) == str(entry.get("role", "")), "%s slot contract role matches entry for %s" % [character_id, slot_key])
			_assert_true(str(contract.get("skeleton", "")) == str(entry.get("skeleton", "")), "%s slot contract skeleton matches entry for %s" % [character_id, slot_key])

func _test_generated_signature_profiles_stay_within_balance_bands() -> void:
	for character_id_variant in GeneratedSkillProfilesStore.PROFILE_BY_CHARACTER.keys():
		var character_id := str(character_id_variant)
		var profile := GeneratedSkillProfilesStore.get_profile(character_id)
		for slot_key in ["signature_a", "signature_b", "signature_c", "ultimate"]:
			var entry_value: Variant = profile.get(slot_key, {})
			if typeof(entry_value) != TYPE_DICTIONARY:
				continue
			var entry := entry_value as Dictionary
			var role := str(entry.get("role", ""))
			var band_value: Variant = GeneratedSkillProfilesStore.ROLE_BALANCE_BANDS.get(role, {})
			_assert_true(typeof(band_value) == TYPE_DICTIONARY, "%s %s resolves a balance band" % [character_id, slot_key])
			if typeof(band_value) != TYPE_DICTIONARY:
				continue
			var band := band_value as Dictionary
			_assert_float_band(
				float(entry.get("damage_scale", 0.0)),
				float(band.get("damage_scale_min", 0.0)),
				float(band.get("damage_scale_max", 99.0)),
				"%s %s stays inside the %s damage band" % [character_id, slot_key, role]
			)
			_assert_float_band(
				float(entry.get("cooldown", 0.0)),
				float(band.get("cooldown_min", 0.0)),
				float(band.get("cooldown_max", 99.0)),
				"%s %s stays inside the %s cooldown band" % [character_id, slot_key, role]
			)
			var control_value: Variant = entry.get("control", {})
			if typeof(control_value) == TYPE_DICTIONARY:
				var control := control_value as Dictionary
				_assert_control_payload_limits(control, "%s %s control payload stays bounded" % [character_id, slot_key])
			var effect_value: Variant = entry.get("effect", {})
			if typeof(effect_value) != TYPE_DICTIONARY:
				continue
			var effect := effect_value as Dictionary
			var effect_type := str(effect.get("type", ""))
			match effect_type:
				"mobility":
					var mode := str(effect.get("mode", ""))
					var limits_value: Variant = GeneratedSkillProfilesStore.MOBILITY_EFFECT_LIMITS.get(mode, {})
					_assert_true(typeof(limits_value) == TYPE_DICTIONARY, "%s %s mobility effect resolves %s limits" % [character_id, slot_key, mode])
					if typeof(limits_value) == TYPE_DICTIONARY:
						var limits := limits_value as Dictionary
						match mode:
							"dash":
								_assert_float_band(
									float(effect.get("speed", 0.0)),
									float(limits.get("speed_min", 0.0)),
									float(limits.get("speed_max", 999.0)),
									"%s %s dash speed stays inside the approach band" % [character_id, slot_key]
								)
							"teleport":
								_assert_float_band(
									float(effect.get("distance", 0.0)),
									float(limits.get("distance_min", 0.0)),
									float(limits.get("distance_max", 999.0)),
									"%s %s teleport distance stays inside the approach band" % [character_id, slot_key]
								)
							"rising":
								_assert_float_band(
									float(effect.get("rise_speed", 0.0)),
									float(limits.get("rise_speed_min", 0.0)),
									float(limits.get("rise_speed_max", 999.0)),
									"%s %s rising speed stays inside the anti-air band" % [character_id, slot_key]
								)
								_assert_float_band(
									float(effect.get("forward_speed", 0.0)),
									float(limits.get("forward_speed_min", 0.0)),
									float(limits.get("forward_speed_max", 999.0)),
									"%s %s rising forward speed stays inside the anti-air band" % [character_id, slot_key]
								)
				"projectile":
					_assert_effect_band(effect, GeneratedSkillProfilesStore.PROJECTILE_EFFECT_LIMITS, character_id, slot_key)
				"summon":
					_assert_effect_band(effect, GeneratedSkillProfilesStore.SUMMON_EFFECT_LIMITS, character_id, slot_key)
				"trap":
					_assert_effect_band(effect, GeneratedSkillProfilesStore.TRAP_EFFECT_LIMITS, character_id, slot_key)
				"buff":
					var buff_limits: Dictionary = GeneratedSkillProfilesStore.ULTIMATE_BUFF_LIMITS if slot_key == "ultimate" else GeneratedSkillProfilesStore.SIGNATURE_BUFF_LIMITS
					var buff_value: Variant = effect.get("buff", {})
					_assert_true(typeof(buff_value) == TYPE_DICTIONARY, "%s %s buff effect keeps a buff payload" % [character_id, slot_key])
					if typeof(buff_value) == TYPE_DICTIONARY:
						_assert_buff_payload_limits(buff_value as Dictionary, buff_limits, character_id, slot_key)

func _test_generated_signature_builder_uses_role_skeletons() -> void:
	var special_base_value: Variant = PlayerDataStore.ATTACK_DATA.get("special", {})
	_assert_true(typeof(special_base_value) == TYPE_DICTIONARY, "builder regression test resolves special base data")
	if typeof(special_base_value) != TYPE_DICTIONARY:
		return
	var special_base := (special_base_value as Dictionary).duplicate(true)
	for character_id_variant in GeneratedSkillProfilesStore.PROFILE_BY_CHARACTER.keys():
		var character_id := str(character_id_variant)
		var profile := GeneratedSkillProfilesStore.get_profile(character_id)
		var unique_skeletons := {}
		var unique_roles := {}
		var unique_fingerprints := {}
		for slot_key in ["signature_a", "signature_b", "signature_c", "ultimate"]:
			var config_value: Variant = profile.get(slot_key, {})
			_assert_true(typeof(config_value) == TYPE_DICTIONARY, "%s builder test resolves %s config" % [character_id, slot_key])
			if typeof(config_value) != TYPE_DICTIONARY:
				continue
			var config := config_value as Dictionary
			var generated := PlayerSignatureAttackBuilderStore.build_generated_signature_attack(slot_key, config, 0.18, 0.14)
			_assert_true(not generated.is_empty(), "%s builder returns runtime attack for %s" % [character_id, slot_key])
			_assert_true(str(generated.get("generated_role", "")) == str(config.get("role", "")), "%s builder stamps generated role for %s" % [character_id, slot_key])
			_assert_true(str(generated.get("generated_skeleton", "")) == str(config.get("skeleton", "")), "%s builder stamps generated skeleton for %s" % [character_id, slot_key])
			var differs_from_special: bool = (
				str(generated.get("block_type", "")) != str(special_base.get("block_type", ""))
				or generated.get("hitbox_size_ground", Vector2.ZERO) != special_base.get("hitbox_size_ground", Vector2.ZERO)
				or generated.get("hitbox_offset_ground", Vector2.ZERO) != special_base.get("hitbox_offset_ground", Vector2.ZERO)
				or not is_equal_approx(float(generated.get("lunge_speed", 0.0)), float(special_base.get("lunge_speed", 0.0)))
			)
			_assert_true(differs_from_special, "%s generated %s differs from the base special profile" % [character_id, slot_key])
			unique_roles[str(generated.get("generated_role", ""))] = true
			unique_skeletons[str(generated.get("generated_skeleton", ""))] = true
			unique_fingerprints[_signature_attack_fingerprint(generated)] = true
		_assert_true(unique_roles.size() >= 3, "%s generated kit exposes at least three distinct roles" % character_id)
		_assert_true(unique_skeletons.size() >= 3, "%s generated kit exposes at least three distinct skeletons" % character_id)
		_assert_true(unique_fingerprints.size() >= 3, "%s generated kit exposes at least three distinct gameplay fingerprints" % character_id)

func _signature_attack_fingerprint(entry: Dictionary) -> String:
	return "%s|%s|%.2f|%s|%s|%s|%s" % [
		str(entry.get("block_type", "")),
		str(entry.get("generated_skeleton", "")),
		float(entry.get("lunge_speed", 0.0)),
		str(entry.get("hitbox_size_ground", Vector2.ZERO)),
		str(entry.get("hitbox_offset_ground", Vector2.ZERO)),
		str(entry.get("knockback_ground", Vector2.ZERO)),
		str(entry.get("cancel_options", []))
	]

func _assert_effect_band(effect: Dictionary, limits: Dictionary, character_id: String, slot_key: String) -> void:
	for key in ["speed", "duration", "spawn_delay"]:
		var min_key := "%s_min" % key
		var max_key := "%s_max" % key
		if effect.has(key) and limits.has(min_key) and limits.has(max_key):
			_assert_float_band(
				float(effect.get(key, 0.0)),
				float(limits.get(min_key, 0.0)),
				float(limits.get(max_key, 999.0)),
				"%s %s %s stays inside its tuned range" % [character_id, slot_key, key]
			)
	if effect.has("size") and limits.has("size_min") and limits.has("size_max"):
		var size_value: Variant = effect.get("size", Vector2.ZERO)
		if size_value is Vector2:
			var min_size: Variant = limits.get("size_min", Vector2.ZERO)
			var max_size: Variant = limits.get("size_max", Vector2.ZERO)
			_assert_vector2_band(
				size_value as Vector2,
				min_size as Vector2,
				max_size as Vector2,
				"%s %s size stays inside its tuned range" % [character_id, slot_key]
			)

func _assert_control_payload_limits(control: Dictionary, message_prefix: String) -> void:
	if control.has("slow_seconds"):
		_assert_float_band(
			float(control.get("slow_seconds", 0.0)),
			float(GeneratedSkillProfilesStore.CONTROL_PAYLOAD_LIMITS.get("slow_seconds_min", 0.0)),
			float(GeneratedSkillProfilesStore.CONTROL_PAYLOAD_LIMITS.get("slow_seconds_max", 99.0)),
			"%s slow duration stays inside the control band" % message_prefix
		)
	if control.has("slow_factor"):
		_assert_float_band(
			float(control.get("slow_factor", 0.0)),
			float(GeneratedSkillProfilesStore.CONTROL_PAYLOAD_LIMITS.get("slow_factor_min", 0.0)),
			float(GeneratedSkillProfilesStore.CONTROL_PAYLOAD_LIMITS.get("slow_factor_max", 1.0)),
			"%s slow factor stays inside the control band" % message_prefix
		)
	if control.has("root_seconds"):
		_assert_true(
			float(control.get("root_seconds", 0.0)) <= float(GeneratedSkillProfilesStore.CONTROL_PAYLOAD_LIMITS.get("root_seconds_max", 0.0)) + 0.0001,
			"%s root duration stays capped" % message_prefix
		)
	if control.has("silence_seconds"):
		_assert_true(
			float(control.get("silence_seconds", 0.0)) <= float(GeneratedSkillProfilesStore.CONTROL_PAYLOAD_LIMITS.get("silence_seconds_max", 0.0)) + 0.0001,
			"%s silence duration stays capped" % message_prefix
		)

func _assert_buff_payload_limits(buff: Dictionary, limits: Dictionary, character_id: String, slot_key: String) -> void:
	_assert_float_band(
		float(buff.get("duration", 0.0)),
		float(limits.get("duration_min", 0.0)),
		float(limits.get("duration_max", 99.0)),
		"%s %s buff duration stays inside its tuned range" % [character_id, slot_key]
	)
	if buff.has("damage_multiplier"):
		_assert_true(
			float(buff.get("damage_multiplier", 1.0)) <= float(limits.get("damage_multiplier_max", 1.0)) + 0.0001,
			"%s %s buff damage multiplier stays capped" % [character_id, slot_key]
		)
	if buff.has("speed_multiplier"):
		_assert_true(
			float(buff.get("speed_multiplier", 1.0)) <= float(limits.get("speed_multiplier_max", 1.0)) + 0.0001,
			"%s %s buff speed multiplier stays capped" % [character_id, slot_key]
		)
	if buff.has("startup_multiplier"):
		_assert_true(
			float(buff.get("startup_multiplier", 1.0)) >= float(limits.get("startup_multiplier_min", 1.0)) - 0.0001,
			"%s %s buff startup multiplier stays above the haste floor" % [character_id, slot_key]
		)
	if buff.has("chip_bonus"):
		_assert_true(
			float(buff.get("chip_bonus", 0.0)) <= float(limits.get("chip_bonus_max", 0.0)) + 0.0001,
			"%s %s buff chip bonus stays capped" % [character_id, slot_key]
		)

func _assert_float_band(value: float, minimum: float, maximum: float, message: String) -> void:
	_assert_true(value >= minimum - 0.0001 and value <= maximum + 0.0001, message)

func _assert_vector2_band(value: Vector2, minimum: Vector2, maximum: Vector2, message: String) -> void:
	_assert_true(
		value.x >= minimum.x - 0.0001
		and value.x <= maximum.x + 0.0001
		and value.y >= minimum.y - 0.0001
		and value.y <= maximum.y + 0.0001,
		message
	)

func _test_match_metrics_telemetry_schema() -> void:
	var metrics_path := ProjectSettings.globalize_path("user://match_metrics.jsonl")
	if FileAccess.file_exists(metrics_path):
		DirAccess.remove_absolute(metrics_path)
	var packed := load("res://scenes/Main.tscn")
	_assert_true(packed is PackedScene, "main scene loads for telemetry schema test")
	if packed is not PackedScene:
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	match_node.call("_end_match", "p1_win")
	await process_frame
	_assert_true(FileAccess.file_exists(metrics_path), "telemetry schema test writes match metrics jsonl file")
	if FileAccess.file_exists(metrics_path):
		var record := _read_latest_metrics_record(metrics_path)
		_assert_true(not record.is_empty(), "telemetry schema test writes at least one metrics line")
		if not record.is_empty():
			_assert_true(int(record.get("schema_version", 0)) >= 3, "telemetry record exposes schema version >= 3")
			_assert_true(record.has("exit_reason"), "telemetry record exposes session exit reason")
			_assert_true(record.has("p1_loadout_signature"), "telemetry record exposes p1 loadout signature")
			_assert_true(record.has("p2_loadout_signature"), "telemetry record exposes p2 loadout signature")
			_assert_true(record.has("loadout_picks"), "telemetry record exposes loadout pick payload")
			_assert_true(record.has("item_activation_events"), "telemetry record exposes item activation events")
			_assert_true(record.has("item_evolution_events"), "telemetry record exposes item evolution events")
			_assert_true(record.has("training_drill_events"), "telemetry record exposes drill funnel events")
			_assert_true(record.has("training_drill_funnels"), "telemetry record exposes drill funnel summaries")
			_assert_true(record.has("onboarding_lesson_events"), "telemetry record exposes onboarding funnel events")
			_assert_true(record.has("onboarding_lesson_funnels"), "telemetry record exposes onboarding funnel summaries")
			_assert_true(record.has("item_evolution_success_rate"), "telemetry record exposes evolution success rate")
			_assert_true(record.has("item_evolution_avg_trigger_time_seconds"), "telemetry record exposes evolution trigger timing")
			_assert_true(record.has("onboarding"), "telemetry record exposes onboarding flow summary")
			var onboarding_value: Variant = record.get("onboarding", {})
			_assert_true(typeof(onboarding_value) == TYPE_DICTIONARY, "telemetry onboarding summary is dictionary")
			if typeof(onboarding_value) == TYPE_DICTIONARY:
				var onboarding := onboarding_value as Dictionary
				_assert_true(onboarding.has("started"), "telemetry onboarding summary includes started flag")
				_assert_true(onboarding.has("completed"), "telemetry onboarding summary includes completed flag")
				_assert_true(onboarding.has("steps_completed"), "telemetry onboarding summary includes completed step list")
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_training_and_onboarding_metrics_emit_funnel_events() -> void:
	var metrics_path := ProjectSettings.globalize_path("user://match_metrics.jsonl")
	if FileAccess.file_exists(metrics_path):
		DirAccess.remove_absolute(metrics_path)
	var packed := load("res://scenes/Training.tscn")
	_assert_true(packed is PackedScene, "training scene loads for funnel telemetry test")
	if packed is not PackedScene:
		return
	var training_node := (packed as PackedScene).instantiate()
	get_root().add_child(training_node)
	await process_frame
	await process_frame
	training_node.set("telemetry_training_drill_events", [])
	training_node.set("telemetry_onboarding_lesson_events", [])
	training_node.set("telemetry_session_log_written", false)
	training_node.call(
		"_on_hud_training_options_changed",
		{
			"enabled": true,
			"dummy_mode": "stand",
			"show_detail": false,
			"ruleset_profile": "platform",
			"drill_id": "recovery_route",
			"throw_tech_assist_mode": "throw_only"
		}
	)
	await process_frame
	var affected_players: Array[String] = []
	affected_players.append("p1")
	affected_players.append("p2")
	training_node.call(
		"_record_training_drill_rep_result",
		"fail",
		"ring_out",
		affected_players,
		{"elapsed_seconds": 0.72, "closest_blast_margin_px": 46.0}
	)
	training_node.call("_start_onboarding_sequence")
	training_node.set("onboarding_step_index", 2)
	var guard_step_value: Variant = training_node.call("_resolve_onboarding_step", 2)
	var guard_step := guard_step_value as Dictionary if typeof(guard_step_value) == TYPE_DICTIONARY else {}
	training_node.call("_prepare_onboarding_lesson", guard_step)
	training_node.call(
		"_queue_onboarding_lesson_outcome",
		guard_step,
		"fail",
		"HUD_ONBOARDING_FEEDBACK_GUARD_FAIL",
		"You got clipped. Guard before the hit lands.",
		"got_hit"
	)
	training_node.call("_prepare_onboarding_lesson", guard_step)
	training_node.call(
		"_queue_onboarding_lesson_outcome",
		guard_step,
		"success",
		"HUD_ONBOARDING_FEEDBACK_GUARD_SUCCESS",
		"Blocked. Guard beats strikes.",
		"blocked_strike"
	)
	training_node.call("_append_match_metrics_log", "", "test_exit")
	await process_frame
	_assert_true(FileAccess.file_exists(metrics_path), "funnel telemetry test writes metrics jsonl file")
	if FileAccess.file_exists(metrics_path):
		var record := _read_latest_metrics_record(metrics_path)
		_assert_true(not record.is_empty(), "funnel telemetry test can parse the latest metrics record")
		if not record.is_empty():
			_assert_true(str(record.get("result", "")) == "session_exit", "training telemetry logs session exits without a match winner")
			_assert_true(str(record.get("exit_reason", "")) == "test_exit", "training telemetry preserves the exit reason")
			var drill_events_value: Variant = record.get("training_drill_events", [])
			_assert_true(typeof(drill_events_value) == TYPE_ARRAY, "training telemetry exposes drill event arrays")
			if typeof(drill_events_value) == TYPE_ARRAY:
				var drill_events := drill_events_value as Array
				var saw_drill_start := false
				var saw_drill_result := false
				for event_value in drill_events:
					if typeof(event_value) != TYPE_DICTIONARY:
						continue
					var event := event_value as Dictionary
					if str(event.get("event_type", "")) == "rep_start" and str(event.get("drill_id", "")) == "recovery_route":
						saw_drill_start = true
					if str(event.get("event_type", "")) == "rep_result" and str(event.get("reason", "")) == "ring_out":
						saw_drill_result = true
				_assert_true(saw_drill_start, "training telemetry records drill rep starts")
				_assert_true(saw_drill_result, "training telemetry records drill rep outcomes with reasons")
			var lesson_events_value: Variant = record.get("onboarding_lesson_events", [])
			_assert_true(typeof(lesson_events_value) == TYPE_ARRAY, "training telemetry exposes onboarding lesson event arrays")
			if typeof(lesson_events_value) == TYPE_ARRAY:
				var lesson_events := lesson_events_value as Array
				var start_count := 0
				var saw_fail := false
				var saw_success := false
				for event_value in lesson_events:
					if typeof(event_value) != TYPE_DICTIONARY:
						continue
					var event := event_value as Dictionary
					if str(event.get("lesson_id", "")) != "guard":
						continue
					if str(event.get("event_type", "")) == "lesson_start":
						start_count += 1
					elif str(event.get("event_type", "")) == "lesson_result" and str(event.get("reason", "")) == "got_hit":
						saw_fail = true
					elif str(event.get("event_type", "")) == "lesson_result" and str(event.get("reason", "")) == "blocked_strike":
						saw_success = true
				_assert_true(start_count >= 2, "training telemetry records onboarding lesson retries as repeated starts")
				_assert_true(saw_fail, "training telemetry records onboarding fail reasons")
				_assert_true(saw_success, "training telemetry records onboarding success reasons")
			var drill_funnels_value: Variant = record.get("training_drill_funnels", {})
			_assert_true(typeof(drill_funnels_value) == TYPE_DICTIONARY, "training telemetry exposes drill funnel summaries as a dictionary")
			if typeof(drill_funnels_value) == TYPE_DICTIONARY:
				var drill_funnels := drill_funnels_value as Dictionary
				var recovery_funnel_value: Variant = drill_funnels.get("recovery_route", {})
				_assert_true(typeof(recovery_funnel_value) == TYPE_DICTIONARY, "training telemetry keeps a recovery-route drill funnel")
				if typeof(recovery_funnel_value) == TYPE_DICTIONARY:
					var recovery_funnel := recovery_funnel_value as Dictionary
					_assert_true(int(recovery_funnel.get("fail_count", 0)) >= 1, "drill funnel counts failed reps")
					_assert_true(int(recovery_funnel.get("rep_start_count", 0)) >= 1, "drill funnel counts started reps")
					_assert_true(int(recovery_funnel.get("closest_blast_margin_sample_count", 0)) >= 1, "drill funnel keeps a blast-margin sample count for cross-session review")
			var lesson_funnels_value: Variant = record.get("onboarding_lesson_funnels", {})
			_assert_true(typeof(lesson_funnels_value) == TYPE_DICTIONARY, "training telemetry exposes onboarding funnel summaries as a dictionary")
			if typeof(lesson_funnels_value) == TYPE_DICTIONARY:
				var lesson_funnels := lesson_funnels_value as Dictionary
				var guard_funnel_value: Variant = lesson_funnels.get("guard", {})
				_assert_true(typeof(guard_funnel_value) == TYPE_DICTIONARY, "training telemetry keeps a guard lesson funnel")
				if typeof(guard_funnel_value) == TYPE_DICTIONARY:
					var guard_funnel := guard_funnel_value as Dictionary
					_assert_true(int(guard_funnel.get("retry_start_count", 0)) >= 1, "lesson funnel counts retry starts")
					_assert_true(int(guard_funnel.get("success_count", 0)) >= 1, "lesson funnel counts successful retries")
					_assert_true(is_equal_approx(float(guard_funnel.get("completion_rate", 0.0)), 1.0), "lesson funnel completion rate measures finished attempts instead of successful attempts")
					_assert_true(is_equal_approx(float(guard_funnel.get("success_rate", 0.0)), 0.5), "lesson funnel success rate stays separate from completion rate after one fail and one success")
					var fail_reason_counts_value: Variant = guard_funnel.get("fail_reason_counts", {})
					_assert_true(typeof(fail_reason_counts_value) == TYPE_DICTIONARY, "lesson funnel exposes fail reason breakdowns")
					if typeof(fail_reason_counts_value) == TYPE_DICTIONARY:
						var fail_reason_counts := fail_reason_counts_value as Dictionary
						_assert_true(int(fail_reason_counts.get("got_hit", 0)) >= 1, "lesson funnel tracks concrete fail reasons")
	if is_instance_valid(training_node):
		training_node.queue_free()
	await process_frame

func _test_training_drill_switch_resets_telemetry_rep_index() -> void:
	var packed := load("res://scenes/Training.tscn")
	_assert_true(packed is PackedScene, "training scene loads for drill-switch telemetry test")
	if packed is not PackedScene:
		return
	var training_node := (packed as PackedScene).instantiate()
	get_root().add_child(training_node)
	await process_frame
	await process_frame
	training_node.call(
		"_on_hud_training_options_changed",
		{
			"enabled": true,
			"dummy_mode": "stand",
			"show_detail": false,
			"ruleset_profile": "platform",
			"drill_id": "recovery_route",
			"throw_tech_assist_mode": "throw_only"
		}
	)
	var seeded_state_value: Variant = training_node.call(
		"_build_training_drill_state",
		"recovery_route",
		{
			"ruleset_profile": "platform",
			"rep_index": 4
		}
	)
	if typeof(seeded_state_value) == TYPE_DICTIONARY:
		training_node.set("training_drill_state", seeded_state_value)
	training_node.set("telemetry_training_drill_events", [])
	training_node.call(
		"_on_hud_training_options_changed",
		{
			"enabled": true,
			"dummy_mode": "stand",
			"show_detail": false,
			"ruleset_profile": "platform",
			"drill_id": "di_survival",
			"throw_tech_assist_mode": "throw_only"
		}
	)
	var drill_events_value: Variant = training_node.get("telemetry_training_drill_events")
	_assert_true(typeof(drill_events_value) == TYPE_ARRAY, "drill-switch telemetry test records drill events")
	if typeof(drill_events_value) == TYPE_ARRAY:
		var drill_events := drill_events_value as Array
		var found_switch_start := false
		for event_value in drill_events:
			if typeof(event_value) != TYPE_DICTIONARY:
				continue
			var event := event_value as Dictionary
			if str(event.get("event_type", "")) == "rep_start" and str(event.get("drill_id", "")) == "di_survival":
				found_switch_start = true
				_assert_true(int(event.get("rep_index", -1)) == 1, "switching drills resets the first rep-start telemetry index back to 1")
		_assert_true(found_switch_start, "switching drills emits a rep-start telemetry event for the new drill")
	if is_instance_valid(training_node):
		training_node.queue_free()
	await process_frame

func _action_has_keyboard_key(action_name: String, keycode: int) -> bool:
	if not InputMap.has_action(action_name):
		return false
	for event in InputMap.action_get_events(action_name):
		if event is InputEventKey:
			var key_event := event as InputEventKey
			if int(key_event.keycode) == keycode:
				return true
	return false

func _action_has_any_keyboard_key(action_name: String) -> bool:
	if not InputMap.has_action(action_name):
		return false
	for event in InputMap.action_get_events(action_name):
		if event is InputEventKey:
			return true
	return false

func _replace_action_keyboard_keys(action_name: String, keycodes: Array) -> void:
	if not InputMap.has_action(action_name):
		return
	for event in InputMap.action_get_events(action_name):
		if event is InputEventKey:
			InputMap.action_erase_event(action_name, event)
	for keycode_value in keycodes:
		var keycode := int(keycode_value)
		var key_event := InputEventKey.new()
		key_event.keycode = keycode
		key_event.physical_keycode = keycode
		InputMap.action_add_event(action_name, key_event)

func _wait_wall_clock_seconds(seconds: float) -> void:
	var wait_msec := maxi(0, int(ceil(seconds * 1000.0)))
	var deadline := Time.get_ticks_msec() + wait_msec
	while Time.get_ticks_msec() < deadline:
		await process_frame

func _test_hitstop_overlap_recovery() -> void:
	var packed := load("res://scenes/Main.tscn")
	_assert_true(packed is PackedScene, "main scene loads for hitstop overlap test")
	if packed is not PackedScene:
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var p1 := match_node.get_node_or_null("Player1")
	var p2 := match_node.get_node_or_null("Player2")
	_assert_true(p1 != null and p2 != null, "hitstop overlap test resolves both fighters")
	match_node.call("_apply_hitstop", 0.03)
	match_node.call("_apply_hitstop", 0.09)
	if p1 != null and p2 != null:
		_assert_true(bool(p1.get("hitstop_active")) and bool(p2.get("hitstop_active")), "overlapping hitstop requests freeze both fighters")
	await _wait_wall_clock_seconds(0.14)
	await process_frame
	if p1 != null and p2 != null:
		_assert_true(not bool(p1.get("hitstop_active")) and not bool(p2.get("hitstop_active")), "overlapping hitstop requests recover fighter motion state")
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_camera_zoom_response() -> void:
	var packed := load("res://scenes/Main.tscn")
	_assert_true(packed is PackedScene, "main scene loads for camera zoom response test")
	if packed is not PackedScene:
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var p1 := match_node.get_node_or_null("Player1")
	var p2 := match_node.get_node_or_null("Player2")
	var camera_value: Variant = match_node.get("camera")
	_assert_true(p1 != null and p2 != null and camera_value is Camera2D, "camera zoom test resolves fighters and camera")
	if p1 != null and p2 != null and camera_value is Camera2D:
		var camera_node := camera_value as Camera2D
		p1.position = Vector2(320, p1.position.y)
		p2.position = Vector2(420, p2.position.y)
		match_node.call("_update_camera", 1.0)
		var near_zoom := float(camera_node.zoom.x)
		p1.position = Vector2(80, p1.position.y)
		p2.position = Vector2(820, p2.position.y)
		match_node.call("_update_camera", 1.0)
		var far_zoom := float(camera_node.zoom.x)
		_assert_true(far_zoom < near_zoom - 0.05, "camera widens framing when fighters are far apart")
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_camera_vertical_framing_response() -> void:
	var packed := load("res://scenes/Main.tscn")
	_assert_true(packed is PackedScene, "main scene loads for camera vertical framing test")
	if packed is not PackedScene:
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var p1 := match_node.get_node_or_null("Player1")
	var p2 := match_node.get_node_or_null("Player2")
	var camera_value: Variant = match_node.get("camera")
	_assert_true(p1 != null and p2 != null and camera_value is Camera2D, "camera vertical framing test resolves fighters and camera")
	if p1 != null and p2 != null and camera_value is Camera2D:
		var camera_node := camera_value as Camera2D
		p1.position = Vector2(330.0, 320.0)
		p2.position = Vector2(430.0, 320.0)
		match_node.call("_update_camera", 1.0)
		var base_y := float(camera_node.position.y)
		var base_zoom := float(camera_node.zoom.x)
		p1.position = Vector2(340.0, 20.0)
		p2.position = Vector2(420.0, 40.0)
		match_node.call("_update_camera", 1.0)
		var lifted_y := float(camera_node.position.y)
		_assert_true(lifted_y < base_y - 35.0, "camera shifts upward when both fighters are launched high")
		p1.position = Vector2(380.0, 40.0)
		p2.position = Vector2(390.0, 520.0)
		match_node.call("_update_camera", 1.0)
		var vertical_spread_zoom := float(camera_node.zoom.x)
		_assert_true(vertical_spread_zoom < base_zoom - 0.03, "camera widens framing for large vertical fighter separation")
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_training_toggle_keeps_dummy_non_ai() -> void:
	var previous_settings := GameSettingsStore.get_onboarding_settings()
	var previous_completed := bool(previous_settings.get("completed", false))
	var previous_hints_enabled := bool(previous_settings.get("hints_enabled", true))
	GameSettingsStore.set_onboarding_completed(true)
	GameSettingsStore.set_onboarding_hints_enabled(false)
	var packed := load("res://scenes/Training.tscn")
	_assert_true(packed is PackedScene, "training scene loads for dummy ai toggle test")
	if packed is not PackedScene:
		GameSettingsStore.set_onboarding_completed(previous_completed)
		GameSettingsStore.set_onboarding_hints_enabled(previous_hints_enabled)
		return
	var training_node := (packed as PackedScene).instantiate()
	get_root().add_child(training_node)
	await process_frame
	await process_frame
	var p1 := training_node.get_node_or_null("Player1")
	var p2 := training_node.get_node_or_null("Player2")
	var hud := training_node.get_node_or_null("Hud")
	_assert_true(p1 != null, "training dummy ai toggle test resolves player1")
	_assert_true(p2 != null, "training dummy ai toggle test resolves player2")
	_assert_true(hud != null, "training dummy ai toggle test resolves hud")
	if p1 != null and p2 != null:
		_assert_true(not bool(p2.get("is_ai")), "training scene keeps dummy non-ai by default")
		var initial_drill_state := training_node.get("training_drill_state") as Dictionary
		_assert_true(str(initial_drill_state.get("drill_id", "")) == "duel_core", "training scene defaults to the free-practice drill")
		training_node.call("_on_hud_training_options_changed", {
			"enabled": true,
			"dummy_mode": "stand",
			"show_detail": false,
			"ruleset_profile": "platform",
			"drill_id": "recovery_route",
			"throw_tech_assist_mode": "button_assist"
		})
		await process_frame
		_assert_true(not bool(p2.get("is_ai")), "switching training drills does not re-enable dummy ai")
		var recovery_drill_state := training_node.get("training_drill_state") as Dictionary
		_assert_true(str(recovery_drill_state.get("ruleset_profile", "")) == "platform", "training drills stay on smash rules")
		_assert_true(str(recovery_drill_state.get("drill_id", "")) == "recovery_route", "training scene routes platform lab through an explicit recovery drill id")
		_assert_true(str(recovery_drill_state.get("rep_status", "")) == "active", "training drill state marks the current rep as active")
		_assert_true(str(p2.get("training_throw_tech_assist_mode")) == "button_assist", "training scene routes throw-tech assist mode to the dummy player")
		if hud != null:
			var mode_button := hud.get_node_or_null("TrainingPanel/TrainingModeButton") as Button
			var tech_button := hud.get_node_or_null("TrainingPanel/TrainingTechButton") as Button
			_assert_true(mode_button != null, "training hud exposes drill mode button")
			_assert_true(tech_button != null, "training hud exposes throw-tech assist button")
			if mode_button != null:
				var recovery_label := str(hud.call("_resolve_training_drill_label", "recovery_route"))
				_assert_true(mode_button.text.findn(recovery_label) != -1, "training hud button surfaces the active recovery drill label")
			if tech_button != null:
				var button_assist_label := str(hud.call("_resolve_throw_tech_assist_mode_label", "button_assist"))
				_assert_true(tech_button.text.findn(button_assist_label) != -1, "training hud button surfaces button-assist state")
		var arena_node := training_node.get_node_or_null("Arena")
		if arena_node != null:
			_assert_true(bool(arena_node.get("side_platforms_enabled")), "training keeps side platforms enabled")
		training_node.call("_on_hud_training_options_changed", {
			"enabled": true,
			"dummy_mode": "stand",
			"show_detail": false,
			"ruleset_profile": "platform",
			"drill_id": "di_survival",
			"throw_tech_assist_mode": "button_assist"
		})
		await process_frame
		var stale_runtime := {
			"drill_id": "di_survival",
			"elapsed_seconds": 0.41,
			"launch_attempted": true,
			"launch_triggered": true,
			"launch_delay_seconds": 0.24,
			"success_armed": true
		}
		training_node.set("training_drill_runtime", stale_runtime)
		training_node.set("training_drill_state", training_node.call("_build_training_drill_state", "di_survival", {
			"ruleset_profile": "platform",
			"rep_index": 2,
			"rep_status": "active",
			"last_result": "success",
			"success_reason": "survived_launch"
		}))
		training_node.call("_on_hud_training_options_changed", {
			"enabled": false,
			"dummy_mode": "stand",
			"show_detail": false,
			"ruleset_profile": "platform",
			"drill_id": "di_survival",
			"throw_tech_assist_mode": "button_assist"
		})
		await process_frame
		var disabled_runtime := training_node.get("training_drill_runtime") as Dictionary
		var disabled_state := training_node.get("training_drill_state") as Dictionary
		_assert_true(disabled_runtime.is_empty(), "disabling training clears stale Air & Edge drill runtime")
		_assert_true(str(disabled_state.get("rep_status", "")) == "idle", "disabling training idles the drill state")
		_assert_true(str(disabled_state.get("last_result", "")) == "", "disabling training clears stale drill outcomes")
		p2.set("attack_state", "heavy")
		p2.set("attack_phase", "active")
		p2.set("blockstun_time", 0.12)
		p2.set("hitstun_time", 0.16)
		p1.call("_start_ledge_hang", 1)
		training_node.call("_on_hud_training_options_changed", {
			"enabled": true,
			"dummy_mode": "stand",
			"show_detail": false,
			"ruleset_profile": "platform",
			"drill_id": "di_survival",
			"throw_tech_assist_mode": "button_assist"
		})
		await process_frame
		var restored_runtime := training_node.get("training_drill_runtime") as Dictionary
		var restored_state := training_node.get("training_drill_state") as Dictionary
		_assert_true(str(restored_runtime.get("drill_id", "")) == "di_survival", "re-enabling training starts a fresh Air & Edge drill rep")
		_assert_true(float(restored_runtime.get("elapsed_seconds", 99.0)) < 0.05, "re-enabling training resets the drill timer")
		_assert_true(not bool(restored_runtime.get("launch_triggered", false)), "re-enabling training clears stale launch flags")
		_assert_true(not bool(restored_runtime.get("success_armed", false)), "re-enabling training clears stale success arming")
		_assert_true(str(restored_state.get("last_result", "")) == "", "re-enabling training keeps the drill summary clean for the new rep")
		_assert_true(not bool(p1.get("is_ledge_hanging")), "re-enabling training respawns the Air & Edge fighter out of stale ledge state")
		_assert_true(str(p2.get("attack_state")) == "", "re-enabling training clears stale dummy attack state")
		_assert_true(float(p2.get("blockstun_time")) <= 0.0, "re-enabling training clears stale dummy blockstun")
		_assert_true(float(p2.get("hitstun_time")) <= 0.0, "re-enabling training clears stale dummy hitstun")
		training_node.call("_on_hud_training_options_changed", {
			"enabled": true,
			"dummy_mode": "random_block",
			"show_detail": true,
			"ruleset_profile": "duel",
			"drill_id": "duel_core",
			"throw_tech_assist_mode": "throw_only"
		})
		await process_frame
		_assert_true(not bool(p2.get("is_ai")), "switching back to free practice keeps the dummy non-ai")
		var duel_drill_state := training_node.get("training_drill_state") as Dictionary
		_assert_true(str(duel_drill_state.get("drill_id", "")) == "duel_core", "training scene restores the free-practice drill id")
		_assert_true(str(duel_drill_state.get("ruleset_profile", "")) == "platform", "a duel ruleset request stays on smash rules")
		var free_practice_arena := training_node.get_node_or_null("Arena")
		_assert_true(free_practice_arena != null and bool(free_practice_arena.get("side_platforms_enabled")), "free practice keeps side platforms enabled")
		_assert_true(str(p2.get("training_throw_tech_assist_mode")) == "throw_only", "training scene can restore throw-only tech contract")
		if hud != null:
			var throw_only_button := hud.get_node_or_null("TrainingPanel/TrainingTechButton") as Button
			if throw_only_button != null:
				var throw_only_label := str(hud.call("_resolve_throw_tech_assist_mode_label", "throw_only"))
				_assert_true(throw_only_button.text.findn(throw_only_label) != -1, "training hud button can restore throw-only label")
			var assist_log := str(
				hud.call("_resolve_training_log_line", {
					"event_type": "throw_tech",
					"attack_kind": "throw",
					"block_type": "throw",
					"throw_tech_source": "light",
					"throw_tech_window_type": "assist",
					"advantage_frames": 0,
					"damage_total": 0,
					"combo_damage": 0,
					"hp_before": 100,
					"hp_after": 100
				})
			)
			var assist_label := str(hud.call("_tr_or_fallback", "HUD_TRAINING_LOG_ASSIST_SHORT", "Assist"))
			_assert_true(assist_log.findn(assist_label) != -1, "training log line surfaces assist throw-tech metadata")
			var whiff_log := str(
				hud.call("_resolve_training_log_line", {
					"event_type": "throw_whiff",
					"attack_kind": "throw",
					"block_type": "throw",
					"advantage_frames": -12,
					"damage_total": 0,
					"combo_damage": 0,
					"hp_before": 100,
					"hp_after": 100
				})
			)
			var whiff_label := str(hud.call("_resolve_training_event_label", "throw_whiff"))
			_assert_true(whiff_log.findn(whiff_label) != -1, "training log line surfaces throw whiff events")
			var drill_log := str(
				hud.call("_resolve_training_log_line", {
					"event_type": "drill_result",
					"training_drill_id": "ledge_escape",
					"training_drill_result": "success",
					"training_drill_reason": "stage_reclaim",
					"metrics": {
						"success_rate": 0.5,
						"last_closest_blast_margin_px": 84.0,
						"last_ledge_option": "roll"
					}
				})
			)
			var option_label := str(hud.call("_resolve_training_drill_option_label", "roll"))
			_assert_true(drill_log.findn(option_label) != -1, "training log line surfaces Air & Edge option metrics")
			var previous_locale := TranslationServer.get_locale()
			TranslationServer.set_locale("zh")
			hud.call("set_training_options", {
				"enabled": true,
				"dummy_mode": "stand",
				"show_detail": true,
				"ruleset_profile": "duel",
				"throw_tech_assist_mode": "button_assist"
			})
			hud.call("set_training_data", {
				"event_type": "throw_tech",
				"attack_kind": "throw",
				"block_type": "throw",
				"guard_mode": "throw_break",
				"stun_frames": 0,
				"recovery_frames": 14,
				"stun_seconds": 0.0,
				"recovery_seconds": 0.23,
				"throw_tech_source": "light",
				"throw_tech_window_type": "assist"
			})
			var detail_label := hud.get_node_or_null("TrainingPanel/TrainingDetailLabel") as Label
			_assert_true(detail_label != null, "training hud exposes detail label for localized throw-tech detail")
			if detail_label != null:
				var tech_prefix := str(hud.call("_tr_or_fallback", "HUD_TRAINING_DETAIL_TECH_LABEL", "Tech"))
				_assert_true(detail_label.text.findn(tech_prefix) != -1, "training detail label localizes throw-tech prefix")
			_assert_true(str(hud.call("_resolve_training_drill_reason_label", "ring_out")) == "出界", "training drill ring-out reason localizes to Chinese")
			_assert_true(str(hud.call("_resolve_training_drill_reason_label", "ko")) == "KO 重置", "training drill KO reason localizes to Chinese")
			_assert_true(str(hud.call("_resolve_training_drill_reason_label", "ledge_recovery")) == "抓边", "training drill ledge recovery reason localizes to Chinese")
			_assert_true(str(hud.call("_resolve_training_drill_reason_label", "stage_recovery")) == "回台", "training drill stage recovery reason localizes to Chinese")
			_assert_true(str(hud.call("_resolve_training_drill_reason_label", "stage_reclaim")) == "上台", "training drill stage reclaim reason localizes to Chinese")
			_assert_true(str(hud.call("_resolve_training_drill_reason_label", "survived_launch")) == "存活", "training drill survival reason localizes to Chinese")
			_assert_true(str(hud.call("_resolve_training_drill_reason_label", "launch_denied")) == "击飞被化解", "training drill denied-launch reason localizes to Chinese")
			_assert_true(str(hud.call("_resolve_training_drill_label", "ledge_escape")) == "抓边脱困", "training drill label localizes to Chinese")
			_assert_true(str(hud.call("_resolve_training_drill_di_direction_label", "left_up")) == "左上", "training drill DI direction localizes to Chinese")
			_assert_true(str(hud.call("_resolve_training_drill_option_label", "roll")) == "翻滚", "training drill ledge option localizes to Chinese")
			TranslationServer.set_locale(previous_locale)
	if is_instance_valid(training_node):
		training_node.queue_free()
	await process_frame
	GameSettingsStore.set_onboarding_completed(previous_completed)
	GameSettingsStore.set_onboarding_hints_enabled(previous_hints_enabled)

func _test_training_sandbox_resets_on_ko_and_ring_out() -> void:
	var previous_settings := GameSettingsStore.get_onboarding_settings()
	var previous_completed := bool(previous_settings.get("completed", false))
	var previous_hints_enabled := bool(previous_settings.get("hints_enabled", true))
	GameSettingsStore.set_onboarding_completed(true)
	GameSettingsStore.set_onboarding_hints_enabled(false)
	var packed := load("res://scenes/Training.tscn")
	_assert_true(packed is PackedScene, "training scene loads for sandbox reset test")
	if packed is not PackedScene:
		GameSettingsStore.set_onboarding_completed(previous_completed)
		GameSettingsStore.set_onboarding_hints_enabled(previous_hints_enabled)
		return
	var training_node := (packed as PackedScene).instantiate()
	get_root().add_child(training_node)
	await process_frame
	await process_frame
	var p1 := training_node.get_node_or_null("Player1") as CharacterBody2D
	var p2 := training_node.get_node_or_null("Player2") as CharacterBody2D
	var hud := training_node.get_node_or_null("Hud")
	var spawn_points: Variant = training_node.get("spawn_points")
	_assert_true(p1 != null and p2 != null, "training sandbox reset test resolves both fighters")
	if p1 != null and p2 != null:
		training_node.call("_on_hud_training_options_changed", {
			"enabled": true,
			"dummy_mode": "stand",
			"show_detail": true,
			"ruleset_profile": "duel",
			"drill_id": "duel_core",
			"throw_tech_assist_mode": "throw_only"
		})
		await process_frame
		var duel_respawn := Vector2(570.0, 316.0)
		if typeof(spawn_points) == TYPE_DICTIONARY:
			var spawn_value: Variant = (spawn_points as Dictionary).get("p2", duel_respawn)
			if spawn_value is Vector2:
				duel_respawn = spawn_value
		if hud != null:
			hud.call("set_training_data", {
				"event_type": "hit",
				"attack_kind": "heavy",
				"attacker_key": "p1",
				"training_drill_rep_index": 0,
				"stun_frames": 18,
				"recovery_frames": 12,
				"advantage_frames": 6
			})
		p2.call("apply_damage", 999, Vector2(180, -24), 0.14, "heavy", {})
		await process_frame
		await process_frame
		var duel_drill_state := training_node.get("training_drill_state") as Dictionary
		_assert_true(not bool(training_node.get("match_over")), "training duel KO reset keeps sandbox active")
		_assert_true(p2.global_position.distance_to(duel_respawn) <= 4.0, "training duel KO reset respawns defender at drill spawn")
		_assert_true(int(p2.get("current_hp")) == 100, "training duel KO reset restores health for the next rep")
		_assert_true(str(duel_drill_state.get("last_result", "")) == "reset", "training duel KO reset records a drill reset outcome")
		_assert_true(str(duel_drill_state.get("reset_reason", "")) == "ko", "training duel KO reset records KO as the reset reason")
		_assert_true(int(duel_drill_state.get("rep_index", 0)) == 1, "training duel KO reset advances the drill rep counter")
		if hud != null:
			var summary_label := hud.get_node_or_null("TrainingPanel/TrainingSummaryLabel") as Label
			var detail_label := hud.get_node_or_null("TrainingPanel/TrainingDetailLabel") as Label
			_assert_true(summary_label != null, "training sandbox reset test resolves training summary label")
			_assert_true(detail_label != null, "training sandbox reset test resolves training detail label")
			if summary_label != null:
				var reset_label := str(hud.call("_resolve_training_drill_result_label", "reset"))
				var ko_label := str(hud.call("_resolve_training_drill_reason_label", "ko"))
				_assert_true(summary_label.text.findn(reset_label) != -1, "training summary surfaces drill reset outcome over stale hit data")
				_assert_true(summary_label.text.findn(ko_label) != -1, "training summary surfaces the drill reset reason over stale hit data")
			if detail_label != null:
				var ko_label := str(hud.call("_resolve_training_drill_reason_label", "ko"))
				_assert_true(detail_label.text.findn(ko_label) != -1, "training detail surfaces the latest drill reset reason over stale hit data")

		training_node.call("_on_hud_training_options_changed", {
			"enabled": true,
			"dummy_mode": "stand",
			"show_detail": true,
			"ruleset_profile": "platform",
			"drill_id": "recovery_route"
		})
		await process_frame
		await process_frame
		var platform_stage_right_x := float(training_node.get("stage_right_x"))
		var platform_stage_floor_y := float(training_node.get("stage_floor_y"))
		if hud != null:
			hud.call("set_training_data", {
				"event_type": "block",
				"attack_kind": "special",
				"attacker_key": "p1",
				"training_drill_rep_index": 0,
				"stun_frames": 9,
				"recovery_frames": 14,
				"advantage_frames": -5
			})
		p1.position = Vector2(1400.0, 300.0)
		p1.set("current_hp", 12)
		await process_frame
		await process_frame
		var platform_drill_state := training_node.get("training_drill_state") as Dictionary
		_assert_true(int((training_node.get("stocks") as Dictionary).get("p1", 0)) == int(training_node.get("stock_count")), "training ring-out resets the rep without consuming a stock")
		_assert_true(not bool(training_node.get("match_over")), "platform drill ring-out reset keeps training sandbox active")
		if hud != null:
			var training_percent := hud.get_node_or_null("CornerHud/P1Percent") as Label
			_assert_true(training_percent != null and training_percent.text.find("%") != -1, "training HUD shows damage percent")
		_assert_true(
			p1.global_position.x > platform_stage_right_x + 40.0 and p1.global_position.y < platform_stage_floor_y - 40.0,
			"platform drill ring-out reset returns fighter to the recovery-route start position"
		)
		_assert_true(int(p1.get("current_hp")) == 100, "platform drill ring-out reset restores health for the next rep")
		_assert_true(str(platform_drill_state.get("drill_id", "")) == "recovery_route", "platform drill sandbox keeps the explicit recovery drill id")
		_assert_true(str(platform_drill_state.get("last_result", "")) == "fail", "platform drill ring-out records a fail outcome")
		_assert_true(str(platform_drill_state.get("fail_reason", "")) == "ring_out", "platform drill ring-out records the fail reason")
		_assert_true(int(platform_drill_state.get("rep_index", 0)) == 1, "platform drill ring-out advances the drill rep counter")
		if hud != null:
			var summary_label := hud.get_node_or_null("TrainingPanel/TrainingSummaryLabel") as Label
			var detail_label := hud.get_node_or_null("TrainingPanel/TrainingDetailLabel") as Label
			if summary_label != null:
				var fail_label := str(hud.call("_resolve_training_drill_result_label", "fail"))
				var ring_out_label := str(hud.call("_resolve_training_drill_reason_label", "ring_out"))
				_assert_true(summary_label.text.findn(fail_label) != -1, "training summary surfaces drill fail outcome over stale platform hit data")
				_assert_true(summary_label.text.findn(ring_out_label) != -1, "training summary surfaces drill fail reason over stale platform hit data")
			if detail_label != null:
				var ring_out_label := str(hud.call("_resolve_training_drill_reason_label", "ring_out"))
				_assert_true(detail_label.text.findn(ring_out_label) != -1, "training detail surfaces the latest drill fail reason over stale platform hit data")
		p2.set("attack_state", "heavy")
		p2.set("attack_phase", "active")
		p2.set("hitstun_time", 0.18)
		p2.set("blockstun_time", 0.12)
		p2.set("velocity", Vector2(-84.0, -46.0))
		p1.set("current_hp", 12)
		p1.set("wake_invuln_time", 0.0)
		p1.call("apply_damage", 999, Vector2(180, -24), 0.14, "heavy", {})
		await process_frame
		await process_frame
		var platform_ko_state := training_node.get("training_drill_state") as Dictionary
		_assert_true(float(p2.get("wake_invuln_time")) > 0.0, "platform drill KO reset respawns the surviving dummy before the next rep")
		_assert_true(str(p2.get("attack_state")) == "", "platform drill KO reset clears stale dummy attack state")
		_assert_true(float(p2.get("hitstun_time")) <= 0.0, "platform drill KO reset clears stale dummy hitstun")
		_assert_true(float(p2.get("blockstun_time")) <= 0.0, "platform drill KO reset clears stale dummy blockstun")
		_assert_true(str(platform_ko_state.get("last_result", "")) == "reset", "platform drill KO reset still records a reset outcome")
		_assert_true(str(platform_ko_state.get("reset_reason", "")) == "ko", "platform drill KO reset records KO as the reset reason")
	if is_instance_valid(training_node):
		training_node.queue_free()
	await process_frame
	GameSettingsStore.set_onboarding_completed(previous_completed)
	GameSettingsStore.set_onboarding_hints_enabled(previous_hints_enabled)

func _test_air_edge_drills_have_rep_behaviors() -> void:
	var previous_settings := GameSettingsStore.get_onboarding_settings()
	var previous_completed := bool(previous_settings.get("completed", false))
	var previous_hints_enabled := bool(previous_settings.get("hints_enabled", true))
	GameSettingsStore.set_onboarding_completed(true)
	GameSettingsStore.set_onboarding_hints_enabled(false)
	var packed := load("res://scenes/Training.tscn")
	_assert_true(packed is PackedScene, "training scene loads for Air & Edge drill behavior test")
	if packed is not PackedScene:
		GameSettingsStore.set_onboarding_completed(previous_completed)
		GameSettingsStore.set_onboarding_hints_enabled(previous_hints_enabled)
		return
	var training_node := (packed as PackedScene).instantiate()
	get_root().add_child(training_node)
	await process_frame
	await process_frame
	var p1 := training_node.get_node_or_null("Player1") as CharacterBody2D
	var hud := training_node.get_node_or_null("Hud")
	var stage_right_x := float(training_node.get("stage_right_x"))
	var stage_floor_y := float(training_node.get("stage_floor_y"))
	_assert_true(p1 != null, "Air & Edge drill behavior test resolves player1")
	if p1 != null:
		training_node.call("_on_hud_training_options_changed", {
			"enabled": true,
			"dummy_mode": "stand",
			"show_detail": true,
			"ruleset_profile": "platform",
			"drill_id": "recovery_route"
		})
		await process_frame
		await process_frame
		_assert_true(p1.global_position.x > stage_right_x + 40.0, "recovery drill starts player1 offstage to the side of the platform")
		_assert_true(p1.global_position.x <= stage_right_x + 80.0, "recovery drill starts close enough to stage to teach routing instead of desperate scramble")
		_assert_true(p1.global_position.y <= stage_floor_y - 96.0, "recovery drill starts high enough to avoid immediate panic falloffs")
		p1.call("_start_ledge_hang", 1)
		await process_frame
		await process_frame
		var recovery_state := training_node.get("training_drill_state") as Dictionary
		var recovery_metrics := recovery_state.get("metrics", {}) as Dictionary
		_assert_true(str(recovery_state.get("last_result", "")) == "success", "recovery drill records success after a ledge grab")
		_assert_true(str(recovery_state.get("success_reason", "")) == "ledge_recovery", "recovery drill records ledge recovery as the success reason")
		_assert_true(int(recovery_metrics.get("success_count", 0)) == 1, "recovery drill metrics count a successful rep")
		_assert_true(absf(float(recovery_metrics.get("success_rate", 0.0)) - 1.0) < 0.001, "recovery drill metrics surface a 100% success rate after the opening rep")
		_assert_true(float(recovery_metrics.get("last_closest_blast_margin_px", -1.0)) >= 0.0, "recovery drill metrics capture the nearest blast-zone distance")
		if hud != null:
			hud.call("set_training_data", {
				"event_type": "block",
				"attack_kind": "heavy",
				"attacker_key": "p1",
				"training_drill_rep_index": 0,
				"stun_frames": 12,
				"recovery_frames": 9,
				"advantage_frames": -3
			})
			await process_frame
			var stun_label := hud.get_node_or_null("TrainingPanel/TrainingStunLabel") as Label
			var recovery_label := hud.get_node_or_null("TrainingPanel/TrainingRecoveryLabel") as Label
			var advantage_label := hud.get_node_or_null("TrainingPanel/TrainingAdvantageLabel") as Label
			var detail_label := hud.get_node_or_null("TrainingPanel/TrainingDetailLabel") as Label
			if stun_label != null:
				_assert_true(stun_label.text == str(hud.call("_resolve_training_drill_rate_label")), "Air & Edge HUD surfaces success-rate metrics instead of stale frame data")
			if recovery_label != null:
				_assert_true(recovery_label.text == str(hud.call("_resolve_training_drill_streak_label")), "Air & Edge HUD surfaces drill streak metrics")
			if advantage_label != null:
				_assert_true(advantage_label.text == str(hud.call("_resolve_training_drill_edge_label")), "Air & Edge HUD surfaces blast-margin metrics instead of frame advantage")
			if detail_label != null:
				var finish_label := str(hud.call("_resolve_training_drill_finish_label", "ledge"))
				_assert_true(detail_label.text.findn(finish_label) != -1, "Air & Edge detail surfaces recovery finish-state metrics")
		p1.position = Vector2(1400.0, 300.0)
		await process_frame
		await process_frame
		var recovery_fail_state := training_node.get("training_drill_state") as Dictionary
		var recovery_fail_metrics := recovery_fail_state.get("metrics", {}) as Dictionary
		_assert_true(int(recovery_fail_metrics.get("rep_total", 0)) == 2, "recovery drill metrics count both successful and failed reps")
		_assert_true(absf(float(recovery_fail_metrics.get("success_rate", 0.0)) - 0.5) < 0.001, "recovery drill metrics surface a mixed success rate after one success and one fail")
		_assert_true(str(recovery_fail_metrics.get("last_finish_state", "")) == "", "recovery drill clears the previous finish-state metric after a fail rep with no finish")
		if hud != null:
			var recovery_detail_label := hud.get_node_or_null("TrainingPanel/TrainingDetailLabel") as Label
			if recovery_detail_label != null:
				var stale_finish_label := str(hud.call("_resolve_training_drill_finish_label", "ledge"))
				_assert_true(recovery_detail_label.text.findn(stale_finish_label) == -1, "Air & Edge detail does not leak the previous finish-state metric into the latest fail rep")

		training_node.call("_on_hud_training_options_changed", {
			"enabled": true,
			"dummy_mode": "stand",
			"show_detail": true,
			"ruleset_profile": "platform",
			"drill_id": "ledge_escape"
		})
		await process_frame
		await process_frame
		_assert_true(bool(p1.get("is_ledge_hanging")), "ledge escape drill starts player1 in ledge hang")
		p1.call("_drop_from_ledge", true)
		p1.global_position = Vector2(stage_right_x - 96.0, stage_floor_y + 72.0)
		await process_frame
		await process_frame
		var ledge_fail_state := training_node.get("training_drill_state") as Dictionary
		_assert_true(str(ledge_fail_state.get("last_result", "")) != "success", "ledge escape drill does not award success while drifting below the stage")
		training_node.call("_on_hud_training_options_changed", {
			"enabled": true,
			"dummy_mode": "stand",
			"show_detail": false,
			"ruleset_profile": "platform",
			"drill_id": "recovery_route"
		})
		await process_frame
		await process_frame
		training_node.call("_on_hud_training_options_changed", {
			"enabled": true,
			"dummy_mode": "stand",
			"show_detail": true,
			"ruleset_profile": "platform",
			"drill_id": "ledge_escape"
		})
		await process_frame
		await process_frame
		_assert_true(bool(p1.get("is_ledge_hanging")), "ledge escape drill can reset after an under-stage drift when the sandbox rep is restarted")
		p1.call("_roll_getup_from_ledge")
		for _frame in range(12):
			await process_frame
			var current_ledge_state := training_node.get("training_drill_state") as Dictionary
			if str(current_ledge_state.get("last_result", "")) == "success":
				break
		var ledge_state := training_node.get("training_drill_state") as Dictionary
		var ledge_metrics := ledge_state.get("metrics", {}) as Dictionary
		_assert_true(str(ledge_state.get("last_result", "")) == "success", "ledge escape drill records success after reclaiming stage")
		_assert_true(str(ledge_state.get("success_reason", "")) == "stage_reclaim", "ledge escape drill records stage reclaim as the success reason")
		_assert_true(str(ledge_metrics.get("last_ledge_option", "")) == "roll", "ledge escape drill metrics remember the last ledge option that reclaimed stage")
		if hud != null:
			await process_frame
			var detail_label := hud.get_node_or_null("TrainingPanel/TrainingDetailLabel") as Label
			if detail_label != null:
				var option_label := str(hud.call("_resolve_training_drill_option_label", "roll"))
				_assert_true(detail_label.text.findn(option_label) != -1, "ledge escape detail surfaces the ledge-option outcome")

		training_node.call("_on_hud_training_options_changed", {
			"enabled": true,
			"dummy_mode": "stand",
			"show_detail": true,
			"ruleset_profile": "platform",
			"drill_id": "di_survival"
		})
		await process_frame
		await process_frame
		var di_runtime := training_node.get("training_drill_runtime") as Dictionary
		_assert_true(int(p1.get("current_hp")) == 44, "DI survival drill starts from a survivable mid-damage HP target")
		_assert_true(float(di_runtime.get("launch_delay_seconds", 0.0)) >= 0.30, "DI survival drill gives the player a readable launch warning before the rep starts")
		p1.set("wake_invuln_time", 0.0)
		p1.set("is_blocking", false)
		training_node.call("_trigger_di_survival_launch")
		var launch_seen := bool((training_node.get("training_drill_runtime") as Dictionary).get("launch_triggered", false))
		_assert_true(launch_seen, "DI survival drill launch helper arms the rep")
		if launch_seen:
			p1.call("_start_ledge_hang", 1)
			training_node.call("_update_di_survival_drill")
			await process_frame
			var di_state := training_node.get("training_drill_state") as Dictionary
			var di_metrics := di_state.get("metrics", {}) as Dictionary
			_assert_true(str(di_state.get("last_result", "")) == "success", "DI survival drill records success after surviving the launch")
			_assert_true(str(di_state.get("success_reason", "")) == "survived_launch", "DI survival drill records survived launch as the success reason")
			_assert_true(str(di_metrics.get("last_di_direction", "")) == "neutral", "DI survival drill metrics record the last DI direction snapshot")
			if hud != null:
				var detail_label := hud.get_node_or_null("TrainingPanel/TrainingDetailLabel") as Label
				if detail_label != null:
					var di_label := str(hud.call("_resolve_training_drill_di_direction_label", "neutral"))
					_assert_true(detail_label.text.findn(di_label) != -1, "DI survival detail surfaces the DI direction metric")

		training_node.call("_on_hud_training_options_changed", {
			"enabled": true,
			"dummy_mode": "stand",
			"show_detail": true,
			"ruleset_profile": "platform",
			"drill_id": "di_survival"
		})
		await process_frame
		await process_frame
		p1.set("facing", -1)
		p1.set("is_blocking", true)
		p1.set("wake_invuln_time", 0.0)
		training_node.call("_trigger_di_survival_launch")
		await process_frame
		await process_frame
		var denied_state := training_node.get("training_drill_state") as Dictionary
		var denied_runtime := training_node.get("training_drill_runtime") as Dictionary
		_assert_true(str(denied_state.get("last_result", "")) == "fail", "DI survival drill fails the rep when the scripted launch gets denied")
		_assert_true(str(denied_state.get("fail_reason", "")) == "launch_denied", "DI survival drill records launch denial when no real launch connects")
		_assert_true(not bool(denied_runtime.get("launch_triggered", false)), "DI survival drill does not arm success after a denied launch")
	if is_instance_valid(training_node):
		training_node.queue_free()
	await process_frame
	GameSettingsStore.set_onboarding_completed(previous_completed)
	GameSettingsStore.set_onboarding_hints_enabled(previous_hints_enabled)

func _test_character_visual_readability_tinting() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var p2 := setup.get("p2") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or p2 == null or host == null:
		return
	p1.call("_update_visual")
	p2.call("_update_visual")
	var p1_visual := p1.get_node_or_null("Visual")
	var p2_visual := p2.get_node_or_null("Visual")
	_assert_true(p1_visual is CanvasItem and p2_visual is CanvasItem, "player visuals resolve for readability tint test")
	if p1_visual is CanvasItem and p2_visual is CanvasItem:
		var c1 := (p1_visual as CanvasItem).modulate
		var c2 := (p2_visual as CanvasItem).modulate
		var tint_delta := absf(c1.r - c2.r) + absf(c1.g - c2.g) + absf(c1.b - c2.b)
		_assert_true(tint_delta > 0.06, "different character profiles produce distinct readability tint")
	host.queue_free()
	await process_frame

func _test_player_visual_fx_pipeline() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return
	p1.set("attack_state", "signature_a")
	p1.set("attack_phase", "startup")
	p1.call("_update_visual")
	var shadow := p1.get_node_or_null("GroundShadow")
	var aura := p1.get_node_or_null("AuraGlow")
	_assert_true(shadow is Sprite2D, "player visual fx pipeline creates ground shadow sprite")
	_assert_true(aura is Sprite2D, "player visual fx pipeline creates aura glow sprite")
	if shadow is Sprite2D:
		_assert_true((shadow as Sprite2D).modulate.a > 0.12, "ground shadow keeps readable grounding alpha")
	if aura is Sprite2D:
		_assert_true((aura as Sprite2D).visible, "signature startup enables aura glow")
		_assert_true((aura as Sprite2D).modulate.a > 0.10, "aura glow carries readable alpha during signature startup")
		var signature_a_tint := (aura as Sprite2D).modulate
		p1.set("attack_state", "signature_b")
		p1.set("attack_phase", "startup")
		p1.call("_update_visual")
		var signature_b_tint := (aura as Sprite2D).modulate
		var tint_shift := absf(signature_a_tint.r - signature_b_tint.r) + absf(signature_a_tint.g - signature_b_tint.g) + absf(signature_a_tint.b - signature_b_tint.b)
		_assert_true(tint_shift > 0.16, "different signature attacks surface distinct aura colors")
	host.queue_free()
	await process_frame

func _test_signature_visual_identity_pipeline() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return
	var mark_table := load("res://assets/data/characters/MarkZuckAttackTable.tres")
	var sam_table := load("res://assets/data/characters/SamAltmynAttackTable.tres")
	var peter_table := load("res://assets/data/characters/PeterThyellAttackTable.tres")
	var zef_table := load("res://assets/data/characters/ZefBezosAttackTable.tres")
	var bill_table := load("res://assets/data/characters/BillGeytzAttackTable.tres")
	var sundar_table := load("res://assets/data/characters/SundarPichoyAttackTable.tres")
	_assert_true(
		mark_table is Resource and sam_table is Resource and peter_table is Resource and zef_table is Resource and bill_table is Resource and sundar_table is Resource,
		"signature visual identity test loads story character tables"
	)
	if mark_table is not Resource or sam_table is not Resource or peter_table is not Resource or zef_table is not Resource or bill_table is not Resource or sundar_table is not Resource:
		host.queue_free()
		await process_frame
		return
	p1.set("use_external_attack_table", true)
	p1.set("attack_table_resource", mark_table)
	p1.call("_setup_attack_data")
	var mark_signature_a := p1.call("_resolve_signature_visual_context", "signature_a") as Dictionary
	var mark_signature_b := p1.call("_resolve_signature_visual_context", "signature_b") as Dictionary
	_assert_true(str(mark_signature_a.get("variant", "")) == "threads", "Mark signature A resolves the threads trail override")
	_assert_true(str(mark_signature_b.get("variant", "")) == "mirror", "Mark signature B resolves the mirrored rift override")
	p1.set("attack_table_resource", sam_table)
	p1.call("_setup_attack_data")
	var sam_signature_a := p1.call("_resolve_signature_visual_context", "signature_a") as Dictionary
	var sam_signature_b := p1.call("_resolve_signature_visual_context", "signature_b") as Dictionary
	var sam_ultimate := p1.call("_resolve_signature_visual_context", "ultimate") as Dictionary
	_assert_true(str(sam_signature_a.get("variant", "")) == "gpt_wave", "GPT Burst resolves the authored GPT wave trail variant")
	_assert_true(str(sam_signature_b.get("variant", "")) == "cutscene", "trap-style signatures resolve the cutscene glyph variant")
	_assert_true(str(sam_ultimate.get("variant", "")) == "cutscene_halo", "buff-style ultimates resolve the cinematic halo ring variant")
	p1.set("attack_table_resource", peter_table)
	p1.call("_setup_attack_data")
	var peter_signature_b := p1.call("_resolve_signature_visual_context", "signature_b") as Dictionary
	_assert_true(str(peter_signature_b.get("variant", "")) == "coup", "Peter signature B resolves the coup slash override")
	p1.set("attack_table_resource", zef_table)
	p1.call("_setup_attack_data")
	var zef_signature_a := p1.call("_resolve_signature_visual_context", "signature_a") as Dictionary
	var zef_signature_b := p1.call("_resolve_signature_visual_context", "signature_b") as Dictionary
	_assert_true(str(zef_signature_a.get("variant", "")) == "drone", "Prime Drone Fleet resolves the drone-style summon trail variant")
	_assert_true(str(zef_signature_b.get("landing_variant", "")) == "launch", "Zef rising signature carries launch landing traces")
	p1.set("attack_table_resource", bill_table)
	p1.call("_setup_attack_data")
	var bill_signature_b := p1.call("_resolve_signature_visual_context", "signature_b") as Dictionary
	_assert_true(str(bill_signature_b.get("variant", "")) == "azure_flood", "Bill signature B resolves the azure flood projectile variant")
	p1.set("attack_table_resource", sundar_table)
	p1.call("_setup_attack_data")
	var sundar_signature_b := p1.call("_resolve_signature_visual_context", "signature_b") as Dictionary
	_assert_true(str(sundar_signature_b.get("variant", "")) == "chrome", "Sundar signature B resolves the chrome rush slash variant")
	p1.call("_clear_transient_visual_fx")
	p1.set("attack_table_resource", peter_table)
	p1.call("_setup_attack_data")
	p1.call("_emit_landing_trace", 360.0, false, "signature_b")
	var transient_fx := p1.get("transient_visual_fx") as Array
	_assert_true(transient_fx.size() >= 2, "signature landing trace spawns primary and support transient fx nodes")
	var saw_coup := false
	var saw_board := false
	for fx_value in transient_fx:
		if typeof(fx_value) != TYPE_DICTIONARY:
			continue
		var fx := fx_value as Dictionary
		if str(fx.get("variant", "")) == "coup":
			saw_coup = true
		if str(fx.get("variant", "")) == "board":
			saw_board = true
	_assert_true(saw_coup, "landing trace keeps Peter's coup impact variant")
	_assert_true(saw_board, "landing trace appends Peter's board support glyph")
	host.queue_free()
	await process_frame

func _test_signature_showcase_autoplay_scene() -> void:
	var packed := load("res://scenes/debug/SignatureShowcaseAutoplay.tscn")
	_assert_true(packed is PackedScene, "signature showcase autoplay scene loads for deterministic visual review")

func _test_double_ko_resolution() -> void:
	var packed := load("res://scenes/Main.tscn")
	_assert_true(packed is PackedScene, "main scene loads for double-KO resolution test")
	if packed is not PackedScene:
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame
	var p1 := match_node.get_node_or_null("Player1")
	var p2 := match_node.get_node_or_null("Player2")
	_assert_true(p1 != null and p2 != null, "double-KO test can resolve both fighters")
	if p1 != null and p2 != null:
		match_node.set("stocks", {"p1": 1, "p2": 1})
		p1.set("current_hp", 0)
		p2.set("current_hp", 0)
		p1.emit_signal("defeated")
		await process_frame
		await process_frame
		var result_key := str(match_node.get("match_result_key"))
		_assert_true(result_key == "draw", "double-KO resolves to draw instead of winner override")
	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_player_damage_and_block_flow() -> void:
	var player_scene := load("res://scenes/Player.tscn")
	_assert_true(player_scene is PackedScene, "player scene is loadable")
	if player_scene is not PackedScene:
		return

	var host := Node2D.new()
	host.name = "TestHost"
	get_root().add_child(host)

	var p1 := (player_scene as PackedScene).instantiate() as CharacterBody2D
	var p2 := (player_scene as PackedScene).instantiate() as CharacterBody2D
	_assert_true(p1 != null and p2 != null, "can instantiate two players")
	if p1 == null or p2 == null:
		host.queue_free()
		await process_frame
		return

	p1.name = "Player1"
	p2.name = "Player2"
	p1.position = Vector2(100, 300)
	p2.position = Vector2(160, 300)
	p1.set("player_id", 1)
	p2.set("player_id", 2)
	p1.set("is_ai", false)
	p2.set("is_ai", false)
	p1.set("opponent_path", NodePath("../Player2"))
	p2.set("opponent_path", NodePath("../Player1"))

	host.add_child(p1)
	host.add_child(p2)
	await process_frame
	await process_frame

	var hp_before := int(p2.get("current_hp"))
	var hit_result: Dictionary = p2.call("apply_damage", 10, Vector2(120, -30), 0.12, "light", {})
	_assert_true(not bool(hit_result.get("blocked", false)), "light hit is not blocked by default")
	_assert_true(int(p2.get("current_hp")) == hp_before - 10, "light hit reduces hp by expected damage")

	p2.set("current_hp", 100)
	p2.set("hitstun_time", 0.0)
	p2.set("blockstun_time", 0.0)
	p2.set("is_knocked_down", false)
	p2.set("getup_time", 0.0)
	p2.set("wake_invuln_time", 0.0)
	p2.set("is_blocking", true)
	var block_meta := {
		"block_type": "mid",
		"air_blockable": true,
		"blockstun": 0.1
	}
	var block_result: Dictionary = p2.call("apply_damage", 10, Vector2(120, -20), 0.12, "light", block_meta)
	_assert_true(bool(block_result.get("blocked", false)), "blocking defender can block mid attack")
	_assert_true(int(p2.get("current_hp")) == 100, "light attack block deals zero chip")

	host.queue_free()
	await process_frame

func _test_throw_tech_and_ai_defense_windows() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var p2 := setup.get("p2") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or p2 == null or host == null:
		return

	p1.set("is_ai", false)
	p2.set("is_ai", false)
	_reset_throw_tech_target_state(p2)

	var throw_meta := {
		"throw_techable": true,
		"block_type": "throw",
		"air_blockable": false
	}

	_reset_throw_tech_target_state(p2)
	p2.call("_prime_throw_tech_buffer", "light")
	var duel_light_result: Dictionary = p2.call("apply_damage", 10, Vector2(110, -16), 0.12, "throw", throw_meta)
	_assert_true(not bool(duel_light_result.get("throw_teched", false)), "throw tech ignores light mashing unless button assist is on")

	_reset_throw_tech_target_state(p2)
	p2.call("_prime_throw_tech_buffer", "heavy")
	var duel_heavy_result: Dictionary = p2.call("apply_damage", 10, Vector2(110, -16), 0.12, "throw", throw_meta)
	_assert_true(not bool(duel_heavy_result.get("throw_teched", false)), "throw tech ignores heavy mashing unless button assist is on")

	_reset_throw_tech_target_state(p2)
	p2.call("_prime_throw_tech_buffer", "throw")
	var tech_result: Dictionary = p2.call("apply_damage", 10, Vector2(110, -16), 0.12, "throw", throw_meta)
	_assert_true(bool(tech_result.get("throw_teched", false)), "throw tech succeeds inside tighter input buffer window")
	_assert_true(str(tech_result.get("throw_tech_source", "")) == "throw", "throw tech records throw input as its source")
	var defender_velocity_value: Variant = p2.get("velocity")
	if defender_velocity_value is Vector2:
		_assert_true(absf((defender_velocity_value as Vector2).x) >= 108.0, "throw tech pushback resets the defender deeper into mid-range")

	_reset_throw_tech_target_state(p2)
	p2.call("_clear_throw_tech_buffer")
	var no_tech_result: Dictionary = p2.call("apply_damage", 10, Vector2(110, -16), 0.12, "throw", throw_meta)
	_assert_true(not bool(no_tech_result.get("throw_teched", false)), "throw tech fails when buffer is not primed")

	_reset_throw_tech_target_state(p2)
	p2.call("set_training_throw_tech_options", true, "button_assist")
	p2.call("_prime_throw_tech_buffer", "light")
	var assist_light_result: Dictionary = p2.call("apply_damage", 10, Vector2(110, -16), 0.12, "throw", throw_meta)
	_assert_true(bool(assist_light_result.get("throw_teched", false)), "training button assist allows light input to tech throws")
	_assert_true(str(assist_light_result.get("throw_tech_window_type", "")) == "assist", "training button assist records assist window metadata")

	_reset_throw_tech_target_state(p2)
	p2.call("set_training_throw_tech_options", true, "off")
	p2.call("_prime_throw_tech_buffer", "throw")
	var assist_off_result: Dictionary = p2.call("apply_damage", 10, Vector2(110, -16), 0.12, "throw", throw_meta)
	_assert_true(not bool(assist_off_result.get("throw_teched", false)), "training can disable throw-tech buffering entirely")

	p2.call("set_training_throw_tech_options", false, "throw_only")

	_reset_throw_tech_target_state(p1)
	_reset_throw_tech_target_state(p2)
	p1.call("_start_attack", "throw")
	p1.call("_update_attack", 0.08)
	p2.call("_start_spot_dodge")
	var dodge_throw_result: Dictionary = p2.call("apply_damage", 11, Vector2(180, -16), 0.24, "throw", throw_meta)
	_assert_true(bool(dodge_throw_result.get("ignored", false)), "spot dodge cleanly avoids throw attempts")
	p1.call("_update_attack", 0.08)
	var throw_data := p1.call("_get_attack_data", "throw") as Dictionary
	var whiff_recovery := float(p1.call("_get_attack_recovery_remaining_seconds", throw_data))
	_assert_true(whiff_recovery >= 0.18 and whiff_recovery < 0.30, "whiffed throw uses authored recovery")
	var whiff_training_info: Dictionary = p1.call("get_last_training_info")
	_assert_true(str(whiff_training_info.get("event_type", "")) == "throw_whiff", "throw whiff training event is recorded as soon as recovery starts")
	_assert_true(int(whiff_training_info.get("advantage_frames", 0)) < 0, "throw whiff training event preserves negative advantage during recovery")
	_assert_true(int(whiff_training_info.get("hp_before", -1)) == int(p1.get("current_hp")), "throw whiff training event records the attacker's current hp snapshot")
	_assert_true(int(whiff_training_info.get("hp_after", -1)) == int(p1.get("current_hp")), "throw whiff training event keeps hp_after aligned with unchanged health")
	p1.call("_record_training_exchange", "throw_whiff", "throw", throw_data, {}, false, 0, 0, 0)
	var fallback_training_info: Dictionary = p1.call("get_last_training_info")
	_assert_true(int(fallback_training_info.get("hp_before", -1)) == int(p1.get("current_hp")), "training exchange defaults missing hp_before to the current hp")
	_assert_true(int(fallback_training_info.get("hp_after", -1)) == int(p1.get("current_hp")), "training exchange defaults missing hp_after to the current hp")
	p2.set("dodge_time", 0.0)
	p2.call("_end_dodge_state")
	p1.call("_update_attack", 0.12)
	_assert_true(str(p1.get("attack_phase")) == "recovery", "throw stays in recovery after dodge invulnerability ends")
	_assert_true(bool(p2.call("_can_start_attack")), "defender can punish after dodging a throw")

	_reset_throw_tech_target_state(p1)
	_reset_throw_tech_target_state(p2)
	p1.call("_start_attack", "throw")
	p1.call("_update_attack", 0.08)
	var landed_throw_result: Dictionary = p2.call("apply_damage", 11, Vector2(180, -16), 0.24, "throw", throw_meta)
	_assert_true(not bool(landed_throw_result.get("throw_teched", false)), "landed throw test starts from an unteched grab")
	_assert_true(int(landed_throw_result.get("damage_total", 0)) > 0, "landed throw test confirms the defender actually took the throw")
	p1.set("attack_confirmed_hit", true)
	p1.call("_update_attack", 0.08)
	var landed_throw_recovery := float(p1.call("_get_attack_recovery_remaining_seconds", throw_data))
	_assert_true(landed_throw_recovery < 0.24, "landed throw keeps authored recovery instead of the whiff floor")

	_reset_throw_tech_target_state(p1)
	p1.call("_start_attack", "throw")
	p1.call("_update_attack", 0.08)
	p1.call("_on_attack_blocked", throw_data)
	var tech_recovery := float(p1.call("_get_attack_recovery_remaining_seconds", throw_data))
	_assert_true(tech_recovery >= 0.18 and tech_recovery < 0.28, "teched throw uses authored block recovery")
	p1.call("_record_training_exchange", "throw_tech", "throw", throw_data, {
		"throw_tech_source": "throw",
		"throw_tech_window_type": "throw"
	}, false, 0, 0, 11)
	p1.call("_update_attack", 0.40)
	var post_tech_training_info: Dictionary = p1.call("get_last_training_info")
	_assert_true(str(post_tech_training_info.get("event_type", "")) == "throw_tech", "throw tech feedback is not overwritten by whiff logging after recovery")

	p2.set("is_ai", true)
	p2.set("ai_style_profile", {
		"throw_tech_chance": 1.0,
		"block_chance": 0.32,
		"throw_bias": 1.0
	})
	_reset_throw_tech_target_state(p2)
	var ai_tech_result: Dictionary = p2.call("apply_damage", 10, Vector2(110, -16), 0.12, "throw", throw_meta)
	_assert_true(bool(ai_tech_result.get("throw_teched", false)), "ai throw tech uses profile-aware chance when explicitly configured")
	p2.call("set_training_throw_tech_options", true, "off")
	_reset_throw_tech_target_state(p2)
	var ai_training_off_result: Dictionary = p2.call("apply_damage", 10, Vector2(110, -16), 0.12, "throw", throw_meta)
	_assert_true(not bool(ai_training_off_result.get("throw_teched", false)), "training throw-tech off mode also disables ai techs in sandbox")
	p2.call("set_training_throw_tech_options", false, "throw_only")
	p2.set("ai_style_profile", {
		"block_chance": 0.20,
		"throw_bias": 0.72,
		"combo_pressure": 0.78
	})
	var low_ai_tech_chance := float(p2.call("_get_ai_throw_tech_chance"))
	p2.set("ai_style_profile", {
		"block_chance": 0.48,
		"throw_bias": 1.24,
		"combo_pressure": 0.40
	})
	var high_ai_tech_chance := float(p2.call("_get_ai_throw_tech_chance"))
	_assert_true(high_ai_tech_chance > low_ai_tech_chance, "ai throw-tech helper scales with defensive profile strength")
	p2.set("ai_block_time", 0.0)
	p2.set("is_blocking", false)
	p2.set("hitstun_time", 0.0)
	p2.set("blockstun_time", 0.0)
	p2.set("is_knocked_down", false)
	p2.set("getup_time", 0.0)
	p2.set("wake_invuln_time", 0.0)
	p2.set("ai_style_profile", {
		"block_chance": 1.0,
		"block_hold_time": 0.12
	})

	p1.set("attack_state", "heavy")
	p1.set("attack_phase", "startup")
	p1.set("attack_time", 0.02)
	p1.set("attack_startup_duration", 0.20)
	var early_block_roll := bool(p2.call("_should_ai_block", 40.0))
	_assert_true(not early_block_roll, "ai does not pre-block at very early startup")

	p2.set("ai_block_time", 0.0)
	p1.set("attack_time", 0.16)
	var late_startup_block_roll := bool(p2.call("_should_ai_block", 40.0))
	_assert_true(late_startup_block_roll, "ai can block when startup nears active threat")

	p2.set("ai_block_time", 0.0)
	p1.set("attack_phase", "active")
	var active_block_roll := bool(p2.call("_should_ai_block", 40.0))
	_assert_true(active_block_roll, "ai blocks reliably during active threat window")

	host.queue_free()
	await process_frame

func _test_knockback_growth_and_di_response() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var p2 := setup.get("p2") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or p2 == null or host == null:
		return

	p1.set("is_ai", false)
	p2.set("is_ai", false)
	p2.set("hitstun_time", 0.0)
	p2.set("blockstun_time", 0.0)
	p2.set("is_knocked_down", false)
	p2.set("getup_time", 0.0)
	p2.set("wake_invuln_time", 0.0)

	var base_knockback := Vector2(180.0, -88.0)
	p2.set("current_hp", 100)
	p2.call("apply_damage", 6, base_knockback, 0.12, "heavy", {})
	var low_damage_velocity := p2.get("velocity") as Vector2

	p2.set("hitstun_time", 0.0)
	p2.set("blockstun_time", 0.0)
	p2.set("is_knocked_down", false)
	p2.set("getup_time", 0.0)
	p2.set("wake_invuln_time", 0.0)
	p2.set("current_hp", 30)
	p2.call("apply_damage", 6, base_knockback, 0.12, "heavy", {})
	var high_damage_velocity := p2.get("velocity") as Vector2
	_assert_true(high_damage_velocity.length() > low_damage_velocity.length() + 8.0, "knockback growth scales with accumulated damage")

	p2.set("hitstun_time", 0.0)
	p2.set("blockstun_time", 0.0)
	p2.set("is_knocked_down", false)
	p2.set("getup_time", 0.0)
	p2.set("wake_invuln_time", 0.0)
	p2.set("current_hp", 90)
	p2.call("apply_damage", 4, base_knockback, 0.12, "heavy", {"di_override": Vector2(-1.0, 0.0)})
	var left_di_velocity := p2.get("velocity") as Vector2

	p2.set("hitstun_time", 0.0)
	p2.set("blockstun_time", 0.0)
	p2.set("is_knocked_down", false)
	p2.set("getup_time", 0.0)
	p2.set("wake_invuln_time", 0.0)
	p2.set("current_hp", 90)
	p2.call("apply_damage", 4, base_knockback, 0.12, "heavy", {"di_override": Vector2(1.0, 0.0)})
	var right_di_velocity := p2.get("velocity") as Vector2

	_assert_true(absf(left_di_velocity.x - right_di_velocity.x) > 18.0, "directional influence changes launch trajectory")
	_assert_true(absf(left_di_velocity.y - right_di_velocity.y) > 6.0, "directional influence affects vertical launch component")

	host.queue_free()
	await process_frame

func _test_hitstop_tier_resolution() -> void:
	var packed := load("res://scenes/Main.tscn")
	_assert_true(packed is PackedScene, "main scene loads for hitstop tier resolution test")
	if packed is not PackedScene:
		return
	var match_node := (packed as PackedScene).instantiate()
	get_root().add_child(match_node)
	await process_frame
	await process_frame

	var light_hitstop := float(match_node.call("_resolve_hitstop_duration", "light", false, 1))
	var heavy_hitstop := float(match_node.call("_resolve_hitstop_duration", "heavy_up", false, 1))
	var signature_hitstop := float(match_node.call("_resolve_hitstop_duration", "signature_b", false, 1))
	var ultimate_hitstop := float(match_node.call("_resolve_hitstop_duration", "ultimate", false, 1))
	_assert_true(heavy_hitstop > light_hitstop, "heavy hitstop tier is stronger than light tier")
	_assert_true(signature_hitstop > heavy_hitstop, "signature hitstop tier is stronger than heavy tier")
	_assert_true(ultimate_hitstop > signature_hitstop, "ultimate hitstop tier is strongest")

	var light_blockstop := float(match_node.call("_resolve_blockstop_duration", "light"))
	var ultimate_blockstop := float(match_node.call("_resolve_blockstop_duration", "ultimate"))
	_assert_true(ultimate_blockstop > light_blockstop, "blockstop tier scales up for ultimate attacks")

	if is_instance_valid(match_node):
		match_node.queue_free()
	await process_frame

func _test_skill_runtime_primitives() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var p2 := setup.get("p2") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or p2 == null or host == null:
		return

	var custom_table = AttackTableStore.new()
	custom_table.character_id = "runtime_test"
	custom_table.display_name = "Runtime Test"
	custom_table.attacks = {
		"light": _make_attack_template(6, "mid"),
		"heavy": _make_attack_template(12, "overhead"),
		"special": _make_attack_template(14, "low"),
		"throw": _make_attack_template(10, "throw", true),
		"signature_a": _make_skill_attack_with_effect("signature_a", "projectile", {
			"speed": 420.0,
			"duration": 0.9,
			"size": Vector2(24, 16),
			"knockback": Vector2(170, -55),
			"damage": 9
		}),
		"signature_b": _make_skill_attack_with_effect("signature_b", "mobility", {
			"mode": "dash",
			"speed": 300.0
		}),
		"signature_c": _make_skill_attack_with_effect("signature_c", "trap", {
			"duration": 1.0,
			"spawn_offset_x": 28.0,
			"size": Vector2(28, 18),
			"knockback": Vector2(130, -40),
			"damage": 7,
			"slow_seconds": 0.8,
			"slow_factor": 0.55
		}),
		"ultimate": _make_skill_attack_with_effect("ultimate", "buff", {
			"buff": {
				"duration": 2.5,
				"damage_multiplier": 1.35,
				"speed_multiplier": 1.2,
				"startup_multiplier": 0.85,
				"chip_bonus": 0.08
			}
		})
	}
	p1.call("apply_attack_table", custom_table)
	await process_frame

	p1.call("_start_attack", "signature_a")
	_assert_true(float(p1.call("get_skill_cooldown_remaining", "signature_a")) > 0.0, "signature cooldown starts after activation")
	_assert_true(not bool(p1.call("_can_trigger_attack_kind", "signature_a")), "cooldown prevents immediate re-use")

	p1.set("hype_meter", 100.0)
	p1.call("_start_attack", "ultimate")
	_assert_true(float(p1.call("get_hype_meter")) <= 0.001, "ultimate consumes full hype meter")

	p1.set("hype_meter", 0.0)
	_assert_true(not bool(p1.call("_can_trigger_attack_kind", "ultimate")), "ultimate blocked when hype is not full")
	p1.set("hype_meter", 100.0)
	p1.set("attack_state", "")
	p1.set("skill_cooldowns", {})
	p1.set("special_input_buffer_time", 0.08)
	p1.set("heavy_input_buffer_time", 0.08)
	_assert_true(bool(p1.call("_can_trigger_buffered_ultimate")), "ultimate chord input buffer supports leniency window")
	p1.call("_consume_ultimate_chord_buffer")
	var runtime_state_value: Variant = p1.call("get_runtime_status_snapshot")
	_assert_true(typeof(runtime_state_value) == TYPE_DICTIONARY, "runtime status snapshot is dictionary")
	if typeof(runtime_state_value) == TYPE_DICTIONARY:
		var runtime_state := runtime_state_value as Dictionary
		_assert_true(runtime_state.has("hype"), "runtime status snapshot includes hype")
		_assert_true(runtime_state.has("cooldowns"), "runtime status snapshot includes cooldown dictionary")

	var debuff_meta := {
		"silence_seconds": 1.2,
		"slow_seconds": 1.0,
		"slow_factor": 0.5,
		"root_seconds": 0.4
	}
	p2.call("apply_damage", 5, Vector2(120, -20), 0.1, "signature_a", debuff_meta)
	_assert_true(float(p2.get("status_silence_time")) > 0.0, "silence status applied from control meta")
	_assert_true(float(p2.get("status_slow_time")) > 0.0, "slow status applied from control meta")
	_assert_true(float(p2.get("status_root_time")) > 0.0, "root status applied from control meta")
	p1.set("attack_state", "")
	p1.call("_start_attack", "light")
	var locked_facing := int(p1.get("facing"))
	p2.position.x = p1.position.x - 36.0 if locked_facing > 0 else p1.position.x + 36.0
	p1.call("_update_facing")
	_assert_true(bool(p1.get("facing_locked")), "starting an attack locks facing direction")
	_assert_true(int(p1.get("facing")) == locked_facing, "facing remains stable while attack lock is active")

	p1.set("current_hp", 100)
	p2.set("current_hp", 100)
	p1.set("attack_state", "")
	p1.set("skill_cooldowns", {})
	p1.call("_start_attack", "signature_a")
	p1.call("_update_attack", 0.09)
	var entities := p1.get("skill_entities") as Array
	_assert_true(entities.size() > 0, "projectile effect spawns runtime entity")
	if entities.size() > 0:
		var first_entity := (entities[0] as Dictionary).duplicate(true)
		first_entity["position"] = p2.global_position + Vector2(0.0, -22.0)
		var overlaps := bool(p1.call("_skill_entity_hit_test", first_entity, p2))
		_assert_true(overlaps, "runtime projectile collision probe detects overlap")
		var payload := first_entity.get("payload", {}) as Dictionary
		p1.call("_apply_skill_entity_hit", p2, payload)
	_assert_true(int(p2.get("current_hp")) < 100, "runtime projectile entity can hit opponent")

	p1.position = Vector2(888.0, p1.position.y)
	p2.position = Vector2(899.0, p2.position.y)
	p1.call("_update_facing")
	p1.set("attack_state", "")
	p1.set("skill_cooldowns", {})
	p1.call("_start_attack", "signature_a")
	p1.call("_update_attack", 0.09)
	p1.call("_update_skill_entities", 0.25)
	var wall_entities := p1.get("skill_entities") as Array
	var wall_bound_ok := wall_entities.is_empty()
	if not wall_entities.is_empty():
		var wall_entry := wall_entities[0] as Dictionary
		var wall_pos_value: Variant = wall_entry.get("position", Vector2.ZERO)
		if wall_pos_value is Vector2:
			wall_bound_ok = (wall_pos_value as Vector2).x <= 900.0
	_assert_true(wall_bound_ok, "skill entities respect stage wall bounds")

	p1.position = Vector2(890.0, p1.position.y)
	p2.position = Vector2(899.0, p2.position.y)
	p1.set("facing", 1)
	p1.call("_apply_mobility_effect", {"mode": "teleport", "distance": 240.0})
	_assert_true(p1.global_position.x <= 888.0 + 0.001, "teleport mobility clamps at right stage bound")
	p1.position = Vector2(10.0, p1.position.y)
	p2.position = Vector2(0.0, p2.position.y)
	p1.set("facing", -1)
	p1.call("_apply_mobility_effect", {"mode": "teleport", "distance": 240.0})
	_assert_true(p1.global_position.x >= 12.0 - 0.001, "teleport mobility clamps at left stage bound")

	host.queue_free()
	await process_frame

func _test_motion_feel_primitives() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return

	p1.set("velocity", Vector2.ZERO)
	p1.call("_apply_horizontal_intent", 220.0, 0.016, 1.0, 1.0)
	var velocity_after_accel := p1.get("velocity") as Vector2
	_assert_true(velocity_after_accel.x > 0.0 and velocity_after_accel.x < 220.0, "horizontal acceleration ramps toward target speed")

	p1.set("velocity", Vector2(220.0, 0.0))
	p1.call("_apply_horizontal_intent", 0.0, 0.016, 1.0, 1.0)
	var velocity_after_decel := p1.get("velocity") as Vector2
	_assert_true(velocity_after_decel.x > 0.0 and velocity_after_decel.x < 220.0, "horizontal deceleration ramps down instead of snapping")

	p1.set("attack_state", "heavy")
	p1.set("attack_phase", "startup")
	var startup_speed := float(p1.call("_resolve_attack_animation_speed_scale", StringName("heavy")))
	p1.set("attack_phase", "active")
	var active_speed := float(p1.call("_resolve_attack_animation_speed_scale", StringName("heavy")))
	p1.set("attack_phase", "recovery")
	var recovery_speed := float(p1.call("_resolve_attack_animation_speed_scale", StringName("heavy")))
	_assert_true(startup_speed < active_speed and recovery_speed < active_speed, "attack animation speed follows startup/active/recovery pacing")

	p1.set("attack_state", "")
	p1.set("attack_phase", "")
	var neutral_speed := float(p1.call("_resolve_attack_animation_speed_scale", StringName("idle")))
	_assert_true(is_equal_approx(neutral_speed, 1.0), "neutral animation speed scale remains default")

	host.queue_free()
	await process_frame

func _test_directional_attack_variants() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var p2 := setup.get("p2") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or p2 == null or host == null:
		return
	_assert_true(bool(p1.call("_has_attack_kind", "light_up")), "runtime attack data includes light_up variant")
	_assert_true(bool(p1.call("_has_attack_kind", "light_down")), "runtime attack data includes light_down variant")
	_assert_true(bool(p1.call("_has_attack_kind", "heavy_up")), "runtime attack data includes heavy_up variant")
	_assert_true(bool(p1.call("_has_attack_kind", "heavy_down")), "runtime attack data includes heavy_down variant")
	var grounded := p1.is_on_floor()
	var neutral_light_expected := "light" if grounded else "light_air"
	var up_light_expected := "light_up" if grounded else "light_air"
	var down_light_expected := "light_down" if grounded else "light_air"
	var up_heavy_expected := "heavy_up" if grounded else "heavy_air"
	var down_heavy_expected := "heavy_down" if grounded else "heavy_air"
	_assert_true(str(p1.call("_resolve_basic_attack_variant", "light")) == neutral_light_expected, "neutral light input resolves to expected variant")
	p1.set("up_input_buffer_time", 0.08)
	_assert_true(str(p1.call("_resolve_basic_attack_variant", "light")) == up_light_expected, "up input resolves light to expected variant")
	p1.set("up_input_buffer_time", 0.0)
	p1.set("down_input_buffer_time", 0.08)
	_assert_true(str(p1.call("_resolve_basic_attack_variant", "light")) == down_light_expected, "down input resolves light to expected variant")
	p1.set("down_input_buffer_time", 0.0)
	p1.set("up_input_buffer_time", 0.08)
	_assert_true(str(p1.call("_resolve_basic_attack_variant", "heavy")) == up_heavy_expected, "up input resolves heavy to expected variant")
	p1.set("up_input_buffer_time", 0.0)
	p1.set("down_input_buffer_time", 0.08)
	_assert_true(str(p1.call("_resolve_basic_attack_variant", "heavy")) == down_heavy_expected, "down input resolves heavy to expected variant")
	_assert_true(str(p2.call("_resolve_input_action", "move_left")) == "p2_move_left", "player2 resolves movement action through dedicated input channel")
	_assert_true(InputMap.has_action("p2_move_left"), "player2 dedicated input actions are registered")
	host.queue_free()
	await process_frame

func _test_local_dual_gamepad_input_actions() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var p2 := setup.get("p2") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or p2 == null or host == null:
		return
	_assert_true(str(p1.call("_resolve_input_action", "move_left")) == "p1_move_left", "player1 resolves movement action through dedicated local channel")
	_assert_true(str(p2.call("_resolve_input_action", "move_left")) == "p2_move_left", "player2 resolves movement action through dedicated local channel")
	_assert_true(InputMap.has_action("p1_move_left"), "player1 dedicated input actions are registered")
	_assert_true(InputMap.has_action("p2_move_left"), "player2 dedicated input actions are registered")
	var p1_device_id := int(p1.get("local_gamepad_device"))
	var p2_device_id := int(p2.get("local_gamepad_device"))
	var p1_device_mapped := false
	var p2_device_mapped := false
	for event in InputMap.action_get_events("p1_move_left"):
		if event is InputEventJoypadButton and (event as InputEventJoypadButton).device == p1_device_id:
			p1_device_mapped = true
		elif event is InputEventJoypadMotion and (event as InputEventJoypadMotion).device == p1_device_id:
			p1_device_mapped = true
	for event in InputMap.action_get_events("p2_move_left"):
		if event is InputEventJoypadButton and (event as InputEventJoypadButton).device == p2_device_id:
			p2_device_mapped = true
		elif event is InputEventJoypadMotion and (event as InputEventJoypadMotion).device == p2_device_id:
			p2_device_mapped = true
	_assert_true(p1_device_mapped, "player1 local channel binds resolved gamepad device")
	_assert_true(p2_device_mapped, "player2 local channel binds resolved gamepad device")
	host.queue_free()
	await process_frame

func _test_forward_tap_triggers_ground_dash() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return
	p1.set("facing", 1)
	p1.set("is_dashing", false)
	p1.set("attack_state", "")
	p1.set("dash_cooldown_timer", 0.0)
	p1.set("hitstun_time", 0.0)
	p1.set("blockstun_time", 0.0)
	p1.set("is_knocked_down", false)
	p1.set("getup_time", 0.0)
	p1.set("shield_break_time", 0.0)
	p1.set("coyote_time", 0.08)
	p1.set("position", Vector2(200, 300))
	var floor := StaticBody2D.new()
	var floor_shape_node := CollisionShape2D.new()
	var floor_shape := RectangleShape2D.new()
	floor_shape.size = Vector2(900.0, 40.0)
	floor_shape_node.shape = floor_shape
	floor.add_child(floor_shape_node)
	floor.position = Vector2(450.0, 344.0)
	host.add_child(floor)
	await process_frame
	var forward_action := str(p1.call("_resolve_input_action", "move_right"))
	Input.action_press(forward_action, 1.0)
	p1.call("_process_player_input", 0.016)
	Input.action_release(forward_action)
	_assert_true(bool(p1.get("is_dashing")), "forward tap starts ground dash without dedicated dash button")
	host.queue_free()
	await process_frame

func _test_jump_leniency_and_fast_fall() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return

	_prepare_airborne_jump_test_player(p1, 1)
	p1.set("velocity", Vector2(0.0, 64.0))
	p1.set("coyote_time", 0.08)
	p1.set("jump_buffer_time", 0.10)
	var coyote_jump_triggered := bool(p1.call("_try_consume_buffered_jump"))
	_assert_true(coyote_jump_triggered, "coyote jump window consumes buffered jump input")
	var coyote_velocity_value: Variant = p1.get("velocity")
	if coyote_velocity_value is Vector2:
		var coyote_velocity := coyote_velocity_value as Vector2
		_assert_true(coyote_velocity.y <= -300.0, "coyote jump applies upward launch velocity")
	_assert_true(float(p1.get("jump_buffer_time")) <= 0.0, "jump buffer clears after successful jump")
	_assert_true(float(p1.get("coyote_time")) <= 0.0, "coyote timer is consumed by jump")

	p1.set("is_ai", false)
	p1.set("velocity", Vector2(0.0, 120.0))
	p1.set("fast_fall_active", false)
	p1.set("down_input_buffer_time", 0.0)
	p1.call("_apply_air_gravity", 0.10)
	var normal_fall_velocity := (p1.get("velocity") as Vector2).y

	p1.set("velocity", Vector2(0.0, 120.0))
	p1.set("fast_fall_active", false)
	p1.set("down_input_buffer_time", 0.08)
	p1.call("_apply_air_gravity", 0.10)
	var fast_fall_velocity := (p1.get("velocity") as Vector2).y
	_assert_true(bool(p1.get("fast_fall_active")), "down input in descent enables fast-fall state")
	_assert_true(fast_fall_velocity > normal_fall_velocity + 30.0, "fast-fall increases downward velocity versus normal gravity")

	host.queue_free()
	await process_frame

func _test_short_hop_jump_cut() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return

	_prepare_airborne_jump_test_player(p1, 1)
	p1.set("is_ai", false)
	p1.set("velocity", Vector2.ZERO)
	p1.set("coyote_time", 0.08)
	p1.set("jump_buffer_time", 0.10)
	var jump_started := bool(p1.call("_try_consume_buffered_jump"))
	_assert_true(jump_started, "jump cut test starts from successful buffered jump")
	_assert_true(bool(p1.get("jump_cut_available")), "successful jump enables jump-cut window")
	var before_cut := (p1.get("velocity") as Vector2).y
	p1.call("_apply_jump_cut")
	var after_cut := (p1.get("velocity") as Vector2).y
	_assert_true(after_cut > before_cut + 80.0, "releasing jump shortens ascent via jump-cut velocity")
	_assert_true(not bool(p1.get("jump_cut_available")), "jump-cut window is consumed after short-hop cut")

	host.queue_free()
	await process_frame

func _test_aerial_landing_lag_and_auto_cancel() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return

	p1.set("attack_state", "heavy")
	p1.set("attack_phase", "active")
	p1.set("attack_time", 0.02)
	p1.set("attack_recovery_duration", 0.26)
	p1.set("attack_started_in_air", true)
	p1.set("fast_fall_active", true)
	p1.set("landing_lag_time", 0.0)
	p1.call("_on_landed_from_air")
	var fast_fall_lag := float(p1.get("landing_lag_time"))
	_assert_true(fast_fall_lag >= 0.12, "aerial landing lag adds fast-fall penalty when not auto-canceled")
	_assert_true(str(p1.get("attack_state")) == "", "landing during aerial attack clears attack state")

	p1.set("attack_state", "heavy")
	p1.set("attack_phase", "startup")
	p1.set("attack_time", 0.01)
	p1.set("attack_started_in_air", true)
	p1.set("fast_fall_active", false)
	p1.set("landing_lag_time", 0.0)
	p1.call("_on_landed_from_air")
	var startup_auto_cancel_lag := float(p1.get("landing_lag_time"))
	_assert_true(startup_auto_cancel_lag <= 0.04, "startup landing uses low auto-cancel lag")

	p1.set("attack_state", "heavy")
	p1.set("attack_phase", "recovery")
	p1.set("attack_recovery_duration", 0.26)
	p1.set("attack_time", 0.20)
	p1.set("attack_started_in_air", true)
	p1.set("fast_fall_active", false)
	p1.set("landing_lag_time", 0.0)
	p1.call("_on_landed_from_air")
	var late_recovery_auto_cancel_lag := float(p1.get("landing_lag_time"))
	_assert_true(late_recovery_auto_cancel_lag <= 0.04, "late recovery landing enters auto-cancel window")

	p1.set("attack_state", "heavy")
	p1.set("attack_phase", "recovery")
	p1.set("attack_recovery_duration", 0.26)
	p1.set("attack_time", 0.05)
	p1.set("attack_started_in_air", true)
	p1.set("fast_fall_active", false)
	p1.set("landing_lag_time", 0.0)
	p1.call("_on_landed_from_air")
	var early_recovery_lag := float(p1.get("landing_lag_time"))
	_assert_true(early_recovery_lag > late_recovery_auto_cancel_lag + 0.06, "early recovery landing keeps full landing lag")

	p1.set("attack_state", "")
	p1.set("is_dashing", false)
	p1.set("is_knocked_down", false)
	p1.set("getup_time", 0.0)
	p1.set("hitstun_time", 0.0)
	p1.set("blockstun_time", 0.0)
	p1.set("landing_lag_time", 0.03)
	_assert_true(not bool(p1.call("_can_start_attack")), "landing lag blocks immediate grounded attack")
	p1.set("landing_lag_time", 0.0)
	_assert_true(bool(p1.call("_can_start_attack")), "attack can start again when landing lag expires")

	host.queue_free()
	await process_frame

func _test_shield_resource_and_break_flow() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return

	p1.set("shield_meter", 4.0)
	p1.set("is_blocking", true)
	p1.call("_apply_block_impact", 20, Vector2(120.0, 0.0), 0.12, "heavy", {"blockstun": 0.12})
	_assert_true(float(p1.get("shield_break_time")) > 0.80, "shield depletes into shield-break stun")
	_assert_true(not bool(p1.get("is_blocking")), "shield break exits block state")
	_assert_true(not bool(p1.call("_can_enter_block")), "shield break prevents immediate blocking")

	p1.call("_physics_process", 1.20)
	_assert_true(float(p1.get("shield_break_time")) <= 0.0, "shield break stun expires after duration")
	_assert_true(float(p1.get("shield_meter")) >= 30.0, "shield break restores minimum shield resource on recovery")

	p1.set("is_blocking", false)
	p1.set("shield_regen_delay", 0.0)
	p1.set("shield_meter", 50.0)
	p1.call("_update_shield_state", 0.50)
	_assert_true(float(p1.get("shield_meter")) > 50.0, "shield regenerates while idle")

	p1.set("shield_meter", 80.0)
	p1.set("shield_break_time", 0.0)
	p1.set("shield_broken", false)
	p1.set("is_blocking", true)
	p1.call("_update_shield_state", 0.50)
	_assert_true(float(p1.get("shield_meter")) < 80.0, "holding block drains shield over time")

	host.queue_free()
	await process_frame

func _test_defensive_dodge_layer() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return

	p1.set("current_hp", 100)
	p1.call("_start_spot_dodge")
	_assert_true(str(p1.get("dodge_state")) == "spot", "spot dodge enters dodge state")
	_assert_true(float(p1.get("dodge_time")) > 0.0, "spot dodge sets active dodge timer")
	var spot_result: Variant = p1.call("apply_damage", 12, Vector2(120.0, 0.0), 0.12, "light", {})
	if typeof(spot_result) == TYPE_DICTIONARY:
		_assert_true(bool((spot_result as Dictionary).get("ignored", false)), "spot dodge invulnerability ignores incoming hit")

	p1.call("_start_roll_dodge", -1)
	_assert_true(str(p1.get("dodge_state")) == "roll", "roll dodge enters roll state")
	var roll_velocity_value: Variant = p1.get("velocity")
	if roll_velocity_value is Vector2:
		_assert_true((roll_velocity_value as Vector2).x < -10.0, "roll dodge moves in requested direction")

	p1.set("air_dodge_available", true)
	var air_dodge_started := bool(p1.call("_start_air_dodge", 1.0, 0.0))
	_assert_true(air_dodge_started, "air dodge starts when resource is available")
	_assert_true(not bool(p1.get("air_dodge_available")), "air dodge consumes airtime dodge resource")
	var second_air_dodge := bool(p1.call("_start_air_dodge", 1.0, 0.0))
	_assert_true(not second_air_dodge, "air dodge cannot be started twice before refresh")

	p1.set("dodge_time", 0.12)
	_assert_true(not bool(p1.call("_can_start_attack")), "active dodge prevents attack startup")

	host.queue_free()
	await process_frame

func _test_double_jump_and_ledge_getup_options() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return

	_prepare_airborne_jump_test_player(p1, 1)
	p1.set("air_jumps_remaining", 1)
	p1.set("coyote_time", 0.0)
	p1.set("jump_buffer_time", 0.10)
	p1.set("velocity", Vector2.ZERO)
	_assert_true(bool(p1.call("_can_execute_jump")), "double jump test starts from a valid airborne jump state")
	var first_air_jump := bool(p1.call("_try_consume_buffered_jump"))
	_assert_true(first_air_jump, "air jump can be consumed when coyote is unavailable")
	_assert_true(int(p1.get("air_jumps_remaining")) == 0, "air jump use decrements remaining jump resource")
	p1.set("jump_buffer_time", 0.10)
	var second_air_jump := bool(p1.call("_try_consume_buffered_jump"))
	_assert_true(not second_air_jump, "air jump cannot be used again when resource is exhausted")

	p1.set("stage_left_x", 0.0)
	p1.set("stage_right_x", 900.0)
	p1.set("stage_floor_y", 340.0)
	p1.call("_start_ledge_hang", 1)
	_assert_true(bool(p1.get("is_ledge_hanging")), "ledge getup test enters ledge hang state")
	p1.call("_roll_getup_from_ledge")
	_assert_true(not bool(p1.get("is_ledge_hanging")), "ledge roll getup exits ledge hang")
	_assert_true(str(p1.get("dodge_state")) == "roll", "ledge roll getup transitions into roll dodge state")

	p1.call("_start_ledge_hang", -1)
	p1.set("attack_state", "")
	p1.call("_attack_getup_from_ledge")
	_assert_true(not bool(p1.get("is_ledge_hanging")), "ledge attack getup exits ledge hang")
	_assert_true(str(p1.get("attack_state")) == "light", "ledge attack getup starts grounded attack")

	host.queue_free()
	await process_frame

func _test_ai_behavior_profiles() -> void:
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return

	p1.set("is_ai", true)
	p1.set("hype_meter", 100.0)
	p1.set("skill_cooldowns", {})

	var travis_table := load("res://assets/data/characters/TravisKalanikAttackTable.tres")
	_assert_true(travis_table != null, "travis attack table loads for ai profile test")
	if travis_table == null:
		host.queue_free()
		await process_frame
		return
	p1.call("apply_attack_table", travis_table)
	await process_frame
	var travis_profile := p1.get("ai_style_profile") as Dictionary
	_assert_true(travis_profile.has("preferred_range"), "ai style profile contains preferred range")
	_assert_true(travis_profile.has("signature_bias"), "ai style profile contains signature bias")

	var close_weights_value: Variant = p1.call("_build_ai_attack_weight_map", 24.0)
	_assert_true(typeof(close_weights_value) == TYPE_DICTIONARY, "ai weight map builder returns dictionary")
	if typeof(close_weights_value) == TYPE_DICTIONARY:
		var close_weights := close_weights_value as Dictionary
		_assert_true(close_weights.has("light"), "close-range ai candidates include light")
		_assert_true(close_weights.has("heavy"), "close-range ai candidates include heavy")
		_assert_true(close_weights.has("signature_a"), "close-range ai candidates include signature skill")
		_assert_true(float(close_weights.get("heavy", 0.0)) > float(close_weights.get("signature_a", 0.0)), "rushdown profile favors heavy over signature at point-blank")

	var larry_table := load("res://assets/data/characters/LarryPagyrAttackTable.tres")
	_assert_true(larry_table != null, "larry attack table loads for ai profile test")
	if larry_table != null:
		p1.call("apply_attack_table", larry_table)
		await process_frame
		var far_weights_value: Variant = p1.call("_build_ai_attack_weight_map", 96.0)
		_assert_true(typeof(far_weights_value) == TYPE_DICTIONARY, "far-range ai weight map builder returns dictionary")
		if typeof(far_weights_value) == TYPE_DICTIONARY:
			var far_weights := far_weights_value as Dictionary
			_assert_true(far_weights.has("signature_a"), "far-range ai candidates include projectile signature")
			_assert_true(far_weights.has("heavy"), "far-range ai candidates keep heavy candidate")
			_assert_true(float(far_weights.get("signature_a", 0.0)) > float(far_weights.get("heavy", 0.0)), "zoning profile favors signature over heavy at long range")

	var selected_kind := str(p1.call("_select_ai_attack_kind", 54.0))
	_assert_true(selected_kind != "", "ai weighted selector can resolve an actionable attack kind")

	host.queue_free()
	await process_frame

func _spawn_test_players() -> Dictionary:
	var player_scene := load("res://scenes/Player.tscn")
	_assert_true(player_scene is PackedScene, "player scene is loadable for runtime tests")
	if player_scene is not PackedScene:
		return {}
	var host := Node2D.new()
	host.name = "SkillRuntimeHost"
	get_root().add_child(host)
	var p1 := (player_scene as PackedScene).instantiate() as CharacterBody2D
	var p2 := (player_scene as PackedScene).instantiate() as CharacterBody2D
	_assert_true(p1 != null and p2 != null, "runtime tests instantiate two players")
	if p1 == null or p2 == null:
		host.queue_free()
		await process_frame
		return {}
	p1.name = "Player1"
	p2.name = "Player2"
	p1.position = Vector2(120, 300)
	p2.position = Vector2(170, 300)
	p1.set("player_id", 1)
	p2.set("player_id", 2)
	p1.set("is_ai", false)
	p2.set("is_ai", false)
	p1.set("opponent_path", NodePath("../Player2"))
	p2.set("opponent_path", NodePath("../Player1"))
	host.add_child(p1)
	host.add_child(p2)
	await process_frame
	await process_frame
	return {"host": host, "p1": p1, "p2": p2}

func _prepare_airborne_jump_test_player(player: CharacterBody2D, air_jump_count: int = 1) -> void:
	if player == null:
		return
	player.set("position", Vector2(120.0, 160.0))
	player.set("current_hp", 100)
	player.set("shield_break_time", 0.0)
	player.set("dodge_state", "")
	player.set("dodge_time", 0.0)
	player.set("dodge_cooldown_time", 0.0)
	player.set("air_dodge_end_lag_time", 0.0)
	player.set("air_dodge_available", true)
	player.set("is_ledge_hanging", false)
	player.set("ledge_side", 0)
	player.set("ledge_hold_time", 0.0)
	player.set("ledge_regrab_lock_time", 0.0)
	player.set("landing_lag_time", 0.0)
	player.set("status_root_time", 0.0)
	player.set("is_knocked_down", false)
	player.set("getup_time", 0.0)
	player.set("hitstun_time", 0.0)
	player.set("blockstun_time", 0.0)
	player.set("jump_buffer_time", 0.0)
	player.set("coyote_time", 0.0)
	player.set("velocity", Vector2.ZERO)
	player.set("air_jumps_remaining", clampi(air_jump_count, 0, 1))

func _resolve_test_player_half_width(player: CharacterBody2D) -> float:
	if player != null and player.has_node("CollisionShape2D"):
		var shape_node := player.get_node("CollisionShape2D") as CollisionShape2D
		if shape_node != null and shape_node.shape is RectangleShape2D:
			return (shape_node.shape as RectangleShape2D).size.x * 0.5
	return 12.0

func _resolve_test_attack_contact_distance(attacker: CharacterBody2D, target: CharacterBody2D, attack_kind: String) -> float:
	if attacker == null or target == null:
		return 0.0
	var attack_value: Variant = attacker.call("_get_attack_data", attack_kind)
	if typeof(attack_value) != TYPE_DICTIONARY:
		return 0.0
	var attack_data := attack_value as Dictionary
	var hitbox_size_value: Variant = attack_data.get("hitbox_size_ground", Vector2(26, 18))
	var hitbox_offset_value: Variant = attack_data.get("hitbox_offset_ground", Vector2(22, 0))
	var hitbox_size := hitbox_size_value as Vector2 if hitbox_size_value is Vector2 else Vector2(26, 18)
	var hitbox_offset := hitbox_offset_value as Vector2 if hitbox_offset_value is Vector2 else Vector2(22, 0)
	return absf(hitbox_offset.x) + (hitbox_size.x * 0.5) + _resolve_test_player_half_width(target)

func _reset_throw_tech_target_state(player: CharacterBody2D) -> void:
	if player == null:
		return
	player.set("current_hp", 100)
	player.set("hitstun_time", 0.0)
	player.set("blockstun_time", 0.0)
	player.set("is_knocked_down", false)
	player.set("knockdown_time", 0.0)
	player.set("getup_time", 0.0)
	player.set("wake_invuln_time", 0.0)
	player.set("velocity", Vector2.ZERO)
	player.call("_clear_throw_tech_buffer")

func _make_attack_template(damage: int, block_type: String, throw_techable: bool = false) -> Dictionary:
	return {
		"startup": 0.07,
		"active": 0.10,
		"recovery": 0.18,
		"block_recovery": 0.21,
		"damage": damage,
		"hitstun": 0.14,
		"blockstun": 0.11,
		"cancel_on_hit": true,
		"cancel_on_block": true,
		"cancel_options": ["light", "heavy", "signature_a"],
		"block_type": block_type,
		"air_blockable": block_type != "throw",
		"throw_techable": throw_techable,
		"knockback_ground": Vector2(165, -62),
		"knockback_air": Vector2(130, -94),
		"hitbox_size_ground": Vector2(28, 18),
		"hitbox_size_air": Vector2(24, 16),
		"hitbox_offset_ground": Vector2(24, -2),
		"hitbox_offset_air": Vector2(20, -8)
	}

func _make_skill_attack_with_effect(kind: String, effect_type: String, effect_payload: Dictionary) -> Dictionary:
	var attack := _make_attack_template(10, "mid")
	attack["cancel_on_hit"] = false
	attack["cancel_on_block"] = false
	attack["cancel_options"] = []
	attack["cooldown"] = 1.0 if kind != "ultimate" else 6.0
	attack["effect"] = {"type": effect_type}
	var effect_dict := attack["effect"] as Dictionary
	for key in effect_payload.keys():
		effect_dict[key] = effect_payload[key]
	attack["effect"] = effect_dict
	return attack

func _test_wave1_vertical_slice_skills() -> void:
	var wave1_paths := [
		"res://assets/data/characters/ElonMvskAttackTable.tres",
		"res://assets/data/characters/MarkZuckAttackTable.tres",
		"res://assets/data/characters/SamAltmynAttackTable.tres",
		"res://assets/data/characters/PeterThyellAttackTable.tres"
	]
	for path in wave1_paths:
		var resource := load(path)
		_assert_true(resource != null, "wave1 table loads: %s" % path)
		if resource == null:
			continue
		var attacks := _resolve_attacks_dictionary(resource)
		for key in ["signature_a", "signature_b", "signature_c", "ultimate"]:
			_assert_true(attacks.has(key), "%s includes %s" % [path, key])
			if not attacks.has(key):
				continue
			var entry_value: Variant = attacks[key]
			_assert_true(typeof(entry_value) == TYPE_DICTIONARY, "%s.%s is dictionary" % [path, key])
			if typeof(entry_value) != TYPE_DICTIONARY:
				continue
			var entry := entry_value as Dictionary
			_assert_true(float(entry.get("cooldown", 0.0)) > 0.0, "%s.%s has cooldown" % [path, key])
			var has_behavior: bool = entry.has("effect") or entry.has("control") or key == "ultimate"
			_assert_true(has_behavior, "%s.%s has special behavior payload" % [path, key])

	var setup := await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return
	for path in wave1_paths:
		var resource := load(path)
		if resource == null:
			continue
		p1.call("apply_attack_table", resource)
		await process_frame
		for key in ["signature_a", "signature_b", "signature_c"]:
			p1.set("attack_state", "")
			p1.set("skill_cooldowns", {})
			p1.call("_start_attack", key)
			_assert_true(str(p1.get("attack_state")) == key, "%s can start %s" % [path, key])
		p1.set("attack_state", "")
		p1.set("skill_cooldowns", {})
		p1.set("hype_meter", 100.0)
		p1.call("_start_attack", "ultimate")
		_assert_true(str(p1.get("attack_state")) == "ultimate", "%s can start ultimate with full hype" % path)
	host.queue_free()
	await process_frame

func _test_full_roster_signature_coverage() -> void:
	var roster_paths := [
		"res://assets/data/characters/ElonMvskAttackTable.tres",
		"res://assets/data/characters/MarkZuckAttackTable.tres",
		"res://assets/data/characters/SamAltmynAttackTable.tres",
		"res://assets/data/characters/PeterThyellAttackTable.tres",
		"res://assets/data/characters/ZefBezosAttackTable.tres",
		"res://assets/data/characters/BillGeytzAttackTable.tres",
		"res://assets/data/characters/SundarPichoyAttackTable.tres",
		"res://assets/data/characters/JensenHwangAttackTable.tres",
		"res://assets/data/characters/LarryPagyrAttackTable.tres",
		"res://assets/data/characters/SergeyBrinnAttackTable.tres",
		"res://assets/data/characters/SatyaNadelloAttackTable.tres",
		"res://assets/data/characters/TimCukeAttackTable.tres",
		"res://assets/data/characters/JackDorseeAttackTable.tres",
		"res://assets/data/characters/TravisKalanikAttackTable.tres",
		"res://assets/data/characters/ReedHestingsAttackTable.tres",
		"res://assets/data/characters/SteveJobzAttackTable.tres"
	]
	var setup := await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 == null or host == null:
		return
	for path in roster_paths:
		var table := load(path) as Resource
		_assert_true(table != null, "roster table loads: %s" % path)
		if table == null:
			continue
		p1.call("apply_attack_table", table)
		await process_frame
		for key in ["signature_a", "signature_b", "signature_c", "ultimate"]:
			_assert_true(bool(p1.call("_has_attack_kind", key)), "%s has runtime %s" % [path, key])
		p1.set("attack_state", "")
		p1.set("skill_cooldowns", {})
		p1.call("_start_attack", "signature_a")
		_assert_true(str(p1.get("attack_state")) == "signature_a", "%s runtime can start signature_a" % path)
		p1.set("attack_state", "")
		p1.set("skill_cooldowns", {})
		p1.set("hype_meter", 100.0)
		p1.call("_start_attack", "ultimate")
		_assert_true(str(p1.get("attack_state")) == "ultimate", "%s runtime can start ultimate" % path)
	host.queue_free()
	await process_frame

func _test_hud_corners_fit_the_viewport() -> void:
	var corners := load("res://scripts/hud/HudCorners.gd")
	_assert_true(corners != null, "hud corners script loads")
	if corners == null:
		return
	var cold: Color = corners.percent_color(0)
	var hot: Color = corners.percent_color(100)
	_assert_true(is_equal_approx(cold.r, corners.PERCENT_WHITE.r), "zero damage uses the white endpoint")
	_assert_true(is_equal_approx(hot.r, corners.PERCENT_RED.r) and hot.g < cold.g, "full damage uses the red endpoint")
	var idle: String = corners.secondary_line({}, {"hype": "Hype", "cooldown": "CD A%s B%s DS%s U%s", "shield": "SH", "item": "Item"})
	_assert_true(idle == "", "a resting fighter hides hype, cooldowns, a full shield, and an empty item")
	var active: String = corners.secondary_line({
		"hype": 12.0,
		"cooldowns": {"signature_a": 1.5},
		"shield": 80.0,
		"shield_max": 100.0,
		"loadout_item_charges": 2
	}, {"hype": "Hype", "cooldown": "CD A%s B%s DS%s U%s", "shield": "SH", "item": "Item"})
	_assert_true(active.find("Hype 12") >= 0 and active.find("1.5") >= 0 and active.find("Item 2") >= 0 and active.find("SH 80") >= 0, "live secondary info stays: %s" % active)
	for size in [Vector2(1024, 576), Vector2(1280, 720), Vector2(1920, 1080)]:
		var placed: Dictionary = corners.layout(size)
		var p1: Dictionary = placed.get("p1", {})
		var p2: Dictionary = placed.get("p2", {})
		var dialogue: Rect2 = placed.get("dialogue", Rect2())
		var timer: Rect2 = placed.get("timer", Rect2())
		var shift := maxf(0.0, size.x - 640.0)
		var center := shift * 0.5
		var pause := Rect2(160.0 + center, 70.0, 320.0, 260.0)
		var banner := Rect2(150.0 + center, 168.0, 340.0, 46.0)
		for side_name in ["p1", "p2"]:
			var cluster: Dictionary = placed.get(side_name, {})
			var card: Rect2 = cluster.get("card", Rect2())
			var percent: Rect2 = cluster.get("percent", Rect2())
			_assert_true(card.position.x >= -1.0 and card.end.x <= size.x + 1.0, "%s card stays inside %s" % [side_name, size])
			_assert_true(card.end.y <= 144.0, "%s card ends above the training panel at %s" % [side_name, size])
			_assert_true(percent.size.x >= 70.0 and int(cluster.get("percent_size", 0)) >= 28, "%s percent stays readable at %s" % [side_name, size])
			_assert_true(not card.intersects(dialogue, true), "%s card clears the dialogue bar at %s" % [side_name, size])
			_assert_true(not card.intersects(pause, true), "%s card clears the pause panel at %s" % [side_name, size])
			_assert_true(not card.intersects(banner, true), "%s card clears the result banner at %s" % [side_name, size])
		_assert_true(absf(timer.get_center().x - size.x * 0.5) < 1.0, "timer stays centred at %s" % size)
		_assert_true(p1.get("card", Rect2()).position.x < size.x * 0.5 and p2.get("card", Rect2()).end.x > size.x * 0.5, "P1 stays left and P2 stays right at %s" % size)
	_assert_true(corners.OUTLINE_SIZE >= 4, "percent keeps a dark outline over bright bokeh")
	var packed := load("res://scenes/ui/Hud.tscn")
	_assert_true(packed is PackedScene, "hud scene loads for corner layout")
	if packed is not PackedScene:
		return
	var hud_node := (packed as PackedScene).instantiate()
	get_root().add_child(hud_node)
	await process_frame
	_assert_true(hud_node.get_node_or_null("P1HpLabel") == null, "the debug damage strip is gone")
	_assert_true(hud_node.get_node_or_null("CornerHud/Tag") == null, "the layout name is not drawn")
	hud_node.call("set_character_profiles", {"display_name": "Elon Mvsk"}, {"display_name": "Mark Zuck"})
	hud_node.call("set_stock_cap", 3)
	hud_node.call("set_health", 100, 100)
	hud_node.call("set_stocks", 3, 2)
	hud_node.call("set_health", 100, 30)
	var percent_label := hud_node.get_node_or_null("CornerHud/P2Percent") as Label
	_assert_true(percent_label != null and percent_label.text == "70%", "corners shows 70%")
	_assert_true(percent_label != null and percent_label.scale.x > 1.0 + corners.POP_SCALE * 0.9, "percent pops on the hit")
	var name_label := hud_node.get_node_or_null("CornerHud/P1Name") as Label
	_assert_true(name_label != null and name_label.text == "Elon Mvsk", "corners shows the fighter name")
	var filled := 0
	var empty := 0
	for index in 3:
		var swatch := hud_node.get_node_or_null("CornerHud/P2Stock%d" % index) as ColorRect
		_assert_true(swatch != null and swatch.visible, "corners shows stock %d" % index)
		if swatch != null and swatch.color.a > 0.8:
			filled += 1
		elif swatch != null:
			empty += 1
	_assert_true(filled == 2 and empty == 1, "corners shows one lost stock")
	hud_node.call("set_result", "Elon Mvsk wins")
	var result := hud_node.get_node_or_null("ResultLabel") as CanvasItem
	_assert_true(result != null and result.visible, "corners keeps the result banner")
	hud_node.call("set_pause_visible", true)
	var pause_panel := hud_node.get_node_or_null("PausePanel") as CanvasItem
	_assert_true(pause_panel != null and pause_panel.visible, "corners keeps the pause panel")
	hud_node.call("set_pause_visible", false)
	hud_node.call("show_dialogue_line", "Terms were accepted.", 2.0)
	var dialogue_label := hud_node.get_node_or_null("DialogueLabel") as CanvasItem
	_assert_true(dialogue_label != null and dialogue_label.visible, "corners keeps the dialogue bar")
	var pause_node := hud_node.get_node_or_null("PausePanel")
	var dialogue_node := hud_node.get_node_or_null("DialogueLabel")
	_assert_true(pause_node != null and dialogue_node != null and dialogue_node.get_index() > pause_node.get_index(), "dialogue stays in front of the pause panel")
	if is_instance_valid(hud_node):
		hud_node.queue_free()
	await process_frame

func _test_result_banner_clears_stat_rows() -> void:
	var packed := load("res://scenes/ui/Hud.tscn")
	_assert_true(packed is PackedScene, "hud scene loads for result banner layout")
	if packed is not PackedScene:
		return
	var hud_node := (packed as PackedScene).instantiate()
	get_root().add_child(hud_node)
	await process_frame
	hud_node.call("set_result", "Player 1 wins")
	var hud_width := hud_node.get_viewport().get_visible_rect().size.x
	var timer_label := hud_node.get_node_or_null("TimerLabel") as Control
	var timer_mid := (timer_label.offset_left + timer_label.offset_right) * 0.5
	_assert_true(absf(timer_mid - hud_width * 0.5) < 40.0, "timer is centred on the viewport")
	var result_label := hud_node.get_node_or_null("ResultLabel") as Control
	var result_mid := (result_label.offset_left + result_label.offset_right) * 0.5
	_assert_true(absf(result_mid - hud_width * 0.5) < 40.0, "result banner is centred on the viewport")
	var blocked := ["P1Card", "P2Card", "P1Percent", "P2Percent", "DialogueLabel"]
	for node_name in ["ResultChip", "ResultLabel"]:
		var banner := _hud_offset_rect(hud_node.get_node_or_null(node_name))
		_assert_true(banner.position.y >= 168.0, "%s sits below the corner blocks" % node_name)
		for blocked_name in blocked:
			var other_node := hud_node.get_node_or_null(blocked_name)
			if other_node == null:
				other_node = hud_node.get_node_or_null("CornerHud/%s" % blocked_name)
			var other := _hud_offset_rect(other_node)
			_assert_true(not banner.intersects(other, true), "%s does not cover %s" % [node_name, blocked_name])
	hud_node.call("set_pause_visible", true)
	var pause_rect := _hud_offset_rect(hud_node.get_node_or_null("PausePanel"))
	for blocked_name in ["P1Card", "P2Card"]:
		var card := _hud_offset_rect(hud_node.get_node_or_null("CornerHud/%s" % blocked_name))
		_assert_true(not pause_rect.intersects(card, true), "pause panel does not cover %s" % blocked_name)
	if is_instance_valid(hud_node):
		hud_node.queue_free()
	await process_frame

func _test_versus_result_offers_rematch_and_menu() -> void:
	var packed := load("res://scenes/ui/Hud.tscn")
	_assert_true(packed is PackedScene, "hud scene loads for versus result actions")
	if packed is not PackedScene:
		return
	var hud_node := (packed as PackedScene).instantiate()
	get_root().add_child(hud_node)
	await process_frame
	hud_node.call("set_result", "Player 1 Wins")
	var rematch_button := hud_node.get_node_or_null("ResultRematchButton") as Button
	var menu_button := hud_node.get_node_or_null("ResultMenuButton") as Button
	var pause_panel := hud_node.get_node_or_null("PausePanel") as CanvasItem
	var result_label := hud_node.get_node_or_null("ResultLabel") as Label
	var result_chip := hud_node.get_node_or_null("ResultChip") as CanvasItem
	_assert_true(rematch_button != null and not rematch_button.visible, "a plain result hides rematch")
	_assert_true(menu_button != null and not menu_button.visible, "a plain result hides back to menu")
	_assert_true(pause_panel != null and not pause_panel.visible, "a plain result leaves the pause panel hidden")
	_assert_true(result_label != null and result_label.text == "Player 1 Wins", "a plain result keeps the winner line")
	hud_node.call("set_result", "Player 1 Wins", true)
	_assert_true(rematch_button != null and rematch_button.visible and not rematch_button.disabled, "versus result shows an enabled rematch button")
	_assert_true(menu_button != null and menu_button.visible and not menu_button.disabled, "versus result shows an enabled menu button")
	_assert_true(rematch_button != null and rematch_button.text == "Rematch", "rematch button reads Rematch")
	_assert_true(menu_button != null and menu_button.text == "Back to Menu", "menu button reads Back to Menu")
	_assert_true(pause_panel != null and not pause_panel.visible, "versus result leaves the pause panel hidden")
	_assert_true(result_chip != null and result_chip.visible, "versus result keeps the result chip")
	var restart_hits: Array[int] = [0]
	var menu_hits: Array[int] = [0]
	hud_node.connect("restart_requested", _note_result_signal.bind(restart_hits))
	hud_node.connect("menu_requested", _note_result_signal.bind(menu_hits))
	if rematch_button != null:
		rematch_button.pressed.emit()
	if menu_button != null:
		menu_button.pressed.emit()
	_assert_true(restart_hits[0] == 1, "rematch emits restart_requested once")
	_assert_true(menu_hits[0] == 1, "back to menu emits menu_requested once")
	hud_node.call("set_result", "")
	_assert_true(result_chip != null and not result_chip.visible, "an empty result hides the chip")
	_assert_true(rematch_button != null and not rematch_button.visible, "an empty result hides rematch")
	_assert_true(menu_button != null and not menu_button.visible, "an empty result hides back to menu")
	TranslationServer.set_locale("zh")
	await process_frame
	hud_node.call("set_result", "Player 1 Wins", true)
	_assert_true(rematch_button != null and rematch_button.text == "再战", "rematch localizes to 再战")
	_assert_true(menu_button != null and menu_button.text == "返回菜单", "menu button reuses the Chinese pause label")
	TranslationServer.set_locale("en")
	if is_instance_valid(hud_node):
		hud_node.queue_free()
	await process_frame

	var main_packed := load("res://scenes/Main.tscn")
	_assert_true(main_packed is PackedScene, "main scene loads for versus result actions")
	if main_packed is PackedScene:
		var match_node := (main_packed as PackedScene).instantiate()
		get_root().add_child(match_node)
		await process_frame
		await process_frame
		await _spend_p2_last_stock(match_node)
		var main_rematch := match_node.get_node_or_null("Hud/ResultRematchButton") as Button
		var main_menu := match_node.get_node_or_null("Hud/ResultMenuButton") as Button
		var main_pause := match_node.get_node_or_null("Hud/PausePanel") as CanvasItem
		var main_label := match_node.get_node_or_null("Hud/ResultLabel") as Label
		_assert_true(main_rematch != null and main_rematch.visible, "a finished local match shows rematch")
		_assert_true(main_menu != null and main_menu.visible, "a finished local match shows back to menu")
		_assert_true(main_pause != null and not main_pause.visible, "a finished local match leaves the pause panel hidden")
		_assert_true(main_label != null and main_label.text.strip_edges() != "", "a finished local match shows a winner line")
		if is_instance_valid(match_node):
			match_node.queue_free()
		await process_frame

	SessionStateStore.set_value(SessionKeysStore.MATCH_MODE, "story")
	var story_packed := load("res://scenes/Story.tscn")
	_assert_true(story_packed is PackedScene, "story scene loads for versus result actions")
	if story_packed is PackedScene:
		var story_node := (story_packed as PackedScene).instantiate()
		get_root().add_child(story_node)
		await process_frame
		await process_frame
		await _spend_p2_last_stock(story_node)
		var story_rematch := story_node.get_node_or_null("Hud/ResultRematchButton") as Button
		var story_menu := story_node.get_node_or_null("Hud/ResultMenuButton") as Button
		var story_label := story_node.get_node_or_null("Hud/ResultLabel") as Label
		_assert_true(story_rematch != null and not story_rematch.visible, "a story result hides rematch")
		_assert_true(story_menu != null and not story_menu.visible, "a story result hides back to menu")
		_assert_true(story_label != null and story_label.text.strip_edges() != "", "a story result keeps the winner line")
		var roster_value: Variant = story_node.get("story_roster")
		var roster_size := 0
		if roster_value is Array:
			roster_size = (roster_value as Array).size()
		var round_index := int(story_node.get("story_round_index"))
		_assert_true(round_index + 1 < roster_size, "a story win at round 0 has a next rival")
		_assert_true(float(story_node.get("story_round_transition_time")) > 0.0, "a story win waits for the next rival")
		_assert_true(story_label != null and story_label.text.contains("Next rival approaches..."), "a story win says the next rival approaches")
		if is_instance_valid(story_node):
			story_node.queue_free()
		await process_frame
	SessionStateStore.set_value(SessionKeysStore.MATCH_MODE, "story")
	var story_loss_packed := load("res://scenes/Story.tscn")
	_assert_true(story_loss_packed is PackedScene, "story scene loads for a story loss")
	if story_loss_packed is PackedScene:
		var story_loss := (story_loss_packed as PackedScene).instantiate()
		get_root().add_child(story_loss)
		await process_frame
		await process_frame
		await _spend_p1_last_stock(story_loss)
		var loss_rematch := story_loss.get_node_or_null("Hud/ResultRematchButton") as Button
		var loss_menu := story_loss.get_node_or_null("Hud/ResultMenuButton") as Button
		var loss_pause := story_loss.get_node_or_null("Hud/PausePanel") as CanvasItem
		var loss_label := story_loss.get_node_or_null("Hud/ResultLabel") as Label
		_assert_true(loss_rematch != null and loss_rematch.visible and not loss_rematch.disabled, "a story loss shows an enabled rematch button")
		_assert_true(loss_menu != null and loss_menu.visible and not loss_menu.disabled, "a story loss shows an enabled menu button")
		_assert_true(loss_rematch != null and loss_rematch.text == "Rematch", "a story loss rematch reads Rematch")
		_assert_true(loss_menu != null and loss_menu.text == "Back to Menu", "a story loss menu reads Back to Menu")
		_assert_true(loss_pause != null and not loss_pause.visible, "a story loss leaves the pause panel hidden")
		_assert_true(loss_label != null and loss_label.text.contains("Story failed. Rematch to retry"), "a story loss says rematch to retry")
		_assert_true(float(story_loss.get("story_round_transition_time")) == 0.0, "a story loss does not advance to the next rival")
		var loss_lang_zh := story_loss.get_node_or_null("Hud/PausePanel/LangZhButton") as Button
		if loss_lang_zh != null:
			loss_lang_zh.pressed.emit()
		TranslationServer.set_locale("zh")
		await process_frame
		_assert_true(loss_label != null and loss_label.text.contains("剧情失败。再战可重试"), "a story loss localizes the retry hint")
		_assert_true(loss_rematch != null and loss_rematch.text == "再战", "a story loss rematch localizes to 再战")
		_assert_true(loss_menu != null and loss_menu.text == "返回菜单", "a story loss menu localizes to 返回菜单")
		_assert_true(loss_pause != null and not loss_pause.visible, "a story loss keeps the pause panel hidden after the language change")
		TranslationServer.set_locale("en")
		if is_instance_valid(story_loss):
			story_loss.queue_free()
		await process_frame
	TranslationServer.set_locale("en")
	SessionStateStore.clear_keys(PackedStringArray([
		SessionKeysStore.MATCH_MODE,
		SessionKeysStore.STORY_ROUND_INDEX
	]))

	SessionStateStore.set_value(SessionKeysStore.MATCH_MODE, "story")
	SessionStateStore.set_value(SessionKeysStore.STORY_ROUND_INDEX, 99)
	var story_clear_packed := load("res://scenes/Story.tscn")
	_assert_true(story_clear_packed is PackedScene, "story scene loads for a story clear")
	if story_clear_packed is PackedScene:
		var story_clear := (story_clear_packed as PackedScene).instantiate()
		get_root().add_child(story_clear)
		await process_frame
		await process_frame
		await _spend_p2_last_stock(story_clear)
		var clear_rematch := story_clear.get_node_or_null("Hud/ResultRematchButton") as Button
		var clear_menu := story_clear.get_node_or_null("Hud/ResultMenuButton") as Button
		var clear_pause := story_clear.get_node_or_null("Hud/PausePanel") as CanvasItem
		var clear_label := story_clear.get_node_or_null("Hud/ResultLabel") as Label
		_assert_true(clear_rematch != null and clear_rematch.visible and not clear_rematch.disabled, "a story clear shows an enabled rematch button")
		_assert_true(clear_menu != null and clear_menu.visible and not clear_menu.disabled, "a story clear shows an enabled menu button")
		_assert_true(clear_rematch != null and clear_rematch.text == "Rematch", "a story clear rematch reads Rematch")
		_assert_true(clear_menu != null and clear_menu.text == "Back to Menu", "a story clear menu reads Back to Menu")
		_assert_true(clear_pause != null and not clear_pause.visible, "a story clear leaves the pause panel hidden")
		_assert_true(clear_label != null and clear_label.text.contains("Story clear! Rematch for encore"), "a story clear says rematch for encore")
		_assert_true(float(story_clear.get("story_round_transition_time")) == 0.0, "a story clear does not advance to the next rival")
		var clear_lang_zh := story_clear.get_node_or_null("Hud/PausePanel/LangZhButton") as Button
		if clear_lang_zh != null:
			clear_lang_zh.pressed.emit()
		TranslationServer.set_locale("zh")
		await process_frame
		_assert_true(clear_label != null and clear_label.text.contains("剧情通关！再战可再来一局"), "a story clear localizes the encore hint")
		_assert_true(clear_rematch != null and clear_rematch.text == "再战", "a story clear rematch localizes to 再战")
		_assert_true(clear_menu != null and clear_menu.text == "返回菜单", "a story clear menu localizes to 返回菜单")
		_assert_true(clear_pause != null and not clear_pause.visible, "a story clear keeps the pause panel hidden after the language change")
		TranslationServer.set_locale("en")
		if is_instance_valid(story_clear):
			story_clear.queue_free()
		await process_frame
	TranslationServer.set_locale("en")
	SessionStateStore.clear_keys(PackedStringArray([
		SessionKeysStore.MATCH_MODE,
		SessionKeysStore.STORY_ROUND_INDEX
	]))

	var training_packed := load("res://scenes/Training.tscn")
	_assert_true(training_packed is PackedScene, "training scene loads for versus result actions")
	if training_packed is not PackedScene:
		return
	var training_node := (training_packed as PackedScene).instantiate()
	get_root().add_child(training_node)
	await process_frame
	await process_frame
	var training_p2 := training_node.get_node_or_null("Player2")
	if training_p2 != null:
		training_p2.call("apply_damage", 999, Vector2(180, -24), 0.14, "heavy", {})
		await process_frame
		await process_frame
	var training_rematch := training_node.get_node_or_null("Hud/ResultRematchButton") as Button
	var training_menu := training_node.get_node_or_null("Hud/ResultMenuButton") as Button
	_assert_true(not bool(training_node.get("match_over")), "a training lethal hit keeps the sandbox running")
	_assert_true(training_rematch != null and not training_rematch.visible, "training hides rematch")
	_assert_true(training_menu != null and not training_menu.visible, "training hides back to menu")
	if is_instance_valid(training_node):
		training_node.queue_free()
	await process_frame

func _spend_p2_last_stock(match_node: Node) -> void:
	var p2 := match_node.get_node_or_null("Player2")
	if p2 == null:
		return
	p2.set("is_ai", false)
	p2.call("apply_damage", 999, Vector2(180, -24), 0.14, "heavy", {})
	await process_frame
	await process_frame
	var stocks_after := match_node.get("stocks") as Dictionary
	var p1_stocks := 0
	if typeof(stocks_after) == TYPE_DICTIONARY:
		p1_stocks = int(stocks_after.get("p1", 0))
	p2.set("wake_invuln_time", 0.0)
	p2.set("current_hp", 40)
	match_node.set("stocks", {"p1": p1_stocks, "p2": 1})
	p2.call("apply_damage", 999, Vector2(180, -24), 0.14, "heavy", {})
	await process_frame
	await process_frame

func _spend_p1_last_stock(match_node: Node) -> void:
	var p1 := match_node.get_node_or_null("Player1")
	if p1 == null:
		return
	p1.set("is_ai", false)
	p1.call("apply_damage", 999, Vector2(180, -24), 0.14, "heavy", {})
	await process_frame
	await process_frame
	var stocks_after := match_node.get("stocks") as Dictionary
	var p2_stocks := 0
	if typeof(stocks_after) == TYPE_DICTIONARY:
		p2_stocks = int(stocks_after.get("p2", 0))
	p1.set("wake_invuln_time", 0.0)
	p1.set("current_hp", 40)
	match_node.set("stocks", {"p1": 1, "p2": p2_stocks})
	p1.call("apply_damage", 999, Vector2(180, -24), 0.14, "heavy", {})
	await process_frame
	await process_frame

func _note_result_signal(hits: Array) -> void:
	if hits.is_empty():
		return
	hits[0] = int(hits[0]) + 1

func _hud_offset_rect(node: Node) -> Rect2:
	if node == null or not (node is Control):
		return Rect2()
	var control := node as Control
	return Rect2(
		Vector2(control.offset_left, control.offset_top),
		Vector2(control.offset_right - control.offset_left, control.offset_bottom - control.offset_top)
	)

func _test_match_driver_replay_is_deterministic() -> void:
	var replay_path := ProjectSettings.globalize_path("user://driver-replay.json")
	var path_a := ProjectSettings.globalize_path("user://driver-a.jsonl")
	var path_b := ProjectSettings.globalize_path("user://driver-b.jsonl")
	var raw := {
		"version": 1,
		"seed": 424242,
		"mode": "local",
		"stage": "grand_arena",
		"frames": 36,
		"p1": "elon_mvsk",
		"p2": "mark_zuck",
		"p1_control": "script",
		"p2_control": "idle",
		"onboarding": false,
		"inputs": [
			{"frame": 0, "p1": {"move_right": true}},
			{"frame": 18, "p1": {"move_right": true, "attack_heavy": true}},
			{"frame": 22, "p1": {"move_right": true}}
		]
	}
	var replay_file := FileAccess.open(replay_path, FileAccess.WRITE)
	_assert_true(replay_file != null, "replay file can be written")
	if replay_file == null:
		return
	replay_file.store_string(JSON.stringify(raw))
	replay_file.close()
	var first := _run_ffc_cli(["replay", "--replay", replay_path, "--out", path_a])
	var second := _run_ffc_cli(["replay", "--replay", replay_path, "--out", path_b])
	_assert_true(int(first.get("code", 1)) == 0, "ffc replay exits 0: %s" % str(first.get("text", "")))
	_assert_true(int(second.get("code", 1)) == 0, "second ffc replay exits 0")
	var first_hash := _sha256_file(path_a)
	var second_hash := _sha256_file(path_b)
	_assert_true(first_hash != "" and first_hash == second_hash, "same seed and inputs produce the same state-log hash")
	_assert_true(FileAccess.get_file_as_bytes(path_a) == FileAccess.get_file_as_bytes(path_b), "replay state logs are byte-identical")
	var last_line := _last_json_line(path_a)
	var players_value: Variant = last_line.get("players", [])
	if typeof(players_value) == TYPE_ARRAY and (players_value as Array).size() > 0:
		var p1_state: Dictionary = (players_value as Array)[0]
		_assert_true(float(p1_state.get("x", 0.0)) > 340.0, "scripted move_right advances p1")

func _run_ffc_cli(args: PackedStringArray) -> Dictionary:
	var output: Array = []
	var command := PackedStringArray(["scripts/ffc.sh"])
	command.append_array(args)
	var code := OS.execute("bash", command, output, false)
	var text := ""
	for line_value in output:
		text += str(line_value)
		if not str(line_value).ends_with("\n"):
			text += "\n"
	var hash_value := ""
	for raw_line in text.split("\n", false):
		var line := raw_line.strip_edges()
		if line.begins_with("hash="):
			hash_value = line.substr(5).strip_edges()
	return {"code": code, "text": text, "hash": hash_value}

func _test_pixel_character_look() -> void:
	var look = load("res://scripts/player/CharacterLook.gd")
	var session = load("res://scripts/SessionState.gd")
	var keys = load("res://scripts/config/SessionKeys.gd")
	session.clear_keys(PackedStringArray([keys.CHARACTER_STYLE]))
	var required := [
		"idle", "walk", "jump", "light", "heavy", "special", "throw",
		"block", "hit_light", "hit_heavy", "hit", "fall", "getup", "ko"
	]
	for character_id in ["elon_mvsk", "steve_jobz"]:
		var source := SpriteFrames.new()
		for animation_name in required:
			source.add_animation(animation_name)
			source.set_animation_speed(animation_name, 8.0)
			source.set_animation_loop(animation_name, animation_name == "idle" or animation_name == "walk" or animation_name == "block")
			var color := Color(0.2, 0.45, 0.9, 1.0) if animation_name == "throw" else Color(0.85, 0.15, 0.15, 1.0)
			source.add_frame(animation_name, _solid_texture(color, Vector2i(24, 48)))
		var styled: SpriteFrames = look.apply(source, character_id)
		for animation_name in required:
			var present := styled.has_animation(animation_name) and styled.get_frame_count(animation_name) > 0
			_assert_true(present, "%s keeps %s" % [character_id, animation_name])
		var idle_tex := styled.get_frame_texture("idle", 0)
		var idle_next := styled.get_frame_texture("idle", 1)
		var jump_tex := styled.get_frame_texture("jump", 0)
		var heavy_tex := styled.get_frame_texture("heavy", 0)
		var throw_tex := styled.get_frame_texture("throw", 0)
		var light_tex := styled.get_frame_texture("light", 0)
		var light_hit := styled.get_frame_texture("light", 1)
		_assert_true(idle_tex != null and idle_tex.get_width() == 48 and idle_tex.get_height() == 96, "%s idle canvas is 48x96" % character_id)
		_assert_true(styled.get_frame_count("walk") >= 4, "%s walk is a cycle" % character_id)
		_assert_true(_texture_bytes(idle_tex) != _texture_bytes(jump_tex), "%s jump is not the idle drawing" % character_id)
		_assert_true(_texture_bytes(idle_tex) != _texture_bytes(idle_next), "%s idle is not a held drawing" % character_id)
		_assert_true(_texture_bytes(heavy_tex) != _texture_bytes(idle_tex), "%s heavy stays off the idle drawing" % character_id)
		_assert_true(heavy_tex != null and heavy_tex.get_width() == 48, "%s heavy is on the pixel canvas" % character_id)
		_assert_true(light_tex != null and light_hit != null and _texture_bytes(light_tex) != _texture_bytes(light_hit), "%s light has an anticipation frame and an extension frame" % character_id)
		for clip_name in ["throw", "block", "hit_light", "hit_heavy", "fall", "getup", "ko"]:
			var clip_tex := styled.get_frame_texture(clip_name, 0)
			_assert_true(clip_tex != null and clip_tex.get_width() == 48 and clip_tex.get_height() == 96, "%s %s is an authored 48x96 frame" % [character_id, clip_name])
			_assert_true(_texture_bytes(clip_tex) != _texture_bytes(idle_tex), "%s %s is not the idle drawing" % [character_id, clip_name])
		var throw_corner := throw_tex.get_image().get_pixel(0, 0)
		_assert_true(throw_corner.a < 0.5, "%s throw is a drawn sprite, not a solid pose" % character_id)
	var plain := SpriteFrames.new()
	plain.add_animation("idle")
	plain.add_frame("idle", _solid_texture(Color.WHITE, Vector2i(24, 48)))
	var skipped: SpriteFrames = look.apply(plain, "mark_zuck")
	_assert_true(skipped.get_frame_texture("idle", 0).get_width() == 24, "unlisted fighters stay on the 24px canvas")
	var setup: Dictionary = await _spawn_test_players()
	var p1 := setup.get("p1") as CharacterBody2D
	var p2 := setup.get("p2") as CharacterBody2D
	var host := setup.get("host") as Node2D
	if p1 != null and p2 != null:
		p1.call("apply_attack_table", load("res://assets/data/characters/ElonMvskAttackTable.tres"))
		p2.call("apply_attack_table", load("res://assets/data/characters/SteveJobzAttackTable.tres"))
		_assert_true(_idle_width(p1) == 24 and _idle_width(p2) == 24, "both founders start on the 24px canvas")
		p1.call("_unhandled_input", _f8_key())
		_assert_true(_idle_width(p1) == 48 and _idle_width(p2) == 48, "one F8 rebuilds both founders")
		var elon_visual := p1.get_node_or_null("Visual") as AnimatedSprite2D
		if elon_visual != null and elon_visual.sprite_frames != null:
			var wired_idle := elon_visual.sprite_frames.get_frame_texture("idle", 0)
			var wired_jump := elon_visual.sprite_frames.get_frame_texture("jump", 0)
			_assert_true(_texture_bytes(wired_idle) != _texture_bytes(wired_jump), "wired elon jump is not idle")
			_assert_true(elon_visual.scale.y > 2.0 and elon_visual.scale.y < 2.4, "pixel look draws the face large enough to read")
		var steve_visual := p2.get_node_or_null("Visual") as AnimatedSprite2D
		_assert_true(steve_visual != null and steve_visual.scale.y > 2.0 and steve_visual.scale.y < 2.4, "steve uses the same readable pixel scale")
		p1.call("_unhandled_input", _f8_key())
		_assert_true(_idle_width(p1) == 24 and _idle_width(p2) == 24, "the next F8 restores both founders")
		session.set_value(keys.CHARACTER_STYLE, "pixel")
		p2.call("apply_attack_table", load("res://assets/data/characters/ElonMvskAttackTable.tres"))
		_assert_true(_idle_width(p2) == 48, "pixel style applies when the table becomes elon")
		p2.call("apply_attack_table", load("res://assets/data/characters/MarkZuckAttackTable.tres"))
		var mark_visual := p2.get_node_or_null("Visual") as AnimatedSprite2D
		_assert_true(_idle_width(p2) == 24, "leaving elon drops the pixel sheet")
		_assert_true(mark_visual != null and mark_visual.scale.y > 2.0, "mark returns to the 24px stage scale")
	session.clear_keys(PackedStringArray([keys.CHARACTER_STYLE]))
	if host != null:
		host.queue_free()
		await process_frame

func _f8_key() -> InputEventKey:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = KEY_F8
	return event

func _idle_width(player: Node) -> int:
	var visual := player.get_node_or_null("Visual") as AnimatedSprite2D
	if visual == null or visual.sprite_frames == null or not visual.sprite_frames.has_animation("idle"):
		return -1
	var texture := visual.sprite_frames.get_frame_texture("idle", 0)
	if texture == null:
		return -1
	return texture.get_width()

func _solid_texture(color: Color, size: Vector2i) -> Texture2D:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(color)
	return ImageTexture.create_from_image(image)

func _texture_bytes(texture: Texture2D) -> PackedByteArray:
	if texture == null:
		return PackedByteArray()
	var image := texture.get_image()
	if image == null:
		return PackedByteArray()
	return image.get_data()

func _test_flat_pixel_stage() -> void:
	var session = load("res://scripts/SessionState.gd")
	var keys = load("res://scripts/config/SessionKeys.gd")
	session.set_value(keys.CHARACTER_STYLE, "pixel")
	var packed = load("res://scenes/Main.tscn")
	var match_node: Node = null
	if packed is PackedScene:
		match_node = (packed as PackedScene).instantiate()
		get_root().add_child(match_node)
		await process_frame
		await process_frame
		_assert_true(match_node.get_node_or_null("StagePicture") == null, "flat pixel match has no 3D stage")
		var camera_value: Variant = match_node.get("camera")
		_assert_true(camera_value is Camera2D and (camera_value as Camera2D).enabled, "flat pixel match uses the side-view camera")
		var background := match_node.get_node_or_null("Arena/Background") as Sprite2D
		_assert_true(background != null and background.visible and background.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "flat stage background is a nearest sprite")
		var deck := match_node.get_node_or_null("Arena/FloorVisual") as Sprite2D
		_assert_true(deck != null and deck.texture != null and deck.texture.get_width() == 380, "flat deck is the pixel slab")
		match_node.queue_free()
		await process_frame
	else:
		_assert_true(false, "main scene loads for the flat stage")
	session.clear_keys(PackedStringArray([keys.CHARACTER_STYLE]))

func _test_picture_contract() -> void:
	var picture_contract = load("res://tests/PictureContract.gd")
	var root := ProjectSettings.globalize_path("res://")
	var scan_failures: PackedStringArray = picture_contract.scan(root)
	_assert_true(scan_failures.is_empty(), "picture contract scan: %s" % _packed_failure_text(scan_failures))
	var boot_failures: PackedStringArray = await picture_contract.boot(self)
	_assert_true(boot_failures.is_empty(), "picture contract boot: %s" % _packed_failure_text(boot_failures))

func _test_cpu_fight_bars() -> void:
	var mind = load("res://scripts/player/CpuMind.gd")
	_assert_true(mind != null, "cpu mind script loads")
	if mind == null:
		return
	var easy: Dictionary = mind.tuning_for("easy")
	var normal: Dictionary = mind.tuning_for("normal")
	var hard: Dictionary = mind.tuning_for("hard")
	_assert_true(float(easy["reaction_delay"]) > float(normal["reaction_delay"]), "easy reacts slower than normal")
	_assert_true(float(normal["reaction_delay"]) > float(hard["reaction_delay"]), "normal reacts slower than hard")
	_assert_true(float(easy["mistake_rate"]) > float(normal["mistake_rate"]), "easy makes more mistakes than normal")
	_assert_true(float(normal["mistake_rate"]) > float(hard["mistake_rate"]), "normal makes more mistakes than hard")
	_assert_true(float(easy["aggression"]) < float(normal["aggression"]), "easy is less aggressive than normal")
	_assert_true(float(normal["aggression"]) < float(hard["aggression"]), "normal is less aggressive than hard")
	var fresh = mind.new()
	_assert_true(str(fresh.difficulty_id) == "normal", "cpu difficulty defaults to normal")

	var deep_one := _run_cpu_bar_match([
		"--seed", "4", "--mode", "cpu", "--frames", "180",
		"--p1", "elon_mvsk", "--p2", "mark_zuck",
		"--p1-control", "script", "--p2-control", "cpu",
		"--setup-p1-x", "400", "--setup-p1-y", "300",
		"--setup-p2-x", "900", "--setup-p2-y", "460"
	], "cpu-deep-4")
	var deep_two := _run_cpu_bar_match([
		"--seed", "4", "--mode", "cpu", "--frames", "180",
		"--p1", "elon_mvsk", "--p2", "mark_zuck",
		"--p1-control", "script", "--p2-control", "cpu",
		"--setup-p1-x", "400", "--setup-p1-y", "300",
		"--setup-p2-x", "900", "--setup-p2-y", "460"
	], "cpu-deep-4-repeat")
	_assert_cpu_back_on_stage(deep_one, "p2", "deep recovery returns the cpu to the stage")
	_assert_true(str(deep_one.get("hash", "")) != "" and str(deep_one.get("hash", "")) == str(deep_two.get("hash", "")), "deep recovery replay is deterministic")
	var near := _run_cpu_bar_match([
		"--seed", "2", "--mode", "cpu", "--frames", "180",
		"--p1", "elon_mvsk", "--p2", "mark_zuck",
		"--p1-control", "script", "--p2-control", "cpu",
		"--setup-p1-x", "400", "--setup-p1-y", "300",
		"--setup-p2-x", "880", "--setup-p2-y", "200"
	], "cpu-near-2")
	_assert_cpu_back_on_stage(near, "p2", "near recovery returns the cpu to the stage")
	var deeper := _run_cpu_bar_match([
		"--seed", "8", "--mode", "cpu", "--frames", "180",
		"--p1", "elon_mvsk", "--p2", "mark_zuck",
		"--p1-control", "script", "--p2-control", "cpu",
		"--setup-p1-x", "400", "--setup-p1-y", "300",
		"--setup-p2-x", "900", "--setup-p2-y", "480"
	], "cpu-deeper-8")
	_assert_cpu_back_on_stage(deeper, "p2", "recovery below the usual air dodge still returns")
	var idle := _run_cpu_bar_match([
		"--seed", "1", "--mode", "cpu", "--frames", "600",
		"--p1", "elon_mvsk", "--p2", "mark_zuck",
		"--p1-control", "cpu", "--p2-control", "script",
		"--setup-p1-x", "330", "--setup-p1-y", "300",
		"--setup-p2-x", "570", "--setup-p2-y", "300"
	], "cpu-idle-1")
	_assert_cpu_stays_alive(idle, "p1", "cpu does not self-destruct against a still opponent")
	var shield := _run_cpu_bar_match([
		"--seed", "4", "--mode", "cpu", "--frames", "140",
		"--p1", "elon_mvsk", "--p2", "mark_zuck",
		"--p1-control", "script", "--p2-control", "cpu",
		"--setup-p1-x", "400", "--setup-p1-y", "300",
		"--setup-p2-x", "460", "--setup-p2-y", "300",
		"--input", ProjectSettings.globalize_path("res://scripts/driver/examples/cpu-punish.json")
	], "cpu-shield-4")
	_assert_cpu_defends(shield, "p2", "cpu shields or dodges a scripted attack")
	var easy_platform := _run_cpu_bar_match([
		"--seed", "7", "--mode", "local", "--frames", "400",
		"--p1", "elon_mvsk", "--p2", "mark_zuck",
		"--p1-control", "cpu", "--p2-control", "cpu",
		"--p1-cpu-difficulty", "easy", "--p2-cpu-difficulty", "easy",
		"--timer-seconds", "60"
	], "cpu-easy-platform")
	_assert_cpu_uses_platform(easy_platform, "easy cpu stands on a platform")
	var normal_match := _run_cpu_bar_match([
		"--seed", "2", "--mode", "local", "--frames", "40",
		"--p1", "elon_mvsk", "--p2", "mark_zuck",
		"--p1-control", "cpu", "--p2-control", "cpu"
	], "cpu-diff-normal")
	var mixed_match := _run_cpu_bar_match([
		"--seed", "2", "--mode", "local", "--frames", "40",
		"--p1", "elon_mvsk", "--p2", "mark_zuck",
		"--p1-control", "cpu", "--p2-control", "cpu",
		"--p1-cpu-difficulty", "hard", "--p2-cpu-difficulty", "easy"
	], "cpu-diff-mixed")
	_assert_true(str(normal_match.get("hash", "")) != "" and str(normal_match.get("hash", "")) != str(mixed_match.get("hash", "")), "difficulty changes the replay")


func _run_cpu_bar_match(args: Array, label: String) -> Dictionary:
	var command := PackedStringArray(["run"])
	for item in args:
		command.append(str(item))
	var out_path := "/tmp/ffc-%s.jsonl" % label
	command.append("--out")
	command.append(out_path)
	var result := _run_ffc_cli(command)
	result["rows"] = _read_state_rows(out_path)
	result["out"] = out_path
	_assert_true(int(result.get("code", 1)) == 0, "%s exits 0: %s" % [label, _tail_text(str(result.get("text", "")))])
	return result


func _assert_cpu_back_on_stage(result: Dictionary, side: String, message: String) -> void:
	var rows: Array = result.get("rows", [])
	_assert_true(not rows.is_empty(), "%s wrote frames" % message)
	if rows.is_empty():
		return
	var player := _state_row_player(rows[rows.size() - 1], side)
	_assert_true(int(player.get("stocks", 0)) == 3, "%s keeps 3 stocks" % message)
	_assert_true(bool(player.get("on_floor", false)), "%s lands on stage" % message)
	var x := float(player.get("x", -999.0))
	_assert_true(x >= 70.0 and x <= 830.0, "%s ends on the slab at x %s" % [message, str(x)])


func _assert_cpu_defends(result: Dictionary, side: String, message: String) -> void:
	var defended := false
	for row_value in result.get("rows", []):
		if typeof(row_value) != TYPE_DICTIONARY:
			continue
		var player := _state_row_player(row_value, side)
		var state := str(player.get("state", ""))
		if bool(player.get("blocking", false)) or state == "block" or state == "dodge":
			defended = true
			break
	_assert_true(defended, message)


func _assert_cpu_uses_platform(result: Dictionary, message: String) -> void:
	var stood := false
	for row_value in result.get("rows", []):
		if typeof(row_value) != TYPE_DICTIONARY:
			continue
		var row := row_value as Dictionary
		var players: Array = row.get("players", [])
		for player_value in players:
			if typeof(player_value) != TYPE_DICTIONARY:
				continue
			var player := player_value as Dictionary
			if bool(player.get("on_floor", false)) and float(player.get("y", 999.0)) < 286.0:
				stood = true
				break
		if stood:
			break
	_assert_true(stood, message)


func _assert_cpu_stays_alive(result: Dictionary, side: String, message: String) -> void:
	var rows: Array = result.get("rows", [])
	_assert_true(not rows.is_empty(), "%s wrote frames" % message)
	var left_stage := false
	for row_value in rows:
		if typeof(row_value) != TYPE_DICTIONARY:
			continue
		var player := _state_row_player(row_value, side)
		if int(player.get("stocks", 0)) < 3:
			_assert_true(false, "%s lost a stock" % message)
			return
		var x := float(player.get("x", 0.0))
		if x < 40.0 or x > 860.0:
			left_stage = true
	_assert_true(not left_stage, "%s stayed on the stage" % message)


func _test_look_b_seed_hashes() -> void:
	var cases: Array[Dictionary] = [
		{
			"label": "heavy",
			"hash": "759285127e8e3dfe1f1a22543b0d06a27b0589ad8347b004dc879d5e71b54c85",
			"args": [
				"run", "--seed", "11", "--mode", "local", "--frames", "90",
				"--p1", "elon_mvsk", "--p2", "mark_zuck",
				"--setup-p1-x", "400", "--setup-p1-y", "300",
				"--setup-p2-x", "448", "--setup-p2-y", "300", "--setup-p2-percent", "50",
				"--input", "res://scripts/driver/examples/heavy.json"
			]
		},
		{
			"label": "cpu",
			"hash": "1c3ee658642e58b9b08bc200d229892b0e862befbd4bd5cf946d0b3058a412c5",
			"args": [
				"run", "--seed", "11", "--mode", "cpu", "--frames", "180",
				"--p1", "elon_mvsk", "--p2", "mark_zuck",
				"--input", "res://scripts/driver/examples/cpu-punish.json"
			]
		},
		{
			"label": "train",
			"hash": "44ee34f263a5ab07b851176d154ae35a6fc2921cd6145cfe64401adc0d96601b",
			"args": [
				"run", "--seed", "11", "--mode", "training", "--frames", "120",
				"--input", "res://scripts/driver/examples/platform-drop.json"
			]
		},
		{
			"label": "story",
			"hash": "1bc2fe0a8dfaed04048fe468d2162b1a88d90d348b02b9d16dcbc3315bc774e6",
			"args": [
				"run", "--seed", "11", "--mode", "story", "--frames", "90",
				"--input", "res://scripts/driver/examples/walk-right.json"
			]
		},
		{
			"label": "pause",
			"hash": "4f0febfeaeb70dae757fb8c115374edbf3cb5d22b32269f3eebd1adf67ae84c3",
			"args": [
				"run", "--seed", "11", "--mode", "local", "--frames", "90",
				"--input", "res://scripts/driver/examples/pause.json"
			]
		},
		{
			"label": "restart",
			"hash": "b3e73932cab77bc3aa06c63a9ff78f3770f5a074c933bac7baa38de4842a5965",
			"args": [
				"run", "--seed", "11", "--mode", "local", "--frames", "120",
				"--input", "res://scripts/driver/examples/restart.json"
			]
		}
	]
	for spec in cases:
		var args := PackedStringArray()
		for item in spec["args"]:
			var text := str(item)
			if text.begins_with("res://"):
				text = ProjectSettings.globalize_path(text)
			args.append(text)
		var label := str(spec["label"])
		args.append("--out")
		args.append(ProjectSettings.globalize_path("user://lookb-%s.jsonl" % label))
		var result := _run_ffc_cli(args)
		_assert_true(int(result.get("code", 1)) == 0, "%s replay exits 0: %s" % [label, _tail_text(str(result.get("text", "")))])
		_assert_true(str(result.get("hash", "")) == str(spec["hash"]), "%s hash %s" % [label, result.get("hash", "")])

func _packed_failure_text(lines: PackedStringArray) -> String:
	var text := ""
	for line in lines:
		if text != "":
			text += " | "
		text += line
	return text

func _tail_text(text: String) -> String:
	if text.length() <= 400:
		return text
	return text.substr(text.length() - 400)

func _test_driver_examples_are_valid_replays_or_inputs() -> void:
	var replay_script := load("res://scripts/driver/ReplayScript.gd")
	_assert_true(replay_script != null, "replay script loads for example validation")
	if replay_script == null:
		return
	var heavy: Dictionary = replay_script.load_file("res://scripts/driver/examples/heavy.json")
	_assert_true(bool(heavy.get("ok", false)), "heavy.json is a replay object: %s" % str(heavy.get("error", "")))
	var heavy_spec: Dictionary = heavy.get("spec", {})
	_assert_true(int(heavy_spec.get("frames", 0)) == 90, "heavy.json replay runs 90 frames")
	_assert_true(str(heavy_spec.get("p1", "")) == "elon_mvsk", "heavy.json replay names p1")
	var rejected: Dictionary = replay_script.normalize({
		"mode": "local",
		"frames": 10,
		"seed": 1,
		"setup": {"p2": {"percent": 150}}
	})
	_assert_true(not bool(rejected.get("ok", true)), "setup percent 150 is rejected")
	var accepted: Dictionary = replay_script.normalize({
		"mode": "local",
		"frames": 10,
		"seed": 1,
		"setup": {"p2": {"percent": 100}}
	})
	_assert_true(bool(accepted.get("ok", false)), "setup percent 100 is accepted")
	var dir := DirAccess.open("res://scripts/driver/examples")
	_assert_true(dir != null, "driver example directory opens")
	if dir == null:
		return
	var example_count := 0
	dir.list_dir_begin()
	while true:
		var file_name := dir.get_next()
		if file_name == "":
			break
		if dir.current_is_dir() or not file_name.ends_with(".json"):
			continue
		example_count += 1
		var path := "res://scripts/driver/examples/%s" % file_name
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if typeof(parsed) == TYPE_DICTIONARY:
			var loaded: Dictionary = replay_script.load_file(path)
			_assert_true(bool(loaded.get("ok", false)), "%s is a valid replay: %s" % [file_name, str(loaded.get("error", ""))])
			continue
		if typeof(parsed) != TYPE_ARRAY:
			_assert_true(false, "%s is a JSON array or replay object" % file_name)
			continue
		var max_frame := 0
		for sample_value in parsed:
			if typeof(sample_value) == TYPE_DICTIONARY:
				max_frame = maxi(max_frame, int((sample_value as Dictionary).get("frame", 0)))
		var wrapped := {
			"mode": "local",
			"frames": max_frame + 1,
			"seed": 1,
			"inputs": parsed
		}
		var normalized: Dictionary = replay_script.normalize(wrapped)
		_assert_true(bool(normalized.get("ok", false)), "%s is a valid input list: %s" % [file_name, str(normalized.get("error", ""))])
	dir.list_dir_end()
	_assert_true(example_count >= 6, "driver examples include the committed input and replay files")

func _sha256_file(path: String) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(FileAccess.get_file_as_bytes(path))
	return ctx.finish().hex_encode()

func _last_json_line(path: String) -> Dictionary:
	var lines := FileAccess.get_file_as_string(path).split("\n", false)
	if lines.is_empty():
		return {}
	var parsed: Variant = JSON.parse_string(lines[lines.size() - 1])
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed as Dictionary
