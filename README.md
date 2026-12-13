<div align="center">

# Enterprise FinOps & Azure Cloud Cost Optimization

[![Azure FinOps](https://img.shields.io/badge/Azure-Cost_Management-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/en-us/products/cost-management)
[![Infracost](https://img.shields.io/badge/Infracost-Shift_Left_FinOps-7C3AED?style=for-the-badge)](https://www.infracost.io/)
[![Terraform](https://img.shields.io/badge/Terraform-Policy_%26_Budgets-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![PowerShell](https://img.shields.io/badge/PowerShell-Az_Automation-5391FE?style=for-the-badge&logo=powershell&logoColor=white)](https://learn.microsoft.com/en-us/powershell/azure/)
[![Python](https://img.shields.io/badge/Python-Chargeback_%26_Anomalies-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)

**Enterprise Azure FinOps platform implementing multi-subscription cost governance, Azure Budgets & Policy tag enforcement, Shift-Left Terraform cost estimation with Infracost, automated non-prod VM scheduling, orphaned resource cleanup, VM/AKS right-sizing, Reserved Instance & Savings Plan analysis, Storage Lifecycle tiering, and Grafana FinOps dashboards.**

</div>

---

## FinOps Governance & Optimization Architecture

```mermaid
flowchart TD
    Subs["Multi-Subscription Azure Estate"] --> Policy["Azure Policy: Enforce CostCenter, Owner & Env Tags"]
    Subs --> Budgets["Azure Budgets: 50% / 80% Actual & 100% Forecast Alerts"]
    PR["Terraform Pull Requests"] --> Infracost["Infracost CI/CD Cost Diff Gate"]
    Subs --> Analyzer["Python FinOps Analyzer: Chargeback, Right-Sizing & Z-Score Anomalies"]
    Subs --> PS["PowerShell Automation: Non-Prod VM Auto-Shutdown & Orphan Cleanup"]
    AKS["AKS Clusters"] --> Kubecost["ResourceQuota, LimitRange & Namespace Cost Allocation"]
    Storage["Azure Storage"] --> Lifecycle["Lifecycle Policy: Hot -> Cool (30d) -> Archive (90d)"]
    Analyzer --> Grafana["Grafana Monthly / Quarterly / Annual Spend Dashboards"]
```

---

## Repository Structure

```text
enterprise-azure-finops-cost-optimization/
├── .gitignore
├── README.md
├── ci-workflows/github-actions/
│   └── infracost-pr-comment.yml           # Shift-left Terraform cost diff on every PR (copy to .github/workflows/)
├── infracost/
│   └── infracost.yml                      # Infracost project configuration
├── terraform/finops-governance/
│   ├── main.tf                            # Azure Budgets, Tag Enforcement Policy & Storage Lifecycle
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
├── automation/
│   ├── powershell/
│   │   └── Optimize-AzureNonProdVMs.ps1   # Tag-based VM auto-stop/start & orphaned disk/NIC audit
│   └── python/
│       └── azure_finops_analyzer.py       # Chargeback, VM right-sizing, RI coverage & anomaly detector
├── kubernetes/
│   └── aks-kubecost-governance.yaml       # AKS ResourceQuota & LimitRange cost guardrails
├── grafana/
│   └── finops-cloud-spend-dashboard.json  # Monthly, quarterly & annual cloud spend dashboard
└── runbooks/
    └── finops-optimization-runbook.md     # Monthly FinOps cadence, RI/SP & anomaly playbook
```

---

## Quick Start

```bash
# 1. Deploy Azure Budgets, Tag Governance Policy & Storage Lifecycle
cd terraform/finops-governance
cp terraform.tfvars.example terraform.tfvars
terraform init && terraform apply

# 2. Run Multi-Subscription Chargeback, Right-Sizing & Anomaly Report
python3 ../../automation/python/azure_finops_analyzer.py

# 3. Audit Orphaned Disks, Unattached NICs & Idle Public IPs
pwsh ../../automation/powershell/Optimize-AzureNonProdVMs.ps1 -Action AuditOrphans
```

---

## Author

**Kishan Maurya** — Senior DevSecOps & Azure Platform Engineer  
[LinkedIn](https://www.linkedin.com/in/kishan-devops) • [Email](mailto:Kishan.maurya4312@gmail.com)
