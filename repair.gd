extends RefCounted
const ANSWERS=[0,0,0,1,0,1,1,0,1,0,0,1,0]
var step=0
var bolts=[]
var load_seconds=0.0
var selected=false
var coolant=22.0
var pressure_drop=0.0
var load_fraction=0.0

func sample(dt:float,clean:bool,open_valve:bool):
 load_fraction=move_toward(load_fraction,0.75,dt*0.46)
 var restriction=0.08 if clean else 0.9
 var flow=(1.0 if open_valve else 0.0)*(1.0-restriction*0.8)
 pressure_drop=restriction*load_fraction/0.75
 var equilibrium=22+load_fraction*74/(0.58+0.39*flow)
 coolant=lerpf(coolant,equilibrium,1-exp(-dt*2))


func choose(index:int):
 if step>=13 or selected or ANSWERS[step]!=index:return false
 if step in [6,8,10]:
  selected=true
  bolts.clear()
  load_seconds=0.0
  coolant=22.0
  load_fraction=0.0
 else:step+=1
 return true

func bolt(index:int):
 if not selected or step not in [6,8] or index not in [0,1,2,3] or bolts.has(index):return false
 if step==8 and bolts.size()%2==1 and (bolts[-1]+2)%4!=index:return false
 bolts.append(index)
 if bolts.size()==4:
  selected=false
  step+=1
 return true

func test(dt:float):
 if step!=10 or not selected:return false
 sample(dt,step>=8,step>=10)
 load_seconds+=dt
 if load_seconds>=4 and coolant<88 and pressure_drop<0.2:
  step+=1
  selected=false
  return true
 return false

func readings():
 return 'AUX 01    /    %d %%     •     Δ %.2f bar     •     %.1f °C' % [round(100*load_fraction),pressure_drop,coolant]
