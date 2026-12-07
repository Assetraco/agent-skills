#!/usr/bin/env bash
# The skills' source of truth is the website (lib/agent-skill.ts in the Assetra
# app). Run this after a site deploy to copy every published skill here, then
# commit. Each file is checked against the digest in the discovery index.
set -euo pipefail
cd "$(dirname "$0")/.."
site="${ASSETRA_URL:-https://assetra.co}"
index="$(curl -fsS "$site/.well-known/agent-skills/index.json")"
echo "$index" | python3 -c 'import json,sys; [print(s["name"], s["url"], s["digest"]) for s in json.load(sys.stdin)["skills"]]' |
while read -r name url digest; do
  tmp="$(mktemp)"
  curl -fsS "$site$url" -o "$tmp"
  got="sha256:$(sha256sum "$tmp" | cut -d' ' -f1)"
  [ "$digest" = "$got" ] || { echo "$name: digest mismatch (index $digest, file $got)" >&2; exit 1; }
  mkdir -p "skills/$name"
  mv "$tmp" "skills/$name/SKILL.md"
  echo "skills/$name/SKILL.md synced"
done
