# ENSO Phase Classification: First Attempt Using Established Indices

This section documents an initial attempt at **ENSO phase classification** based on established large-scale climate indices. The goal of this exploration is to evaluate whether commonly used ENSO indices can meaningfully separate snowpack behavior within the ACCESS1.0 RCP4.5 dataset, particularly for more recent decades.

Rather than introducing a new classification framework at the outset, this first attempt deliberately relies on **existing, well-established ENSO indices** obtained from official and governmental sources (e.g., NOAA, etc). 

---

## Data Scope and Temporal Focus

All ENSO classification analyses are conducted using the **ACCESS1.0 RCP4.5** dataset.  
To emphasize periods most relevant to contemporary and near-future hydroclimatic behavior, the analysis is restricted to two time windows:

- **1970–1999**
- **2000–2025**

These periods allow comparison between a late-20th-century reference interval and a more recent, warming-influenced period.

---

## Using the Southern Oscillation Index (SOI)

The first ENSO classification approach is based on the **Southern Oscillation Index (SOI)**.

Following standard practice, the SOI-based ENSO phase is defined using **DJF (December–January–February)** conditions aligned with the corresponding **water year**. For each water year, the DJF SOI values are aggregated, and ENSO phase is assigned using the following thresholds:

- **Cold (La Niña):** DJF SOI < −0.5  
- **Warm (El Niño):** DJF SOI > +0.5  
- **Neutral:** −0.5 ≤ DJF SOI ≤ +0.5  

Using this classification, snowpack characteristics are compared across ENSO phases for both time windows (1970–1999 and 2000–2025).

Here is some of concerns: 
- During **1970–1999**, years classified as **neutral** exhibit the **highest snowpack**, exceeding both cold and warm phases.
- In the **post-2000 period (2000–2025)**, snowpack differences between **warm and neutral years** are relatively small, with limited separation between the two categories.

![SOI - ACCESS1.0 RCP4.5](../Viz/ENSO_phase/SWE_by_ENSO_Class_Periods_soi.png)

---

## Using Multivariate ENSO Index (MEI)

Given the limited phase separation observed using SOI, the analysis subsequently shifts toward the **Multivariate ENSO Index (MEI)**. And time window with 1970–1999 and 2000–2025.

Similarly, the classification is defined using **DJF (December–January–February)** conditions aligned with the corresponding **water year**: 
- **Cold (La Niña):** DJF MEI < −0.5  
- **Warm (El Niño):** DJF MEI > +0.5  
- **Neutral:** −0.5 ≤ DJF MEI ≤ +0.5  

Here is some of concerns: 
- During **1970–1999**, years classified as **neutral** exhibit the **highest snowpack**, exceeding both cold and warm phases.
- In the **post-2000 period (2000–2025)**, snowpack differences between **warm and neutral years** are relatively small, with limited separation between the two categories.

Really Same concern as the SOI. 

![MEI - ACCESS1.0 RCP4.5](../Viz/ENSO_phase/SWE_by_ENSO_Class_Periods_1979_2025_MEI.png)

## Using Simple Ranking

Given that both SOI- and MEI-based classifications exhibit similar limitations, a more direct and exploratory approach is subsequently considered.

I decide to try something more straight-forward, seasonal **temperature and precipitation** (e.g., DJF conditions) are combined, and years are ranked based on their relative positions along these dimensions.

Preliminary results suggest that snowpack responses under this ranking framework exhibit **clearer separation** across categories than those obtained using SOI or MEI alone. In particular, differences in snowpack magnitude and variability appear more distinct when temperature and precipitation are combined directly, rather than inferred indirectly through a single ENSO index.

![Ranking - ACCESS1.0 RCP4.5](../Viz/ENSO_phase/SWE_by_Ranking.png)