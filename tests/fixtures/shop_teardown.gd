extends RefCounted

## Fixed simulation frames can finish before the Windows audio driver has
## consumed the stop requests. Observe playback lifetimes without retaining them.
static func release(tree: SceneTree, game: Control) -> bool:
	var audio := game.get("audio") as MarketAudio
	var pending: Array[WeakRef] = []
	for player: AudioStreamPlayer in [audio.music] + audio.voices:
		if player.playing:
			var playback := player.get_stream_playback()
			if playback: pending.append(weakref(playback))
	game.queue_free()
	await tree.process_frame
	var started := Time.get_ticks_msec()
	var grace := 0 if DisplayServer.get_name() == "headless" else 100
	while Time.get_ticks_msec() - started < 1500:
		await tree.process_frame
		if is_instance_valid(game) or Time.get_ticks_msec() - started < grace: continue
		while not pending.is_empty() and pending.back().get_ref() == null:
			pending.pop_back()
		if pending.is_empty(): return true
	return false
