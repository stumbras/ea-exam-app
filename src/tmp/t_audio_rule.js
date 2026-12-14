// Linas's rule (Dec 13 2026): audio never reads answer choices. Fails if any audio list part is multiple-choice style.
const fs=require('fs'),path=require('path');let bad=[];
for(const f of fs.readdirSync(path.join(__dirname,'..')).filter(f=>/_audio_list\.js$/.test(f))){const s=fs.readFileSync(path.join(__dirname,'..',f),'utf8');
  if(/exam style|all four answers|answer choices/i.test(s))bad.push(f)}
if(bad.length){console.log('AUDIO RULE BROKEN (multiple choice in audio):',bad.join(' '));process.exit(1)}console.log('audio rule ok: no multiple-choice audio');
