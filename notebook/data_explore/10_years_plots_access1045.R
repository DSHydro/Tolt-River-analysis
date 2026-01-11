library(httr)
library(lubridate)
library(dplyr)
library(ggplot2)
library(tidyr)
library(viridis)

url <- "https://data.cig.uw.edu/picea/mauger/misc/snotel_pixel/access1.0_RCP45/Pixel.Skookum_Creek"
out_dir <- "~/Desktop/Hydro/task4"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

model_years <- 2016:2025
hist_years  <- 1990:1999

resp <- GET(url)
if (status_code(resp) != 200) stop("Failed to retrieve data.")
raw_text <- content(resp, "text")

lines <- strsplit(raw_text, "\n")[[1]]
lines <- lines[nzchar(lines)]

header <- strsplit(trimws(lines[1]), "\\s+")[[1]]
data_lines <- lines[-1]

df <- read.table(
   text = paste(data_lines, collapse = "\n"),
   header = FALSE,
   sep = "",
   fill = TRUE,
   stringsAsFactors = FALSE
)
colnames(df) <- header

df$time <- parse_date_time(df$Date, orders = c("mdY-HM", "mdY-HMS"), tz = "UTC")
df <- df %>% filter(!is.na(time))

df$Date  <- as.Date(df$time)
df$Month <- month(df$Date)
df$Year  <- year(df$Date)

df$Swq <- as.numeric(df$Swq)
df$Tair <- as.numeric(df$Tair)
df$Precip_mm <- as.numeric(df$`Precip(m)`) * 1000.0

df$Swq_mm <- df$Swq * 1000.0

daily_data <- df %>%
   group_by(Date, Month, Year) %>%
   summarise(
      SWE_mm = mean(Swq_mm, na.rm = TRUE),
      Tair_C = mean(Tair, na.rm = TRUE),
      Precip_mm = sum(Precip_mm, na.rm = TRUE),
      .groups = "drop"
   )

water_year_order <- c(10, 11, 12, 1, 2, 3, 4, 5, 6, 7, 8, 9)
month_labels <- c("Oct", "Nov", "Dec", "Jan", "Feb", "Mar",
                  "Apr", "May", "Jun", "Jul", "Aug", "Sep")

make_compare <- function(data, value_col, stat = c("median", "mean")) {
   stat <- match.arg(stat)
   data %>%
      filter(Year %in% c(hist_years, model_years)) %>%
      mutate(Period = case_when(
         Year %in% hist_years  ~ paste0(min(hist_years), "-", max(hist_years)),
         Year %in% model_years ~ paste0(min(model_years), "-", max(model_years)),
         TRUE ~ NA_character_
      )) %>%
      filter(!is.na(Period)) %>%
      group_by(Period, Month) %>%
      summarise(
         Value = if (stat == "median") median(.data[[value_col]], na.rm = TRUE) else mean(.data[[value_col]], na.rm = TRUE),
         .groups = "drop"
      ) %>%
      mutate(WaterMonth = factor(Month, levels = water_year_order, labels = month_labels, ordered = TRUE)) %>%
      arrange(WaterMonth)
}

plot_compare <- function(df_cmp, title, ylab) {
   ggplot(df_cmp, aes(x = WaterMonth, y = Value, color = Period, group = Period)) +
      geom_line(linewidth = 1.2) +
      geom_point(size = 2) +
      labs(title = title, x = "Month (Water Year)", y = ylab, color = "Period") +
      theme_minimal(base_size = 14) +
      theme(axis.text.x = element_text(angle = 45, hjust = 1))
}

tair_median <- make_compare(daily_data, "Tair_C", "median")
tair_mean   <- make_compare(daily_data, "Tair_C", "mean")
p_tair_median <- plot_compare(tair_median, "Median Air Temperature: Historical vs Model", "Median Temperature (C)")
p_tair_mean   <- plot_compare(tair_mean,   "Mean Air Temperature: Historical vs Model",   "Mean Temperature (C)")

swe_median <- make_compare(daily_data, "SWE_mm", "median")
swe_mean   <- make_compare(daily_data, "SWE_mm", "mean")
p_swe_median <- plot_compare(swe_median, "Median SWE: Historical vs Model", "Median SWE (mm)")
p_swe_mean   <- plot_compare(swe_mean,   "Mean SWE: Historical vs Model",   "Mean SWE (mm)")

