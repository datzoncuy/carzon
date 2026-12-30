extends SceneTree
# Exercise the live mixer without paying for scene rendering in this fixture.
# Real drive recordings with rendered frames are captured separately.
var errors=0
func expect(ok,key):
	if not ok:
		print("FAIL ",key)
		errors+=1
func _init(): call_deferred("run")
func run():
	var r=preload("res://race.gd").new()
	var s=preload("res://sounds.gd").new()
	get_root().add_child(s)
	var size=s.get_child_count()
	var rec=AudioEffectRecord.new()
	AudioServer.add_bus_effect(0,rec)
	rec.set_recording_active(true)
	var ids=[]
	var motors=[]
	var events=0
	var peak_voices=0
	Engine.target_fps=60
	for id in range(7):
		r.begin(id,1,6)
		r.weather.begin(0,0,32)
		var v=r.player
		var start=v.ignitions
		var gear=0
		var high=0
		var shift=false
		var stale=0
		var cursor=0
		for frame in range(173):
			if frame==116:
				s.suspend()
				expect(s.layers[0].stream_paused and s.resting.stream_paused,"focus")
			if frame==137:
				s.sync(v,true,r,5)
				expect(s.silent_now,"mute")
			for _i in range(2):
				r.step(Vector3(1 if frame>=17 and frame<115 else 0,1 if frame>147 else 0,v.test_inputs().z))
			if v.gear()>1: shift=true
			high=max(high,v.rpm())
			s.sync(v,false,r,5)
			if frame==0:
				expect(not s.engines[id] in ids and s.layers[0].stream==s.engines[id],"unique")
				ids.append(s.engines[id])
				motors.append(s.resting.stream)
			expect(s.layers[0].playing and not s.layers[0].stream_paused and s.resting.playing,"engine loop")
			expect(s.layers[0].bus=="Master" and s.resting.bus=="Master" and AudioServer.get_bus_index("Underpass")==-1,"routing")
			expect(size==s.get_child_count(),"pool")
			var voices=0
			for p in s.get_children():
				if p.playing and not p.stream_paused: voices+=1
			peak_voices=max(peak_voices,voices)
			yield(self,"idle_frame")
		expect(shift and high>3300 and v.ignitions>start,"powertrain events")
		print("MIX ",id," high ",high," events ",v.ignitions-start," speed ",v.speed)
		events+=v.ignitions-start
		v.pos.y+=1.2
		v.rear_slip=5
		v.slip=1
		s.sync(v,false,r,5)
		expect(s.shear==0 and s.scrub.volume_db< -60,"contact")
		s.suspend()
	rec.set_recording_active(false)
	var mix=rec.get_recording()
	var bytes=mix.data
	var peak=0
	var clipped=0
	for n in range(0,bytes.size(),2):
		var a=int(bytes[n])+256*int(bytes[n+1])
		if a>=32768: a-=65536
		peak=max(peak,abs(a))
		if abs(a)>=32767: clipped+=1
	expect(peak>2500 and clipped==0 and mix.get_length()>10,"nonempty bounded mix")
	if OS.get_environment("OUT")!="": mix.save_to_wav(OS.get_environment("OUT")+"/focus")
	print("MIX BUS sample_rate ",mix.mix_rate," duration ",mix.get_length()," peak ",peak," clipping ",clipped," voices ",peak_voices," pool ",size," events ",events)
	print("AUDIO39 FAILURES ",errors)
	quit(1 if errors else 0)
