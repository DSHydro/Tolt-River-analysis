## Density Plot Analysis Across Different ENSO Phases

To explore the relationships between **peak SWE**, **air temperature**, and **melt characteristics**, I constructed a series of density plots using **the cleaned observational dataset**.

### 3 ENSO Phases
---
- MEI
- KMean Clustering
- Hierarchical Clustering

### Variables Shown in Density Plots
----
Each density plot focuses on the relationship between **Peak SWE** and one of the following variables:

- **Mean air temperature in DJF**
- **Melt rate**
- **Melt duration**

#### Melt Metrics Definition
---
Special care was taken in defining melt-related variables:

- **Melt duration** is defined as the number of days from the **date of peak SWE** to the **first day when SWE reaches zero**.
- **Melt rate** is calculated as:

  > Peak SWE \ Melt Duration


  This formulation represents the average rate of snowpack depletion following peak accumulation.

### Visual Encoding in the Density Plots
---
- **Density contours** illustrate the joint distribution between peak SWE and each explanatory variable.
- **Circle size (bubble density)** represents the Precip on DJF, and Temp Max

![mei density](../Viz/Density_plot/MEI_density.png)

![kmean density](../Viz/Density_plot/KMean_density.png)


![HC density](../Viz/Density_plot/HC_density.png)

