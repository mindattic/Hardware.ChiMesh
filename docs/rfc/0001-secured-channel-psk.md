---
codex: 1
project: ChiMesh
code: CM
layer: rfc
status: implemented
updated: 2026-12-25
---

# RFC 0001 — Secured channel-0 PSK across the mesh

**Status: implemented** in commit `1f70b49` (2026-12-25, HCM-T6), with the differences under
[As built](#as-built-hcm-t6). The key check in step 3 of the phased plan is **not built**, and nothing has run on a
real node.

## Problem

(As written on 2026-06-07, before HCM-T6.)
`provision-node.ps1` writes channel-0 name (`ChiMeshTest`) but **leaves the PSK at the Meshtastic
default**. A default-PSK channel is effectively open: anyone within RF range running stock
Meshtastic on the same name/region can read and inject traffic. For a throwaway proof run this is
acceptable; for any node left deployed it is not. We need a way to generate one PSK and apply it
identically to all proof nodes.

## Options compared
1. **Per-node manual `--ch-set psk`** — flexible, but error-prone: a single mistyped/mismatched PSK
   silently partitions the mesh (nodes hear each other but can't decrypt).
2. **Generate once, distribute via the channel URL/QR** — Meshtastic's native sharing; copy the
   Primary channel URL from node A and import it on B and C. Low typo risk, app-driven.
3. **Scripted: generate a random PSK once, loop `provision-node.ps1` with a `-Psk` parameter** —
   repeatable, scriptable for ≥3 nodes, fits the existing idempotent-provisioner pattern.

## Decision
Adopt **Option 3** as the default, with Option 2 documented as the manual fallback. Add an optional
`-Psk` parameter to `provision-node.ps1` (generate one with `meshtastic --ch-set psk random` on the
first node, read it back, then pass the same value to the rest). Keep the default-PSK behavior only
behind an explicit `-Insecure` / test flag so a forgotten PSK can't silently ship.

### As built (HCM-T6)
Option 3, but with no `-Psk` parameter: a key on a command line is visible to other programs on the PC.
`provision-node.ps1` takes the key from the Vault token `MindAttic:Vault:Tokens:chimeshPsk`, and
`scripts/cli/channel_psk.py` writes it through Meshtastic's Python API (the `meshtastic` command only
accepts it as an argument), then reads it back after the reboot and compares. A missing or publicly known
key stops the script before it touches the node; `-Insecure` is the only way on without one.
Not yet run against a real node.

Where the build differs from this RFC:

- The key is not generated with `meshtastic --ch-set psk random` or read back from the first node. The owner generates
  32 random bytes once and stores them in the Vault ([Configure the node](../overview.md#configure-the-node)).
- `-Insecure` sets no key at all: the node keeps the one it has, which is the public default only if it never had
  another.
- The Option 2 fallback is documented in the guide, using the Meshtastic Android app:
  [copy the channel from the first node](../overview.md#fallback-copy-the-channel-from-the-first-node).

## What NOT to do
- Do NOT hard-code or commit a PSK — [see HOUSE-LAW-3](../../../MindAttic.HouseRules.md#HOUSE-LAW-3).
- Do NOT set different PSKs per node and expect a mesh — mismatched PSKs partition silently.
- Do NOT change the channel **name** as a security measure; name is not a secret.

## Phased plan (with risk)
1. Add `-Psk` (optional) + `-Insecure` (explicit) params to `provision-node.ps1`; default refuses to
   leave the default PSK unless `-Insecure`. *(Risk: behavior change for existing test scripts —
   gate behind the flag.)* — touches app tooling; out of scope for the Codex docs pass.
   **Built** (`1f70b49`), without `-Psk`: the key comes from the Vault.
2. Document the generate-once-distribute flow in `README.md` §05.
   **Done** in [`docs/overview.md`](../overview.md#configure-the-node), where the guide now lives.
3. Verify with `healthcheck-mesh.ps1` that all nodes share a non-default channel and still peer.
   **Not built:** the healthcheck does not look at the key, so it cannot tell a private channel from the default one.
   `provision-node.ps1` compares each node's key with the Vault's as it provisions it. Peering has not been tried on
   real nodes.

## Graduates into
- BIBLE [§7 Active frontier](../BIBLE.md#CM-§7) (points here) and a new law if PSK becomes mandatory. No law has been
  added.
- USER_STORIES: a new Epic B story "provision a secured channel", citing the healthcheck. The work is tracked as
  HCM-T5 instead; no healthcheck cites the key.
