---
codex: 1
project: Hardware.ChiMesh
code: HCM
layer: stories
status: living
updated: 2026-11-22
---
<!-- GENERATED from MindAttic.Tickets/data/Tickets.db by `tickets db render`. Do not edit: this file is rewritten from the database; change stories and tickets with the tickets CLI. -->

# Hardware.ChiMesh — User Stories
> ✅ done (shipped & tested) · 🟡 partial · ⬜ planned. Every ✅ cites the test.

## Priority backlog
_Nothing recorded yet._

## Tickets
> Permanent log of every change and fix — this repo's ticket system. Rows are append-only: never
> delete or reword one; only move its Status (open → closed / wont-do) and fill in Ref. Status is
> a word, not a glyph, so tickets don't count toward the story index. Keep this section last.

| ID | Date | Type | Status | Summary | Ref |
|---|---|---|---|---|---|
| HCM-T1 | 2026-11-22 | docs | closed | Start the permanent ticket log in the ticket database | — |
| HCM-T2 | 2026-11-22 | docs | closed | 2026-11-22 morning | — |
| HCM-T3 | 2026-11-24 | fix | wont-do | Hunt the whole repo for real bugs with no time limit and fix every confirmed one | portfolio reset: generic bughunt sweep; defects found during the hardware build are filed as fix tasks |
| HCM-T4 | 2026-11-27 | feature | open | Provisioning sets a secured channel and the docs match the repo before any hardware is built | — |
| HCM-T5 | 2026-11-27 | feature | open | provision-node.ps1 applies one shared PSK to every node per RFC 0001 | — |
| HCM-T6 | 2026-11-27 | feature | open | Add optional -Psk to scripts/cli/provision-node.ps1 and ChiMesh.Console provision per RFC 0001 option 3 (write with meshtastic --ch-set psk, read back to confirm, never echo the key); keep default-PSK behaviour only when -Psk is omitted; PS 5.1 ASCII-safe | — |
| HCM-T7 | 2026-11-27 | docs | open | docs/overview.md Configure the node: generate one PSK on the first node, pass it to the rest with -Psk, Option 2 channel-URL fallback; mark RFC 0001 status implemented and drop the default-PSK line from Limitations | — |
| HCM-T8 | 2026-11-27 | feature | open | BIBLE and README cite only files that exist, and the parts table is current | — |
| HCM-T9 | 2026-11-27 | docs | open | docs/BIBLE.md sections 3 and 4.1 still cite tools/build-readme.ps1 and README.htm, both gone (the README is now a wiki pointer and docs/overview.md holds the guide, HCM-T21): point them at docs/overview.md, the wiki and the brochure, regenerate BIBLE.digest.md; codex doctor passes | — |
| HCM-T10 | 2026-11-27 | docs | open | Re-check every part in config/parts.json (price, link, stock) and copy the result by hand into the docs/overview.md parts tables (CM-LAW-7); note the check date | — |
| HCM-T11 | 2026-11-27 | feature | open | One node built exactly by the guide, provisioned, healthchecked and holding up outdoors on solar | — |
| HCM-T12 | 2026-11-27 | feature | open | Parts ordered, one node assembled, flashed, provisioned and passing the healthcheck | — |
| HCM-T13 | 2026-11-27 | chore | open | Owner hands-on: order one node worth of core parts plus consumables and tools from config/parts.json (SMA not RP-SMA, LFP cell, TP5000) | — |
| HCM-T14 | 2026-11-27 | chore | open | Owner hands-on: TP5000 jumper to LFP first (CM-LAW-3), assemble per README Assemble, flash stock Meshtastic over USB with the cell unplugged (CM-LAW-2); note any guide step that was wrong or unclear | — |
| HCM-T15 | 2026-11-27 | chore | open | Run ChiMesh.Console provision chimesh-001 with -Psk and healthcheck; all six checks pass (a public Meshtastic node or phone app may serve as the NodeDB peer); paste the output into docs/overview.md Verify the mesh; file fix tasks for script defects | — |
| HCM-T16 | 2026-11-27 | docs | open | Correct the docs/overview.md Assemble/Flash/Configure steps from the first-build notes, and move BIBLE section 6 tooling and node rows to verified with the date | — |
| HCM-T17 | 2026-11-27 | feature | open | The node runs outdoors on its panel and LFP cell for seven days and the power budget is confirmed | — |
| HCM-T18 | 2026-11-27 | chore | open | Owner hands-on: install the LFP cell, mount the node outdoors, log battery voltage daily (meshtastic --info or app telemetry) for seven days | — |
| HCM-T19 | 2026-11-27 | docs | open | Write the measured harvest vs draw from the seven-day run into docs/overview.md Power budget and Limitations, and decide whether a second cell or 5 W panel is needed | — |
| HCM-T20 | 2026-11-29 | feature | closed | Replace the README-rendered GitHub Page with a marketing brochure (.github/brochure.json, shared Agency generator, MAT-T356) | 17d390f |
| HCM-T21 | 2026-11-29 | chore | closed | README.md becomes the standard short pointer to the repo's MindAttic docs wiki page; its full content moves to docs/overview.md, the wiki front page (MAT-T355) | — |
| HCM-T22 | 2026-11-30 | feature | closed | The written guide, parts catalog and PowerShell tooling for a solar Meshtastic node | built: docs/overview.md, config/parts.json, scripts/cli |
| HCM-T23 | 2026-11-30 | feature | closed | A reader can choose, order and assemble a node from the guide | built: docs/overview.md, config/parts.json |
| HCM-T24 | 2026-11-30 | feature | closed | The guide walks from parts through assembly, flashing, configuration and verification, with the two safety rules surfaced everywhere | built: docs/overview.md sections 01-08 |
| HCM-T25 | 2026-11-30 | feature | closed | Every part in the chain panel to antenna is checked end to end, with prices and links | built: config/parts.json (20 parts) |
| HCM-T26 | 2026-11-30 | feature | closed | Region, role, deployment and antenna choices are described with the steps they change | built: config/parts.json configAxes |
| HCM-T27 | 2026-11-30 | feature | closed | Nodes are provisioned identically and checked from one console | built: scripts/cli |
| HCM-T28 | 2026-11-30 | feature | closed | provision-node.ps1 sets region, role, channel and name, reads them back and refuses wrong region codes | built: scripts/cli/provision-node.ps1, CM-T29 |
| HCM-T29 | 2026-11-30 | feature | closed | healthcheck-mesh.ps1 runs six checks against a provisioned node | built: scripts/cli/healthcheck-mesh.ps1 |
| HCM-T30 | 2026-11-30 | feature | closed | ChiMesh.Console offers provision, healthcheck and pull-latest from one menu | built: scripts/cli/ChiMesh.Console.ps1, pull-latest-finisher.ps1 |
| HCM-T31 | 2026-11-30 | feature | open | Three nodes prove a message routes A via B to C across Chicago (CM-LAW-6) | — |
| HCM-T32 | 2026-11-30 | feature | open | Two more nodes built by the proven recipe | — |
| HCM-T33 | 2026-11-30 | feature | open | Owner hands-on: order, assemble, flash and provision chimesh-002 and chimesh-003 with the shared PSK; both pass the healthcheck | — |
| HCM-T34 | 2026-11-30 | feature | open | Placement and a recorded A via B to C route | — |
| HCM-T35 | 2026-11-30 | feature | open | Owner hands-on: place the three nodes so A and C cannot hear each other directly, confirmed by the node lists | — |
| HCM-T36 | 2026-11-30 | feature | open | A traceroute and a delivered message show A via B to C; the output goes into docs/overview.md Verify the mesh | — |
| HCM-T37 | 2026-11-30 | feature | open | The power chain holds through a Chicago winter | — |
| HCM-T38 | 2026-11-30 | feature | open | From a month of winter telemetry, decide whether the second cell or 5 W panel option is needed, apply it, and record the numbers in docs/overview.md Power budget | — |
| HCM-T39 | 2026-11-30 | feature | open | The guide is marked proven for a three-node mesh | — |
| HCM-T40 | 2026-11-30 | feature | open | docs/overview.md, BIBLE section 6 and the brochure describe the proven three-node mesh; the owner signs off | — |
| HCM-T41 | 2026-11-30 | feature | open | The v2 lamp-style enclosure, after the protocol is proven | — |
| HCM-T42 | 2026-11-30 | feature | open | The streetlight-style enclosure on paper | — |
| HCM-T43 | 2026-11-30 | feature | open | docs/enclosure.md and the parts catalog gain a weatherproof lamp-style enclosure that keeps IP65, the panel's sun exposure and SMA antenna clearance; docs/overview.md links it | — |
| HCM-T44 | 2026-11-30 | feature | open | One node rehoused and proven | — |
| HCM-T45 | 2026-11-30 | feature | open | Owner hands-on: move one node into the enclosure; it passes the healthcheck and keeps its place in the multi-hop route for seven days | — |
| HCM-T46 | 2026-11-30 | feature | open | The finished guide | — |
| HCM-T47 | 2026-11-30 | feature | open | Every doc describes both enclosures as built and verified; the owner signs off on the finished guide | — |
