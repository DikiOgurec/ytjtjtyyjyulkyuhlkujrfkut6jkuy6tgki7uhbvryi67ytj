extends Node3D

const STEEL = '344858'
const DARK = '192939'
const RUST = 'bf4627'
const GOLD = 'ffae34'
const PALE = 'd3d9d3'
var blocks:Array[Rect2] = []
var materials = {}
var cover:MeshInstance3D
var dirt:MeshInstance3D
var wheel:MeshInstance3D
var sun:DirectionalLight3D
var avatar:Node3D
var legs=[]
var motor:Node3D
var routes=AStarGrid2D.new()
var beacon:OmniLight3D

func part(p:Vector3,s:Vector3,c:String,parent:Node=self,round_part=false):
 var m=MeshInstance3D.new()
 if round_part:
  var cyl=CylinderMesh.new()
  cyl.radial_segments=16
  cyl.top_radius=s.x*0.5
  cyl.bottom_radius=s.x*0.5
  cyl.height=s.y
  m.mesh=cyl
 else:
  var b=BoxMesh.new()
  b.size=s
  m.mesh=b
 if not materials.has(c):
  var mat=StandardMaterial3D.new()
  mat.albedo_color=Color(c)
  mat.roughness=0.68
  mat.metallic=0.18
  materials[c]=mat
 m.material_override=materials[c]
 parent.add_child(m)
 m.position=p
 return m

func box(x,y,z,w,h,d,c,solid=false):
 if solid: blocks.append(Rect2(x-w/2.0-0.3,z-d/2.0-0.3,w+0.6,d+0.6))
 return part(Vector3(x,y,z),Vector3(w,h,d),c)

func pipe(x,y,z,w,h,c,angle=0):
 var m=part(Vector3(x,y,z),Vector3(w,h,w),c,self,true)
 m.rotation_degrees.z=angle
 return m

func signpost(txt,x,y,z,size,angle=0):
 var l=Label3D.new()
 l.text=txt
 l.font_size=64
 l.outline_size=2
 l.pixel_size=size/64.0
 l.position=Vector3(x,y,z)
 l.rotation_degrees.y=angle
 add_child(l)

func worker(at:Vector3,jacket:String):
 var guy=Node3D.new()
 add_child(guy)
 guy.position=at
 for i in [-1,1]:
  var leg=Node3D.new()
  guy.add_child(leg)
  leg.position=Vector3(i*0.13,0.81,0)
  part(Vector3(0,-0.37,0),Vector3(0.215,0.74,0.24),STEEL,leg)
  part(Vector3(0,-0.73,0.055),Vector3(0.23,0.16,0.35),DARK,leg)
  part(Vector3(0,-0.53,0),Vector3(0.219,0.06,0.245),PALE,leg)
  part(Vector3(i*0.335,1.07,0),Vector3(0.15,0.58,0.24),jacket,guy).rotation.z=i*0.1
  part(Vector3(i*0.36,0.76,0.03),Vector3(0.16,0.18,0.21),DARK,guy)
  if at==Vector3.ZERO: legs.append(leg)
 part(Vector3(0,1.08,0),Vector3(0.51,0.65,0.33),jacket,guy)
 for y in [0.91,1.21]: part(Vector3(0,y,0),Vector3(0.518,0.07,0.34),PALE,guy)
 part(Vector3(0,1.565,0),Vector3(0.33,0.36,0.32),'b57956',guy,true)
 part(Vector3(0,1.61,0.14),Vector3(0.33,0.08,0.08),DARK,guy)
 part(Vector3(0,1.77,0),Vector3(0.39,0.17,0.39),GOLD,guy,true)
 part(Vector3(0,1.69,0.045),Vector3(0.45,0.04,0.45),GOLD,guy,true)
 return guy

