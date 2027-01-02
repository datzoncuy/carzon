extends Reference
# Intervals between _process callbacks using monotonic microseconds.
# A pause or focus loss invalidates an active run. Lab may export completed traces.
const WARMUP_US = 5000000
var duration = 600000000
const MAX_SAMPLES = 240000
var active = false
var started = 0
var previous = 0
var elapsed = 0
var slow = 0
var samples = []
var result = {}
var message = ""

func begin(now):
	active = true
	started = now
	previous = 0
	elapsed = 0
	slow = 0
	samples.clear()
	result = {}
	message = ""

func interrupt(reason):
	if active:
		active = false
		samples.clear()
		message = reason

func tick(now):
	if not active or now - started < WARMUP_US:
		return
	if previous == 0:
		previous = now
		return
	var us = now - previous
	previous = now
	if us <= 0 or samples.size() >= MAX_SAMPLES:
		interrupt("Sampel tidak valid. Ulangi uji.")
		return
	elapsed += us
	samples.append(us)
	if us > 50000:
		slow += 1
	if elapsed >= duration:
		active = false
		result = summarize(samples.duplicate(), elapsed, slow)

func summarize(values, duration, stalls):
	if values.empty() or duration<=0: return {}
	values.sort()
	var n = values.size()
	var median = (values[(n-1)/2] + values[n/2]) / 2000.0
	var worst=int(ceil(n*0.01))
	var tail_us=0
	for i in range(n-worst,n): tail_us+=values[i]
	# Binary search for the first interval strictly over each threshold.
	return {"fps_min":1000000.0/values[n-1],"fps_max":1000000.0/values[0],
		"p99_ms":values[int(ceil(n*0.99))-1]/1000.0,"low1_fps":worst*1000000.0/tail_us,
		"over_16_67":n-values.bsearch(16667,false),"over_33_33":n-values.bsearch(33333,false),
		"over_100":n-values.bsearch(100000,false),"n": n, "seconds": duration / 1000000.0, "fps": n * 1000000.0 / duration,
		"min_ms": values[0] / 1000.0, "median_ms": median, "p95_ms": values[int(ceil(n * 0.95)) - 1] / 1000.0,
		"max_ms": values[n-1] / 1000.0, "stalls": stalls}

