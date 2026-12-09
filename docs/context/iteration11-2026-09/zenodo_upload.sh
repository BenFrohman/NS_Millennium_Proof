#!/usr/bin/env bash
# Optional: publish this folder through the Zenodo REST API.
# There is no Grok-account CLI that can do this for you.
#
# 1. Create a personal token:
#    https://zenodo.org/account/settings/applications/tokens/new
#    scopes: deposit:write  and  deposit:actions
# 2. export ZENODO_TOKEN=xxxxxxxx
# 3. bash zenodo_upload.sh
#
# Docs: https://developers.zenodo.org/

set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
TOKEN="${ZENODO_TOKEN:-}"
if [[ -z "$TOKEN" ]]; then
  echo "Set ZENODO_TOKEN first. Create one at"
  echo "https://zenodo.org/account/settings/applications/tokens/new"
  exit 1
fi

API="https://zenodo.org/api"
AUTH="Authorization: Bearer ${TOKEN}"

echo "Creating empty deposit..."
DEPOSIT=$(curl -sS -H "$AUTH" -H "Content-Type: application/json" \
  -X POST "$API/deposit/depositions" -d '{}')
ID=$(python3 - <<PY
import json,sys
print(json.loads('''$DEPOSIT''')["id"])
PY
)
BUCKET=$(python3 - <<PY
import json
print(json.loads('''$DEPOSIT''')["links"]["bucket"])
PY
)
echo "Deposition id: $ID"
echo "Bucket: $BUCKET"

# First file = preview. Cover first.
for f in \
  00_COVER_Official_Proposed_Theorem.pdf \
  01_Frohman_Conditional_Criterion_I11.pdf \
  02_Iteration11_Kappa32_Ledger.pdf \
  03_H1_Trials_v02.pdf \
  README.md CITATION.cff NOTICE.txt LICENSE ZENODO_FORM.md .zenodo.json
do
  echo "Uploading $f"
  curl -sS -H "$AUTH" -X PUT \
    "$BUCKET/$f" \
    --data-binary @"$DIR/$f" >/dev/null
done

echo "Writing metadata..."
curl -sS -H "$AUTH" -H "Content-Type: application/json" \
  -X PUT "$API/deposit/depositions/$ID" \
  --data @"$DIR/zenodo_api_metadata.json" >/dev/null

echo
echo "Draft created. Review and publish yourself:"
echo "  https://zenodo.org/deposit/$ID"
echo
echo "To publish from the API after you have reviewed the draft:"
echo "  curl -H \"$AUTH\" -X POST $API/deposit/depositions/$ID/actions/publish"
echo
echo "This script does NOT publish automatically."
