const fs=require('fs');global.window={};const B=[];global.Q=(p,d,lv,st,c,w,ex)=>B.push({p,d,t:'q',st});global.QX=(...a)=>Q(...a);global.F=(p,d)=>B.push({p,d,t:'f'});global.TY=()=>{};
const files=JSON.parse(require('child_process').execSync("python3 -c \"import re;s=open('build.py').read();print(__import__('json').dumps(eval(re.search(r'files=(\\[.*?\\])',s,re.S).group(1))))\"").toString());
for(const f of files){try{eval(fs.readFileSync(f,'utf8').replace(/^\s*const /gm,'var ').replace(/^\s*let /gm,'var '))}catch(e){}}
const c={};B.filter(x=>x.p===5).forEach(x=>{const k=x.t+'-'+x.d;c[k]=(c[k]||0)+1});console.log(c,B.filter(x=>x.p===5&&x.t==='q').length)