func build(q:int):
 var env=WorldEnvironment.new()
 var e=Environment.new()
 e.background_mode=Environment.BG_SKY
 e.sky=Sky.new()
 var sky=ProceduralSkyMaterial.new()
 sky.sky_top_color=Color('214268')
 sky.sky_horizon_color=Color('e7cfac')
 e.sky.sky_material=sky
 e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 e.ambient_light_color=Color('d6e3ff')
 e.ambient_light_energy=0.47
 e.fog_enabled=true
 e.fog_density=0.004
 e.fog_light_color=Color('bfced8')
 env.environment=e
 add_child(env)
 sun=DirectionalLight3D.new()
 sun.rotation_degrees=Vector3(-31,43,0)
 sun.light_color=Color('ffdfaf')
 sun.light_energy=1.12
 sun.shadow_enabled=q>0
 sun.directional_shadow_max_distance=[0,25,46,76][q]
 add_child(sun)
 var sea=box(0,-1.6,0,300,0.1,300,'226883')
 var shader=Shader.new()
 shader.code="shader_type spatial; void fragment(){vec2 p=UV*1200.;float r=sin(p.y*3.+sin(p.x+TIME)+TIME*1.6)+sin(p.y*6.+p.x*.4-TIME); ALBEDO=vec3(.03,.18,.23)+.04*r;ROUGHNESS=.28;NORMAL_MAP=vec3(.5,.5+r*.12,1.); }"
 var sm=ShaderMaterial.new()
 sm.shader=shader
 sea.material_override=sm
 box(-5,-1,-2,16,2,34,'707577')
 for i in range(-18,15,3):
  box(2.55,0.01,i,0.14,0.015,2.85,GOLD)
  box(-4,0.004,i,13,0.008,0.035,STEEL)
  if abs(i-1)>2:
   pipe(2.2,0.24,i,0.38,0.48,DARK)
   pipe(2.2,0.505,i,0.58,0.11,GOLD)
 for i in range(6):
  var x=-17+i*6
  box(x,2,-25,5.6,10,7,STEEL)
  box(x,7.5,-25,5.7,1,7.2,DARK)
  for j in range(4): box(x-1.8+j*1.2,4,-21.46,1,2,0.1,'87b0bf')
 for i in [-24,0,31]:
  var z=-30-abs(i)*0.35
  for dx in [-1,1]:box(i+dx,8,z,0.4,20,0.6,RUST)
  for j in range(9):box(i,1+j*2,z,2.8,0.2,0.35,RUST).rotation.z=0.78*pow(-1,j)
  box(i,18,z,4,1.5,3,GOLD)
  box(i+5,20,z,23,0.7,0.65,RUST)
  box(i+10,14,z,0.08,12,0.1,DARK)
  box(i+10,8,z,1,1,1,GOLD)
 for i in range(5):
  var x=-10.5+i*2.55
  box(x,1.3,-16,2.5,2.6,5,[RUST,STEEL,'317673'][i%3],true)
  for dx in [-1,1]:box(x+dx,1.3,-13.46,0.07,2.55,0.08,PALE)
 box(-7,2,-10,8,4,0.3,STEEL,true)
 for x in [-11,-3]:box(x,2,-6,0.22,4,8,STEEL,true)
 box(-7,4,-6,8.6,0.3,8.6,DARK)
 box(-7,3.55,-2,8.2,0.8,0.24,RUST)
 signpost('04    /    SERVICE',-7,3.55,-1.865,0.49)
 for x in [-10.7,-3.3]:box(x,1.55,-2,0.15,3.1,0.2,GOLD,true)
 box(-7,0.52,-7.5,5,1,1,DARK,true)
 box(-7,1.08,-7.5,5.1,0.13,1.1,'bc8655')
 for i in range(10):box(-9+i*0.45,2,-9.72,0.09,0.6+i%3*0.12,0.1,PALE)
 box(-7,1.34,-7.5,0.94,0.41,0.56,RUST)
 box(-7,1.4,-7.5,0.96,0.08,0.58,DARK)
 worker(Vector3(-2,0,3),RUST)
 blocks.append(Rect2(-2.6,2.4,1.2,1.2))
 avatar=worker(Vector3.ZERO,'215d78')
 # Kestrel: deck, wheelhouse, access ramp and engine compartment
 box(10,-1,-3,10,2,24,RUST)
 box(10,-0.03,-3,10,0.06,24,STEEL)
 box(10,2.5,-11,9,5,7,PALE)
 box(10,5.8,-11,10,1.65,7.7,PALE)
 for i in range(8): box(5.8+i*1.2,5.8,-7.12,1,1,0.08,DARK)
 pipe(10,8.8,-11,0.12,5,STEEL)
 pipe(10,9.2,-11,0.13,4,PALE,90)
 box(10,3.55,-1.5,9,0.25,12,PALE)
 box(10,1.8,4.4,9,3.6,0.25,PALE,true)
 box(14.4,1.8,-1.5,0.25,3.6,12,PALE,true)
 box(5.65,1.8,-3.75,0.3,3.6,7.5,PALE,true)
 box(5.65,1.8,3.75,0.3,3.6,1.5,PALE,true)
 box(5.65,3.1,1.5,0.3,0.95,3,RUST)
 signpost('KESTREL',5.46,3.08,1.5,0.45,-90)
 signpost('AUX   /   01',10,2.9,-7.46,0.65)
 box(4,0,1.5,2.2,0.09,2.95,STEEL)
 for z in [0.1,2.9]:
  for x in [3,4,5]:box(x,0.5,z,0.05,1,0.05,GOLD)
  box(4,1,z,2.1,0.06,0.06,GOLD)
 for i in range(4):
  var x=6.8+i*1.9
  box(x,3.35,-1.5,0.12,0.1,11.8,GOLD if i%2 else STEEL)
  box(x,0.02,-2,0.04,0.03,10,GOLD)
 motor=Node3D.new()
 add_child(motor)
 box(10,0.3,-5,4.9,0.6,3,DARK,true)
 part(Vector3(10,1.1,-5),Vector3(4,1.1,2),'28796b',motor)
 for i in range(6):
  var x=8.25+i*0.7
  part(Vector3(x,1.8,-5),Vector3(0.64,0.35,1.75),STEEL,motor)
  pipe(x,1.12,-3.96,0.25,0.82,PALE)
  pipe(x,1.55,-3.96,0.28,0.16,DARK)
 pipe(10,2.12,-5.4,0.34,4.8,STEEL,90)
 pipe(10,0.69,-3.52,0.17,5,'4a9abd',90)
 pipe(7.5,1.8,-3.52,0.18,2.4,'4a9abd')
 wheel=box(7.5,1.5,-3.3,0.8,0.12,0.12,RUST)
 pipe(10,1.04,-3.35,0.69,0.96,'9f6a37')
 dirt=pipe(10,1.51,-3.35,0.59,0.16,'227ccd')
 cover=pipe(10,1.59,-3.35,0.84,0.14,PALE)
 beacon=OmniLight3D.new()
 beacon.position=Vector3(10,2.6,-2)
 beacon.omni_range=6
 beacon.light_energy=2.1
 add_child(beacon)
 # Perimeter fixtures, warning stripes and steel siding.
 for x in [-11.2,-5.2,1.7]:
  pipe(x,3.5,-12.8,0.16,7,STEEL)
  box(x,6.8,-12.6,0.82,0.31,0.65,DARK)
  box(x,6.62,-12.5,0.75,0.06,0.42,'ffe4a0')
 for i in range(18):
  box(-10.8+i*0.45,1.9,-9.8,0.08,3.8,0.17,DARK)
 for j in range(7):
  box(5.48,0.25+j*0.43,-3.75,0.07,0.055,7.52,'acada4')
 for j in range(5):
  pipe(5.42,1.96,-6.9+j*1.35,0.8,0.11,DARK,90)
  pipe(5.35,1.96,-6.9+j*1.35,0.62,0.1,'406479',90)
 for j in range(13):
  box(-10+j*0.5,0.015,-2,0.22,0.018,0.45,GOLD).rotation.y=-0.5
 for i in range(5):
  var z=5+i*1.65
  box(-10.25,0.81,z,3,1.62,1.5,'8d6344',true)
  for dx in [-1.2,1.2]:box(-10.25+dx,0.82,z,0.09,1.66,1.56,STEEL)
 for j in range(2):
  var x=7.5+5*j
  box(x,2.4,-7.28,1.25,1.4,0.41,STEEL)
  box(x,2.66,-7.02,0.92,0.35,0.12,DARK)
  for k in range(4):box(x-0.4+k*0.25,2.13,-7.01,0.13,0.14,0.12,GOLD if k%2 else RUST)
 for j in range(3):
  box(13.9,1.25+j*0.45,-1.5,0.16,0.16,11,STEEL if j!=1 else RUST)
 routes.region=Rect2i(-24,-36,53,65)
 routes.cell_size=Vector2(0.5,0.5)
 routes.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 routes.update()
 for x in range(-24,29):
  for z in range(-36,29):
   if not can_walk(Vector3(x*0.5,0,z*0.5)):routes.set_point_solid(Vector2i(x,z))

func route(start:Vector3,end:Vector3):
 var point=Vector2i(round(start.x*2),round(start.z*2))
 var target=Vector2i(round(end.x*2),round(end.z*2))
 if routes.is_point_solid(point):
  for d in [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]:
   if routes.is_in_boundsv(point+d) and not routes.is_point_solid(point+d):
    point+=d
    break
 return routes.get_point_path(point,target)

func can_walk(p:Vector3):
 var v=Vector2(p.x,p.z)
 if not (Rect2(-11.8,-18,14.45,32).has_point(v) or Rect2(2.55,0.45,4,2.1).has_point(v) or Rect2(6.15,-7,7.8,10.9).has_point(v)):return false
 for rect in blocks:
  if rect.has_point(v):return false
 return true
