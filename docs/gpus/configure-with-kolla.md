---
title: "Configure with Kolla-Ansible"
description: "What stays on the GPU host (BIOS, IOMMU, vendor driver, licence), what goes in Kolla-Ansible's nova.conf overrides, how to target only the GPU hosts, the scheduler filter Kolla does not add, and the trap of Kolla's SR-IOV list."
tags: [gpu, kolla-ansible, nova, configuration, pci-passthrough, vgpu]
---

# Configure with Kolla-Ansible

> [!NOTE]
> **In one minute**
>
> - Kolla-Ansible 22.2.0 has **no GPU switch**. GPU support is plain Nova configuration, written in Kolla's
>   **override files**.
> - The vendor driver, the vGPU manager, the IOMMU and the licence stay **on the host**, outside the containers.
> - Two traps: Kolla does **not** add `PciPassthroughFilter`, and its SR-IOV list is written with `devname`, which
>   PCI tracking in Placement refuses.

**Before you start.** [PCI passthrough in Nova](pci-passthrough.md), [Virtual GPUs in Nova](vgpu.md), and how Kolla
overrides work. Version read: Kolla-Ansible `22.2.0`, Nova `33.0.2` ([Sources](../reference/sources.md)).

## Who does what

| Layer | Done by | Example |
|---|---|---|
| BIOS: VT-d or AMD-Vi, SR-IOV, above-4G decoding (lets the BIOS map the large memory areas of GPUs) | You, per server | Vendor's BIOS menu or BMC |
| Kernel: `intel_iommu=on` or `amd_iommu=on`, `vfio-pci` for passthrough GPUs | You, with your OS tooling | GRUB, `modprobe.d` |
| Vendor host software: vGPU manager, VF enabling at boot | You, from the vendor's packages | NVIDIA vGPU manager, `sriov-manage` unit |
| `nova.conf` of nova-compute, nova-api, nova-scheduler | Kolla-Ansible, from your override files | `/etc/kolla/config/nova/...` |
| Flavors, aggregates, traits | You, through the API | `openstack flavor set ...` |
| Guest driver and licence | The image owner | NVIDIA guest driver, licence token |

The libvirt container runs privileged and mounts the host's `/dev` and `/lib/modules`, so it sees the devices and
the modules the host prepared [CODE 1]. Nothing in Kolla installs a GPU driver.

??? abstract "Sources of this section"

    - **[CODE 1]** `kolla-ansible/ansible/roles/nova-cell/defaults/main.yml:5-13`, `kolla-ansible/ansible/roles/nova-cell/defaults/main.yml:448-453`

## Where the configuration goes

Kolla merges, in this order, its template and your files into each nova-compute's `nova.conf`
[CODE 2]:

```text
/etc/kolla/config/global.conf
/etc/kolla/config/nova.conf                          all Nova services, all hosts
/etc/kolla/config/nova/nova-compute.conf             nova-compute, all hosts
/etc/kolla/config/nova/<hostname>/nova.conf          all Nova services of one host
/etc/kolla/config/nova/<hostname>/nova-compute.conf  nova-compute of one host
```

The API and scheduler services follow the same pattern, without the last line
[CODE 3].

```mermaid
flowchart LR
    T["Kolla's template<br/>nova.conf.j2"] --> M{"merge_configs<br/>later files win"}
    G["global.conf"] --> M
    N["nova.conf"] --> M
    S["nova/nova-compute.conf"] --> M
    H["nova/&lt;host&gt;/nova.conf"] --> M
    HS["nova/&lt;host&gt;/nova-compute.conf"] --> M
    M --> R["/etc/kolla/nova-compute/nova.conf<br/>on that host"]
%% narrow:
%% flowchart TB
%%     F["Read from first to last:<br/>1. Kolla's nova.conf.j2<br/>2. global.conf<br/>3. nova.conf<br/>4. nova/nova-compute.conf<br/>5. nova/&lt;host&gt;/nova.conf<br/>6. nova/&lt;host&gt;/<br/>nova-compute.conf"] --> M{"merge_configs<br/>later files win"}
%%     M --> R["/etc/kolla/nova-compute/<br/>nova.conf<br/>on that host"]
```

Each source is rendered as a Jinja template before the merge; a key set in a later file replaces the same key of an
earlier one.

**Only the GPU hosts.** There is no per-group directory, but the override files are rendered as Jinja templates
[CODE 4], so a condition on the inventory groups works:

```ini
# /etc/kolla/config/nova/nova-compute.conf
{% if 'gpu-a100' in group_names %}
[pci]
device_spec = { "vendor_id": "10de", "product_id": "20b5" }
{% endif %}
```

`gpu-a100` is a group you add to your inventory, with the GPU compute hosts in it.

??? abstract "Sources of this section"

    - **[CODE 2]** `kolla-ansible/ansible/roles/nova-cell/tasks/config.yml:127-139`
    - **[CODE 3]** `kolla-ansible/ansible/roles/nova/tasks/config.yml:57-68`
    - **[CODE 4]** `kolla-ansible/ansible/action_plugins/merge_configs.py:164-177`

## The alias: everywhere

The alias is read by nova-api and by nova-compute, so put it in the file that reaches all Nova services:

```ini
# /etc/kolla/config/nova.conf
[pci]
alias = { "name": "a100", "vendor_id": "10de", "product_id": "20b5", "device_type": "type-PCI", "numa_policy": "preferred" }
```

## The scheduler filter Kolla does not add

