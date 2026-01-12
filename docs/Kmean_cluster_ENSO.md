## K-Means–Based ENSO Classification Using DJF Climate Conditions

This approach groups years according to their **local winter temperature and precipitation characteristics**, with the goal of identifying internally coherent snow regimes and evaluating their snowpack behavior.

---

### Datasets

Two datasets are analyzed in parallel using the same clustering framework:

1. **Calibration / Observational Dataset**
   - Variables:
     - `SWE`: observed snow water equivalent
     - `SWQ`: model-simulated snow water equivalent (calibrated to observations)
     - `prec_ref`, `tmean_ref`: observed precipitation and temperature
     - `prec_point`, `tmean_point`: model-simulated precipitation and temperature
   - Purpose:
     - Compare observed SWE and modeled SWQ under the same climate-based classification


2. **ACCESS1.0 RCP4.5 Climate Projection Dataset**
   - Variables:
     - `Swq`: simulated snow water equivalent
     - `Precip(m)`, `Tair`: DJF precipitation and air temperature
   - Purpose:
     - Apply the same clustering logic to a climate model scenario

---

### Clustering Methodology

For both datasets, the classification follows an identical procedure:

- DJF mean **precipitation** and **temperature** are computed for each water year
- Variables are standardized using `StandardScaler`
- **K-means clustering (k = 3)** is applied in the DJF climate space
- Clusters are interpreted post hoc based on their mean climate characteristics

Across datasets, the three clusters consistently correspond to:

- **Warm–Dry years**: higher winter temperature and lower precipitation
- **Cold–Wet years**: lower temperature and higher precipitation
- **Moderate years**: intermediate climate conditions

This interpretation is based purely on the clustered DJF climate statistics and does not rely on external ENSO labels.

---

### Observed Kmeans (SWE)

From the **average daily SWE by cluster** plot, the **Warm–Dry (Low Snow)** years are clearly distinct, with substantially lower SWE throughout the accumulation season and an earlier melt-out. In contrast, the **Moderate** and **Cold–Wet (High Snow)** clusters show very similar accumulation trajectories from early winter through late winter, with comparable timing of peak SWE and overlapping magnitudes over much of the season.

This pattern is further reinforced in the **all-year SWE trajectories** plot. Individual yearly curves classified as **Moderate** and **Cold–Wet** exhibit substantial overlap, and the spread within each cluster is large relative to the separation between the two clusters. While Cold–Wet years tend to reach higher peak SWE on average, many Moderate years fall within the same range, making the boundary between these two regimes less distinct.


![Observed SWE](../Viz/Kmean_ENSO/Avg_daily_SWE_KMean_obs.png)


![Observed SWE](../Viz/Kmean_ENSO/Daily_SWE_KMean_obs.png)


### Model-Based Snowpack (SWQ)

The model-based figures show snow year behavior after clustering years according to DJF precipitation and temperature. In the **average daily SWQ** plot, the three snow year types exhibit clearly distinct seasonal evolution. Warm–Dry (Low Snow) years maintain low snowpack throughout winter and experience early melt-out. Cold–Wet (High Snow) years show rapid accumulation beginning in early winter, reach the largest peak SWQ, and retain snowpack well into late spring. Moderate years follow a similar accumulation–melt pattern but remain consistently intermediate in magnitude.

The **individual-year SWQ trajectories** indicate that, despite interannual variability, the clustering yields coherent groupings. Warm–Dry years form a narrow low-snow envelope, while Cold–Wet years display both higher peak magnitudes and a broader spread in snow persistence. Moderate years occupy a transitional regime, overlapping with Cold–Wet years during accumulation but diverging more clearly during peak and ablation phases.

![model SWE](../Viz/Kmean_ENSO/Avg_daily_SWQ_KMean_model.png)


![model SWE](../Viz/Kmean_ENSO/Daily_SWQ_KMean_Model.png)

---

### ACCESS1.0 RCP4.5 Snowpack (SWE)

The ACCESS1.0 RCP4.5 figures present the same clustering applied to simulated SWE. In the **average daily SWE** curves, the three snow year types again display systematic differences in accumulation magnitude and melt timing. Cold–Wet years achieve the largest snowpack and persist the longest, Warm–Dry years show reduced accumulation and earlier ablation, and Moderate years lie between these extremes.

The **full ensemble of yearly SWE trajectories** reveals increased variability within clusters, particularly among Cold–Wet years, where some years reach very high peak SWE and maintain snowpack later into the season. Moderate and Cold–Wet years partially overlap during mid-winter, but separation becomes more evident near peak accumulation and during melt. Warm–Dry years remain consistently distinct, with low snowpack and early disappearance across all realizations.

![Access SWE](../Viz/Kmean_ENSO/Avg_daily_SWE_KMean_Access.png)


![Access SWE](../Viz/Kmean_ENSO/Daily_SWQ_KMean_Access.png)

----


> Note: Sensitivity Tests on Clustering Variables and Time Windows
>
>In addition to the baseline KMeans clustering using **DJF precipitation and temperature**, a series of exploratory clustering experiments were conducted to assess the sensitivity of snow year classification to the choice of variables and seasonal windows.
>
>The temporal window used to compute clustering variables was also varied. In addition to the DJF period, an extended **October–March** window was considered. Within this window, clustering was performed using different sets of variables, including:
>- precipitation and temperature only,
>- precipitation, temperature, and peak SWE/SWQ,
>- precipitation, temperature, and total SWE/SWQ,
>- precipitation, temperature, snow duration, and either peak or total SWE/SWQ.
>

