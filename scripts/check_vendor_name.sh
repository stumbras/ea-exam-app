#!/usr/bin/env bash
# Fail if a user-facing file still names the tax-software vendor,
# or still uses the retired plural product name "Solving Life Taxes".
# Vendor names: OLT, OLTPRO, OLT Pro, OLT Pro Web, OnLine Taxes, Online Taxes,
# olt.com, and MyTaxOffice. Word boundaries skip bolt, volt, revolt, and Thunderbolt.
# The CSS class ".olt" (and class="olt") is an internal identifier and is ignored.
# "Solving Life Tax" (singular) is the current name and is allowed.
set -eu
cd "$(dirname "$0")/.."
python3 - << 'PY'
import os, re, sys
root = "."
pat = re.compile(
    r"(?i)(?<![A-Za-z])(?:"
    r"oltpro(?:\s*web)?|"
    r"olt\s+pro(?:\s+web)?|"
    r"online\s+taxes|"
    r"olt\.com|"
    r"mytaxoffice|"
    r"olt|"
    r"solving\s+life\s+taxes"
    r")(?![A-Za-z])"
)
skip_dirs = {".git", "node_modules", ".wrangler"}
skip_files = {
    "HISTORY.md",
    "src/HISTORY.md",
    "scripts/check_vendor_name.sh",
}
text_ext = {
    ".html", ".js", ".json", ".md", ".txt", ".css", ".py",
    ".xml", ".webmanifest", ".svg", ".mjs", ".sh",
}
hits = []
for dirpath, dirs, files in os.walk(root):
    dirs[:] = [d for d in dirs if d not in skip_dirs and not d.startswith(".")]
    for fn in files:
        ext = os.path.splitext(fn)[1].lower()
        if ext not in text_ext:
            continue
        path = os.path.join(dirpath, fn)
        rel = os.path.relpath(path, root)
        if rel in skip_files or rel.startswith("src/tmp/"):
            continue
        try:
            lines = open(path, encoding="utf-8").read().splitlines()
        except (UnicodeDecodeError, OSError):
            continue
        for i, line in enumerate(lines, 1):
            for m in pat.finditer(line):
                before = line[:m.start()]
                if before.endswith(".") or before.endswith('class="') or before.endswith("class='"):
                    continue
                hits.append(f"{rel}:{i}: {m.group()}")
if hits:
    print(f"vendor name or retired product name found in {len(hits)} place(s):")
    print("\n".join(hits))
    sys.exit(1)
print("ok: no vendor name or retired product name in user-facing files")
PY
