library(httr)
library(data.table)
library(lubridate)
library(dplyr)
library(ggplot2)
library(tidyr)
library(viridis)

url <- "https://data.cig.uw.edu/picea/mauger/misc/snotel_pixel/access1.0_RCP45/Pixel.Skookum_Creek"

out_dir <- "~/Desktop/Hydro/task6/20_years"
response <- GET(url)
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

raw_text <- content(response, "text", encoding = "UTF-8")
lines <- unlist(strsplit(raw_text, "\n"))
lines <- lines[nzchar(trimws(lines))]

header <- unlist(strsplit(lines[1], "\\s+"))
data_lines <- lines[-1]

df <- read.table(
   text = paste(data_lines, collapse = "\n"),
   header = FALSE,
   sep = "",
   fill = TRUE,
   stringsAsFactors = FALSE
)
colnames(df) <- header

df$time <- as.POSIXct(df$Date, format = "%m/%d/%Y-%H:%M", tz = "UTC")
df$Date <- as.Date(df$time)
df$Month <- month(df$Date)
df$Year <- year(df$Date)

daily_data <- df %>%
   group_by(Date, Month, Year) %>%
   summarise(
      Swq = mean(Swq, na.rm = TRUE),
      Tair = mean(Tair, na.rm = TRUE),
      Precip = sum(`Precip(m)`, na.rm = TRUE),
      .groups = "drop"
   )

daily_data$Swq <- daily_data$Swq * 1000
daily_data$Precip <- daily_data$Precip * 1000

water_year_order <- c(10, 11, 12, 1, 2, 3, 4, 5, 6, 7, 8, 9)
month_labels <- c("Oct", "Nov", "Dec", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep")

add_water_month <- function(d) {
   d %>% mutate(
      WaterMonth = factor(Month, levels = water_year_order, labels = month_labels, ordered = TRUE)
   )
}

years_focus_start <- 2006
years_focus_end <- 2025

daily_focus <- daily_data %>%
   filter(Year >= years_focus_start, Year <= years_focus_end) %>%
   add_water_month()

monthly_focus <- daily_data %>%
   filter(Year >= years_focus_start, Year <= years_focus_end) %>%
   group_by(Year, Month) %>%
   summarise(
      SWE_monthly_mean_mm = mean(Swq, na.rm = TRUE),
      SWE_monthly_peak_mm = max(Swq, na.rm = TRUE),
      Precip_monthly_total_mm = sum(Precip, na.rm = TRUE),
      Tair_monthly_mean_C = mean(Tair, na.rm = TRUE),
      .groups = "drop"
   ) %>%
   add_water_month()

plot_swe_daily_box <- ggplot(daily_focus, aes(x = WaterMonth, y = Swq, fill = WaterMonth)) +
   geom_boxplot(alpha = 0.7, outlier.size = 0.6) +
   scale_fill_viridis_d(option = "cividis") +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "none") +
   labs(
      title = paste0("Daily SWE by Month (", years_focus_start, "–", years_focus_end, ")"),
      x = "Month (Water Year)",
      y = "SWE (mm)"
   )

plot_swe_monthly_mean_bar <- ggplot(monthly_focus, aes(x = WaterMonth, y = SWE_monthly_mean_mm, fill = as.factor(Year))) +
   geom_col(position = "dodge") +
   scale_fill_viridis_d(option = "plasma") +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
   labs(
      title = paste0("Monthly Mean SWE (", years_focus_start, "–", years_focus_end, ")"),
      x = "Month (Water Year)",
      y = "Monthly Mean SWE (mm)",
      fill = "Year"
   )

plot_swe_monthly_peak_bar <- ggplot(monthly_focus, aes(x = WaterMonth, y = SWE_monthly_peak_mm, fill = as.factor(Year))) +
   geom_col(position = "dodge") +
   scale_fill_viridis_d(option = "magma") +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
   labs(
      title = paste0("Monthly Peak SWE (", years_focus_start, "–", years_focus_end, ")"),
      x = "Month (Water Year)",
      y = "Monthly Peak SWE (mm)",
      fill = "Year"
   )

tair_model <- daily_data %>%
   filter(Year >= years_focus_start, Year <= years_focus_end) %>%
   group_by(Month) %>%
   summarise(
      Tair_Mean = mean(Tair, na.rm = TRUE),
      Tair_Min = min(Tair, na.rm = TRUE),
      Tair_Max = max(Tair, na.rm = TRUE),
      .groups = "drop"
   ) %>%
   add_water_month()

tair_hist <- daily_data %>%
   filter(Year < 2000) %>%
   group_by(Month) %>%
   summarise(
      Tair_Hist_Mean = mean(Tair, na.rm = TRUE),
      Tair_Hist_Min = min(Tair, na.rm = TRUE),
      Tair_Hist_Max = max(Tair, na.rm = TRUE),
      .groups = "drop"
   ) %>%
   add_water_month()

final_tair <- merge(tair_model, tair_hist, by = "WaterMonth", all.x = TRUE)
final_tair <- final_tair %>% arrange(WaterMonth)

