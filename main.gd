extends Node3D
const Yard=preload('res://yard.gd')
const Repair=preload('res://repair.gd')
var yard=Yard.new()
var repair=Repair.new()
var player=Vector3(0,0,10)
var yaw=0.15
var pitch=-0.12
var third=false
var cam=Camera3D.new()
var lang=0
var slot=0
var sens=0.005
var data:Dictionary
var web=OS.has_feature('web')
var ui=CanvasLayer.new()
var hud=Label.new()
var guide=Label.new()
var marker=Button.new()
var path_points=PackedVector2Array()
var use_button:Button
var walk:Button
var modal=ColorRect.new()
var card=VBoxContainer.new()
var feedback:Label
var mode=''
var elapsed=0.0
var since_save=0.0
var voice=AudioStreamPlayer.new()
var audio=AudioStreamPlayer.new()
var motor_sound=AudioStreamPlayer3D.new()
var dragging=false
var goal:Vector3:
 get:
  if repair.step==1:return Vector3(-7,1.65,-7.5)
  if repair.step==0 or repair.step>=12:return Vector3(-2,2.22,3)
  return Vector3(10,2,-3.25)

func param(key,default_value):
 if not web:return get_tree().get_meta('preferences',{}).get(key,default_value)
 var value=JavaScriptBridge.eval("new URLSearchParams(location.search).get('%s')" % key,true)
 if value==null:return default_value
 return int(value)

func txt(key):return data[key][lang]
func task():return data.tasks[repair.step][lang]
func _ready():
 data=JSON.parse_string(FileAccess.get_file_as_string('res://lines.json'))
 lang=clampi(param('lang',0),0,2)
 slot=clampi(param('slot',0),0,2)
 sens=param('sens',50)*0.0001
 cam.fov=param('fov',75)
 var quality=clampi(param('quality',2),0,3)
 get_viewport().scaling_3d_scale=[0.6,0.8,1.0,1.0][quality]
 get_viewport().msaa_3d=Viewport.MSAA_2X if quality==3 else Viewport.MSAA_DISABLED
 AudioServer.set_bus_volume_db(0,linear_to_db(param('volume',65)*0.01))
 add_child(yard)
 yard.build(quality)
 add_child(cam)
 add_child(audio)
 add_child(voice)
 add_child(motor_sound)
 motor_sound.position=Vector3(10,1,-4)
 motor_sound.stream=wave(44,1.0,true)
 motor_sound.volume_db=-9
 setup_ui()
 if param('fresh',0)==0:restore()
 update_world()
 store()
 if web:JavaScriptBridge.eval("parent.postMessage('nav-ready','*')",true)

func wave(hz:float,duration:float,loop=false):
 var stream=AudioStreamWAV.new()
 stream.format=AudioStreamWAV.FORMAT_16_BITS
 stream.mix_rate=16000
 var n=int(16000*duration)
 var bytes=PackedByteArray()
 bytes.resize(n*2)
 for i in range(n):
  var t=i/16000.0
  var x=t*hz*TAU
  var sample=(sin(x)+0.38*sin(2*x)+0.17*sin(5*x)+randf_range(-0.08,0.08))*(0.7+0.29*sin(t*TAU*8))
  bytes.encode_s16(i*2,int(9400*sample*(1.0 if loop else exp(-t*26))))
 stream.data=bytes
 if loop:
  stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
  stream.loop_end=n
 return stream

func click(freq=460):
 if DisplayServer.get_name()=='headless':return
 audio.stream=wave(freq,0.15)
 audio.play()

func store():
 since_save=0
 var save=JSON.stringify({'v':1,'step':repair.step,'x':player.x,'z':player.z,'yaw':yaw,'third':third,'time':Time.get_unix_time_from_system()})
 if web:
  return JavaScriptBridge.eval("(()=>{try{localStorage.setItem('nav%d',%s);return true}catch{return false}})()" % [slot,JSON.stringify(save)],true)==true
 var f=FileAccess.open('user://shift%d.json'%slot,FileAccess.WRITE)
 if f==null:return false
 f.store_string(save)
 f.close()
 return true

