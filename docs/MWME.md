## MWME Event Definition (Observation-Based Criteria)
---
**Mid-Winter Melt Events (MWMEs)** are identified using a set of physically motivated and conservative criteria applied to the **cleaned observational SWE dataset**.

### Core Detection Threshold
---
An MWME is defined as a **continuous SWE decline event** that satisfies all of the following conditions:

1. **Minimum Total SWE Loss**  
   - The cumulative decrease in SWE over the event must be **at least 1.0 cm (10 mm)**.  
   - This threshold ensures that only melt events with hydrologically meaningful magnitude are retained.

2. **Minimum Duration Requirement**  
   - The SWE decline must persist for **at least 2 consecutive days**.  
   - Single-day drops are excluded to reduce sensitivity to measurement noise or short-lived weather fluctuations.

3. **Event Continuity Rule (Tolerance Threshold)**  
   - A **daily recovery tolerance of 0 mm** is applied (`TOL_MM = 0`).  
   - As long as SWE does **not increase** (flat days are allowed), the decline is treated as part of the same MWME.  
   - Any **positive daily SWE increase** immediately terminates the current event and marks the end of that MWME.

4. **Seasonal Constraint**  
   - MWME detection is **strictly limited to the period before the peak SWE of each water year**.  
   - This restriction ensures that only **mid-winter melt processes** are captured and excludes spring ablation dynamics.

### Mid-Winter Melt Plot
---
Although my primary tagging of **mid-winter melt (MWM)** events is based on changes in **SWE (Snow Water Equivalent)**, I believe that SWE alone does not fully capture the physical processes driving these events.

In particular, variables that co-evolve with SWE during mid-winter melt periods—such as **air temperature**, **precipitation**, and **discharge**—can provide additional and critical context. These variables help distinguish between different melt mechanisms, for example:
- temperature-driven melt,
- rain-on-snow processes,
- or hydrologic responses amplified through runoff.

To better understand these relationships, I constructed a **four-panel visualization** using observational data. Within a single figure, I can simultaneously examine how **SWE**, **temperature**, **precipitation**, and **discharge** behave during identified mid-winter melt periods.  

![MWME plot](../Viz/mid_winter_melt_increase_0mm_fix_scale_swe/wy_2008.png)

---

### Rain or Snow
---
I am aware that your group has an ongoing project, **Flakes and Flows**, which uses machine learning models to learn and predict **rain-or-snow transitions**, particularly mixed-phase precipitation events where rain and snow occur simultaneously.

These mixed-phase conditions are especially relevant because **rain falling on existing snowpack can accelerate snowmelt**, suggesting that *rain-or-snow regimes may act as a triggering or amplifying mechanism for mid-winter melt events*.

Motivated by this idea, I explored whether **rain-or-snow conditions could be a potential cause or precursor** to the mid-winter melt events identified in my dataset.

To do this:
- I created an additional visualization that explicitly incorporates **rain-or-snow classification** alongside SWE, temperature, precipitation, and discharge.
- Inspired by the **Flakes and Flows** workflow, I applied a similar rain-or-snow tagging methodology to my **cleaned observational dataset**, producing a consistent rain-or-snow label for each time period.

![ROS](../Viz/mid_winter_melt_increase_0.5mm_decrease_5mm_3days_fix_scale_swe_with_ROS/wy_2008.png)


## Random Forest–based Event Classification and Prediction
---
This analysis is inspired by the **Flakes and Flows** project, which demonstrates the potential of machine learning approaches for learning complex hydro-meteorological processes. Motivated by this work, I explore whether machine learning—specifically Random Forest (RF)—can be used to learn and predict different types of mid-/winter melt events (MWME).

A key motivation is that MWME is not a single-process phenomenon. Similar declines in SWE may be driven by fundamentally different physical mechanisms, such as temperature-driven melt or rain-on-snow (ROS) processes. These mechanisms can have distinct hydrologic signatures, particularly in streamflow response. Therefore, instead of predicting SWE change alone, I first classify events based on their dominant drivers and then use RF to learn from the tagged events.

### Event Classification Schemes
----
I experimented with two tagging strategies: a physically detailed four-class classification and a simplified three-class grouping. Both are defined using SWE, precipitation (P), air temperature (T), and streamflow (Q).

#### Four-class classification

1. **ROS with streamflow response**
   - SWE decreases  
   - Precipitation increases  
   - Streamflow increases (can have a lagged response)  

2. **Temperature increase with streamflow response**
   - SWE decreases  
   - Temperature anomaly is positive  
   - Precipitation equals zero  
   - Streamflow increases  

3. **ROS without streamflow response**
   - SWE decreases  
   - Precipitation is non-zero  
   - Temperature is positive  
   - Streamflow remains low (Q < 25 cfs)  

4. **Temperature increase without streamflow response**
   - SWE decreases  
   - Temperature is positive  
   - Precipitation equals zero  
   - Streamflow remains low (Q < 25 cfs)  

![mei density](../Viz/mwme_plots_from_4class/wy_2008.png)

#### Three-class simplified classification
---
To reduce model complexity and increase sample sizes per class, I also tested a simplified classification:
- ROS  
- Only rain  
- Only temperature increase  

![mei density](../Viz/mwme_plots_from_class/wy_2008.png)

### Random Forest Training and Performance
---
Using the tagged dataset, I trained a Random Forest classifier to learn the relationship between meteorological and hydrologic predictors and event type. The RF performs well for ROS events, which dominate the dataset. However, this dominance introduces a strong class imbalance.

As a result:
- The model achieves high accuracy for ROS events  
- Prediction skill for non-ROS classes is substantially lower  
- RF decision trees tend to over-optimize splits that favor ROS characteristics  

This imbalance leads to biased learning and limits the model’s ability to distinguish less frequent MWME mechanisms.


![mei density](../Viz/rf_pipeline_outputs/confusion_matrix_events.png)


### Ongoing Exploration and Future Directions
---
These results suggest that directly applying Random Forest to imbalanced hydroclimatic event classes is insufficient.
This work is ongoing and represents an exploratory step toward integrating physically informed event definitions with machine learning–based prediction frameworks.