plot_tair_model_vs_hist <- ggplot(final_tair, aes(x = WaterMonth, group = 1)) +
   geom_ribbon(aes(ymin = Tair_Min, ymax = Tair_Max, fill = "Model Range"), alpha = 0.25) +
   geom_ribbon(aes(ymin = Tair_Hist_Min, ymax = Tair_Hist_Max, fill = "Historical Range"), alpha = 0.25) +
   geom_line(aes(y = Tair_Mean, color = "Model Mean"), linewidth = 1.1) +
   geom_line(aes(y = Tair_Hist_Mean, color = "Historical Mean"), linewidth = 1.1, linetype = "dashed") +
   scale_color_manual(values = c("Historical Mean" = "red", "Model Mean" = "blue")) +
   scale_fill_manual(values = c("Historical Range" = "pink", "Model Range" = "lightblue")) +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
   labs(
      title = "Average Temperature: Model vs. Historical Data",
      x = "Month (Water Year)",
      y = "Temperature (°C)",
      color = "Data Type",
      fill = "Range"
   )

make_decade_label <- function(y) {
   if (y >= 1980 && y <= 1999) return("1980–1999")
   if (y >= 2006 && y <= 2025) return("2006–2025")
   return(NA_character_)
}

decade_compare_monthly <- function(var_col, ylab, title_prefix) {
   tmp <- daily_data %>%
      mutate(Decade = vapply(Year, make_decade_label, character(1))) %>%
      filter(!is.na(Decade)) %>%
      group_by(Decade, Month) %>%
      summarise(
         Mean = mean(.data[[var_col]], na.rm = TRUE),
         Median = median(.data[[var_col]], na.rm = TRUE),
         .groups = "drop"
      ) %>%
      pivot_longer(cols = c("Mean", "Median"), names_to = "Type", values_to = "Value") %>%
      add_water_month()
   
   ggplot(tmp, aes(x = WaterMonth, y = Value, color = Decade, group = Decade)) +
      geom_line(linewidth = 1.1) +
      geom_point(size = 2) +
      facet_wrap(~Type, ncol = 1) +
      theme_minimal(base_size = 14) +
      theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
      labs(
         title = paste0(title_prefix, ": 1980–1999 vs 2006–2025"),
         x = "Month (Water Year)",
         y = ylab,
         color = "Period"
      )
}

plot_tair_compare <- decade_compare_monthly("Tair", "Temperature (°C)", "Monthly Temperature Comparison")
plot_swe_compare <- decade_compare_monthly("Swq", "SWE (mm)", "Monthly SWE Comparison")

precip_decades <- daily_data %>%
   filter(Year >= 1980, Year <= 2099) %>%
   mutate(Decade = case_when(
      Year >= 1980 & Year <= 1999 ~ "1980–1999",
      Year >= 2000 & Year <= 2019 ~ "2000–2019",
      Year >= 2020 & Year <= 2039 ~ "2020–2039",
      Year >= 2040 & Year <= 2059 ~ "2040–2059",
      Year >= 2060 & Year <= 2079 ~ "2060–2079",
      Year >= 2080 & Year <= 2099 ~ "2080–2099",
      TRUE ~ NA_character_
   )) %>%
   filter(!is.na(Decade)) %>%
   group_by(Month, Decade) %>%
   summarise(Total_Precip_mm = sum(Precip, na.rm = TRUE), .groups = "drop") %>%
   add_water_month()

plot_precip_decades <- ggplot(precip_decades, aes(x = WaterMonth, y = Total_Precip_mm, color = Decade, group = Decade)) +
   geom_line(linewidth = 1.1) +
   geom_point(size = 2) +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
   labs(
      title = "Total Precipitation Across Decades (Water Year Order)",
      x = "Month (Water Year)",
      y = "Total Precipitation (mm)",
      color = "Decade"
   )

total_precip_1970_2099_mm <- daily_data %>%
   filter(Year >= 1970, Year <= 2099) %>%
   summarise(total_mm = sum(Precip, na.rm = TRUE), .groups = "drop") %>%
   pull(total_mm)

cat("Total precipitation from 1970 to 2099 (mm): ", round(total_precip_1970_2099_mm, 2), "\n", sep = "")

print(plot_swe_daily_box)
print(plot_swe_monthly_mean_bar)
print(plot_swe_monthly_peak_bar)
print(plot_tair_model_vs_hist)
print(plot_tair_compare)
print(plot_swe_compare)
print(plot_precip_decades)

ggsave(file.path(out_dir, "SWE_Daily_Boxplot_2006_2025.png"), plot_swe_daily_box, width = 10, height = 6, dpi = 300, bg = "white")
ggsave(file.path(out_dir, "SWE_MonthlyMean_Bar_2006_2025.png"), plot_swe_monthly_mean_bar, width = 12, height = 6, dpi = 300, bg = "white")
ggsave(file.path(out_dir, "SWE_MonthlyPeak_Bar_2006_2025.png"), plot_swe_monthly_peak_bar, width = 12, height = 6, dpi = 300, bg = "white")
ggsave(file.path(out_dir, "Tair_Model_vs_Historical.png"), plot_tair_model_vs_hist, width = 10, height = 6, dpi = 300, bg = "white")
ggsave(file.path(out_dir, "Tair_1980_1999_vs_2006_2025_MeanMedian.png"), plot_tair_compare, width = 10, height = 8, dpi = 300, bg = "white")
ggsave(file.path(out_dir, "SWE_1980_1999_vs_2006_2025_MeanMedian.png"), plot_swe_compare, width = 10, height = 8, dpi = 300, bg = "white")
ggsave(file.path(out_dir, "Precip_Total_By_Decades.png"), plot_precip_decades, width = 10, height = 6, dpi = 300, bg = "white")