func restore():
 var raw
 if web:raw=JavaScriptBridge.eval("localStorage.getItem('nav%d')" % slot,true)
 elif FileAccess.file_exists('user://shift%d.json'%slot):raw=FileAccess.get_file_as_string('user://shift%d.json'%slot)
 if not raw:return
 var s=JSON.parse_string(raw)
 if typeof(s)!=TYPE_DICTIONARY or s.get('v')!=1:return
 for k in ['x','z','step','yaw']:
  if typeof(s.get(k)) not in [TYPE_FLOAT,TYPE_INT]:return
 if s.step<0 or s.step>13:return
 var pos=Vector3(s.x,0,s.z)
 if not yard.can_walk(pos):return
 repair.step=int(s.step)
 player=pos
 yaw=s.yaw
 third=s.get('third')==true

func style(c:String):
 var bg=StyleBoxFlat.new()
 bg.bg_color=Color(c)
 bg.content_margin_left=18
 bg.content_margin_right=18
 bg.content_margin_top=10
 bg.content_margin_bottom=10
 return bg

func button(title,fn,parent=ui):
 var b=Button.new()
 b.text=title
 b.add_theme_font_size_override('font_size',18)
 b.add_theme_stylebox_override('normal',style('193144f5'))
 b.add_theme_stylebox_override('hover',style('ae4821'))
 b.add_theme_stylebox_override('pressed',style('c25422'))
 b.pressed.connect(fn)
 parent.add_child(b)
 return b

func setup_ui():
 add_child(ui)
 ui.add_child(hud)
 hud.position=Vector2(24,24)
 hud.add_theme_stylebox_override('normal',style('081523e6'))
 hud.add_theme_font_size_override('font_size',19)
 ui.add_child(guide)
 guide.add_theme_stylebox_override('normal',style('081523cf'))
 guide.add_theme_font_size_override('font_size',16)
 ui.add_child(marker)
 marker.add_theme_stylebox_override('normal',style('f88033'))
 marker.add_theme_stylebox_override('hover',style('ba491f'))
 marker.pressed.connect(navigate)
 marker.modulate=Color.WHITE
 marker.add_theme_color_override('font_color',Color('07131f'))
 marker.add_theme_font_size_override('font_size',18)
 use_button=button('E',interact)
 walk=button(txt('go'),func():pass)
 var pause=button('II   '+txt('pause'),pause_menu)
 var camera=button('V',switch_view)
 ui.add_child(modal)
 modal.color=Color('020b1588')
 modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var panel=PanelContainer.new()
 modal.add_child(panel)
 panel.add_theme_stylebox_override('panel',style('081624fa'))
 panel.custom_minimum_size.x=580
 panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
 panel.grow_horizontal=Control.GROW_DIRECTION_BOTH
 panel.grow_vertical=Control.GROW_DIRECTION_BOTH
 panel.add_child(card)
 card.add_theme_constant_override('separation',10)
 modal.hide()
 var layout=func():
  var size=get_viewport().get_visible_rect().size
  guide.text=txt('controls')
  guide.position=Vector2((size.x-guide.get_minimum_size().x)/2,size.y-55)
  walk.position=Vector2(24,size.y-125)
  pause.position=Vector2(size.x-157,24)
  camera.position=Vector2(size.x-225,24)
 layout.call()
 get_viewport().size_changed.connect(layout)

func clear_card():
 for child in card.get_children():
  card.remove_child(child)
  child.queue_free()
 path_points.clear()
 modal.show()
 dragging=false

func line(value,highlight=false):
 var l=Label.new()
 l.text=value
 l.custom_minimum_size.x=544
 l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 l.add_theme_font_size_override('font_size',22 if highlight else 19)
 if highlight:l.add_theme_color_override('font_color',Color('ff8538'))
 card.add_child(l)
 return l

