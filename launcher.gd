extends Control
var prefs={'lang':0,'volume':65,'quality':2,'fov':75,'sens':50}
var labels:Dictionary
var stack=VBoxContainer.new()

func _ready():
 if OS.has_feature('web'):
  get_tree().call_deferred('change_scene_to_file','res://Main.tscn')
  return
 var cfg=ConfigFile.new()
 if cfg.load('user://prefs.cfg')==OK:
  for key in prefs:prefs[key]=cfg.get_value('prefs',key,prefs[key])
 labels=JSON.parse_string(FileAccess.get_file_as_string('res://menu.json'))
 var image=TextureRect.new()
 image.texture=load('res://harbor.jpg')
 image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
 add_child(image)
 image.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
 var shade=ColorRect.new()
 shade.color=Color('061623de')
 add_child(shade)
 shade.set_anchors_and_offsets_preset(PRESET_LEFT_WIDE)
 shade.offset_right=560
 add_child(stack)
 stack.set_anchors_and_offsets_preset(PRESET_CENTER_LEFT)
 stack.grow_vertical=GROW_DIRECTION_BOTH
 stack.position.x=55
 stack.custom_minimum_size.x=450
 stack.add_theme_constant_override('separation',12)
 home()

func word(key):return labels[key][prefs.lang]
func clear():
 for c in stack.get_children():
  stack.remove_child(c)
  c.queue_free()
 var title=Label.new()
 title.text='N A V R I O N'
 title.add_theme_font_size_override('font_size',60)
 stack.add_child(title)
 var sub=Label.new()
 sub.text=word('subtitle').to_upper()+'\n'
 sub.add_theme_color_override('font_color',Color('ff8538'))
 stack.add_child(sub)

func option(text,fn):
 var b=Button.new()
 b.text=text
 b.alignment=HORIZONTAL_ALIGNMENT_LEFT
 b.custom_minimum_size.y=48
 b.add_theme_font_size_override('font_size',20)
 var normal=StyleBoxFlat.new()
 normal.bg_color=Color('1a3245')
 normal.content_margin_left=16
 var hover=normal.duplicate()
 hover.bg_color=Color('bc4b18')
 b.add_theme_stylebox_override('normal',normal)
 b.add_theme_stylebox_override('hover',hover)
 b.pressed.connect(fn)
 stack.add_child(b)
 return b

func home():
 clear()
 option(word('new'),slots.bind(true))
 option(word('load'),slots.bind(false))
 option(word('settings'),settings)
 option(word('quit'),get_tree().quit)

func slots(fresh):
 clear()
 for i in range(3):
  var name='user://shift%d.json'%i
  var occupied=FileAccess.file_exists(name)
  var label=word('free')
  var valid=false
  if occupied:
   var s=JSON.parse_string(FileAccess.get_file_as_string(name))
   valid=typeof(s)==TYPE_DICTIONARY and s.get('v')==1 and typeof(s.get('step'))==TYPE_FLOAT and s.step>=0 and s.step<=13
   label=(word('stage')+'   %d / 13'%s.step) if valid else word('broken')
  var btn=option(word('slot')+' 0%d     '%(i+1)+label,begin.bind(i,fresh,occupied))
  btn.disabled=not fresh and not valid
 option(word('back'),home)

func begin(i,fresh,occupied):
 if fresh and occupied:
  clear()
  option(word('replace'),begin.bind(i,true,false))
  option(word('back'),home)
  return
 get_tree().set_meta('preferences',prefs.merged({'slot':i,'fresh':int(fresh)},true))
 get_tree().change_scene_to_file('res://Main.tscn')

func adjust(key):
 if key=='lang':prefs.lang=(prefs.lang+1)%3
 elif key=='quality':prefs.quality=(prefs.quality+1)%4
 else:
  prefs[key]+=5
  if prefs[key]>100:prefs[key]={'fov':55,'sens':5,'volume':0}[key]
 var cfg=ConfigFile.new()
 for k in prefs:cfg.set_value('prefs',k,prefs[k])
 cfg.save('user://prefs.cfg')
 settings()

func settings():
 clear()
 for k in prefs:
  var value=str(prefs[k])
  if k=='lang':value=['English','Українська','Русский'][prefs.lang]
  if k=='quality':value=word('levels')[prefs.quality]
  option(word('language' if k=='lang' else k)+'   /   '+value,adjust.bind(k))
 option(word('full'),func():
  var w=get_window()
  w.mode=Window.MODE_FULLSCREEN if w.mode==Window.MODE_WINDOWED else Window.MODE_WINDOWED)
 option(word('back'),home)
