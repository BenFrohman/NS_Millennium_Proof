#!/usr/bin/env bash
# Compare the main theorem text of the paper (Thm 3.1, between %% LOCK-QUOTE-BEGIN and
# %% LOCK-QUOTE-END) byte for byte with the locked PAPER_QUOTE in NSFormB/Semantics.lean, and both
# with the "quote" field of the lock FormBStrainReduction in truth-gate-formb.lock.json.
# Then do the same for every other lock of truth-gate-formb.lock.json, whose blocks are marked
# "%% LOCK-QUOTE-BEGIN <id>" / "%% LOCK-QUOTE-END <id>" in the paper and
# "PAPER_QUOTE_BEGIN <id>" / "PAPER_QUOTE_END <id>" in NSFormB/Semantics.lean.
# No normalisation: trailing newlines and whitespace count. Exit 0 only if all three are identical
# and the quote is non-empty. Fails if a marker is missing or occurs more than once.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(git -C "$here" rev-parse --show-toplevel)"
tex="$here/FormB_Conditional_Theorem_T3.tex"
sem="$root/NSFormB/Semantics.lean"
lock="$root/truth-gate-formb.lock.json"
for f in "$tex" "$sem" "$lock"; do
  test -s "$f" || { echo "LOCK QUOTE FAIL: missing or empty $f"; exit 1; }
done
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
python3 - "$tex" "$sem" "$lock" "$work" <<'PY'
import json, sys
tex, sem, lock, work = sys.argv[1:5]

def block(path, begin, end):
    lines = open(path, 'rb').read().split(b'\n')
    b = [i for i, l in enumerate(lines) if l.rstrip(b'\r') == begin]
    e = [i for i, l in enumerate(lines) if l.rstrip(b'\r') == end]
    if len(b) != 1 or len(e) != 1 or not b[0] < e[0]:
        sys.exit(f"LOCK QUOTE FAIL: {path}: need exactly one {begin!r} before one {end!r} "
                 f"(found {len(b)} begin, {len(e)} end)")
    inner = lines[b[0] + 1:e[0]]
    # the bytes between the marker lines, including the newline that ends the last inner line
    return b'\n'.join(inner) + b'\n'

paper = block(tex, b'%% LOCK-QUOTE-BEGIN', b'%% LOCK-QUOTE-END')
seman = block(sem, b'PAPER_QUOTE_BEGIN', b'PAPER_QUOTE_END')
open(f"{work}/paper_quote.txt", 'wb').write(paper)
open(f"{work}/semantics_quote.txt", 'wb').write(seman)
print(f"paper quote bytes: {len(paper)}; Semantics.lean quote bytes: {len(seman)}")
PY
# JSON string -> bytes: decode the JSON escape sequences of the quote value only.
python3 - "$lock" "$work" <<'PY'
import json, sys
lock, work = sys.argv[1:3]
j = json.load(open(lock, encoding='utf-8'))
locks = [l for l in j['locks'] if l.get('id') == 'FormBStrainReduction']
if len(locks) != 1:
    sys.exit(f"LOCK QUOTE FAIL: expected one lock FormBStrainReduction, found {len(locks)}")
open(f"{work}/lockjson_quote.txt", 'wb').write((locks[0]['paper']['quote'] + '\n').encode('utf-8'))
PY
for f in paper_quote semantics_quote lockjson_quote; do
  if ! test -s "$work/$f.txt"; then echo "LOCK QUOTE FAIL: $f is empty"; exit 1; fi
done
cmp "$work/paper_quote.txt" "$work/semantics_quote.txt"
cmp "$work/paper_quote.txt" "$work/lockjson_quote.txt"
echo "LOCK QUOTE PASS: paper Thm 3.1 == NSFormB/Semantics.lean PAPER_QUOTE == truth-gate-formb.lock.json quote (byte-identical, sha256 $(sha256sum "$work/paper_quote.txt" | cut -d' ' -f1))"
python3 - "$tex" "$sem" "$lock" <<'PY'
import json, sys
tex, sem, lock = sys.argv[1:4]

def block(path, begin, end):
    lines = open(path, 'rb').read().split(b'\n')
    b = [i for i, l in enumerate(lines) if l.rstrip(b'\r') == begin]
    e = [i for i, l in enumerate(lines) if l.rstrip(b'\r') == end]
    if len(b) != 1 or len(e) != 1 or not b[0] < e[0]:
        sys.exit(f"LOCK QUOTE FAIL: {path}: need exactly one {begin!r} before one {end!r} "
                 f"(found {len(b)} begin, {len(e)} end)")
    return b'\n'.join(lines[b[0] + 1:e[0]]) + b'\n'

j = json.load(open(lock, encoding='utf-8'))
others = [l for l in j['locks'] if l.get('id') != 'FormBStrainReduction']
for l in others:
    i = l['id'].encode()
    paper = block(tex, b'%% LOCK-QUOTE-BEGIN ' + i, b'%% LOCK-QUOTE-END ' + i)
    seman = block(sem, b'PAPER_QUOTE_BEGIN ' + i, b'PAPER_QUOTE_END ' + i)
    js = (l['paper']['quote'] + '\n').encode('utf-8')
    if len(paper) <= 1:
        sys.exit(f"LOCK QUOTE FAIL: {l['id']}: empty quote")
    if not (paper == seman == js):
        sys.exit(f"LOCK QUOTE FAIL: {l['id']}: paper / Semantics.lean / lock file quotes differ")
    print(f"LOCK QUOTE PASS: {l['id']}: paper == NSFormB/Semantics.lean PAPER_QUOTE == lock file quote ({len(paper)} bytes)")
PY