func close():
 modal.hide()
 mode=''
 repair.selected=false
 voice.stop()
 update_world()

func navigate():
 if nearby():
  interact()
  return
 var end=Vector3(-2,0,4.5)
 if repair.step==1:end=Vector3(-7,0,-6)
 if repair.step>=2 and repair.step<12:end=Vector3(10,0,-1.5)
 path_points=yard.route(player,end)

func pause_menu():
 if mode!='':return
 mode='pause'
 clear_card()
 line('NAVRION   /   '+txt('pause'),true)
 line(txt('shift')+'     '+str(repair.step)+' / 13')
 line(task())
 line('A. VALE      /      $220       100 XP' if repair.step==13 else 'A. VALE      /      $80       0 XP')
 button(txt('resume'),close,card)
 button(txt('save'),func():
  if store():close()
  else:line(txt('error')),card)
 button(txt('exit'),leave,card)

func leave():
 if not store():
  line(txt('error'))
  return
 if web:JavaScriptBridge.eval("parent.postMessage('nav-home','*')",true)
 else:get_tree().change_scene_to_file('res://Launcher.tscn')

func nearby():
 var d=Vector2(player.x-goal.x,player.z-goal.z).length()
 return d<2.9 and (repair.step!=1 or (player.x< -3.3 and player.z< -2)) and (repair.step<2 or repair.step>=12 or player.x>6.3)

func interact():
 if not nearby() or mode!='' or repair.step>=13:return
 mode='job'
 var path='res://voices/%d_%d.mp3'%[repair.step,lang]
 if ResourceLoader.exists(path):
  voice.stream=load(path)
  voice.play()
 else:click()
 job()

func job():
 clear_card()
 line('%02d   /   '%(repair.step+1)+task(),true)
 line(data.brief[repair.step][lang])
 if repair.selected:
  if repair.step in [6,8]:
   var grid=GridContainer.new()
   grid.columns=2
   card.add_child(grid)
   for i in [0,1,3,2]:
    var b=button(('OK  ' if repair.bolts.has(i) else '#  ')+str(i+1),tighten.bind(i),grid)
    b.custom_minimum_size=Vector2(267,64)
    b.disabled=repair.bolts.has(i)
 else:
  var i=0
  for option in data.choices[repair.step][lang].split('|'):
   button(option,choose.bind(i),card)
   i+=1
 feedback=line('',true)
 button(txt('back'),close,card)

func tighten(index):
 if not repair.bolt(index):
  feedback.text='1  -  3      /      2  -  4'
  click(95)
  return
 click(215)
 if repair.selected:job()
 else:advance()

func choose(index):
 if not repair.choose(index):
  feedback.text=txt('wrong')
  click(95)
  return
 click()
 if repair.selected:
  if repair.step==10 and DisplayServer.get_name()!='headless':motor_sound.play()
  job()
 else:advance()

func advance():
 voice.stop()
 update_world()
 store()
 if repair.step in [1,2,12,13]:
  close()
  if repair.step==13:pause_menu()
 else:job()

func update_world():
 var n=repair.step
 hud.text=txt('shift')+'       %02d / 13\n'%n+task()
 hud.reset_size()
 yard.cover.visible=n not in [7,8]
 yard.dirt.visible=n<8
 yard.wheel.rotation.z=PI/2 if n>=6 and n<10 else 0.0
 yard.beacon.light_color=Color('70ffbe') if n>=11 else Color('ffba77')
 if DisplayServer.get_name()=='headless':return
 if n<6 or n>=11:
  if not motor_sound.playing:motor_sound.play()
 else:motor_sound.stop()

