library(httr)
library(lubridate)
library(dplyr)
library(ggplot2)
library(tidyr)
library(viridis)

url <- "https://data.cig.uw.edu/picea/mauger/misc/snotel_pixel/access1.0_RCP45/Pixel.Skookum_Creek"
out_dir <- "~/Desktop/Hydro/task3"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

raw_text <- content(GET(url), "text")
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
df$Date <- as.Date(df$time)
df$Year <- year(df$Date)
df$Month <- month(df$Date)

df$Swq <- as.numeric(df$Swq) * 1000.0
df$Tair <- as.numeric(df$Tair)
df$Precip_mm <- as.numeric(df$`Precip(m)`) * 1000.0

daily_data <- df %>%
   group_by(Date, Year, Month) %>%
   summarise(
      SWE_mm = mean(Swq, na.rm = TRUE),
      Tair_C = mean(Tair, na.rm = TRUE),
      Precip_mm = sum(Precip_mm, na.rm = TRUE),
      .groups = "drop"
   )

latest_year <- max(daily_data$Year, na.rm = TRUE)
start_year <- latest_year - 9

daily_10yrs <- daily_data %>% filter(Year >= start_year & Year <= latest_year)

water_year_order <- c(10, 11, 12, 1, 2, 3, 4, 5, 6, 7, 8, 9)
month_labels <- c("Oct", "Nov", "Dec", "Jan", "Feb", "Mar",
                  "Apr", "May", "Jun", "Jul", "Aug", "Sep")

daily_10yrs <- daily_10yrs %>%
   mutate(WaterMonth = factor(Month, levels = water_year_order, labels = month_labels, ordered = TRUE))

monthly_10yrs <- daily_10yrs %>%
   group_by(Year, Month) %>%
   summarise(
      SWE_monthly_mean_mm = mean(SWE_mm, na.rm = TRUE),
      SWE_monthly_peak_mm = max(SWE_mm, na.rm = TRUE),
      Precip_monthly_total_mm = sum(Precip_mm, na.rm = TRUE),
      Tair_monthly_mean_C = mean(Tair_C, na.rm = TRUE),
      .groups = "drop"
   ) %>%
   mutate(WaterMonth = factor(Month, levels = water_year_order, labels = month_labels, ordered = TRUE))

plot_swe_daily_box <- ggplot(daily_10yrs, aes(x = WaterMonth, y = SWE_mm, fill = WaterMonth)) +
   geom_boxplot(alpha = 0.75, outlier.size = 0.5) +
   scale_fill_viridis_d(option = "cividis") +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "none") +
   labs(title = "SWE (Daily) Boxplot, Last 10 Years", x = "Month (Water Year)", y = "SWE (mm)")

plot_swe_monthly_mean_bar <- ggplot(monthly_10yrs, aes(x = WaterMonth, y = SWE_monthly_mean_mm, fill = as.factor(Year))) +
   geom_col(position = "dodge") +
   scale_fill_viridis_d(option = "plasma") +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "right") +
   labs(title = "SWE Monthly Mean (mm), Last 10 Years", x = "Month (Water Year)", y = "SWE Monthly Mean (mm)", fill = "Year")

plot_swe_monthly_peak_bar <- ggplot(monthly_10yrs, aes(x = WaterMonth, y = SWE_monthly_peak_mm, fill = as.factor(Year))) +
   geom_col(position = "dodge") +
   scale_fill_viridis_d(option = "magma") +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "right") +
   labs(title = "SWE Monthly Peak (mm), Last 10 Years", x = "Month (Water Year)", y = "SWE Monthly Peak (mm)", fill = "Year")

ggsave(file.path(out_dir, "SWE_daily_boxplot_last10yrs.png"), plot_swe_daily_box, width = 10, height = 6, dpi = 300, bg = "white")
ggsave(file.path(out_dir, "SWE_monthly_mean_last10yrs.png"), plot_swe_monthly_mean_bar, width = 12, height = 6, dpi = 300, bg = "white")
ggsave(file.path(out_dir, "SWE_monthly_peak_last10yrs.png"), plot_swe_monthly_peak_bar, width = 12, height = 6, dpi = 300, bg = "white")

print(plot_swe_daily_box)
print(plot_swe_monthly_mean_bar)
print(plot_swe_monthly_peak_bar)
