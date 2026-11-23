extends SceneTree

var failures: Array[String] = []
var stage: SubViewport

func _initialize() -> void:
	call_deferred("run")

func require(value: bool, message: String) -> void:
	if not value:
		failures.append(message)
		push_error(message)

func run() -> void:
	root.size = Vector2i(1200, 1120)
	stage = SubViewport.new()
	stage.size = Vector2i(1200, 1120)
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	var players: Array = []
	for index in range(1, 11):
		var player = load("res://scenes/character/player.tscn").instantiate()
		stage.add_child(player)
		player.position = Vector2(48 + ((index - 1) % 4) * 300, 140 + ((index - 1) / 4) * 370)
		player.scale = Vector2(.32, .32)
		player.change_shirt(index)
		player.change_pants(index)
		player.change_shoe((index - 1) % 6 + 1)
		for pair in [[player.shirt_body, player.body_skin], [player.shirt_sleeve_l, player.arm_l_skin], [player.shirt_sleeve_r, player.arm_r_skin], [player.pants_l, player.leg_l_skin], [player.pants_r, player.leg_r_skin], [player.waistband, player.body_skin], [player.shoe_l, player.leg_l_skin], [player.foot_l, player.leg_l_skin]]:
			require(pair[0].material == null and pair[0].scale == Vector2.ONE, "Clothing must render at native size without runtime masks: %d" % index)
			require(pair[0].texture.get_size() == pair[1].texture.get_size(), "Clothing canvas must match its body part: %d" % index)
			var fabric: Image = pair[0].texture.get_image()
			var skin_image: Image = pair[1].texture.get_image()
			var overflow := 0
			for y in range(fabric.get_height()):
				for x in range(fabric.get_width()):
					if fabric.get_pixel(x, y).a > .5 and skin_image.get_pixel(x, y).a < .1:
						overflow += 1
			require(overflow == 0, "SVG artwork exceeds body silhouette: %d (%d pixels)" % [index, overflow])
		for pair in [[player.shoe_l, player.leg_l_skin], [player.shoe_r, player.leg_r_skin]]:
			var shoe: Sprite2D = pair[0]
			var skin: Sprite2D = pair[1]
			require(is_equal_approx(shoe.texture.get_width() * shoe.scale.x, skin.texture.get_width() * skin.scale.x), "Shoe must match leg width: %d" % index)
			require(is_equal_approx(shoe.scale.x, shoe.scale.y), "Shoe proportions must be preserved")
			require(shoe.position == skin.position and shoe.scale == Vector2.ONE and shoe.texture.get_size() == skin.texture.get_size(), "Shoes must share the leg canvas at native size")
		if index in [9, 10]:
			require(player.skirt.visible and player.skirt.material == null and player.skirt.scale == Vector2.ONE, "Dress skirt must remain whole without a clipping mask")
			var skirt_top: float = player.skirt.position.y - player.skirt.texture.get_height() / 2.0
			require(is_equal_approx(skirt_top, player.body_skin.position.y + 35.0), "Skirt must begin at the belly above the legs")
		require(player.waistband.z_index < player.shirt_body.z_index and player.waistband.z_index < player.arm_l_skin.get_parent().get_parent().z_index, "Waist must stay behind shirt and arms")
		players.append(player)
	await process_frame
	if "--capture" in OS.get_cmdline_user_args():
		await capture("rest")
	# Exercise different joint angles without waiting for full movement animations.
	for player in players:
		var sleeve: Sprite2D = player.shirt_sleeve_l
		var relative: Transform2D = player.arm_l_skin.global_transform.affine_inverse() * sleeve.global_transform
		player._blend_pose(1.0, [0, 0, 0, 0, 0, 0, 0], [.15, 2.5, -2.5, -.5, .5, 0, 0], "equilibrio")
		var moved: Transform2D = player.arm_l_skin.global_transform.affine_inverse() * sleeve.global_transform
		require(relative.origin.distance_to(moved.origin) < .001 and relative.x.distance_to(moved.x) < .001 and relative.y.distance_to(moved.y) < .001, "Sleeve mask must follow the arm during motion")
	if "--capture" in OS.get_cmdline_user_args():
		await capture("pose")
	for player in players:
		player.free()
	stage.free()
	root.get_node("BackgroundMusic")._exit_tree()
	root.get_node("UISounds")._exit_tree()
	await create_timer(.4).timeout
	print("CLOTHING_FIT_REGRESSION: %d failure(s)" % failures.size())
	quit(0 if failures.is_empty() else 1)

func capture(label: String) -> void:
	DirAccess.make_dir_recursive_absolute("res://tmp/review")
	await process_frame
	await RenderingServer.frame_post_draw
	stage.get_texture().get_image().save_png("res://tmp/review/clothing_fit_" + label + ".png")
