extends Reference
# ZIP32 stored entries, standard CRC32, streaming 64 KiB chunks. No external deps.
var table=[]
var records=[]
var output
var failure=""
func _init():
	for i in range(256):
		var c=i
		for j in range(8): c=(c>>1)^0xedb88320 if c&1 else c>>1
		table.append(c)
func crc(data,c=0xffffffff):
	for v in data: c=(c>>8)^table[(c^v)&255]
	return c
func fail(message):
	failure=message
	return false
func start(path):
	output=File.new()
	return output.open(path,File.WRITE)==OK
func add_bytes(name,data):
	return add_entry(name,null,data)
func add_path(name,path):
	var f=File.new()
	if f.open(path,File.READ)!=OK: return fail("Tidak bisa membaca: "+name)
	var ok=add_entry(name,f,PoolByteArray())
	f.close()
	return ok
func add_entry(name,f,data):
	var bytes=name.to_utf8()
	var size=f.get_len() if f else data.size()
	if size>0x7fffffff or output.get_position()+size>0x7fffffff or records.size()>=65534: return fail("Batas ZIP32")
	var offset=output.get_position()
	var sum=0xffffffff
	if f:
		while f.get_position()<size:
			var chunk=f.get_buffer(min(65536,size-f.get_position()))
			if chunk.empty(): return fail("Berkas tidak lengkap: "+name)
			sum=crc(chunk,sum)
		f.seek(0)
	else: sum=crc(data)
	sum=sum^0xffffffff
	output.store_32(0x04034b50)
	output.store_16(20)
	output.store_16(0x800)
	output.store_16(0)
	output.store_16(0)
	output.store_16(0x21)
	output.store_32(sum)
	output.store_32(size)
	output.store_32(size)
	output.store_16(bytes.size())
	output.store_16(0)
	output.store_buffer(bytes)
	if f:
		while f.get_position()<size:
			var chunk=f.get_buffer(min(65536,size-f.get_position()))
			if chunk.empty(): return fail("Berkas berubah: "+name)
			output.store_buffer(chunk)
			if output.get_error()!=OK: return fail("Ruang penyimpanan tidak cukup")
	else: output.store_buffer(data)
	if output.get_error()!=OK: return fail("Gagal menulis ZIP")
	records.append([bytes,size,sum,offset])
	return true
func finish():
	var start=output.get_position()
	for r in records:
		output.store_32(0x02014b50)
		output.store_16(20)
		output.store_16(20)
		output.store_16(0x800)
		output.store_16(0)
		output.store_16(0)
		output.store_16(0x21)
		output.store_32(r[2])
		output.store_32(r[1])
		output.store_32(r[1])
		output.store_16(r[0].size())
		for _i in range(4): output.store_16(0)
		output.store_32(0)
		output.store_32(r[3])
		output.store_buffer(r[0])
	var size=output.get_position()-start
	output.store_32(0x06054b50)
	output.store_16(0)
	output.store_16(0)
	output.store_16(records.size())
	output.store_16(records.size())
	output.store_32(size)
	output.store_32(start)
	output.store_16(0)
	var ok=output.get_error()==OK
	output.close()
	return ok
func abort():
	if output and output.is_open(): output.close()
