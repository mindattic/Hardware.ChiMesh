---
layer: release
status: living
---
# ChiMesh — Release charter

> The one finish line this repo is working toward. Every open ticket in this repo sits under one of the epics
> below, and every epic is part of the milestone. Work that does not fit is out of scope until this milestone is
> reached (owner, 2026-11-27, MAT-T319).

## 1. What this is
A buildable guide and PowerShell tooling for solar-powered RAK4631 Meshtastic nodes (stock firmware, LiFePO4
power) that prove multi-hop LoRa routing across Chicago.

## 2. The milestone: ChiMesh 1.0, first node live {#milestone}
- **Milestone:** MS-71, "first node built, provisioned and running on solar"
- **Published means:** the guide is the GitHub README plus its GitHub Pages docs site; the unit is one physical
  node deployed outdoors.
- **The natural stopping point:** the guide, parts catalog and provision/healthcheck tooling exist but have never
  met hardware. One node, built exactly by the guide, provisioned on a secured channel, passing the healthcheck and
  holding up on solar outdoors for a week, proves the whole build path and the power chain. Every later node is a
  repeat of a proven recipe, so this is where the guide becomes trustworthy.

## 3. Done when (acceptance checks)
1. exists — `scripts/cli/provision-node.ps1` sets the channel key from the MindAttic Vault (never from the command
   line) and `docs/overview.md` documents the secured channel (RFC 0001).
2. signoff — one node assembled per the README, provisioned with `ChiMesh.Console provision`, and
   `healthcheck` passes all six checks; output recorded in the README's Verify section.
3. signoff — the node runs outdoors on its panel and LFP cell for seven days without a brown-out; the observed
   power numbers are recorded in the README's Power budget.

## 4. Epics, in priority order
| Priority | Epic (ticket) | What it delivers | Features |
|---|---|---|---|
| 900 | HCM-T4 Node tooling ready | Secured-channel provisioning and docs that match the repo | HCM-T5 Secured channel PSK (990), HCM-T8 Docs match the repo (980) |
| 800 | HCM-T11 First node live | One node built, provisioned, healthchecked and proven on solar | HCM-T12 Build and provision (890), HCM-T17 Outdoor solar run (880) |

## 5. Out of scope (not before this milestone)
The complete product and its release sequence are in `docs/SPEC.md`. Permanent rejections (custom firmware, an
interactive configurator, bughunt sweeps) are on its Never list. Deferred to the next milestones, not dropped:
- The three-node multi-hop proof (`A → via B → C`) and the winter power verdict — MS-124.
- v2 disguised lamp-style enclosure — MS-125, after the protocol is proven.

## 6. Current verified state
- README sections 01–08, `config/parts.json` (20 parts, 4 axes), `config/versions.json` and part images exist and
  cross-reference (review only).
- `provision-node.ps1` / `healthcheck-mesh.ps1` / `ChiMesh.Console` hardened across CM-T11..T29 (region codes,
  exit codes, PS 5.1 parsing, read-back confirmation, pull-latest fast-forward) — never run against hardware.
- Docs site on GitHub Pages (f93c254, CM-T31).
- No node has been ordered or built; setting the channel key from the Vault (`1f70b49`, HCM-T6) has never run on
  hardware.

## 7. Decision record
- 2026-11-27 — charter drafted from README, BIBLE, RFC 0001 and tickets (FOR-T41); Legion vote: Approve, plurality quorum reached, 6/6 answering voters approve (3 providers without keys), no dissent.
- Triage: 1 open → done 0, duplicate 0, wont-do 1 (HCM-T3 generic bughunt), kept 0, new tasks 10.
- 2026-11-30 — MAT-T360 consolidation: 16 open → done 0, superseded 0, wont-do 0, kept 16 (six summaries reworded
  from README to docs/overview.md); spec: built 6, active 10 tasks, next milestones 8 stories (MS-124, MS-125).
  See `docs/SPEC.md`.
