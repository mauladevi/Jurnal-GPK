const enc=new TextEncoder();
export function json(data,status=200,headers={}){return new Response(JSON.stringify(data),{status,headers:{'content-type':'application/json; charset=utf-8','cache-control':'no-store',...headers}})}
export function fail(error,status=400){return json({error},status)}
export function id(){return crypto.randomUUID()}
function b64(bytes){return btoa(String.fromCharCode(...new Uint8Array(bytes))).replace(/\+/g,'-').replace(/\//g,'_').replace(/=+$/,'')}
async function digest(s){return b64(await crypto.subtle.digest('SHA-256',enc.encode(s)))}
export async function hashPassword(password,salt=b64(crypto.getRandomValues(new Uint8Array(16)))){const key=await crypto.subtle.importKey('raw',enc.encode(password),'PBKDF2',false,['deriveBits']);const bits=await crypto.subtle.deriveBits({name:'PBKDF2',salt:enc.encode(salt),iterations:210000,hash:'SHA-256'},key,256);return `${salt}.${b64(bits)}`}
export async function verifyPassword(password,stored){const [salt,hash]=stored.split('.');return await hashPassword(password,salt)===stored}
export async function session(context){const cookie=context.request.headers.get('Cookie')||'';const token=cookie.match(/(?:^|;\s*)gpk_session=([^;]+)/)?.[1];if(!token)return null;const th=await digest(decodeURIComponent(token));return await context.env.DB.prepare(`SELECT u.id,u.username,u.display_name AS displayName,u.role FROM sessions s JOIN users u ON u.id=s.user_id WHERE s.token_hash=? AND s.expires_at>? AND u.active=1`).bind(th,new Date().toISOString()).first()}
export async function requireUser(c){const u=await session(c);if(!u)throw new Error('401');return u}
export function cookie(token,maxAge=60*60*12){return `gpk_session=${encodeURIComponent(token)}; Path=/; HttpOnly; Secure; SameSite=Lax; Max-Age=${maxAge}`}
export async function createSession(c,userId){const token=b64(crypto.getRandomValues(new Uint8Array(32)));await c.env.DB.prepare('INSERT INTO sessions(token_hash,user_id,expires_at) VALUES(?,?,?)').bind(await digest(token),userId,new Date(Date.now()+12*3600e3).toISOString()).run();return token}
export async function body(c){try{return await c.request.json()}catch{return {}}}
export function admin(u){return u.role==='admin'}