func switch_view():third=not third
func _unhandled_input(event):
 if event is InputEventKey and event.pressed and not event.echo:
  if event.keycode in [KEY_P,KEY_ESCAPE]:
   if mode=='':pause_menu()
   else:close()
  elif mode=='':
   if event.keycode==KEY_E:interact()
   if event.keycode==KEY_V:switch_view()
 if mode!='':return
 if event is InputEventMouseButton and event.button_index==1:dragging=event.pressed
 if event is InputEventMouseMotion and dragging and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
  yaw-=event.relative.x*sens
  pitch=clamp(pitch-event.relative.y*sens,-1.2,1.15)

func _process(delta):
 if mode!='':
  if repair.selected and repair.step==10:
   feedback.text=repair.readings()
   if repair.test(delta):advance()
  return
 var dt=min(delta,0.16)
 elapsed+=dt
 since_save+=delta
 if since_save>12:store()
 yaw+=(int(Input.is_key_pressed(KEY_LEFT))-int(Input.is_key_pressed(KEY_RIGHT)))*dt*2.2
 var dir=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W) or walk.button_pressed)).normalized().rotated(Vector3.UP,yaw)
 var move=dir*dt*(5.8 if Input.is_key_pressed(KEY_SHIFT) else 3.15)
 if not dir.is_zero_approx():path_points.clear()
 if path_points.size()>0:
  var dest=Vector3(path_points[0].x,0,path_points[0].y)
  var distance=dest.distance_to(player)
  dir=(dest-player).normalized()
  move=dir*min(distance,dt*3.4)
  if distance<0.02:path_points.remove_at(0)
  if path_points.is_empty():
   yaw=atan2(player.x-goal.x,player.z-goal.z)
   pitch=-0.15
  elif distance>0.02:yaw=lerp_angle(yaw,atan2(-dir.x,-dir.z),min(1,dt*6))
 if yard.can_walk(player+Vector3(move.x,0,0)):player.x+=move.x
 if yard.can_walk(player+Vector3(0,0,move.z)):player.z+=move.z
 yard.avatar.visible=third
 yard.avatar.position=player
 yard.avatar.rotation.y=yaw+PI
 yard.legs[0].rotation.x=sin(elapsed*10)*dir.length()*0.52
 yard.legs[1].rotation.x=-yard.legs[0].rotation.x
 cam.rotation=Vector3(pitch,yaw,0)
 cam.position=player+Vector3.UP*(1.62+0.024*sin(elapsed*11)*dir.length())
 if third:
  cam.position.y+=0.6
  for i in range(12):
   var pos=cam.position+cam.global_basis.z*0.22
   if not yard.can_walk(pos) or pos.y>3.25 or pos.y<0.6:break
   cam.position=pos
 if motor_sound.playing:yard.motor.position.y=0.009*sin(elapsed*55)
 var size=get_viewport().get_visible_rect().size
 var target=goal
 if repair.step==2 and player.x<6:
  target=Vector3(-6,1.4,-0.4) if player.z< -1 and player.x< -3 else Vector3(4,1.5,1.5)
 if repair.step==12 and player.x>5:
  target=Vector3(8,1.5,1.5) if player.z<0 else Vector3(4,1.5,1.5)
 var point=cam.unproject_position(target)
 var behind=cam.is_position_behind(target)
 var left=cam.to_local(target).x<0
 if behind:point=Vector2(0 if left else size.x,size.y*0.5)
 marker.visible=repair.step<13
 marker.text=('<  ' if point.x<70 else '>  ' if point.x>size.x-70 else '>  ')+str(ceili(Vector2(player.x-target.x,player.z-target.z).length()))+' m'
 marker.reset_size()
 marker.position=(point-marker.size/2).clamp(Vector2(10,116),size-marker.size-Vector2(10,140))
 use_button.visible=nearby() and repair.step<13
 if use_button.visible:
  use_button.text='[ E ]    '+task()
  use_button.reset_size()
  use_button.position=Vector2((size.x-use_button.size.x)/2,size.y-136)
