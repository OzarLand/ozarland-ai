---
title: "Sources"
description: "The source trees and documents OzarLand AI reads, with their versions."
tags: [evidence, sources, versions]
---

# Sources

Every source named at the bottom of a page points into one of these trees, and every [DOC] statement links to one of these documents or to
a page named next to it. The list grows with the steps.

## Source trees

| Short name | Repository | Tag | Read by |
|---|---|---|---|
| `nova` | openstack/nova | `33.0.2` | Step 3 (OpenStack 2026.1) |
| `kolla-ansible` | openstack/kolla-ansible | `22.2.0` | Steps 3 and 4 (OpenStack 2026.1) |
| `ozarland-academy` | OzarLand/ozarland-academy | commit `21f28db` | Step 5 (operator skills) |

OpenStack 2026.2 is read for the "What changes in 2026.2" boxes of step 3: Nova `34.0.0` is published; Kolla-Ansible
2026.2 had no final release on 2026-12-06 (`23.0.0.0rc2`).

## Documents

| Document | Used for |
|---|---|
| [Nova: Attaching virtual GPU devices to guests (2026.2)](https://docs.openstack.org/nova/2026.2/admin/virtual-gpu.html) | Step 3, virtual GPUs |
| [Nova: Attaching physical PCI devices to guests](https://docs.openstack.org/nova/latest/admin/pci-passthrough.html) | Step 3, PCI passthrough (the 33.0.2 text is read in the `nova` tree) |
| [Nova: Filtering hosts by isolating aggregates](https://docs.openstack.org/nova/latest/reference/isolate-aggregates.html) | Step 3, keeping GPU hosts for GPU instances |
| [Kolla-Ansible: Nova guide](https://docs.openstack.org/kolla-ansible/latest/reference/compute/nova-guide.html) | Step 3, provider configuration |
| [Cyborg documentation](https://docs.openstack.org/cyborg/latest/) | Step 3, Cyborg |
| [vLLM quickstart](https://docs.vllm.ai/en/latest/getting_started/quickstart/), [online serving](https://docs.vllm.ai/en/latest/serving/online_serving/), [Docker](https://docs.vllm.ai/en/latest/deployment/docker/) | Step 4, serving a model |
| [Red Hat AI Inference: key vLLM server arguments](https://docs.redhat.com/en/documentation/red_hat_ai_inference/3.4/html/vllm_server_arguments/key-server-arguments-server-arguments) | Step 4, vLLM options |
| [About the NVIDIA GPU Operator](https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/latest/index.html), [installing it](https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/latest/getting-started.html) | Step 4, Kubernetes |
| [DCGM exporter metrics](https://docs.nvidia.com/datacenter/dcgm/latest/reference/dcgm-exporter-metrics.html) | Step 4, monitoring |
| [Neutron SR-IOV guide](https://docs.openstack.org/neutron/latest/admin/config-sriov.html) | Step 4, training networks |
| [NCCL environment variables](https://docs.nvidia.com/deeplearning/nccl/user-guide/docs/env.html) | Step 4, training networks |
| [Agent Skills overview](https://docs.anthropic.com/en/docs/agents-and-tools/agent-skills/overview) | Step 5, what a skill is |
| [Nova 2026.2 release notes](https://docs.openstack.org/releasenotes/nova/2026.2.html) | Step 3, what changes in 2026.2 |
| [Cyborg 2026.2 release notes](https://docs.openstack.org/releasenotes/cyborg/2026.2.html) | Step 3, Cyborg |
| [NVIDIA Virtual GPU Software, Linux with KVM release notes](https://docs.nvidia.com/vgpu/latest/grid-vgpu-release-notes-generic-linux-kvm) | Steps 2 and 3, vGPU |
| [NVIDIA H100 Tensor Core GPU](https://www.nvidia.com/en-us/data-center/h100/) | Step 2, the example data sheet (memory, bandwidth, NVLink, PCIe, MIG) |
| [NVIDIA vGPU for Compute, overview (AI Enterprise 8)](https://docs.nvidia.com/ai-enterprise/release-8/latest/infra-software/vgpu/overview.html) | Step 2, time-sliced and MIG-backed vGPU, licensing |
| [NVIDIA vGPU software licensing, introduction (21.0)](https://docs.nvidia.com/vgpu/21.0/grid-licensing-user-guide/intro-to-grid-licensing.html) | Step 2, unlicensed guests |
| [ZeRO: Memory Optimizations Toward Training Trillion Parameter Models](https://arxiv.org/abs/1910.02054) | Steps 1 and 2, memory of training |
| [gpt-oss-120b model card](https://huggingface.co/openai/gpt-oss-120b) | Step 1, total and active parameters of a mixture-of-experts model |
| [Qwen3-8B model card](https://huggingface.co/Qwen/Qwen3-8B) | Steps 1 and 4, thinking mode, the example model (size, licence) |
| [Qwen on Hugging Face](https://huggingface.co/Qwen) | Step 1, size of the largest open models (seen on 2026-12-06) |
| [NVIDIA HGX platform](https://www.nvidia.com/en-us/data-center/hgx/) | Steps 1 and 2, memory of recent GPUs and servers (Rubin, HGX B300) |
| [Kubernetes v1.34: DRA has graduated to GA](https://kubernetes.io/blog/2025/09/01/kubernetes-v1-34-dra-updates/) | Step 4, Dynamic Resource Allocation |
| [vLLM releases on PyPI](https://pypi.org/project/vllm/#history) | Step 4, the pinned vLLM version (`0.34.0`, 2026-11-16) |
| [gpt-oss-20b model card](https://huggingface.co/openai/gpt-oss-20b) | Step 1, mixture of experts |
| [Inside NVIDIA Blackwell Ultra](https://developer.nvidia.com/blog/inside-nvidia-blackwell-ultra-the-chip-powering-the-ai-factory-era) | Step 2, GPU generations |
| [AMD Instinct MI355X](https://www.amd.com/en/products/accelerators/instinct/mi350/mi355x.html) | Step 2, GPU generations |
| [NVIDIA DGX B300](https://www.nvidia.com/en-us/data-center/dgx-b300) | Step 2, power of a server |
| [llm-d 1.0 announcement (IBM, 2026-10-20)](https://newsroom.ibm.com/2026-10-20-llm-d-1-0-advances-open,-cost-efficient-ai-inference-for-production-scale) | Step 4, distributed inference |
| [vLLM disaggregated prefilling](https://docs.vllm.ai/en/latest/features/disagg_prefill/), [expert parallel deployment](https://docs.vllm.ai/en/latest/serving/expert_parallel_deployment/) | Step 4, distributed inference |
| [Dynamic Resource Allocation](https://kubernetes.io/docs/concepts/scheduling-eviction/dynamic-resource-allocation/) | Step 4, DRA |
| [DRA Driver for NVIDIA GPUs, GPU Operator 26.7](https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/26.7/dra-intro-install.html) | Step 4, DRA |
| [MCP specification 2026-07-28](https://modelcontextprotocol.io/specification/2026-07-28), [security best practices](https://modelcontextprotocol.io/specification/2026-07-28/basic/security_best_practices) | Step 5, MCP |
| [Agentic AI Foundation: MCP update of July 2026](https://aaif.io/blog/mcp-graduates-to-enterprise-infrastructure-stateless-architecture-formal-governance-and-security) | Step 5, MCP governance and enterprise authorization |
| [OWASP LLM01:2025 Prompt Injection](https://genai.owasp.org/llmrisk/llm01-prompt-injection/) | Step 5, hidden instructions |
| [OSI Open Source AI Definition 1.0](https://opensource.org/ai/open-source-ai-definition) | Step 1, open weights and licences |
| [Llama 4 Scout model card](https://huggingface.co/meta-llama/Llama-4-Scout-17B-16E-Instruct) | Step 1, an example of a model licence |
| [vLLM quickstart](https://docs.vllm.ai/en/latest/getting_started/quickstart/), [LiteLLM virtual keys](https://docs.litellm.ai/docs/proxy/virtual_keys) | Step 4, an AI gateway |
| [VMware Private Cloud Outlook 2026](https://www.vmware.com/docs/private-cloud-outlook-2026) | For decision makers, private AI |
| [Virtualization Review on the Digital Realty survey (2026-09-29)](https://virtualizationreview.com/articles/2026/09/29/ai-infrastructure-tops-enterprise-ai-challenges-survey-finds.aspx) | For decision makers, private and sovereign AI |
| [OpenInfra newsletter, September 2026](https://openinfra.org/blog/openinfra-newsletter-september-2026/) | For decision makers, the Digital Sovereignty working group |
| [AI Act Service Desk: enforcement for general-purpose AI models](https://ai-act-service-desk.ec.europa.eu/en/ai-act/faq/commissions-enforcement-powers-related-ai-act-obligations-providers-most-advanced-models) | For decision makers, AI Act dates |
| [AI Act Explorer: Digital Omnibus on AI](https://artificialintelligenceact.eu/ai-act-explorer/digital-omnibus/) | For decision makers, Regulation (EU) 2026/1744 |
