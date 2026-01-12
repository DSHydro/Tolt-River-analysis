## Model Selection

The climate model outputs used in this study originate from a diverse set of sources. The available models differ in their **institutional origin, geographical configuration, physical parameterizations, and downscaling approaches**, and therefore are not guaranteed to align consistently with the observational snowpack record at the study site.

At present, the full ensemble includes **approximately 13 climate models**, which introduces both analytical complexity and interpretability challenges. I focus on Averge SWE and Peak SWE to **reduce the ensemble to a subset of models whose snowpack characteristics are broadly consistent with observations**, thereby enabling more focused and interpretable downstream analyses.

---

### Metrics Used for Model Screening

Model screening is based on two primary snowpack diagnostics:

- **Average SWE** over a defined time window  
- **Peak SWE**, representing maximum seasonal snow accumulation

---

### Average SWE: Decadal Distribution Analysis

To examine model behavior systematically, **average SWE is first aggregated over 10-year periods**. For each model and period, a **boxplot** is constructed to summarize the distribution of average SWE values.

Boxplots are used intentionally because they allow simultaneous visualization of:
- the median,
- the interquartile range (25th–75th percentiles),
- the overall spread,
- and potential outliers.

This representation makes it possible to quickly identify models with unusually large variability, skewed distributions, or persistent outliers relative to the rest of the ensemble.

![decades model boxplot](../Viz/graphs_all_scenario_model/Avg_SWE_Model_RCP__10year_boxplot.png)


---

### Alignment with Observational Period

The observational SWE dataset spans **1996–2025**, which constrains the time window over which direct comparison with model output is meaningful. To ensure consistency, model-derived SWE metrics are **restricted to the same 1996–2025 period** when constructing comparative boxplots.

![compare model boxplot](../Viz//graphs_all_scenario_model/Avg_SWE_Model_RCP_comapre_Obs_Boxplot_timeasObs.png)

![compare model boxplot](../Viz//graphs_all_scenario_model/Avg_SWE_Model_RCP_compare_Obs_boxplot_flltime.png)

![compare model boxplot](../Viz//graphs_all_scenario_model/Peak_SWE_Model_RCP_compare_Obs_boxplot_fulltime.png)


---

###  Model Selection

By examining the relative position of each model’s boxplot with respect to observations, models that consistently produce values far outside the observed distribution—either due to extreme magnitudes or excessive spread—can be identified.

Based on this exploratory screening, a subset of models that exhibit **reasonable agreement with observed SWE distributions** is selected for further analysis. Models exhibiting persistent outlier behavior are deprioritized, as their snowpack dynamics appear inconsistent with local observations.

> Model:
>  "bcc-csm1.1_RCP85", "canesm2_RCP85","csiro-mk3.6.0_RCP85","miroc5_RCP85", "noresm1-m_RCP85"
