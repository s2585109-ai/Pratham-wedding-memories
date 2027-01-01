import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS"};
Deno.serve(async (req)=>{
  if(req.method==="OPTIONS") return new Response("ok",{headers:cors});
  const json=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:{...cors,"Content-Type":"application/json"}});
  try{
    const url=Deno.env.get("SUPABASE_URL")!, anon=Deno.env.get("SUPABASE_ANON_KEY")!, service=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const authHeader=req.headers.get("Authorization"); if(!authHeader) return json({error:"Login required"},401);
    const caller=createClient(url,anon,{global:{headers:{Authorization:authHeader}}});
    const {data:{user},error:userErr}=await caller.auth.getUser(); if(userErr||!user) return json({error:"Invalid session"},401);
    const admin=createClient(url,service);
    const {data:role}=await admin.from("app_users").select("role").eq("id",user.id).maybeSingle();
    if(role?.role!=="admin") return json({error:"Only Main Admin can manage users"},403);
    const body=await req.json(); const action=body.action; const username=String(body.username||"").trim().toLowerCase();
    if(!/^[a-z0-9._-]{3,30}$/.test(username)) return json({error:"Invalid username"},400);
    const email=`${username}@users.prathamshadi.com`;
    if(action==="create"){
      const password=String(body.password||""); if(password.length<8) return json({error:"Password must be at least 8 characters"},400);
      const {data:created,error:createErr}=await admin.auth.admin.createUser({email,password,email_confirm:true});
      if(createErr) return json({error:createErr.message},400);
      const {error:insertErr}=await admin.from("app_users").insert({id:created.user.id,username,role:"uploader"});
      if(insertErr){await admin.auth.admin.deleteUser(created.user.id);return json({error:insertErr.message},400);}
      return json({success:true,username});
    }
    if(action==="revoke"){
      const {data:member,error:findErr}=await admin.from("app_users").select("id,role").eq("username",username).maybeSingle();
      if(findErr||!member) return json({error:"User not found"},404);
      if(member.role==="admin") return json({error:"Main Admin cannot be revoked here"},400);
      const {error:deleteErr}=await admin.auth.admin.deleteUser(member.id);
      if(deleteErr) return json({error:deleteErr.message},400);
      return json({success:true,revoked:username});
    }
    return json({error:"Unsupported action"},400);
  }catch(e){return json({error:e?.message||"Unexpected server error"},500);}
});
