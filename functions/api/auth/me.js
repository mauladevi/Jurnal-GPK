import {json,session,fail} from '../_lib.js';
export async function onRequestGet(c){const u=await session(c);return u?json({user:u}):fail('Belum login.',401)}
