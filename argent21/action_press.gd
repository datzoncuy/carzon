extends Reference
# Discrete actions own the original pointer until release. Leaving the
# hit region permanently cancels that gesture; a different key cannot fire.
var captures={}
func clear():
	captures.clear()
func armed(key):
	for entry in captures.values():
		if entry[0]==key and entry[2]: return true
	return false
func consume(h,id,p,pressed,drag,context,excluded=[]):
	if captures.has(id):
		var entry=captures[id]
		var valid=entry[2] and entry[1]==context and h.zones.has(entry[0]) and h.hit(entry[0],p)
		entry[2]=valid
		if not pressed:
			captures.erase(id)
			return [true,entry[0] if valid else ""]
		return [true,""]
	if not pressed or drag: return [false,""]
	for key in h.zones:
		if key in excluded or not h.hit(key,p): continue
		# One action per pointer and button; do not duplicate an armed key.
		captures[id]=[key,context,not armed(key)]
		return [true,""]
	return [false,""]
