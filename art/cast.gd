# One skeleton per actor. The meshes, bind poses and materials are shared.
extends Skeleton3D

const DIR="res://art/cast/"
const WALKERS=["relay","ranger","mason","driver"]
const SPECIALISTS=["lada","yan","lev"]
const CLASS=["","runner","breaker","mira","chief","singer","guard"]
const CLOSE=0
const MEDIUM=1
const DISTANT=2
const SUFFIX=["","_mid","_far"]
const RANGE_NEAR=[3.9,6.5,9.5]
const RANGE_MID=[12.,21.,29.]
static var scenes={}
static var variants={}
static var finishes={}
static var damp=0.
static var detailed=true
var detail_level=CLOSE
var identity=""
var originals=[]

# A scene is also a directly editable, fully dressed model in the Godot editor.
# Only the animated skeleton and attachments belong to an individual enemy.
static func spawn(mode,outfit,role,close_up):
	var key=role
	if key.is_empty(): key=WALKERS[outfit] if mode==0 else CLASS[mode]
	if not scenes.has(key): scenes[key]=load("res://art/people/"+key+".tscn")
	var model=scenes[key].instantiate()
	model.identity=key
	model.reset_bone_poses()
	for part in model.get_children():
		model.originals.append(part.mesh)
	if not finishes.has(key):
		var shade=model.get_child(0).material_override
		shade.set_shader_parameter("wetness",damp)
		shade.set_shader_parameter("detail",detailed)
		finishes[key]=shade
	if not close_up: model.use_detail(MEDIUM if key.begins_with("mine_") else DISTANT)
	return model

static func weather(water,quality):
	var level=snappedf(water,.025)
	if level==damp and detailed==(quality>0): return
	damp=level
	detailed=quality>0
	for mat in finishes.values():
		mat.set_shader_parameter("wetness",damp)
		mat.set_shader_parameter("detail",detailed)

func use_detail(level):
	if level==detail_level: return
	detail_level=level
	for i in get_child_count():
		var part=get_child(i)
		if level==CLOSE:
			part.mesh=originals[i]
		else:
			var key=String(part.name)+SUFFIX[level]
			if not variants.has(key): variants[key]=load(DIR+key+".res")
			part.mesh=variants[key]

func distance_lod(metres,quality,fov,full=true):
	# Zoom magnifies the subject. Hysteresis avoids mesh swaps on each footfall.
	var magnification=clampf(75./maxf(fov,19.),1.,3.)
	if identity=="breaker": magnification*=2.
	var distance=metres/magnification
	var high=RANGE_NEAR[quality]*(1.13 if detail_level==CLOSE else .93)
	var medium=RANGE_MID[quality]*(.93 if detail_level==DISTANT else 1.12)
	if full and distance<high:
		use_detail(CLOSE)
	elif distance<medium:
		use_detail(MEDIUM)
	else:
		use_detail(DISTANT)

func express(opening,blink,concern,gaze,relief=0.):
	if detail_level==DISTANT: return
	var eye=Quaternion.from_euler(Vector3(gaze.y,gaze.x,0.))
	set_bone_pose_rotation(5,Quaternion(Vector3.RIGHT,-.255*opening))
	set_bone_pose_rotation(9,eye)
	set_bone_pose_rotation(10,eye)
	var shut=clampf(blink+.14*relief,0.,1.)
	for i in [9,10]:
		set_bone_pose_position(i,get_bone_rest(i).origin+Vector3.BACK*.004*shut)
	set_bone_pose_position(6,get_bone_rest(6).origin+Vector3.DOWN*.008*shut)
	set_bone_pose_position(7,get_bone_rest(7).origin+Vector3.UP*.003*shut)
	set_bone_pose_position(8,get_bone_rest(8).origin+Vector3.UP*(.004*concern+.001*opening))

func follow(actor):
	# All positions are in actor space. The spine divides the twist across the
	# coat and chest, keeping the receiver and vest fixed to the upper torso.
	var chest=actor.spine.quaternion
	var flex=Quaternion.IDENTITY.slerp(chest,.42)
	set_bone_pose_position(0,actor.spine.position)
	set_bone_pose_rotation(1,flex)
	set_bone_pose_rotation(2,flex.inverse()*chest)
	set_bone_pose_rotation(3,Quaternion.IDENTITY.slerp(actor.skull.quaternion,.43))
	set_bone_pose_rotation(4,actor.skull.quaternion)
	for i in 2:
		var index=12+6*i
		set_bone_pose_rotation(index,actor.arms[i].quaternion)
		set_bone_pose_rotation(index+1,actor.elbows[i].quaternion)
		set_bone_pose_rotation(index+2,actor.wrists[i])
		set_bone_pose_position(index+3,get_bone_rest(index+3).origin+Vector3.UP*(actor.legs[i].position.y+.004-actor.spine.position.y))
		set_bone_pose_rotation(index+3,actor.legs[i].quaternion)
		set_bone_pose_rotation(index+4,actor.knees[i].quaternion)
		set_bone_pose_rotation(index+5,actor.boots[i].quaternion)
	if identity=="mira":
		set_bone_pose_rotation(11,Quaternion.from_euler(Vector3(-.48*actor.skull.rotation.x,sin(actor.clock*2.3)*.061,.29*actor.skull.rotation.y)))
