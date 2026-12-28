extends Node
var layers=[]
var last_hit=0
var last_gear=1
var shift=0.0
var engines=[]
var selected=-1
var tick
var rivals=[]
var ambience=[]
var release=0.0
var previous_load=0.0
var tunnel_bus
func _ready():
	for key in ["motor","wind","gravel","bump"]:
		var file=File.new()
		if file.open("res://art/"+key+".raw",File.READ)!=OK:
			printerr("Missing layer ",key)
			return
		file.seek(44)
		var stream=AudioStreamSample.new()
		stream.data=file.get_buffer(file.get_len()-44)
		file.close()
		stream.format=AudioStreamSample.FORMAT_16_BITS
		stream.mix_rate=22050
		stream.loop_end=44100
		if key!="bump": stream.loop_mode=AudioStreamSample.LOOP_FORWARD
		var layer=AudioStreamPlayer.new()
		add_child(layer)
		layer.stream=stream
		layer.volume_db=-60
		if key!="bump": layer.play()
		layers.append(layer)
	for name in ["vanta","elara","nivra","aurex","kairo","ravex","bravon","surf","rain","turbo"]:
		var f=File.new()
		f.open("res://art/"+name+".raw",File.READ)
		f.seek(44)
		var voice=layers[0].stream.duplicate()
		voice.data=f.get_buffer(88200)
		f.close()
		if engines.size()<7: engines.append(voice)
		else:
			var play=AudioStreamPlayer.new()
			add_child(play)
			play.stream=voice
			play.volume_db=-60
			play.play()
			ambience.append(play)
	for j in range(5):
		var motor=AudioStreamPlayer.new()
		add_child(motor)
		rivals.append(motor)
	tunnel_bus=AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(tunnel_bus,"Underpass")
	AudioServer.add_bus_effect(tunnel_bus,AudioEffectReverb.new())
	AudioServer.add_bus_effect(0,AudioEffectLimiter.new())
	tick=AudioStreamPlayer.new()
	var stream=AudioStreamSample.new()
	var pcm=PoolByteArray()
	for i in range(4200):
		var v=int(sin(TAU*840*i/22050.0)*exp(-i/1310.0)*19500)
		pcm.append(v&255)
		pcm.append((v>>8)&255)
	stream.data=pcm
	stream.format=AudioStreamSample.FORMAT_16_BITS
	stream.mix_rate=22050
	tick.stream=stream
	tick.volume_db=-16
	add_child(tick)

func cue(pitch):
	tick.pitch_scale=pitch
	tick.play()

func sync(v,silent,r,volume):
	AudioServer.set_bus_volume_db(0,linear2db(max(.001,volume*.2)))
	var tunnel=r.port and r.R.tunnel(r.R.angle(v.pos))
	layers[0].bus="Underpass" if tunnel else "Master"
	for j in range(5):
		var ai=r.grid[j+1]
		var motor=rivals[j]
		var distance=ai.pos.distance_to(v.pos)
		var off=silent or j+1>=r.count or r.times[j+1]>0 or distance>64
		if off:
			motor.stream_paused=true
			continue
		if motor.stream!=engines[ai.variant]:
			motor.stream=engines[ai.variant]
			motor.play()
		motor.stream_paused=false
		motor.volume_db=-29-distance*.45+ai.throttle*4
		motor.pitch_scale=clamp(ai.rpm()/3110.0,.44,2.1)
	for sound in ambience: sound.stream_paused=silent
	release=max(0,release-get_process_delta_time()*3)
	if previous_load>.66 and v.throttle<.28 and v.variant in [2,4,5]: release=1.0
	previous_load=v.throttle
	ambience[0].volume_db=-26 if r.port and not tunnel else -59
	ambience[1].volume_db=-56+r.weather.values[1]*(21+min(9,abs(v.speed)*.45))
	ambience[2].volume_db=-54+release*32

	if layers.size()!=4: return
	if selected!=v.variant:
		selected=v.variant
		last_gear=v.gear()
		last_hit=v.hits
		shift=0.0
		layers[0].stream=engines[selected]
		layers[0].play()
	for sound in layers: sound.stream_paused=silent
	if silent: return
	if last_gear!=v.gear():
		last_gear=v.gear()
		shift=1.0
	var dt=min(0.08,get_process_delta_time())
	shift=move_toward(shift,0,6.0*dt)
	layers[0].pitch_scale=lerp(layers[0].pitch_scale,clamp(v.rpm()/[2460.0,3050.0,2700.0,3800.0,3020.0,3140.0,2410.0][v.variant],0.43,2.74)*(1.0-shift*0.11),1.0-exp(-8.3*dt))
	layers[0].volume_db=-22+v.throttle*8+min(abs(v.speed),32)*0.072-shift*8
	layers[1].volume_db=-40+min(24,abs(v.speed)*0.92)
	layers[2].volume_db=-52+36*v.slip
	if v.hits>last_hit:
		layers[3].volume_db=-12
		layers[3].play()
	last_hit=v.hits
