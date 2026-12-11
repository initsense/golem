extends GdUnitTestSuite

const FIXTURE := "res://test/player/player_fixture.tscn"


func test_footsteps_and_landing_stay_silent_when_disabled() -> void:
	var runner := scene_runner(FIXTURE)
	var player: CharacterBody3D = runner.scene().find_child("Player", true, false)
	await _wait_until(runner, func() -> bool: return player.is_inside_tree(), 1000)
	var inair: Node = player.get_node("StateMachine/InairState")
	inair.cR = player
	player.velocity.y = -10.0

	player.can_hear_footsteps = false
	player.play_footstep(1.0)
	assert_bool(player.foot_step_audio.playing).is_false()
	inair.impact_audio_playing()
	assert_bool(player.impact_audio.playing).is_false()

	player.can_hear_footsteps = true
	player.play_footstep(1.0)
	assert_bool(player.foot_step_audio.playing).is_true()
	inair.impact_audio_playing()
	assert_bool(player.impact_audio.playing).is_true()


func _wait_until(runner: GdUnitSceneRunner, condition: Callable, timeout_ms: int) -> void:
	var waited := 0
	while waited < timeout_ms:
		if condition.call():
			return
		await runner.simulate_frames(1, 20)
		waited += 20
	assert_bool(condition.call()).is_true()
