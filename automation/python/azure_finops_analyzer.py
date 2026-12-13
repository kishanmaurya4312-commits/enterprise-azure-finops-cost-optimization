#!/usr/bin/env python3
"""Enterprise Azure FinOps Analyzer: Chargeback, Right-Sizing, Anomalies & Forecasting."""

from dataclasses import dataclass
import json
import statistics


@dataclass
class ResourceSpend:
    subscription: str
    resource_group: str
    cost_center: str
    environment: str
    monthly_cost_usd: float
    avg_cpu_pct: float
    avg_mem_pct: float
    covered_by_ri_or_sp: bool


def analyze_finops_portfolio(records: list[ResourceSpend], monthly_budget: float) -> dict:
    total_spend = sum(r.monthly_cost_usd for r in records)
    chargeback: dict[str, float] = {}
    rightsize_candidates = []
    ri_covered_spend = 0.0

    for r in records:
        chargeback[r.cost_center] = round(chargeback.get(r.cost_center, 0.0) + r.monthly_cost_usd, 2)
        if r.covered_by_ri_or_sp:
            ri_covered_spend += r.monthly_cost_usd
        if r.avg_cpu_pct < 20.0 and r.avg_mem_pct < 35.0:
            est_savings = round(r.monthly_cost_usd * 0.45, 2)
            rightsize_candidates.append({
                "resource_group": r.resource_group,
                "environment": r.environment,
                "avg_cpu_pct": r.avg_cpu_pct,
                "avg_mem_pct": r.avg_mem_pct,
                "recommended_action": "Downsize SKU by 1 tier (e.g., D8s_v5 -> D4s_v5)",
                "estimated_monthly_savings_usd": est_savings,
            })

    ri_coverage_pct = round((ri_covered_spend / total_spend) * 100.0, 2) if total_spend else 0.0
    budget_variance_pct = round(((total_spend - monthly_budget) / monthly_budget) * 100.0, 2)

    return {
        "total_monthly_spend_usd": round(total_spend, 2),
        "monthly_budget_usd": monthly_budget,
        "budget_variance_pct": budget_variance_pct,
        "ri_savings_plan_coverage_pct": ri_coverage_pct,
        "chargeback_by_cost_center": chargeback,
        "vm_rightsizing_recommendations": rightsize_candidates,
        "potential_monthly_savings_usd": round(
            sum(c["estimated_monthly_savings_usd"] for c in rightsize_candidates), 2
        ),
    }


def detect_daily_anomalies(daily_costs: list[float]) -> list[dict]:
    mean = statistics.mean(daily_costs)
    stdev = statistics.pstdev(daily_costs) or 1.0
    anomalies = []
    for day_idx, cost in enumerate(daily_costs, start=1):
        z_score = (cost - mean) / stdev
        if z_score > 2.0:
            anomalies.append({"day": day_idx, "cost_usd": cost, "z_score": round(z_score, 2)})
    return anomalies


if __name__ == "__main__":
    sample_portfolio = [
        ResourceSpend("sub-prod-01", "rg-aks-payments-prod", "CC-4100", "prod", 8400.0, 62.0, 71.0, True),
        ResourceSpend("sub-prod-01", "rg-data-warehouse-prod", "CC-4200", "prod", 6200.0, 54.0, 68.0, True),
        ResourceSpend("sub-nonprod-02", "rg-aks-uat-01", "CC-4100", "uat", 3900.0, 14.5, 28.0, False),
        ResourceSpend("sub-nonprod-02", "rg-ml-sandbox-dev", "CC-4300", "dev", 2800.0, 9.2, 22.0, False),
    ]
    report = analyze_finops_portfolio(sample_portfolio, monthly_budget=25000.0)
    report["cost_anomalies"] = detect_daily_anomalies([680, 705, 690, 710, 695, 1420, 700])
    print(json.dumps(report, indent=2))
