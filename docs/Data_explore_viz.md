# Dataset Exploration: Multi-Model SWE, Precipitation, and Temperature

This repository contains an exploratory analysis of a multi-model hydroclimate dataset, with a focus on **snow water equivalent (SWE)**, **precipitation**, and **air temperature** across historical and future periods.

The dataset includes outputs from multiple climate models under different emissions scenarios (e.g. RCP4.5, RCP8.5), enabling both **inter-model comparison** and **temporal comparison** between historical and future conditions.

The goal of this exploration is to better understand:
- how SWE, precipitation, and temperature distributions vary across models,
- how seasonal patterns differ between historical and future periods, and
- how model-based projections compare to historical observations at monthly and daily scales.

---

## Dataset Overview

The dataset consists of:
- Multiple climate models (e.g. ACCESS1.0, ACCESS1.3, etc.)
- Multiple emissions scenarios (e.g. RCP4.5, RCP8.5)
- Variables including:
  - Snow Water Equivalent (SWE)
  - Precipitation
  - Near-surface air temperature
- Temporal resolution:
  - Daily data (used for distributional analysis)
  - Monthly aggregated data (used for seasonal patterns)
- Time ranges varies:
  - The last 20 or 10 years of the centry
  - Dividing into decades
  - sperating into historical and now(10 years or 20 years)
- Methods:
  - Median, Mean, Max
- Type of graph:
  - Bar, Boxplot, Lineplot

All analyses are organized using the **water year** convention (October–September), which is more appropriate for snow-dominated hydrologic systems.

---

## Exploration Strategy

Given the large number of available models, the exploration was carried out in multiple steps:

### 1. Per-Model Variable Inspection Across all models and scenarios

Each model was first examined individually to assess:
- the seasonal cycle of SWE, precipitation, and temperature,
- the magnitude and timing of peak SWE,
- inter-month variability within a model.

This step helps identify obvious model-specific biases or structural differences before combining results across models.

Like the only model with both RCP4.5 and 8.5 for comparision. 

![Monthly SWE Index - ACCESS1.0 RCP4.5 and 8.5 compare](../Viz/graphs_all_scenario_model/compare/SFToltRNrIndex_access1.0_comparison.png)

Also, series of models for individual trend iditification. 

![Monthly SWE Index - model individual](../Viz/graphs_all_scenario_model/single/SFToltRNrIndex_bcc-csm1.1_RCP85.png)

---

### 2. Variable Inspection on single model and scenario

This section documents a focused exploratory analysis for a **single climate model and scenario**:  
**ACCESS1.0 under RCP4.5**, with an emphasis on understanding how snow and temperature characteristics evolve across specific time windows.

Unlike the multi-model overview, this analysis fixes both the model and emissions pathway in order to isolate **temporal changes** without the influence of inter-model variability.

#### 2.1 Inspection Across the Full Time Series

To reduce year-to-year noise and highlight long-term behavior, model outputs were aggregated into **10-year periods** (e.g. 1980s, 1990s, etc.).

##### 2.1.1 Role of Monthly SWE in Trend Assessment

Monthly climatologies were computed for each decadal period to examine:
- shifts in the timing of SWE accumulation and melt,
- changes in peak SWE magnitude,
- seasonal redistribution of snow-related processes.

The primary variables considered in this analysis include:
- **Snow Water Equivalent (SWE / Swq)**
- **Near-surface air temperature (Tair)**
- **Precipitation**

An example of decadal SWE-related indices for the ACCESS1.0–RCP4.5 configuration is shown below.

![Monthly SWE Index - ACCESS1.0 RCP4.5](../Viz/access1.0_RCP45/decades/SWE_by_Decade.png)

---

##### 2.1.2 Role of Daily SWE in Trend Assessment

While monthly climatologies are effective for identifying seasonal structure and long-term shifts, daily SWE data provide additional insight into intra-seasonal variability and extreme behavior.

As such, daily SWE is examined alongside monthly summaries to ensure that trends inferred from aggregated data are consistent with behavior at finer temporal resolution.

An example of daily SWE evolution for a selected decadal period is shown below.

![Daily SWE Index - ACCESS1.0 RCP4.5](../Viz/access1.0_RCP45/decades/SWE_Daily_2000s.png)


----
#### 2.2 Sepcific times 

To maintain consistency and interpretability, the analysis is conducted using **10-year time windows**, which provide a balance between reducing interannual noise and preserving meaningful variability.

Three key periods are selected:

- **Historical reference period:** 1990–1999  
- **Near-present / model baseline period:** 2016–2025  
- **Late-century future period:** 2090–2099  

The first two periods are used for **direct historical vs. model-period comparison**, while the late-century period is used to examine projected end-of-century snowpack behavior.

---

##### 2.2.1 Historical vs. Model-Period Comparison (1990–1999 vs. 2016–2025)

For the historical (1990–1999) and near-present model (2016–2025) periods, the analysis focuses on both **central tendency** and **variability** in snow and temperature.

