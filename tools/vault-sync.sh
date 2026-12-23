#!/bin/bash
# Copies the repo's handover, plan, rules and handoff into the owner's Obsidian vault (this PC only). Run it before every commit:
#   bash tools/vault-sync.sh
# The session notes in the vault's wiki/ are written by hand: see NEXT_CLAUDE.md, "The Obsidian vault".
vault="/c/Users/Admin/Documents/SUPABURB Vault"; cd "$(dirname "$0")/.." || exit 1
[ -d "$vault" ] || { echo "no vault here"; exit 1; }
cp NEXT_CLAUDE.md "$vault/Instructions for the next Claude.md" && cp PLAN.md "$vault/SUPABURB Master Plan.md" && cp PLAN2.md "$vault/SUPABURB Master Plan 2.md" && cp PLAN3.md "$vault/SUPABURB Profiles and Stickers Brief.md" &&
cp START_HERE.md "$vault/START HERE (next Claude).md" && cp STICKERS.md "$vault/SUPABURB Stickers Guide.md" && cp AUDIT.md "$vault/SUPABURB Audit.md" && cp CLAUDE.md "$vault/SUPABURB Rules (CLAUDE.md).md" && cp HANDOFF.md "$vault/SUPABURB Handoff.md" && echo "vault is up to date"
