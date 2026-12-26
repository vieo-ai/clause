# `packages` — Monorepo Core Packages & Language Runtimes

> **Subsystem Role:** Compiler, BEAM Control Plane & AI Runtime Workspaces

The `packages` directory houses the core Clause (`.cx`) compiler fork, the Erlang/OTP 29 mission control runtime, and the TIGAH agent runtime.

---

## Target Layout

* **`packages/clause/` (`cxc`):** Upstream-clean fork of `gleam-lang/gleam` with Monkey-X multi-target emitters (`--target rust`, `--target beam`, `--target client`).
* **`packages/clause_jet/`:** Erlang/OTP 29 distributed actor runtime and `jet_sap` schema repair engine.
* **`packages/tigah/`:** TIGAH agent runtime, MCP/A2A routers, and local SLM bindings.
* **`packages/clause_site/`:** Lustre SSG documentation & Vieo.ai curriculum portal.
