#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

test -f backend/src/index.ts
test -f backend/migrations/0001_initial.sql
test -f backend/wrangler.jsonc
test -f AuraAudit/App/AuraAuditApp.swift
test -f AuraAudit/Features/Home/HomeView.swift
test -f AuraAuditTests/RemoteAuraAuditServiceTests.swift
test -f AuraAudit.xcodeproj/project.pbxproj
test -f project.yml
test -f web/pages/privacy.html
test -f docs/app-store-review-notes.md

echo "Aura Audit production structure looks good."
