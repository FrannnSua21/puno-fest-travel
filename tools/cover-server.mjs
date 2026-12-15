import {createServer} from 'node:http';
import {readFileSync} from 'node:fs';
import {randomUUID} from 'node:crypto';

const key = process.env.IMGBB_KEY || readFileSync(process.env.IMGBB_KEY_FILE,'utf8').trim();
if (!key) throw Error('Configura IMGBB_KEY_FILE');
const limit = 8 * 1024 * 1024;
const uploads = new Map();
const allowed = ['http://localhost:53821','http://127.0.0.1:53821'];
const project = 'punofesttravel';
const webKey = readFileSync(new URL('../lib/firebase_options.dart',import.meta.url),'utf8')
  .match(/web = FirebaseOptions\([\s\S]*?apiKey:\s*'([^']+)'/)[1];

async function organizer(token) {
  // Firebase validates the signature and project before we use the returned uid.
  const identity = await fetch('https://identitytoolkit.googleapis.com/v1/accounts:lookup?key='+webKey,{
    method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({idToken:token}),signal:AbortSignal.timeout(10000)
  });
  if(!identity.ok)return;
  const uid = (await identity.json()).users?.[0]?.localId;
  if(!uid)return;
  const profile = await fetch('https://firestore.googleapis.com/v1/projects/'+project+'/databases/(default)/documents/users/'+encodeURIComponent(uid),{
    headers:{Authorization:'Bearer '+token}, signal:AbortSignal.timeout(10000)
  });
  if(!profile.ok)return;
  const role = (await profile.json()).fields?.role?.stringValue;
  if(['admin','organizer'].includes(role))return uid;
}

createServer(async(req,res)=>{
  const send=(status,data={})=>{res.writeHead(status,{'Content-Type':'application/json','Cache-Control':'no-store'});res.end(JSON.stringify(data));};
  const origin=req.headers.origin;
  if(origin && !allowed.includes(origin))return send(403);
  if(origin)res.setHeader('Access-Control-Allow-Origin',origin);
  res.setHeader('Access-Control-Allow-Headers','authorization,content-type');
  res.setHeader('Access-Control-Allow-Methods','POST, OPTIONS');
  if(req.url!='/cover')return send(404);
  if(req.method==='OPTIONS')return send(204);
  if(req.method!=='POST')return send(405);
  const token=req.headers.authorization?.match(/^Bearer (\S+)$/)?.[1];
  if(!token)return send(401);
  try{
    const uid=await organizer(token);
    if(!uid)return send(403);
    const now=Date.now();
    const recent=(uploads.get(uid)||[]).filter(t=>now-t<60000);
    if(recent.length>=6)return send(429);
    uploads.set(uid,[...recent,now]);
    const chunks=[];
    let size=0;
    for await(const chunk of req){
      size+=chunk.length;
      if(size>limit)return send(413);
      chunks.push(chunk);
    }
    const bytes=Buffer.concat(chunks);
    const sig=bytes.subarray(0,12).toString('hex');
    const ext=sig.startsWith('ffd8ff')?'jpg':sig.startsWith('89504e470d0a1a0a')?'png':/^52494646.{8}57454250/.test(sig)?'webp':null;
    if(!ext)return send(415);
    const form=new FormData();
    form.set('key',key);
    form.set('image',new Blob([bytes]),'puno-fest-'+randomUUID()+'.'+ext);
    const response=await fetch('https://api.imgbb.com/1/upload',{method:'POST',body:form,redirect:'error',signal:AbortSignal.timeout(40000)});
    if(!response.ok)return send(502);
    const url=new URL((await response.json()).data.url);
    if(url.origin!=='https://i.ibb.co')return send(502);
    send(201,{url:url.href});
  }catch{send(502);}
}).listen(53822,'127.0.0.1',()=>console.log('Portadas listas en 127.0.0.1:53822'));
