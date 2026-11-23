extends SceneTree

var failures: Array[String] = []
var capture := false

func _initialize() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	call_deferred("run")

func require(value: bool, message: String) -> void:
	if not value:
		failures.append(message)
		push_error(message)

func snapshot(name: String) -> void:
	if not capture:
		return
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tmp/review/custom_new_" + name + ".png")

func run() -> void:
	root.content_scale_size = Vector2i(1152, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	if capture:
		DirAccess.make_dir_recursive_absolute("res://tmp/review")
	TranslationServer.set_locale("pt_BR")
	change_scene_to_file("res://scenes/character/character_creator.tscn")
	await process_frame
	await process_frame
	var editor = current_scene.get_node("KidsCustomization")
	var player = editor.player
	var data = root.get_node("CharacterData")
	var original: Dictionary = {}
	for property in data.get_property_list():
		if str(property.name).ends_with("_index"):
			original[property.name] = data.get(property.name)
	for index in range(1, player.HAIR_STYLE_COUNT + 1):
		editor._choose_style("hair", index)
		require(player.hair_index == index and player.hair.texture != null, "Hair style missing: %d" % index)
		var hair_rect := Rect2(player.hair.position - player.hair.texture.get_size() * player.hair.scale / 2.0, player.hair.texture.get_size() * player.hair.scale)
		var head_rect := Rect2(player.head_skin.position - player.head_skin.texture.get_size() / 2.0, player.head_skin.texture.get_size())
		require(hair_rect.intersects(head_rect), "Hair must touch head: %d" % index)
	for index in range(player.FACE_ACCESSORY_COUNT + 1):
		editor._choose_style("face_accessory", index)
		require(player.face_accessory.visible == (index != 0), "Glasses visibility incorrect")
		if index != 0:
			require(player.face_accessory.texture != null, "Glasses missing")
	for index in range(player.HAIR_ACCESSORY_COUNT + 1):
		editor._choose_style("hair_accessory", index)
		require(player.hair_accessory.visible == (index != 0), "Hair accessory visibility incorrect")
	player.change_hair(1)
	player.change_eyes(1)
	player.change_mouth(1)
	player.change_hair_accessory(0)
	player.set_clothing_color("shirt", 11)
	player.set_clothing_color("pants", 15)
	for index in range(5):
		editor._outfit(index)
		require(player.shirt_index == [7, 8, 9, 1, 2][index] and player.pants_index == [7, 8, 9, 2, 1][index] and player.shoe_index == (0 if index < 3 else 1), "Outfit preset incomplete")
		require(player.shirt_sleeve_l.visible == (index in [1, 3, 4]), "Outfit sleeves incorrect")
		require(player.hair_index == 1 and player.eyes_index == 1 and player.mouth_index == 1 and player.hair_accessory_index == 0, "Outfit must preserve hairstyle, face and accessories")
		require(player.shirt_color_index == 11 and player.pants_color_index == 15, "Outfit must preserve selected colors")
		await snapshot("outfit_%d" % index)
	for index in range(player.CLOTHING_COLORS.size()):
		editor._choose_color("shirt", index)
		editor._choose_color("accessory", index)
		require(player.shirt_body.modulate == player.CLOTHING_COLORS[index], "Clothing color missing")
	require(not editor.has_method("_soft_look"), "Remove the gendered appearance shortcut")
	editor._choose_style("hair", 6)
	editor._choose_style("eyes", 4)
	editor._choose_style("mouth", 4)
	editor._choose_style("hair_accessory", 1)
	editor._choose_style("face_accessory", 2)
	editor._choose_color("hair", 2)
	require(player.eyes_index == 4 and player.hair_index == 6 and player.hair_accessory_index == 1, "All appearance options must remain freely combinable")
	editor.show_page(0)
	editor.next_step.pressed.emit()
	require(editor.selected_page == 1 and not editor.previous_step.disabled, "The down arrow must move to the next section")
	editor.previous_step.pressed.emit()
	require(editor.selected_page == 0 and editor.previous_step.disabled, "The up arrow must return to the first section")
	for page in range(editor.pages.size()):
		editor.show_page(page)
		await snapshot("page_%d" % page)
	editor.show_page(1)
	await snapshot("hairstyles")
	await snapshot("hair_accessories")
	require(editor.pages.size() == 4 and not player.has_node("Skeleton2D/Body/Head/Hat"), "Hat customization must be removed")
	for feature in ["eyes", "mouth", "nose"]:
		var count: int = player.get(feature.to_upper() + "_COUNT")
		editor._cycle(feature, -1, count)
		editor._choose_style(feature, count)
		var sprite := player.get_node("Skeleton2D/Body/Head/" + feature.capitalize()) as Sprite2D
		require(sprite.texture.resource_path.ends_with("%s_%02d.svg" % [feature, count]), "The last face option must use its own texture")
	editor.show_page(2)
	await snapshot("glasses")
	var access = root.get_node("Accessibility")
	var original_large: bool = access.options.large_text
	for locale in ["pt_BR", "en", "es", "fr"]:
		TranslationServer.set_locale(locale)
		for enlarged in [false, true]:
			access.update_option("large_text", enlarged)
			for window_size in [Vector2i(1024, 576), Vector2i(1280, 720), Vector2i(1920, 1080)]:
				root.size = window_size
				for page in range(editor.pages.size()):
					editor.show_page(page)
					await process_frame
					await process_frame
					for button in editor.pages[page].find_children("*", "BaseButton", true, false):
						var rect: Rect2 = button.get_global_rect()
						var bounds: Rect2 = editor.pages[page].get_parent().get_parent().get_global_rect().grow(1)
						require(bounds.encloses(rect), "Choices must fit the visible section: %s %s" % [locale, button.name])
	TranslationServer.set_locale("pt_BR")
	root.size = Vector2i(1152, 720)
	access.update_option("large_text", true)
	editor.show_page(0)
	await snapshot("large_text")
	access.update_option("large_text", original_large)
	data.save_character(player)
	var copy = load("res://scenes/character/player.tscn").instantiate()
	root.add_child(copy)
	data.apply_to_player(copy)
	for key in original:
		require(copy.get(key) == player.get(key), "Saved appearance failed to transfer: " + key)
	copy.free()
	player.change_hair(2)
	editor.find_child("DoneButton", true, false).pressed.emit()
	await process_frame
	await process_frame
	require(current_scene.scene_file_path.ends_with("main_menu.tscn"), "Done must save and return to the menu")
	change_scene_to_file("res://scenes/character/character_creator.tscn")
	await process_frame
	await process_frame
	editor = current_scene.get_node("KidsCustomization")
	require(editor.player.hair_index == 2, "Reopening must restore the character saved with Done")
	editor.player.change_hair(7)
	editor.find_child("BackButton", true, false).pressed.emit()
	await process_frame
	await process_frame
	require(current_scene.scene_file_path.ends_with("main_menu.tscn"), "Back must save and return to the menu")
	var restarted = load("res://scenes/character/character_data.gd").new()
	root.add_child(restarted)
	require(restarted.hair_index == 7, "A new session must load the appearance saved with Back")
	restarted.free()
	change_scene_to_file("res://scenes/character/character_creator.tscn")
	await process_frame
	await process_frame
	editor = current_scene.get_node("KidsCustomization")
	editor.player.change_hair(9)
	editor.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	restarted = load("res://scenes/character/character_data.gd").new()
	root.add_child(restarted)
	require(restarted.hair_index == 9, "Closing the game window from the editor must also save the character")
	restarted.free()
	for key in original:
		data.set(key, original[key])
	current_scene.free()
	Input.set_custom_mouse_cursor(null)
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.4).timeout
	print("CUSTOMIZATION_REGRESSION: %d failure(s)" % failures.size())
	quit(0 if failures.is_empty() else 1)
