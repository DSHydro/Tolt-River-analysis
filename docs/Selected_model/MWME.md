## Midwinter Melt Detection under Future Climate Scenarios

This analysis continues to focus on **the five selected climate model scenarios** that are most representative of and aligned with the observational dataset. Using these scenarios, I perform midwinter melt event detection for future projections.

The detection framework and implementation follow the same coding structure used in earlier analyses. However, exploratory results from line plots and data exploration indicate a clear shift in future conditions across all models: **projected snow accumulation decreases substantially over time, and snow events become increasingly rare. This change in background snow conditions has important implications for midwinter melt detection.**

Under the original detection criteria—defined as a 10 mm decrease in SWE within 2 days—the frequency of detected midwinter melt events drops sharply in future periods. This decline is not necessarily indicative of the absence of melt processes, but rather reflects the reduced snow availability and smaller-magnitude SWE fluctuations under future climate conditions.

To account for this shift and maintain sensitivity to midwinter melt dynamics in a low-snow future, the detection threshold is adjusted. In the updated framework:
- A midwinter melt event is defined as a **3 mm decrease in SWE over 3 days**.
- Any subsequent **increase in SWE greater than 0 mm** is treated as a stopping condition for the event.

To better understand these relationships, I constructed a **three-panel visualization** using observational data. Within a single figure, I can simultaneously examine how **SWE**, **temperature**, and **precipitation** behave during identified mid-winter melt periods.  

![decades model boxplot](../../Viz/Density_plot/Selected_climate_dataset/mwme_by_model_wy_folder/bcc-csm1.1_RCP85/WY2029.png)