daily_10yrs <- daily_data %>%
   filter(Year >= (max(Year, na.rm = TRUE) - 9) & Year <= max(Year, na.rm = TRUE)) %>%
   mutate(WaterMonth = factor(Month, levels = water_year_order, labels = month_labels, ordered = TRUE))

p_swe_daily_box <- ggplot(daily_10yrs, aes(x = WaterMonth, y = SWE_mm, fill = WaterMonth)) +
   geom_boxplot(alpha = 0.75, outlier.size = 0.5) +
   scale_fill_viridis_d(option = "cividis") +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "none") +
   labs(title = "SWE (Daily) Boxplot, Last 10 Years", x = "Month (Water Year)", y = "SWE (mm)")

monthly_10yrs <- daily_10yrs %>%
   group_by(Year, Month) %>%
   summarise(
      SWE_monthly_mean_mm = mean(SWE_mm, na.rm = TRUE),
      SWE_monthly_peak_mm = max(SWE_mm, na.rm = TRUE),
      .groups = "drop"
   ) %>%
   mutate(WaterMonth = factor(Month, levels = water_year_order, labels = month_labels, ordered = TRUE)) %>%
   arrange(WaterMonth)

p_swe_monthly_mean_bar <- ggplot(monthly_10yrs, aes(x = WaterMonth, y = SWE_monthly_mean_mm, fill = as.factor(Year))) +
   geom_col(position = "dodge") +
   scale_fill_viridis_d(option = "plasma") +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "right") +
   labs(title = "SWE Monthly Mean (mm), Last 10 Years", x = "Month (Water Year)", y = "SWE Monthly Mean (mm)", fill = "Year")

p_swe_monthly_peak_bar <- ggplot(monthly_10yrs, aes(x = WaterMonth, y = SWE_monthly_peak_mm, fill = as.factor(Year))) +
   geom_col(position = "dodge") +
   scale_fill_viridis_d(option = "magma") +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "right") +
   labs(title = "SWE Monthly Peak (mm), Last 10 Years", x = "Month (Water Year)", y = "SWE Monthly Peak (mm)", fill = "Year")

tair_monthly_model <- daily_data %>%
   filter(Year %in% model_years) %>%
   group_by(Month) %>%
   summarise(
      Model_Mean = mean(Tair_C, na.rm = TRUE),
      Model_Min  = min(Tair_C, na.rm = TRUE),
      Model_Max  = max(Tair_C, na.rm = TRUE),
      .groups = "drop"
   )

tair_monthly_hist <- daily_data %>%
   filter(Year %in% hist_years) %>%
   group_by(Month) %>%
   summarise(
      Hist_Mean = mean(Tair_C, na.rm = TRUE),
      Hist_Min  = min(Tair_C, na.rm = TRUE),
      Hist_Max  = max(Tair_C, na.rm = TRUE),
      .groups = "drop"
   )

tair_band <- tair_monthly_model %>%
   left_join(tair_monthly_hist, by = "Month") %>%
   mutate(WaterMonth = factor(Month, levels = water_year_order, labels = month_labels, ordered = TRUE)) %>%
   arrange(WaterMonth)

p_tair_band <- ggplot(tair_band, aes(x = WaterMonth, group = 1)) +
   geom_ribbon(aes(ymin = Hist_Min, ymax = Hist_Max, fill = "Historical Range"), alpha = 0.25) +
   geom_ribbon(aes(ymin = Model_Min, ymax = Model_Max, fill = "Model Range"), alpha = 0.25) +
   geom_line(aes(y = Hist_Mean, color = "Historical Mean"), linewidth = 1, linetype = "dashed") +
   geom_line(aes(y = Model_Mean, color = "Model Mean"), linewidth = 1) +
   labs(title = "Average Temperature: Model vs. Historical Data",
        x = "Month (Water Year)", y = "Temperature (C)", color = "Data Type", fill = "Range") +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1))

swe_monthly_model <- daily_data %>%
   filter(Year %in% model_years) %>%
   group_by(Month) %>%
   summarise(
      Model_Mean = mean(SWE_mm, na.rm = TRUE),
      Model_Min  = min(SWE_mm, na.rm = TRUE),
      Model_Max  = max(SWE_mm, na.rm = TRUE),
      .groups = "drop"
   )

swe_monthly_hist <- daily_data %>%
   filter(Year %in% hist_years) %>%
   group_by(Month) %>%
   summarise(
      Hist_Mean = mean(SWE_mm, na.rm = TRUE),
      Hist_Min  = min(SWE_mm, na.rm = TRUE),
      Hist_Max  = max(SWE_mm, na.rm = TRUE),
      .groups = "drop"
   )

