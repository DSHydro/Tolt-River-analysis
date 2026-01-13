# Data Overview and Unit Conventions

This study integrates climate forcing, snowpack, and hydrologic datasets from multiple sources.  
To ensure consistency across analyses, **all variables used in this repository are converted to a unified set of units prior to analysis**, regardless of the units in the original source datasets.

Unless otherwise noted, the following unit conventions are used throughout this project:

- **Snow Water Equivalent (SWE / SWQ)**: millimeters (mm)  
- **Precipitation**: millimeters (mm)  
- **Air Temperature**: degrees Celsius (°C)  
- **Streamflow / Discharge**: cubic feet per day (ft³/day)  

If variables in the original datasets are provided in different units (e.g., meters, Kelvin, or cubic feet per second), they are converted during preprocessing. All analyses, figures, and derived metrics are based on the standardized units listed above.

---

# Climate Forcing Data

Climate forcing data were obtained from the **pixel-level downscaled climate archive hosted by the University of Washington Climate Impacts Group (CIG)**, with the source truncated at the following directory level:

https://data.cig.uw.edu/picea/mauger/misc/snotel_pixel/


This archive provides **daily climate forcing time series collocated with SNOTEL sites**, including the **Skookum Creek** pixel used in this study. The dataset consists of statistically downscaled and bias-corrected outputs from multiple **global climate models**.

---

### Climate Models and Scenarios

The climate forcing archive includes outputs from a multi-model ensemble of global climate models, allowing representation of inter-model structural uncertainty. The models available in this dataset include:

- ACCESS1.0  
- ACCESS1.3  
- BCC-CSM1.1  
- CanESM2  
- CCSM4  
- CSIRO-Mk3.6.0  
- FGOALS-g2  
- GFDL-CM3  
- GISS-E2-H  
- MIROC5  
- MRI-CGCM3  
- NorESM1-M  

Most models are provided under the **RCP8.5 emissions scenario**, with a subset also available under **RCP4.5**, enabling comparison between moderate and high emissions pathways.


### Temporal Coverage

All datasets under different scenario have a lomg time range. The exact starts and end may differ, but they all roughly falls in the range: 
- **1969 – 2100**



### Climate Variables (Forcing Factors)


Each pixel-level forcing file includes key atmospheric variables that drive snowpack and hydrologic processes. The climate forcing factors used in the data pipeline include:

- **Precipitation (`Precip`)**  
  Total daily precipitation  
  *Analysis unit*: millimeters (mm)

- **Mean air temperature (`Tair`)**  
  Near-surface daily mean air temperature  
  *Analysis unit*: degrees Celsius (°C)

- **Solar radiation (`Srad`)**  
  Incoming shortwave radiation  
  *Analysis unit*: watts per square meter (W/m²)

- **Relative humidity (`RH`)**  
  Near-surface atmospheric moisture content  
  *Analysis unit*: percent (%)

- **Wind speed (`Wind`)**  
  Near-surface wind speed  
  *Analysis unit*: meters per second (m/s)

### Snowpack State and Derived Variables

In addition to atmospheric forcing factors, the dataset includes modeled snowpack state variables and derived indicators used for analysis:

- **Snow Water Equivalent (`Swq`)**  
  Modeled snow water storage  
  *Analysis unit*: millimeters (mm)

- **Snow presence indicators**  
  Binary or fractional variables describing snow cover state (e.g., `HasSnow`, `SnowCover`, `LastS


---

### Variables of Primary Interest

The analysis in this repository focuses primarily on:

- **Snow Water Equivalent (SWE)**  
- **Air Temperature (Tair)**  
- **Precipitation (Precip)**  

These variables directly control snow accumulation, mid-winter melt processes, and snowpack sensitivity to warming, and form the basis for event-based analysis and future snowpack assessment in the Tolt River basin.

`Note`, all unit are converted and hourly data points are all integreated to daily. 

---

# Observational SWE, Meteorology, and Streamflow Data

### Data Sources

Observed snow and meteorological variables were obtained from the **Skookum Creek SNOTEL station (station ID: 912)** using publicly available NRCS data services:

- Station overview:  
  https://wcc.sc.egov.usda.gov/nwcc/site?sitenum=912

- Daily SWE time series (WTEQ):  
  https://wcc.sc.egov.usda.gov/reportGenerator/view_csv/customMultiTimeSeriesGroupByStationReport/daily/start_of_period/912:WA:SNTL%7Cid=%22%22%7Cname/POR_BEGIN,POR_END/WTEQ::value

The dataset includes daily observations of:
- Snow Water Equivalent (SWE)
- Mean air temperature (Tmean)
- Precipitation

All variables are reported at **daily resolution**, and no temporal resampling or aggregation was required.

---

### Streamflow (Discharge) Data

Daily discharge data were obtained from the **USGS stream gauge upstream of the South Fork Tolt River reservoir**:

- USGS site number: **12147600**  
- Source:  
  https://waterdata.usgs.gov/nwis/dv?referred_module=sw&site_no=12147600

Streamflow values were converted to the project-standard unit:

- **Discharge**: cubic feet per day (ft³/day)

No temporal resampling was required, as the USGS data are provided at daily resolution.


### Temporal Coverage

The observational dataset spans the period:

- **August 28, 1995 – July 28, 2025**

This extended record enables analysis of long-term snowpack variability as well as recent conditions relevant to future snowpack assessment.

---

### Unit Conventions and Variable Handling

All variables in this dataset were converted to match the standardized unit conventions used throughout this project:

- **SWE**: millimeters (mm)  
- **Precipitation**: millimeters (mm)  
- **Air temperature**: degrees Celsius (°C)  

Original units provided by the data source were converted during preprocessing where necessary.

#### Precipitation Processing

Precipitation data from the SNOTEL station are provided as **cumulative totals**. To support multiple analysis needs, precipitation was processed into two parallel variables:

- **Cumulative precipitation** (original format, unit: mm)  
- **Daily precipitation** derived by differencing the cumulative series (unit: mm/day)

Both versions are retained in the final dataset and explicitly labeled.

---

### Missing Data Treatment

Missing values (NA) were addressed through a multi-step procedure:

1. **Regression-based infilling**  
   Missing SWE, temperature, and precipitation values were estimated using regression relationships with **SNOTEL station 908** and additional higher-elevation datasets.

2. **Post-scaling NA handling**  
   After scaling using station 908, residual NA values were present in:
   - Air temperature
   - SWE
   - Streamflow

3. **Temporal interpolation**  
   Remaining gaps were filled using interpolation methods to ensure continuity of daily time series.

After these steps, the dataset was verified to contain **no remaining missing values**.


---

### Final Merged Dataset

The fully processed and merged dataset is stored as conbined_dataset_clean.csv

