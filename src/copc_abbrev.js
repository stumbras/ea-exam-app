/* ===== Colorado Property (part 23) and Casualty (part 24): plain-English meanings next to abbreviations.
   Solving Life LLC. Runs after every P&C bank file, so question ids (hash of the original stem) and flashcard ids
   (hash of the original front) stay the same. Answer choices are left unchanged so length balance stays intact.
   First mention in each stem, explanation, flashcard front/back, or study-note fact gets a short meaning in parentheses.
   Skips a stem when the question is asking what the abbreviation itself means. Skips a term that is already expanded. ===== */
(function(){
const M={
"P&C":"Property and Casualty",
"DICE":"Declarations, Insuring Agreement, Conditions, Exclusions",
"ACV":"Actual Cash Value",
"RCV":"Replacement Cost Value",
"RC":"Replacement Cost",
"ISO":"Insurance Services Office",
"NAIC":"National Association of Insurance Commissioners",
"FCRA":"Fair Credit Reporting Act",
"DP-1":"Dwelling Basic Form",
"DP-2":"Dwelling Broad Form",
"DP-3":"Dwelling Special Form",
"DP":"Dwelling Policy",
"HO-2":"Homeowners Broad Form",
"HO-3":"Homeowners Special Form",
"HO-4":"Homeowners Contents Broad Form",
"HO-5":"Homeowners Comprehensive Form",
"HO-6":"Homeowners Unit-Owners Form",
"HO-7":"Homeowners Mobile Home Form",
"HO-8":"Homeowners Modified Coverage Form",
"HO":"Homeowners",
"MH":"Mobile Home",
"HUD":"Department of Housing and Urban Development",
"WHARVVES":"Windstorm, Hail, Aircraft, Riot, Vehicles, Volcanic Eruption, Explosion, Smoke",
"BIG AFFECT":"Burglary damage, Ice and snow, Glass, Accidental water discharge, Falling objects, Freezing, Electrical damage, Collapse, Tearing apart",
"V&MM":"Vandalism and Malicious Mischief",
"VMM":"Vandalism and Malicious Mischief",
"EC":"Extended Coverage",
"CPL":"Comprehensive Personal Liability",
"SIR":"Self-Insured Retention",
"PAP":"Personal Auto Policy",
"BI":"Bodily Injury",
"PD":"Property Damage",
"UM/UIM":"Uninsured and Underinsured Motorist",
"UIM":"Underinsured Motorist",
"UM":"Uninsured Motorist",
"UMPD":"Uninsured Motorist Property Damage",
"CSL":"Combined Single Limit",
"PIP":"Personal Injury Protection",
"CPP":"Commercial Package Policy",
"BOP":"Businessowners Policy",
"CGL":"Commercial General Liability",
"DIC":"Difference in Conditions",
"MCS-90":"Motor Carrier Act endorsement",
"E&O":"Errors and Omissions",
"D&O":"Directors and Officers liability",
"EL":"Employers Liability",
"NFIP":"National Flood Insurance Program",
"FEMA":"Federal Emergency Management Agency",
"FAIR":"Fair Access to Insurance Requirements",
"TRIA":"Terrorism Risk Insurance Act",
"ALE":"Additional Living Expense",
"BPP":"Business Personal Property",
"WC":"Workers' Compensation",
"EPLI":"Employment Practices Liability Insurance",
"JUA":"Joint Underwriting Association",
"DOI":"Division of Insurance",
"CE":"Continuing Education",
"NIPR":"National Insurance Producer Registry",
"DORA":"Department of Regulatory Agencies",
"GLBA":"Gramm-Leach-Bliley Act",
"TNC":"Transportation Network Company",
"NCCI":"National Council on Compensation Insurance",
"TTD":"Temporary Total Disability",
"ERP":"Extended Reporting Period",
"CLUE":"Comprehensive Loss Underwriting Exchange",
"FELA":"Federal Employers Liability Act",
"WYO":"Write Your Own",
"CIGA":"Colorado Insurance Guaranty Association",
"P&I":"Protection and Indemnity",
"MVR":"Motor Vehicle Report",
"RRG":"Risk Retention Group",
"ICC":"Increased Cost of Compliance",
"SAWW":"State Average Weekly Wage",
"FTC":"Federal Trade Commission",
"CP":"Commercial Property",
"C.R.S.":"Colorado Revised Statutes",
"CAN-SPAM":"Controlling the Assault of Non-Solicited Pornography and Marketing Act",
"A&H":"Accident and Health",
"MedPay":"Medical Payments",
"HOA":"Homeowners Association"
};
const KEYS=Object.keys(M).sort((a,b)=>b.length-a.length);
function escRe(s){return s.replace(/[.*+?^${}()|[\]\\]/g,"\\$&")}
const RX=new RegExp("(?<![A-Za-z0-9])(?:"+KEYS.map(escRe).join("|")+")(?![A-Za-z0-9])","g");
function boundOk(text,idx,abbr){
  if(abbr==="UM" && text.slice(idx,idx+6)==="UM/UIM")return false;
  if(abbr==="UIM" && text.slice(Math.max(0,idx-3),idx)==="UM/")return false;
  if((abbr==="HO"||abbr==="DP") && text.charAt(idx+abbr.length)==="-")return false;
  return true;
}
function parenSpan(text,idx){
  const before=text.slice(0,idx);
  const open=before.lastIndexOf("("), close=before.lastIndexOf(")");
  if(open<=close)return null;
  const end=text.indexOf(")",idx);
  if(end<0)return null;
  return {open, end, inner:text.slice(open+1,end)};
}
function norm(s){return String(s||"").toLowerCase().replace(/[^a-z0-9]+/g,"")}
function already(text,idx,abbr,meaning){
  const after=text.slice(idx+abbr.length);
  if(/^\s*\(/.test(after))return true;
  const before=text.slice(Math.max(0,idx-meaning.length-24),idx);
  const ml=norm(meaning), bl=norm(before);
  if(ml && bl.includes(ml))return true;
  const span=parenSpan(text,idx);
  if(span && span.inner.trim()===abbr){
    const pre=norm(text.slice(Math.max(0,span.open-meaning.length-12),span.open));
    if(ml && pre.includes(ml))return true;
  }
  const win=text.slice(Math.max(0,idx-meaning.length-abbr.length-16), Math.min(text.length, idx+abbr.length+meaning.length+16));
  const nw=norm(win), na=norm(abbr);
  if(ml && nw.includes(ml) && (nw.includes(na) ))return true;
  return false;
}
function expand(text){
  text=String(text||"");
  if(!text)return text;
  const seen=new Set();
  let out="", last=0, m;
  RX.lastIndex=0;
  while((m=RX.exec(text))){
    const abbr=m[0], meaning=M[abbr];
    if(!meaning)continue;
    if(!boundOk(text,m.index,abbr))continue;
    if(seen.has(abbr))continue;
    if(already(text,m.index,abbr,meaning)){seen.add(abbr);continue}
    const span=parenSpan(text,m.index);
    if(span){
      out+=text.slice(last,m.index)+abbr+": "+meaning;
      last=m.index+abbr.length;
    }else{
      out+=text.slice(last,m.index)+abbr+" ("+meaning+")";
      last=m.index+abbr.length;
    }
    seen.add(abbr);
  }
  return last?out+text.slice(last):text;
}
function hasAbbr(text){RX.lastIndex=0;return RX.test(String(text||""))}
function spoilerStem(it){
  const s=String(it.s||"");
  if(/\b(stands? for|which abbreviation|which acronym)\b/i.test(s))return true;
  if(/\bwhat does\b/i.test(s) && /\bmean\b/i.test(s) && hasAbbr(s))return true;
  const ans=String((it.opts&&it.opts[it.ans])||"");
  if(!ans)return false;
  RX.lastIndex=0;let m;
  while((m=RX.exec(s))){
    const meaning=M[m[0]];
    if(meaning && ans.toLowerCase().indexOf(meaning.toLowerCase())>=0 && ans.length<=meaning.length+24)return true;
  }
  return false;
}
function isPureAcronymFront(f){return /^[A-Z][A-Z0-9&\/ -]{1,12}$/.test(String(f||""))}
try{
  BANK.forEach(it=>{
    if(it.p!==23 && it.p!==24)return;
    if(it.t==="q"){
      it._s0=it.s;
      if(!spoilerStem(it))it.s=expand(it.s);
      if(it.ex)it.ex=expand(it.ex);
    }else if(it.t==="f"){
      if(it.f && !isPureAcronymFront(it.f))it.f=expand(it.f);
      if(it.b)it.b=expand(it.b);
    }
  });
  if(typeof EXPL==="object"){
    Object.keys(EXPL).forEach(id=>{
      if(/^p2[34]f/.test(id) && EXPL[id])EXPL[id]=expand(EXPL[id]);
    });
  }
}catch(e){}
if(typeof window!=="undefined")window.pcAbbrevExpand=expand;
})();
