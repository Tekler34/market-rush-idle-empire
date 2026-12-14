class_name MarketAudio
extends Node

var music := AudioStreamPlayer.new()
var voices: Array[AudioStreamPlayer] = []
var sounds: Dictionary[String,AudioStream] = {}
var store: StoreLedger
var last_sound: Dictionary = {}
var last_vibration := -500
var next := 0

func setup(ledger: StoreLedger) -> void:
	store = ledger
	add_child(music)
	if DisplayServer.get_name() == "headless": return
	for i in range(3):
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	var score := preload("res://assets/audio/market_day.ogg")
	score.loop = true
	music.stream = score
	refresh()

func refresh() -> void:
	if not store or not music.stream: return
	var gain := store.style.gain("music")
	music.volume_db = linear_to_db(maxf(0.0001,gain))-9.0
	if gain <= 0 or not store.book.sound:
		music.stop()
	elif not music.playing: music.play()

func _exit_tree() -> void:
	music.stop()
	music.stream = null
	for voice in voices:
		voice.stop()
		voice.stream = null
	sounds.clear()

func release_spares() -> void:
	sounds.clear()
	for voice in voices:
		if not voice.playing: voice.stream = null

func play(id: String, pulse := false) -> void:
	if not store: return
	var now := Time.get_ticks_msec()
	if pulse and store.book.haptics and OS.has_feature("mobile") and now-last_vibration >= 300:
		last_vibration = now
		Input.vibrate_handheld(22)
	var gain := store.style.gain("effects")
	if voices.is_empty() or not store.book.sound or gain <= 0: return
	if now - int(last_sound.get(id,-500)) < 100: return
	last_sound[id] = now
	if not sounds.has(id):
		var path := "res://assets/audio/%s.ogg" % id
		if not ResourceLoader.exists(path): return
		sounds[id] = load(path) as AudioStream
	var voice := voices[next]
	next = (next+1)%voices.size()
	voice.stream = sounds[id]
	voice.volume_db = linear_to_db(gain)-6.0
	voice.pitch_scale = [1.0,1.024,0.985][next]
	voice.play()
