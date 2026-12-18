// Run on the production workstation only. Use voices licensed for game distribution.
import {readFile,mkdir,writeFile,rename,access} from 'node:fs/promises'
import {createHash} from 'node:crypto'
const key=process.env.FISH_API_KEY, model=process.env.FISH_MODEL||'s2.1-pro'
const lines=JSON.parse(await readFile('game/lines.json','utf8'))
const queue=[['MARA',0],['MARA',12]]
const langs=['EN','UK','RU']
if(!key) {console.error('FISH_API_KEY missing. Keeping offline dialogue.');process.exitCode=1}
else {
 await mkdir('game/voices',{recursive:true})
 for(const [name,i] of queue) for(const [l,lang] of langs.entries()){
  const reference_id=process.env[`FISH_${name}_${lang}`]; if(!reference_id)continue
  const text=lines.brief[i][l].split('\n\n').pop().trim()
  const body=JSON.stringify({text,reference_id,format:'mp3'})
  const hash=createHash('sha256').update(model+body).digest('hex')
  const path=`game/voices/${i}_${l}.mp3`, stamp=path+'.sha256'
  if(await access(path).then(()=>true,()=>false) && await readFile(stamp,'utf8').catch(()=>'')===hash)continue
  for(let n=0;n<3;n++){
   try{
    const r=await fetch('https://api.fish.audio/v1/tts',{method:'POST',headers:{Authorization:`Bearer ${key}`,model,'Content-Type':'application/json'},body,signal:AbortSignal.timeout(45000)})
    if([401,403].includes(r.status)){console.error('Fish Audio rejected authorization. Check API key, voice and model permissions.');process.exit(1)}
    if(r.status===429||r.status>=500)throw Error('Temporary outage')
    if(!r.ok||!r.headers.get('content-type')?.startsWith('audio/')){console.error(`Fish TTS ${r.status}: check request, model and voice for ${lang}`);process.exitCode=1;break}
    const audio=new Uint8Array(await r.arrayBuffer());if(audio.length<200)throw Error('Empty audio')
    await writeFile(path+'.tmp',audio);await rename(path+'.tmp',path);await writeFile(stamp,hash);break
   }catch{if(n===2){console.error(`Voice ${i}/${lang} unavailable. Retaining offline fallback.`);process.exitCode=1}else await new Promise(resolve=>setTimeout(resolve,1000*2**n))}
  }
 }
}
