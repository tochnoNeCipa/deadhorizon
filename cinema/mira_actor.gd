# Local +Z faces the visitor across the radio desk. World actors face -Z.
extends Node3D
const Actor=preload("res://art/actor.gd")
const TURN=Basis(Vector3.UP,PI)
var body

func build():
	body=Actor.new().make(self,3,-1,"mira",true)
	body.rotation.y=PI
	body.rest=.45

func act(t,look,tilt,speech,concern,relief,lean):
	body.clock=t
	body.spine.position=Vector3(0,.84+.004*sin(t*2.04),0)
	body.spine.rotation=Vector3(-.036-lean*.088-.008*sin(t*1.83),look.x*.16,0.)
	body.skull.rotation=Vector3(look.y*.84-.009*sin(t*2.21)-speech*.012,look.x+.013*sin(t*1.37),-tilt-.008*cos(t*1.42))
	var blink=0.
	for moment in [1.87,4.16,7.62,10.21,14.28,17.3,19.86]:
		blink=maxf(blink,1.-smoothstep(.019,.108,absf(t-moment)))
	var opening=speech*(.34+.32*pow(sin(t*12.8),2)+.29*absf(sin(t*8.4)))
	var gaze=Vector2(look.x*.26+.017*sin(t*6.7),look.y*.19)
	body.rig.express(opening,blink,concern,gaze,relief)

# Solve in chest space to keep both wrists on the moving switches.
func reach(j,wrist,tilt):
	var i=1-j
	var s=2*j-1
	var target=body.spine.transform.affine_inverse()*(TURN*wrist)
	var shoulder=body.arms[i].position
	var axis=(target-shoulder).normalized()
	var d=clampf(target.distance_to(shoulder),.064,.6129)
	var along=(.328*.328-.285*.285+d*d)/(2.*d)
	var pole=Vector3(-.5*s,-.83,.30)
	var link=axis*along+(pole-axis*pole.dot(axis)).normalized()*sqrt(maxf(0.,.328*.328-along*along))
	var upper=Basis(Quaternion(Vector3.DOWN,link.normalized()))
	var fore=Basis(Quaternion(Vector3.DOWN,(axis*d-link).normalized()))
	body.arms[i].basis=upper
	body.elbows[i].basis=upper.inverse()*fore
	var hand=TURN*Basis.from_euler(tilt)*TURN.inverse()*Basis(Vector3.BACK,-s*PI*.5)*Basis(Vector3.RIGHT,PI*.5)
	body.wrists[i]=(fore.inverse()*body.spine.basis.inverse()*hand).get_rotation_quaternion()
	if j==1: body.rig.follow(body)
