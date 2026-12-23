/* ===== Colorado insurance apps: plain-English meanings next to abbreviations.
   Parts 23 and 24: Property and Casualty. Parts 22 and 25: Accident and Health, and Life.
   Solving Life LLC. Runs after every bank file, so question ids (hash of the original stem) and flashcard ids
   (hash of the original front) stay the same. Answer choices are left unchanged so length balance stays intact.
   First mention in each stem, explanation, flashcard front/back, or study-note fact gets a short meaning in parentheses.
   Skips a stem when the question is asking what the abbreviation itself means. Skips a term that is already expanded.
   Mock exams keep the original stem in _s0. ===== */
(function(){
const PC={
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
"APA":"Administrative Procedure Act",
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
const LH={
"A&H":"Accident and Health",
"ACA":"Affordable Care Act",
"AD&D":"Accidental Death and Dismemberment",
"ADL":"Activities of Daily Living",
"AIME":"Average Indexed Monthly Earnings",
"AML":"Anti-Money Laundering",
"APS":"Attending Physician Statement",
"ASO":"Administrative Services Only",
"BOE":"Business Overhead Expense",
"C.R.S.":"Colorado Revised Statutes",
"CHP+":"Child Health Plan Plus",
"CHIP":"Children's Health Insurance Program",
"CLHIPA":"Colorado Life and Health Insurance Protection Association",
"COB":"Coordination of Benefits",
"COBRA":"Consolidated Omnibus Budget Reconciliation Act",
"COLA":"Cost of Living Adjustment",
"CSR":"Cost-Sharing Reduction",
"CSV":"Cash Surrender Value",
"DB":"Death Benefit",
"DOI":"Division of Insurance",
"DORA":"Department of Regulatory Agencies",
"DRG":"Diagnosis-Related Group",
"EAP":"Employee Assistance Program",
"EIA":"Equity-Indexed Annuity",
"EOB":"Explanation of Benefits",
"EPO":"Exclusive Provider Organization",
"ERISA":"Employee Retirement Income Security Act",
"ETI":"Extended Term Insurance",
"FCRA":"Fair Credit Reporting Act",
"FIA":"Fixed Indexed Annuity",
"FINRA":"Financial Industry Regulatory Authority",
"GLBA":"Gramm-Leach-Bliley Act",
"APA":"Administrative Procedure Act",
"HIV":"Human Immunodeficiency Virus",
"FPDA":"Flexible Premium Deferred Annuity",
"FSA":"Flexible Spending Account",
"GIR":"Guaranteed Insurability Rider",
"GPO":"Guaranteed Purchase Option",
"HDHP":"High Deductible Health Plan",
"HIPAA":"Health Insurance Portability and Accountability Act",
"HMO":"Health Maintenance Organization",
"HRA":"Health Reimbursement Arrangement",
"HSA":"Health Savings Account",
"IADL":"Instrumental Activities of Daily Living",
"IEP":"Initial Enrollment Period",
"IRA":"Individual Retirement Account",
"IRC":"Internal Revenue Code",
"IUL":"Indexed Universal Life",
"LIFO":"Last In, First Out",
"LTC":"Long-Term Care",
"LTCI":"Long-Term Care Insurance",
"LTDI":"Long-Term Disability Income",
"MCO":"Managed Care Organization",
"MEC":"Modified Endowment Contract",
"MIB":"Medical Information Bureau",
"MOOP":"Maximum Out of Pocket",
"MVA":"Market Value Adjustment",
"MYGA":"Multi-Year Guaranteed Annuity",
"NAIC":"National Association of Insurance Commissioners",
"NFO":"Nonforfeiture Option",
"NIPR":"National Insurance Producer Registry",
"OASDI":"Old-Age, Survivors, and Disability Insurance",
"OEP":"Open Enrollment Period",
"OOP":"Out of Pocket",
"PCP":"Primary Care Physician",
"PIA":"Primary Insurance Amount",
"POS":"Point of Service",
"PPACA":"Patient Protection and Affordable Care Act",
"PPO":"Preferred Provider Organization",
"RMD":"Required Minimum Distribution",
"RPU":"Reduced Paid-Up",
"SEP":"Special Enrollment Period",
"SNF":"Skilled Nursing Facility",
"SPDA":"Single Premium Deferred Annuity",
"SPIA":"Single Premium Immediate Annuity",
"SSDI":"Social Security Disability Insurance",
"STDI":"Short-Term Disability Income",
"STOLI":"Stranger-Owned Life Insurance",
"TPA":"Third-Party Administrator",
"UCR":"Usual, Customary, and Reasonable",
"UL":"Universal Life",
"VUL":"Variable Universal Life",
"WOP":"Waiver of Premium",
"CE":"Continuing Education"
};
const LIFE=Object.assign({},LH,{"SEP":"Simplified Employee Pension","SIMPLE":"Savings Incentive Match Plan for Employees"});
delete LIFE.POS;
function escRe(s){return s.replace(/[.*+?^${}()|[\]\\]/g,"\\$&")}
function makeRx(M){const KEYS=Object.keys(M).sort((a,b)=>b.length-a.length);return new RegExp("(?<![A-Za-z0-9])(?:"+KEYS.map(escRe).join("|")+")(?![A-Za-z0-9])","g")}
function boundOk(text,idx,abbr){
  if(abbr==="UM" && text.slice(idx,idx+6)==="UM/UIM")return false;
  if(abbr==="UIM" && text.slice(Math.max(0,idx-3),idx)==="UM/")return false;
  if((abbr==="HO"||abbr==="DP") && text.charAt(idx+abbr.length)==="-")return false;
  if(abbr==="UL" && /universal life/i.test(text.slice(Math.max(0,idx-16),idx)))return false;
  if(abbr==="IRA" && /retirement account/i.test(text.slice(Math.max(0,idx-28),idx)))return false;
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
function expandWith(M,RX,text){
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
function hasAbbr(RX,text){RX.lastIndex=0;return RX.test(String(text||""))}
function spoilerStem(M,RX,it){
  const s=String(it.s||"");
  if(/\b(stands? for|which abbreviation|which acronym)\b/i.test(s))return true;
  if(/\bwhat does\b/i.test(s) && /\bmean\b/i.test(s) && hasAbbr(RX,s))return true;
  const ans=String((it.opts&&it.opts[it.ans])||"");
  if(!ans)return false;
  RX.lastIndex=0;let m;
  while((m=RX.exec(s))){
    const meaning=M[m[0]];
    if(meaning && ans.toLowerCase().indexOf(meaning.toLowerCase())>=0 && ans.length<=meaning.length+24)return true;
  }
  return false;
}
function isPureAcronymFront(f){return /^[A-Z][A-Z0-9&\/+ -]{1,12}$/.test(String(f||""))}
const PCRX=makeRx(PC), LHRX=makeRx(LH), LIFERX=makeRx(LIFE);
function pack(p){
  if(p===23||p===24)return [PC,PCRX];
  if(p===22)return [LH,LHRX];
  if(p===25)return [LIFE,LIFERX];
  return null;
}
try{
  BANK.forEach(it=>{
    const pk=pack(it.p); if(!pk)return;
    const M=pk[0], RX=pk[1];
    const expand=t=>expandWith(M,RX,t);
    if(it.t==="q"){
      it._s0=it.s;
      if(!spoilerStem(M,RX,it))it.s=expand(it.s);
      if(it.ex)it.ex=expand(it.ex);
    }else if(it.t==="f"){
      if(it.f && !isPureAcronymFront(it.f))it.f=expand(it.f);
      if(it.b)it.b=expand(it.b);
    }
  });
  if(typeof EXPL==="object"){
    Object.keys(EXPL).forEach(id=>{
      const m=/^p(2[2-5])f/.exec(id);
      if(!m)return;
      const pk=pack(+m[1]); if(!pk||!EXPL[id])return;
      EXPL[id]=expandWith(pk[0],pk[1],EXPL[id]);
    });
  }
}catch(e){}
if(typeof window!=="undefined"){
  window.pcAbbrevExpand=t=>expandWith(PC,PCRX,t);
  window.lhAbbrevExpand=t=>expandWith(LH,LHRX,t);
  window.lifeAbbrevExpand=t=>expandWith(LIFE,LIFERX,t);
}
})();
