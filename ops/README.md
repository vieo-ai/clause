# `ops` — Infrastructure Declarations & Orchestration Stack

> **Subsystem Role:** Declarative Cloud & Cluster Orchestration Layer

The `ops` directory houses Pulumi infrastructure-as-code stacks, Nomad job specs, Consul service catalogs, and Vault secret policies.

---

## Directory Function

* **Cloud Bursting Engine:** Works alongside `crates/clause-pulumi/` (`catapult`) to provision external compute resources from `.cx` `infra` declarations.
* **Local & Remote Cluster Specs:** Manages Nomad, Consul, and Vault HCL configurations (`ops/config/`) and Packer golden rootfs templates (`ops/packer/`).

---

## Structure

```text
ops/
├── config/     # Hermetic Nomad, Consul, and Vault HCL configs bound to .home/
├── jobs/       # Nomad job specs (raw_exec workers, batch runs, k3s)
├── packer/     # Packer templates for in-memory golden rootfs images
└── stacks/     # Pulumi infrastructure stack definitions
```
