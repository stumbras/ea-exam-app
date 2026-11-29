// Writes split_parts.json: bank files that hold ONLY question data for given parts (no code, no declarations).
// build.py leaves such a file out of the light per-app pages (cit.html, drive.html, moto.html, cdl.html) whose part is not listed.
// Any file not in split_parts.json is always kept, so a new bank file is safe by default.
// Run: (cd /home/claude/tools-acorn || npm i acorn) ; NODE_PATH=/home/claude/tools-acorn/node_modules node tools/split_scan.js
const acorn = require('acorn'), fs = require('fs');
const src = fs.readFileSync('build.py', 'utf8');
const files = [...src.split('files=')[1].split('\n')[0].matchAll(/"([a-z0-9_]+\.js)"/g)].map(m => m[1]);
const REG = new Set(['Q', 'F', 'EX', 'QX', 'CX', 'U', 'LAB', 'TY']);
const out = {};
for (const f of files) {
  const ast = acorn.parse(fs.readFileSync(f, 'utf8'), {ecmaVersion: 'latest', sourceType: 'script'});
  let ok = true; const parts = new Set();
  for (const st of ast.body) {
    if (st.type === 'EmptyStatement') continue;
    const e = st.type === 'ExpressionStatement' && st.expression;
    if (e && e.type === 'CallExpression' && e.callee.type === 'Identifier' && REG.has(e.callee.name) && e.arguments[0] && e.arguments[0].type === 'Literal' && typeof e.arguments[0].value === 'number') { parts.add(e.arguments[0].value); continue; }
    // window.SIGNQ=Object.assign(window.SIGNQ||{},{...}) in the driver bank: sign pictures, read defensively by signs.js
    if (e && e.type === 'AssignmentExpression' && e.left.type === 'MemberExpression' && e.left.object.name === 'window' && e.left.property.name === 'SIGNQ') continue;
    ok = false; break;
  }
  if (ok && parts.size) out[f] = [...parts].sort((a, b) => a - b);
}
fs.writeFileSync('split_parts.json', JSON.stringify(out, null, 0));
console.log('pure data files:', Object.keys(out).length, 'of', files.length);