The following metrics are computed and compared between the two periods:

- **Mean SWE**
- **Mean air temperature**
- **Median SWE**
- **Median air temperature**

These statistics are evaluated at the **monthly scale** using the water year convention (October–September), allowing for direct comparison of seasonal structure.

![historical and. model compare - ACCESS1.0 RCP4.5](../Viz/access1.0_RCP45/10_years/Mean_Tair_Comparison.png)


To clearly distinguish differences in both average behavior and variability, multiple visual elements are combined within the same figures:

- **Solid lines** represent the **mean** seasonal cycle for the model-period data.
- **Dashed lines** represent the **mean** seasonal cycle for the historical reference period.
- **Shaded regions** indicate the **range** (minimum to maximum) across years within each 10-year window.

![historical and. model compare - ACCESS1.0 RCP4.5](../Viz/access1.0_RCP45/10_years/SWE_Band_Model_vs_Historical.png)

![historical and. model compare - ACCESS1.0 RCP4.5](../Viz/access1.0_RCP45/10_years/Tair_Band_Model_vs_Historical.png)



---

##### 2.2.2 End-of-Century SWE Characteristics (2090–2099)

To assess late-century snowpack conditions under RCP4.5, the final decade of the dataset (2090–2099) is analyzed separately.

At the monthly scale, SWE is summarized using two metrics:
- **Mean SWE**
- **Peak SWE**

Both metrics are visualized using **bar charts**, which allow for direct comparison of seasonal accumulation patterns and facilitate identification of shifts in peak snowpack timing and magnitude toward the end of the century.
![end of century - ACCESS1.0 RCP4.5](../Viz/access1.0_RCP45/10_years/SWE_monthly_mean_last10yrs.png)

In addition to monthly summaries, **daily SWE** is examined to capture sub-monthly variability and distributional characteristics that are not fully represented by aggregated statistics. Daily SWE values for the 2090–2099 period are visualized using **box plots**.

![end of century - ACCESS1.0 RCP4.5](../Viz/access1.0_RCP45/10_years/SWE_daily_boxplot_last10yrs.png)

> **Note:**  
> In addition to the 10-year windows presented above, the same analyses were performed using **20-year aggregation periods** for ACCESS1.0 RCP4.5. 


### 3. Relationship Between Maximum SWE and Climate Drivers

Results from the end-of-century analysis indicate that snowpack becomes both **smaller in magnitude** and **less frequent** toward the late 21st century under **Access1.0 RCP4.5**. Motivated by this observation, we further examine which climate factors are most strongly associated with **maximum SWE (Max SWE)**.

Previous analyses primarily focused on seasonal SWE evolution. Here, we shift attention to **annual maximum SWE** as a summary metric representing peak snowpack conditions, and investigate its relationship with key hydroclimatic drivers.

To account for seasonal differences, each driver is examined separately for **winter** and **spring** periods. Specifically, Max SWE is compared against:
- Spring precipitation
- Winter precipitation
- Spring air temperature
- Winter air temperature

For each factor, a **scatter (dot) plot** is constructed with Max SWE on the y-axis and the corresponding seasonal climate variable on the x-axis. Individual points represent water years and are color-coded by water year.

A **linear regression line** is overlaid on each plot to quantify the direction and strength of association between Max SWE and the examined factor. The slope of the regression line is used as a first-order indicator of whether the relationship is **positive or negative**.


The examined relationships exhibit clear and physically interpretable patterns:

- **Max SWE vs. Spring Precipitation**  
  A **positive relationship** is observed, indicating that higher spring precipitation is generally associated with larger maximum snowpack.

- **Max SWE vs. Winter Precipitation**  
  A **positive relationship** is also evident, consistent with the role of winter precipitation in driving snow accumulation.

- **Max SWE vs. Spring Temperature**  
  A **negative relationship** is observed, suggesting that warmer spring temperatures are associated with reduced peak snowpack, likely due to enhanced melt and rain–snow transition.

- **Max SWE vs. Winter Temperature**  
  A **negative relationship** is similarly observed, indicating that warmer winter conditions reduce maximum SWE through reduced snow fraction and increased mid-winter melt.

These relationships are consistent with physical expectations and reinforce the importance of both **precipitation supply** and **temperature-driven phase and melt processes** in controlling peak snowpack.
![relation of max swe and drivers - ACCESS1.0 RCP4.5](../Viz/access1.0_RCP45/relation/MaxSWE_vs_Spring_Precip.png)

![relation of max swe and drivers - ACCESS1.0 RCP4.5](../Viz/access1.0_RCP45/relation/MaxSWE_vs_Winter_Precip.png)


![relation of max swe and drivers - ACCESS1.0 RCP4.5](../Viz/access1.0_RCP45/relation/MaxSWE_vs_Spring_Tair.png)

![relation of max swe and drivers - ACCESS1.0 RCP4.5](../Viz/access1.0_RCP45/relation/MaxSWE_vs_Winter_Tair.png)


