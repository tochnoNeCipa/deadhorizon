extends RefCounted
const LEVEL=["Путник","Выживший","Последний"]
var slot=0
var level=1
var legacy=""
var status=""
var saved=0.
var completed=false

func path(i):
	return "user://horizon_1_%d.dat"%(i+1)

func setup(old):
	legacy=old
	var cfg=ConfigFile.new()
	cfg.load("user://journey.cfg")
	slot=clampi(cfg.get_value("run","slot",0),0,2)

func load_data(file_name):
	if file_name=="" or not FileAccess.file_exists(file_name): return []
	var f=FileAccess.open(file_name,FileAccess.READ)
	if not f or f.get_length()<32 or f.get_length()>16777216: return []
	var data=f.get_var(false)
	if not data is Array or data.size() not in [18,21,22]: return []
	if not data[0] is Vector3 or not data[12] is Array or not data[16] is Array or not data[17] is Array: return []
	if typeof(data[13]) not in [TYPE_FLOAT,TYPE_INT]: return []
	for i in data[12]:
		if not i is int or i<0 or i>=4: return []
	if data.size()==22:
		var extra=data[21]
		if not extra is Array or extra.size()<6: return []
		if not extra[1] is Array or extra[1].size()<4 or not extra[2] is Transform3D: return []
		if extra.size()>=13:
			var gear=extra[12]
			if not gear is Dictionary or gear.get("level",1) not in [0,1,2]: return []
			for key in ["bolts","cargo","field","chase","loading","cock","cooldown"]:
				if not gear.has(key): return []
	return data

func current(i):
	for p in [path(i),path(i)+".bak"]:
		if not load_data(p).is_empty(): return p
	if i==0 and not load_data(legacy).is_empty(): return legacy
	return ""

func summary(i):
	var p=current(i)
	if p=="": return ""
	var a=load_data(p)
	var info="Импорт"
	if a.size()==22 and a[21].size()>=13:
		var gear=a[21][12]
		if gear.has("level"): info=LEVEL[gear.level]
		if gear.get("completed",false): info="Пройдено"
	if p.ends_with(".bak"): info="Резерв"
	return "%s   /   %02d мин   /   Вышки %d из 4"%[info,int(a[13]/60.),a[12].size()]

func remember():
	var config=ConfigFile.new()
	config.set_value("run","slot",slot)
	config.save("user://journey.cfg")

# Validate a complete temporary file before rotating the last known good copy.
func write(data):
	var p=path(slot)
	var tmp=p+".new"
	var f=FileAccess.open(tmp,FileAccess.WRITE)
	if not f: return false
	f.store_var(data)
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	if not ok or load_data(tmp).is_empty(): return false
	var dir=DirAccess.open("user://")
	if not load_data(p).is_empty():
		if dir.file_exists(p+".bak") and dir.remove(p+".bak")!=OK: return false
		if dir.rename(p,p+".bak")!=OK: return false
	if dir.rename(tmp,p)!=OK: return false
	remember()
	saved=2.3
	return true
