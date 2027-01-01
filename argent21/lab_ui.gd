extends Reference

static func render(l,h):
	var g=l.g
	var x=h.m
	var w=h.width-2*x
	if g.qa=="lab":
		var left=max(0,l.seconds+5-l.elapsed)
		var eta=left+g.queue.size()*(l.seconds+5)
		var progress=1.0-eta/float(l.total*(l.seconds+5))
		if l.manual:
			h.play()
			h.box(x,390,w,6,h.FOG)
			h.box(x,390,w*progress,6,h.TEAL)
			h.panel(h.width*.5-154,339,308,41,h.FOG)
			h.txt(h.width*.5,367,"UJI MANUAL   /   %d dtk   /   II Stop"%ceil(eta),16,h.MILK,false,1)
			return
		h.panel(x,30,w-174,70,h.FOG)
		h.txt(x+22,59,l.MODES[l.selection].to_upper()+"    /    "+l.row.profile,23,h.MILK,true)
		h.txt(x+22,84,"%s    %s    /    %s    /    %d FPS" % [g.driver,l.row.render,"PEMANASAN" if l.elapsed<5 else "AUTO",Engine.get_frames_per_second()],16,h.TEAL)
		h.button("stop",x+w-164,30,164,70,"HENTIKAN",true)
		if l.selection==6:
			var info="PADAM" if l.daytime<2 else ("SAPU" if g.valley.beacon.target<0 else ("PEMAIN" if g.valley.beacon.target==0 else "AI %d"%g.valley.beacon.target))
			h.panel(x,109,328,38,h.FOG)
			h.txt(x+20,135,"SOROT   /   "+info+"     •     "+g.HOURS[l.daytime],17,h.TEAL)
		h.panel(x,492,w,74,h.FOG)
		h.txt(x+22,527,"%d / %d    •    %s    /    CP %d    /    LAP %d" % [l.total-g.queue.size(),l.total,h.MODELS[l.car],g.race.gates[0],g.laps],20,h.MILK,true)
		h.txt(x+w-25,527,"%d%%    /    ~%d dtk" % [progress*100,ceil(eta)],19,h.TEAL,false,2)
		h.box(x+20,544,w-44,5,h.SOFT)
		h.box(x+20,544,(w-44)*progress,5,h.TEAL)
		return
	h.box(-100,-300,h.width+200,1200,Color(0.012,0.035,0.065,0.84))
	h.logo()
	h.button("exit",x+w-148,23,148,52,"KEMBALI")
	h.button("history",x+w-328,23,172,52,"RIWAYAT  /  %02d"%l.store.history.size() if l.page<0 else "LAINNYA  %d / %d"%[l.page+1,l.store.history.size()])
	if l.page<0:
		h.button("advanced",x+w-490,23,154,52,"SIAP" if l.advanced else "SKENARIO",l.advanced)
		if l.advanced:
			h.begin_region()
			var o=l.settings
			var keys=["map","grid","difficulty","role","weather","climate","camera","control","manual","seed","fps","assist"]
			var names=[g.MAPS[o.map],"%d MOBIL"%l.racers,"AI   /   "+g.race.Brain.LEVELS[o.difficulty],"AI 1   /   "+("ACAK" if l.role<0 else g.race.Brain.ROLES[l.role]),g.race.weather.NAMES[o.weather],g.race.weather.MODES[o.climate],g.CAMERAS[o.camera],g.CONTROLS[o.control],"MANUAL" if o.manual else "OTOMATIS","SEED   /   %d"%l.number,"FPS   /   "+["PROFIL","30","60","90","120"][o.fps],"AUTO GAS   /   "+["OFF","60%","82%","100%"][o.assist]]
			h.txt(x,137,"SKENARIO",48,h.MILK,true)
			for i in range(keys.size()): h.button(keys[i],x+(i%2)*w*.5,151+int(i/2)*55,w*.5-6,49,names[i]+"   ›")
			h.txt(x,508,"Kontrol dan transmisi mengikuti pilihan pada Quick Manual. Modifikasi mengikuti garasi.",16,h.MUTE)
			h.txt(x,543,"Lighthouse memakai Lake Argent. Multi, Overtake dan Lighthouse memakai 6 mobil.",16,h.TEAL)
			h.end_region()
			return
		h.txt(x,139,"PERFORMANCE LAB",56,h.MILK,true)
		h.txt(x+w,131,"%s   /   %s   /   %d × %d   /   %d CORE"%[OS.get_name(),g.driver,g.screen.x,g.screen.y,OS.get_processor_count()],17,h.MUTE,false,2)
		var a=floor(w*0.48)
		var b=x+a+28
		var c=w-a-28
		h.button("bank",x,151,a,38,"01 – 07     /     KLASIK    ›" if not l.bank else "08 – 13     /     HARBOR    ›")
		for i in range(7*l.bank,min(l.MODES.size(),7*l.bank+7)):
			h.button("mode"+str(i),x,193+(i%7)*44,a,40,"%02d     %s"%[i+1,l.MODES[i].to_upper()],i==l.selection)
		h.begin_region()
		h.box(b,165,c,330,Color(0.035,0.08,0.13,0.94))
		h.box(b,165,c,3,h.TEAL)
		if l.selection==0:
			h.button("check",b+15,173,c-30,46,"DIAGNOSIS     /     "+l.CHECKS[l.choice]+"    ›")
		elif l.selection==5:
			h.button("vista",b+15,173,c-30,46,"KAMERA   /   "+l.vista_label(l.settings.map)+"    ›")
		else: h.txt(b+20,195,"KETUK UNTUK MENGUBAH",14,h.MUTE)
		var s=l.TIMES[l.selection][l.duration_index]
		if l.selection==4 and l.settings.map: s=max(s,300 if l.settings.map==2 else 180)
		if l.selection==6: s=max(s,60)
		h.button("car",b+15,224,c-30,47,"MOBIL     /     "+h.MODELS[l.car]+"    ›")
		h.button("tier",b+15,276,c-30,47,"SEMUA PROFIL" if l.selection==1 else "GRAFIS     /     "+h.LEVELS[l.tier]+"    ›")
		h.button("time",b+15,328,c*.48-16,47,"%d DETIK   ›"%s)
		h.button("hour",b+c*.48+5,328,c*.52-20,47,g.HOURS[l.daytime]+"    ›")
		h.txt(b+20,413,"Pemanasan 5 dtk   /   Total ~%d dtk"%[(s+5)*(g.Quality.COUNT if l.selection==1 else 1)],16,h.MUTE)
		h.button("run",b+15,429,c-30,55,"MULAI UJI    ›",true,true)
		var description=["Balap otomatis, resolusi tetap dan AA profil.","Auto dengan resolusi adaptif permainan normal.","Resolusi tetap, MSAA dan FXAA mati.","Resolusi tetap, FXAA saja.","PSS di awal dan menjelang akhir. Proteksi panas tetap aktif.","Kendarai sendiri pada resolusi tetap. II untuk berhenti.","Kendarai sendiri dengan adaptif. II untuk berhenti.","MSAA 2× dan glow di GLES3, resolusi tetap.","Tanpa interpolasi visual. Fisika tetap 60 Hz."]
		h.txt(x,537,[description[l.choice],"Enam profil, mobil dan rute sama, resolusi tetap per profil.","Beban balap dengan kamera berganti dan batas 120 FPS.","Cek kestabilan jangka panjang. Awasi panas perangkat.","Uji rem, tabrakan, reset, lawan dan finis.","Simpan PNG otomatis dari kamera pada tick 150.","Uji salip CP 06. Pilih SORE atau MALAM untuk melihat sorot.","Enam mobil, keputusan AI dan peringkat.","Uji celah dan pengereman. Lihat peristiwa aktual di JSON.","Transisi cuaca otomatis setiap 15 detik simulasi.","Verdant Vale, jelajahi jalur utama." if l.settings.map==2 else "Port Velora, akses ke jalur servis.","Rotasi otomatis empat kamera.","Uji salinan modifikasi dan rekor pada berkas terpisah."][l.selection],18,h.MILK)
		h.end_region()
		h.txt(x,570,l.note if l.note!="" else "Hentikan jika HP panas. Jangan pindah aplikasi saat pengujian.",16,h.FIRE)
	else:
		h.begin_region()
		var d=l.store.history[l.page]
		h.txt(x,132,d.scenario.to_upper(),43,h.MILK,true)
		h.txt(x+w,130,d.status,25,h.TEAL if d.status=="COMPLETE" else h.FIRE,true,2)
		h.txt(x,167,d.version+"    /    "+d.renderer+"    /    "+d.car+"    /    "+d.get("daytime","-")+"    /    "+d.get("diagnostic","STANDAR")+"    /    #"+d.id,16,h.MUTE)
		var columns=["PROFIL","RENDER","FPS","1% LOW","P95 ms","P99 ms","LAP"]
		var offsets=[0.02,0.19,0.40,0.51,0.65,0.79,0.93]
		h.box(x,187,w,38,h.SOFT)
		for j in range(7): h.txt(x+w*offsets[j],212,columns[j],15,h.TEAL)
		for i in range(d.rows.size()):
			var r=d.rows[i]
			var fields=[r.profile,r.render,"%.1f"%r.fps,"%.1f"%r.low1_fps,"%.1f"%r.p95_ms,"%.1f"%r.p99_ms,str(int(r.laps))]
			for j in range(7): h.txt(x+w*offsets[j],252+i*30,fields[j],17,h.MILK)
		if not d.partial.empty(): h.txt(x+16,252+d.rows.size()*30,"Parsial   /   %s   /   %.1f detik   /   %d interval"%[d.partial.profile,d.partial.seconds,d.partial.n],17,h.FIRE)
		if d.scenario=="Lighthouse" and d.rows.size()>0:
			var t=d.rows[0].tracking
			h.txt(x,308,"Alih sorot %d    /    Keluar zona %d    /    Salah target %d"%[t.handoffs,t.exits,t.errors],19,h.TEAL)
		h.txt(x,445,"Saran    /    "+d.advice,18,h.TEAL)
		h.txt(x,477,l.store.warning if l.store.warning!="" else (l.note if l.note!="" else "Salin ringkasan atau pilih format untuk laporan lengkap."),16,h.MUTE)
		var actions=["copy","share","txt","json","csv","png"]
		for i in range(6 if d.screenshot else 5):
			h.button(actions[i],x+i*w/6,499,w/6-5,61,["SALIN","BAGIKAN","TXT","JSON","CSV","PNG"][i],i==0)

	h.end_region()
