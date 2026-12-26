# `tests` — System Integration & Verification Suite

> **Subsystem Role:** End-to-End Environment & Bootloader Validation

The `tests` directory houses test suites, boot checks, and isolation verification scripts that validate the ClauseOS environment across supported platforms.

---

## Directory Function

* **Bootloader Testing:** Validates that Stage 0 launchers (`cx.ps1`, `cx.sh`) correctly isolate `$HOME` and `$USERPROFILE`.
* **Hermeticity Verification:** Asserts that no tool installs, temp files, or configurations escape into host system paths during execution.
* **CLI & Environment Tests:** Ensures `config/env/*.toml` symbol expansion and Nushell command routers (`scripts/cli/nu/`) execute cleanly.

---

## Structure

```text
tests/
├── env/            # Cross-shell environment invariant tests (run_tests.ps1, test_env.*)
└── system/         # Automated Stage 0, Stage 1 & hermeticity suites (run_all.nu)
```
