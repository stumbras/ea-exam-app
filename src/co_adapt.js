/* ================= Colorado insurance exams get the EA engine (Dec 12 2026) =================
   Owner: "make sure all colorado insurance exams use ai api same as enrolled agent exam prep course, adaptive smart keeps
   progress and does everything to help pass exam, give readiness scores and all."
   Parts 22 (Accident & Health), 23 (Property) and 24 (Casualty) join the EA adaptive engine (exam_path.js, ea_adapt.js):
   - the guided exam path per blueprint topic, the red "Do this next" button, ask-first learning, high-yield first;
   - the readiness forecast weighted by the state blueprint (first try counts, untouched topics count against you,
     long-answer cue and thin-data cautions), shown live during every session instead of the old "readiness 0.4%";
   - the Diagnosis page (why answers are missed) and look-alike questions after fixing misses;
   - the AI coach card (exam date, day plan, readiness by topic, "Ask the AI coach") and the AI tutor
     ("Explain my mistake", "Ask the tutor") through the same sign-in, daily limit and cost cap as EA.
   These exams have no slide lessons, so the path is Learn, Practice, exam-style pack, mock, Strong per topic. */
[22,23,24,25].forEach(p=>{if(!XPU[p])XPU[p]=[]});
const coOn0=coOn;coOn=function(){try{if([22,23,24,25].includes(+part))return !!PARTS[part];return coOn0()}catch(_){return false}};
/* Loaded last, after coah_simple.js: the no-nonsense drill panel stays on top; under it come the readiness forecast
   card and the AI coach card, the same cards EA Parts 1 to 3 show. */
const coDoNextCO=doNextHtml;doNextHtml=function(){const h=coDoNextCO();try{if(![22,23,24,25].includes(+part))return h;
  return h+(typeof xaReadyHtml==="function"?xaReadyHtml():"")+(typeof coachHtml==="function"?coachHtml():"")}catch(_){return h}};