swe_band <- swe_monthly_model %>%
   left_join(swe_monthly_hist, by = "Month") %>%
   mutate(WaterMonth = factor(Month, levels = water_year_order, labels = month_labels, ordered = TRUE)) %>%
   arrange(WaterMonth)

p_swe_band <- ggplot(swe_band, aes(x = WaterMonth, group = 1)) +
   geom_ribbon(aes(ymin = Hist_Min, ymax = Hist_Max, fill = "Historical Range"), alpha = 0.25) +
   geom_ribbon(aes(ymin = Model_Min, ymax = Model_Max, fill = "Model Range"), alpha = 0.25) +
   geom_line(aes(y = Hist_Mean, color = "Historical Mean"), linewidth = 1, linetype = "dashed") +
   geom_line(aes(y = Model_Mean, color = "Model Mean"), linewidth = 1) +
   labs(title = "Average SWE: Model vs. Historical Data",
        x = "Month (Water Year)", y = "SWE (mm)", color = "Data Type", fill = "Range") +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1))

precip_decades <- daily_data %>%
   filter(Year %in% c(1980:1989, 1990:1999, 2020:2029, 2050:2059, 2080:2089)) %>%
   mutate(Decade = case_when(
      Year >= 1980 & Year < 1990 ~ "1980s",
      Year >= 1990 & Year < 2000 ~ "1990s",
      Year >= 2020 & Year < 2030 ~ "2020s",
      Year >= 2050 & Year < 2060 ~ "2050s",
      Year >= 2080 & Year < 2090 ~ "2080s",
      TRUE ~ NA_character_
   )) %>%
   filter(!is.na(Decade)) %>%
   group_by(Month, Decade) %>%
   summarise(Total_Precip_mm = sum(Precip_mm, na.rm = TRUE), .groups = "drop") %>%
   mutate(WaterMonth = factor(Month, levels = water_year_order, labels = month_labels, ordered = TRUE)) %>%
   arrange(WaterMonth)

p_precip <- ggplot(precip_decades, aes(x = WaterMonth, y = Total_Precip_mm, color = Decade, group = Decade)) +
   geom_line(linewidth = 1.2) +
   geom_point(size = 2) +
   labs(title = "Total Precipitation Trends Across Decades (Water Year Order)",
        x = "Month (Water Year)", y = "Total Precipitation (mm)", color = "Decade") +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1))

print(p_tair_median)
print(p_tair_mean)
print(p_swe_median)
print(p_swe_mean)
print(p_swe_daily_box)
print(p_swe_monthly_mean_bar)
print(p_swe_monthly_peak_bar)
print(p_tair_band)
print(p_swe_band)
print(p_precip)

ggsave(file.path(out_dir, "Median_Tair_Comparison.png"), plot = p_tair_median, width = 10, height = 6, dpi = 300, bg = "white")
ggsave(file.path(out_dir, "Mean_Tair_Comparison.png"),   plot = p_tair_mean,   width = 10, height = 6, dpi = 300, bg = "white")

ggsave(file.path(out_dir, "Median_SWE_Comparison.png"),  plot = p_swe_median,  width = 10, height = 6, dpi = 300, bg = "white")
ggsave(file.path(out_dir, "Mean_SWE_Comparison.png"),    plot = p_swe_mean,    width = 10, height = 6, dpi = 300, bg = "white")

ggsave(file.path(out_dir, "SWE_Daily_Boxplot_Last10Yrs.png"),   plot = p_swe_daily_box,         width = 10, height = 6, dpi = 300, bg = "white")
ggsave(file.path(out_dir, "SWE_Monthly_Mean_Last10Yrs.png"),    plot = p_swe_monthly_mean_bar,  width = 12, height = 6, dpi = 300, bg = "white")
ggsave(file.path(out_dir, "SWE_Monthly_Peak_Last10Yrs.png"),    plot = p_swe_monthly_peak_bar,  width = 12, height = 6, dpi = 300, bg = "white")

ggsave(file.path(out_dir, "Tair_Band_Model_vs_Historical.png"), plot = p_tair_band, width = 12, height = 6, dpi = 300, bg = "white")
ggsave(file.path(out_dir, "SWE_Band_Model_vs_Historical.png"),  plot = p_swe_band,  width = 12, height = 6, dpi = 300, bg = "white")

ggsave(file.path(out_dir, "Total_Precip_WaterYear.png"),        plot = p_precip,    width = 12, height = 6, dpi = 300, bg = "white")

