## ENSO Phase Review Based on Previously Compiled Dataset

This note documents an exploratory review of a dataset that was previously compiled by a student collaborator. The dataset serves as an initial reference for ENSO–snowpack analysis, but it is important to note that its temporal coverage extends **only up to 2018**.

---

### ENSO Phase Assignment Using MEI

Using the **Multivariate ENSO Index (MEI)** and the same phase definition criteria adopted in the original work, ENSO phase is recomputed for each available year in the dataset.

To examine overall ENSO-related structure in the dataset, all years are plotted together in a single visualization. Line color is used to convey temporal proximity, with **darker colors indicating years closer in time**, and lighter colors representing earlier years.


From the combined visualization:

- **Cold (La Niña) years are notably frequent** within the dataset.
- Cold and **neutral years exhibit substantial overlap**, with limited separation between the two categories.
- Distinctions between ENSO phases appear muted when all years are considered together, particularly between cold and neutral conditions.

![previous - ACCESS1.0 RCP4.5](../Viz/ENSO_phase/SWQ_all_years_by_ENSO_WaterYear_alpha.png)


## ENSO Phase Review Based on Current Dataset
This note documents an exploratory analysis based on the **current, fully processed dataset**, which was independently cleaned and completed to remove missing values and extend temporal coverage through **Water Year 2025**. Compared to the earlier student-compiled dataset (ending in 2018), this updated dataset provides a more complete and internally consistent basis for examining ENSO–snowpack relationships.

From the combined visualization, several features emerge:

- **Cold (La Niña) years remain relatively frequent** across the extended record, consistent with earlier observations.
- **Cold and neutral years continue to exhibit substantial overlap** in their SWE evolution, with limited separation in both accumulation and melt timing.
- While extending the dataset through 2025 increases sample size and temporal coverage, **ENSO phase alone still does not produce strong, clean separation in daily SWE behavior**, particularly between cold and neutral conditions.

These results suggest that, although MEI-based ENSO classification provides useful large-scale context, **ENSO phase alone may be insufficient to fully characterize snowpack variability** in this region. This motivates further exploration of alternative or complementary classification approaches, such as multivariate ranking schemes or clustering methods that jointly consider temperature and precipitation controls.

![Current dataset – ACCESS1.0 RCP4.5](../Viz/ENSO_phase/Avg_Daily_swe_ENSO_MEI_class.png)

![Current dataset – ACCESS1.0 RCP4.5](../Viz/ENSO_phase/Daily_swe_ENSO_MEI.png)

![Current dataset – ACCESS1.0 RCP4.5](../Viz/ENSO_phase/Daily_swe_ENSO_MEI_10years.png)

----

## ENSO-Conditioned SWE Evolution under ACCESS1.0 RCP4.5 (MEI-based)

This section examines snowpack evolution under the **ACCESS1.0 model with the RCP4.5 scenario**.

- **Cold (La Niña) years consistently exhibit the highest snowpack**, with enhanced accumulation throughout winter and a higher peak SWE in late spring.
- **Neutral years occupy an intermediate position**, closely tracking La Niña during early accumulation but diverging during peak and melt phases.
- **Warm (El Niño) years show reduced accumulation and earlier melt**, with lower peak SWE and a noticeably shorter snow season.

Differences among ENSO phases are most pronounced during **late winter and spring (February–July)**, indicating that ENSO influences not only peak magnitude but also the persistence of snowpack into the melt season.

![Average Daily SWE by ENSO Class](../Viz/ENSO_phase/ACCESS1.0_RCP45_MEI_mean_SWE.png)


To complement the phase-mean perspective, individual **water-year SWE trajectories** are plotted with line color denoting ENSO phase and line transparency reflecting interannual variability.

![Daily SWE by Year and ENSO Phase](../Viz/ENSO_phase/ACCESS1.0_RCP45_MEI_all_years.png)
