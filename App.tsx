import {useState,useEffect,useRef} from 'react'
import {Play,FolderOpen,Settings,UsersRound,ChevronRight,ChevronDown,Globe,Volume2,VolumeX,Maximize,Minimize,CornerDownLeft,ArrowUp,ArrowDown,ArrowLeft,LoaderCircle,MapPin,ChevronsRight} from 'lucide-react'
import {text} from './menu'

function Brand(){return <svg role="img" aria-label="NAVRION" viewBox="0 0 576 74" fill="currentColor">
<g transform="translate(10 2) skewX(-8)">
<path id="n" d="M0 70V0H20L60 43V0H79V70H60L19 26V70Z"/>
<path d="M84 70L122 0H144L182 70H159L133 20L107 70Z"/><path fill="#ff782d" d="M118 70L133 42L148 70Z"/>
<path d="M158 0H182L207 49L233 0H256L218 70H196Z"/>
<path fillRule="evenodd" d="M262 70V0H322Q341 0 341 18V29Q341 43 326 45L346 70H321L302 46H282V70ZM282 16V30H316Q321 30 321 26V21Q321 16 316 16Z"/>
<path d="M353 0H374V70H353Z"/><path fillRule="evenodd" d="M405 0H448Q468 0 468 19V51Q468 70 448 70H405Q385 70 385 51V19Q385 0 405 0ZM412 17Q405 17 405 24V46Q405 53 412 53H441Q448 53 448 46V24Q448 17 441 17Z"/><use href="#n" x="479"/></g></svg>}
const languages=['English','Українська','Русский']
const defaults={lang:0,volume:65,sens:50,fov:75,quality:2}
function read(key:string){try{return JSON.parse(localStorage.getItem(key)||'null')}catch{return {bad:true}}}
function slot(i:number){const s=read('nav'+i);return s&&s.v===1&&Number.isInteger(s.step)&&s.step>=0&&s.step<=13&&[s.x,s.z,s.yaw,s.time].every(Number.isFinite)?s:s?{bad:true}:null}
let ctx:AudioContext|undefined
function tone(volume:number,freq=520){if(!volume||!window.AudioContext)return;ctx??=new AudioContext();const o=ctx.createOscillator(),g=ctx.createGain();o.type='sine';o.frequency.value=freq;g.gain.value=volume*.00045;g.gain.exponentialRampToValueAtTime(.00001,ctx.currentTime+.13);o.connect(g).connect(ctx.destination);o.start();o.stop(ctx.currentTime+.14)}
export default function App(){
 const [prefs,set]=useState<typeof defaults>(()=>({...defaults,...read('navprefs')}));const {lang,volume}=prefs
 const t=(k:Exclude<keyof typeof text,'levels'>)=>text[k][lang]
 const [panel,open]=useState<'home'|'settings'|'credits'|'new'|'load'|'replace'|'game'>('home'),[langOpen,toggle]=useState(false),[active,pick]=useState(0),[full,fs]=useState(false),[launch,start]=useState(''),[ready,show]=useState(false),[failed,fail]=useState(false),[chosen,choose]=useState(0)
 const frame=useRef<HTMLIFrameElement>(null)
 const slots=[0,1,2].map(slot);const last=slots.map((s,i)=>({...s,i})).filter(s=>s.time).sort((a,b)=>b.time-a.time)[0]
 const menu=[...(last?[{key:'resume' as const,icon:Play}]:[]),{key:'new',icon:Play},{key:'load',icon:FolderOpen},{key:'settings',icon:Settings},{key:'credits',icon:UsersRound}] as const
 useEffect(()=>{try{localStorage.setItem('navprefs',JSON.stringify(prefs))}catch{}document.documentElement.lang=['en','uk','ru'][lang]},[prefs,lang])
 useEffect(()=>{const change=()=>fs(!!document.fullscreenElement);document.addEventListener('fullscreenchange',change);return()=>document.removeEventListener('fullscreenchange',change)},[])
 function back(){open('home');toggle(false);pick(0);show(false);fail(false)}
 function run(i:number,fresh:boolean){start('play/index.html?slot='+i+'&fresh='+Number(fresh)+'&'+new URLSearchParams(Object.entries(prefs).map(([k,v])=>[k,String(v)])));open('game')}
 useEffect(()=>{if(panel!=='game')return;const timeout=setTimeout(()=>fail(true),60000);function receive(e:MessageEvent){if(e.source!==frame.current?.contentWindow)return;if(e.data==='nav-ready'){clearTimeout(timeout);show(true);frame.current?.contentWindow?.focus()}if(e.data==='nav-home')back()}window.addEventListener('message',receive);return()=>{clearTimeout(timeout);window.removeEventListener('message',receive)}},[panel])
 function action(i:number){const k=menu[i]?.key;if(k==='resume')run(last.i,false);else if(k==='new'&&slots.includes(null))run(slots.indexOf(null),true);else if(k)open(k)}
 useEffect(()=>{function keys(e:KeyboardEvent){if(panel==='game')return;if(e.key==='Escape'){back();return}if(panel!=='home'||langOpen)return;const d=e.key==='ArrowDown'?1:e.key==='ArrowUp'?-1:0;if(d){e.preventDefault();(document.activeElement as HTMLElement)?.blur();pick((active+d+menu.length)%menu.length);tone(volume,330)}if(e.key==='Enter'&&document.activeElement===document.body){tone(volume);action(active)}}window.addEventListener('keydown',keys);return()=>window.removeEventListener('keydown',keys)})
 const language=(i:number)=>{set({...prefs,lang:i});toggle(false)}
 const top=<header><button title={t('sound')} aria-label={t('sound')} onClick={()=>{set({...prefs,volume:volume?0:65});tone(volume?0:65)}}>{volume?<Volume2/>:<VolumeX/>}</button><i/><button className="locale" onClick={()=>toggle(!langOpen)}><Globe/>{['EN','UA','RU'][lang]}<ChevronDown size={15}/></button><i/><button title={t('full')} onClick={async()=>{try{if(full)await document.exitFullscreen();else await document.documentElement.requestFullscreen()}catch{}}}>{full?<Minimize/>:<Maximize/>}</button>{langOpen&&<aside>{languages.map((l,i)=><button key={l} onClick={()=>language(i)}>{l}</button>)}</aside>}</header>
 if(panel==='game')return <main className="play"><iframe ref={frame} src={launch} title="NAVRION" allow="autoplay; fullscreen" style={{opacity:ready?1:0}}/>{!ready&&<section><Brand/><h2>{failed?t('error'):t('loading')}</h2>{!failed&&<LoaderCircle className="animate-spin"/>}<button onClick={back}><ArrowLeft/>{t('back')}</button></section>}</main>
 return <main onClick={e=>{tone(volume);if(!(e.target as HTMLElement).closest('header'))toggle(false)}}>
 {top}
 {panel==='home'?<section className="home"><Brand/><h1>{t('subtitle')}</h1><nav onMouseLeave={()=>pick(0)}>{menu.map(({key,icon:Icon},i)=><button key={key} className={i===active?'active':''} onFocus={()=>pick(i)} onMouseEnter={()=>pick(i)} onClick={()=>action(i)}><Icon/>{t(key)}{i===active&&<ChevronRight className="next"/>}</button>)}</nav></section>:
 <section className="dialog"><div className="mini"><Brand/></div><h2>{panel==='replace'?t('replace'):t(panel)}</h2>
 {panel==='settings'&&<><label>{t('language')}<select value={lang} onChange={e=>language(+e.target.value)}>{languages.map((l,i)=><option key={l} value={i}>{l}</option>)}</select></label><label>{t('quality')}<select value={prefs.quality} onChange={e=>set({...prefs,quality:+e.target.value})}>{text.levels[lang].map((l,i)=><option key={l} value={i}>{l}</option>)}</select></label>{(['volume','sens','fov'] as const).map(k=><label key={k}>{t(k)}<input type="range" min={k==='fov'?55:k==='sens'?5:0} max="100" value={prefs[k]} onChange={e=>set({...prefs,[k]:+e.target.value})}/><output>{prefs[k]}</output></label>)}</>}
 {panel==='credits'&&<><p>{t('about')}</p><p>{t('art')}</p><small>GODOT ENGINE · MIT · <a href="https://godotengine.org/license/" target="_blank" rel="noreferrer">LICENSE</a></small><a className="back block" download href="NAVRION-Windows.zip">{t('download')}</a></>}
 {(panel==='new'||panel==='load')&&slots.map((s,i)=><button className="slot" disabled={panel==='load'&&(!s||s.bad)} key={i} onClick={()=>{if(panel==='load')run(i,false);else{choose(i);open('replace')}}}><span>{t('slot')} 0{i+1}</span>{!s?t('free'):s.bad?t('broken'):<span>{t('stage')} · {Math.round(s.step/13*100)}%<small>{new Date(s.time*1000).toLocaleString()}</small></span>}</button>)}
 {panel==='replace'&&<button className="slot" onClick={()=>run(chosen,true)}>{t('new')} · {t('slot')} 0{chosen+1}<ChevronsRight/></button>}
 <button className="back" onClick={back}><ArrowLeft/>{t('back')}</button></section>}
 <footer><div className="keys"><kbd><ArrowUp/></kbd><kbd><ArrowDown/></kbd>{t('navigate')}<kbd><CornerDownLeft/></kbd>{t('select')}</div><div className="location"><MapPin/>{t('port')}<i/>06:42 <span>LT</span></div></footer>
 </main>
}