Kolla's template sets `enabled_filters` only when Blazar or the fake driver is enabled; otherwise Nova's default
list applies, which has no `PciPassthroughFilter` [CODE 5]. Add it for passthrough:

```ini
# /etc/kolla/config/nova/nova-scheduler.conf
[filter_scheduler]
available_filters = nova.scheduler.filters.all_filters
enabled_filters = ComputeFilter,ComputeCapabilitiesFilter,ImagePropertiesFilter,ServerGroupAntiAffinityFilter,ServerGroupAffinityFilter,PciPassthroughFilter
```

If Blazar is enabled, your list replaces Kolla's: keep `BlazarFilter` and its `available_filters` line in it.

??? abstract "Sources of this section"

    - **[CODE 5]** `kolla-ansible/ansible/roles/nova/templates/nova.conf.j2:28-36`, `nova/nova/conf/scheduler.py:323-333`

## The SR-IOV trap

When Neutron SR-IOV is enabled, Kolla fills `nova_pci_passthrough_whitelist` from your physnet mappings, as
`devname` entries, and writes it as `[pci] passthrough_whitelist`, the old name of `device_spec`
[CODE 6]. Two consequences:

- Do not write the GPU entries under a second option name next to Kolla's: keep **one list**. Set
  `nova_pci_passthrough_whitelist` yourself in the GPU hosts' `host_vars` or `group_vars`, with the GPU entries and
  any SR-IOV NIC entries together.
- **PCI tracking in Placement refuses `devname` entries**: nova-compute raises an error and asks for PCI addresses
  [CODE 7].
  If you turn on `report_in_placement`, write the NIC entries with addresses too.

??? abstract "Sources of this section"

    - **[CODE 6]** `kolla-ansible/ansible/roles/nova-cell/defaults/main.yml:671-675`, `kolla-ansible/ansible/roles/nova-cell/templates/nova.conf.j2:288-290`
    - **[CODE 7]** `nova/nova/compute/pci_placement_translator.py:675-684`, `nova/nova/compute/pci_placement_translator.py:750`

## vGPU through mediated devices

```ini
# /etc/kolla/config/nova/nova-compute.conf
{% if 'gpu-l40s' in group_names %}
[devices]
enabled_mdev_types = nvidia-1000

[mdev_nvidia-1000]
max_instances = 4
{% endif %}
```

`nvidia-1000` stands for the type you read on the host ([Virtual GPUs in Nova](vgpu.md#choose-a-type)). For live
migration of vGPUs, the downtime settings Nova asks for go in the same file under `[libvirt]`
[CODE 8].

??? abstract "Sources of this section"

    - **[CODE 8]** `nova/doc/source/admin/virtual-gpu.rst:444-470`

## Custom resources without a GPU option

For a device Nova does not model, Kolla can write a provider configuration file per host from the variable
`nova_cell_compute_provider_config`; Kolla's own example declares `CUSTOM_GPU` inventory on a GPU host
[CODE 9]. A badly formatted file stops nova-compute.

??? abstract "Sources of this section"

    - **[CODE 9]** `kolla-ansible/ansible/roles/nova-cell/tasks/config.yml:155-166`, `kolla-ansible/doc/source/reference/compute/nova-guide.rst:92-131`

## Apply

```console
kolla-ansible reconfigure -i <inventory> --tags nova
```

Check the result on a GPU host, read-only: the rendered file is `/etc/kolla/nova-compute/nova.conf`.

## Worked example: one rack of A100 hosts

> [!TIP]
> **On the island.** Jo deploys the island's cloud with Kolla-Ansible. These are the files Jo writes for the four
> GPU hosts of [the island's case](../start/the-island-case.md).

1. Inventory: a group `gpu-a100` with the four hosts, also members of `compute`.
2. Hosts: IOMMU on, GPUs bound to `vfio-pci`, done by your OS tooling.
3. `/etc/kolla/config/nova.conf`: the `a100` alias. `/etc/kolla/config/nova/nova-compute.conf`: the `device_spec`
   inside `{% if 'gpu-a100' in group_names %}`. `/etc/kolla/config/nova/nova-scheduler.conf`: the filter list.
4. `kolla-ansible reconfigure --tags nova`; then the flavor and the isolated aggregate of
   [Scheduling and capacity](scheduling.md#keep-gpu-hosts-for-gpu-instances).

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer lab]. The whole sequence on real hosts has not been done by the
> maintainers.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## Common mistakes

- **Installing the NVIDIA driver "in the container".** It belongs on the host; the containers see what the host has.
- **Putting the alias only in `nova-compute.conf`.** nova-api does not read that file and rejects the flavor.
- **Copying the filter list from a blog without Blazar's filter** when Blazar is on.
- **Enabling `report_in_placement` with Kolla's SR-IOV `devname` list in place.**

## Check yourself

??? question "How do you give a setting to the GPU hosts only, when Kolla has no per-group directory?"

    With a Jinja condition on `group_names` in the override file, or with a per-host directory.

??? question "Why add `PciPassthroughFilter` yourself?"

    Kolla sets the filter list only for Blazar or the fake driver; Nova's default list does not have it.

??? question "What breaks if Neutron SR-IOV is on and you enable PCI tracking in Placement?"

    Kolla's SR-IOV entries use `devname`, which tracking in Placement rejects; nova-compute raises an error until the
    entries use PCI addresses.

## Go further

- Kolla-Ansible: [Nova guide](https://docs.openstack.org/kolla-ansible/latest/reference/compute/nova-guide.html).
- Next page: [Lifecycle of a GPU instance](lifecycle.md).
