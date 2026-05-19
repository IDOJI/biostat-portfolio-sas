# Sample Size Quick Map

## Core Rule

Sample size planning follows this chain:

```text
endpoint type + study design + primary hypothesis + planned analysis
```

That means the same clinical topic can need different formulas depending on the
primary endpoint and primary comparison.

## Quick Map

| Situation | What is being compared | Typical planning inputs |
|---|---|---|
| Independent continuous endpoint | Two group means | Mean difference, SD, alpha, power |
| Paired endpoint | Mean of within-person differences | Mean difference, SD of the paired difference or member SD plus correlation |
| Binary endpoint | Two proportions | Control rate, treatment rate, alpha, power |
| Survival endpoint | Survival curves or hazards | Hazard ratio, baseline hazard/survival, accrual, follow-up, event rate |
| ANCOVA | Treatment effect after baseline adjustment | Mean difference, residual SD, baseline-outcome relationship |
| Non-inferiority | Whether treatment is not too much worse than control | Margin, expected difference, SD or proportions, one-sided alpha |
| Cluster randomized design | Cluster-level randomization with correlated individuals | Individual-level n, average cluster size, ICC, dropout |

## Practical Takeaway

In a protocol, sample size is usually anchored to one primary analysis. Other
planned analyses can be checked for power, but they are usually secondary or
exploratory unless the study is explicitly designed around them.
