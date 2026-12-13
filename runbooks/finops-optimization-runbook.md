# Enterprise Azure FinOps Optimization & Governance Runbook

## 1. Monthly FinOps Operating Cadence
- **Week 1 (Tag & Hygiene Audit):** Enforce `CostCenter`, `Environment`, `Owner`, `Application` tags via Azure Policy; run `Optimize-AzureNonProdVMs.ps1 -Action AuditOrphans` to reclaim unattached disks and idle Public IPs.
- **Week 2 (Compute & AKS Right-Sizing):** Review Azure Advisor + `azure_finops_analyzer.py` recommendations for VMs under 20% CPU/35% Memory and tune AKS `requests`/`limits`.
- **Week 3 (Commitments & Storage Tiering):** Evaluate 1-year / 3-year Azure Reserved Instances & Compute Savings Plans (target >= 75% steady-state coverage) and verify Storage Lifecycle rules.
- **Week 4 (Chargeback & Forecasting):** Publish CostCenter showback/chargeback report and review budget variance > 5%.

## 2. Cost Anomaly Investigation Workflow
1. Check `azure_finops_analyzer.py` z-score anomaly output (`z_score > 2.0`).
2. Drill down in Azure Cost Management by `MeterCategory` (e.g., Egress Bandwidth, Log Analytics Ingestion, Premium SSD IOPS).
3. Apply immediate mitigation (cap Log Analytics daily cap, scale down runaway HPA/non-prod VMs).
