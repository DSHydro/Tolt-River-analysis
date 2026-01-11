library(httr)
library(data.table)
library(lubridate)
library(dplyr)
library(tidyr)
library(ggplot2)

url <- "https://data.cig.uw.edu/picea/mauger/misc/snotel_pixel/access1.0_RCP45/Pixel.Skookum_Creek"
output_path <- "~/Desktop/Hydro/task7"
dir.create(output_path, recursive = TRUE, showWarnings = FALSE)

resp <- GET(url)
raw_text <- content(resp, "text", encoding = "UTF-8")

lines <- unlist(strsplit(raw_text, "\n"))
lines <- lines[nzchar(trimws(lines))]

header <- unlist(strsplit(lines[1], "\\s+"))
df <- read.table(
   text = paste(lines[-1], collapse = "\n"),
   header = FALSE,
   sep = "",
   fill = TRUE,
   stringsAsFactors = FALSE
)
colnames(df) <- header

df$time <- as.POSIXct(df$Date, format = "%m/%d/%Y-%H:%M", tz = "UTC")
df$Date <- as.Date(df$time)
df$Year <- year(df$Date)
df$Month <- month(df$Date)
df$DayOfYear <- yday(df$Date)

daily <- df %>%
   group_by(Date, Year, Month, DayOfYear) %>%
   summarise(
      SWE_cm = 1000 * mean(as.numeric(Swq), na.rm = TRUE),              
      Tair_C = mean(as.numeric(Tair), na.rm = TRUE),                  
      Precip_mm = 1000 * sum(as.numeric(`Precip(m)`), na.rm = TRUE), 
      .groups = "drop"
   ) %>%
   mutate(
      WaterYear = ifelse(Month >= 10, Year + 1, Year)
   ) %>%
   filter(WaterYear >= 1930 & WaterYear <= 2025)

soi_url <- "https://www.cpc.ncep.noaa.gov/data/indices/soi"
raw_lines <- readLines(soi_url)

data_lines <- raw_lines[grepl("^\\s*\\d{4}\\s", raw_lines)]
data_lines_clean <- data_lines[sapply(strsplit(data_lines, "\\s+"), length) == 13]

soi_raw <- read.table(text = paste(data_lines_clean, collapse = "\n"), header = FALSE)
colnames(soi_raw) <- c("Year", month.abb)

soi_monthly <- soi_raw %>%
   pivot_longer(cols = Jan:Dec, names_to = "Mon", values_to = "SOI") %>%
   mutate(
      MonthNum = match(Mon, month.abb)
   )

soi_djf <- soi_monthly %>%
   filter(MonthNum %in% c(12, 1, 2)) %>%
   mutate(
      WaterYear = ifelse(MonthNum == 12, Year + 1, Year)
   ) %>%
   group_by(WaterYear) %>%
   summarise(
      SOI_DJF = mean(SOI, na.rm = TRUE),
      .groups = "drop"
   ) %>%
   mutate(
      ENSO_Class = case_when(
         SOI_DJF <= -0.5 ~ "ElNino",
         SOI_DJF >=  0.5 ~ "LaNina",
         TRUE ~ "Neutral"
      )
   ) %>%
   filter(WaterYear >= 1930 & WaterYear <= 2025)

daily_enso <- daily %>%
   mutate(
      Period = case_when(
         WaterYear >= 1930 & WaterYear <= 1969 ~ "1930-1969",
         WaterYear >= 1970 & WaterYear <= 1999 ~ "1970-1999",
         WaterYear >= 2000 & WaterYear <= 2025 ~ "2000-2025",
         TRUE ~ NA_character_
      )
   ) %>%
   left_join(soi_djf %>% select(WaterYear, ENSO_Class), by = "WaterYear") %>%
   filter(!is.na(Period), !is.na(ENSO_Class))

water_months <- c(10, 11, 12, 1, 2, 3, 4, 5, 6, 7, 8, 9)
month_labels <- c("Oct","Nov","Dec","Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep")

avg_swe_period_enso <- daily_enso %>%
   mutate(
      WaterMonth = factor(Month, levels = water_months, labels = month_labels, ordered = TRUE)
   ) %>%
   group_by(Period, ENSO_Class, WaterMonth) %>%
   summarise(
      SWE_cm = mean(SWE_cm, na.rm = TRUE),
      .groups = "drop"
   )

enso_plot <- ggplot(
   avg_swe_period_enso,
   aes(
      x = WaterMonth,
      y = SWE_cm,
      color = ENSO_Class,
      linetype = ENSO_Class,
      group = ENSO_Class
   )
) +
   geom_line(linewidth = 1.1) +
   facet_wrap(~Period, ncol = 1) +
   scale_color_manual(values = c("LaNina" = "blue", "Neutral" = "black", "ElNino" = "red")) +
   scale_linetype_manual(values = c("LaNina" = "dotted", "Neutral" = "solid", "ElNino" = "dashed")) +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
   labs(
      title = "Average SWE by Water Month and ENSO Class (DJF SOI)",
      x = "Month (Water Year)",
      y = "Snow Water Equivalent (cm)",
      color = "ENSO Class",
      linetype = "ENSO Class"
   )

ggsave(
   filename = file.path(output_path, "SWE_by_ENSO_Class_Periods_soi.png"),
   plot = enso_plot,
   width = 10,
   height = 8,
   dpi = 300,
   bg = "white"
)

# period_colors <- c(
#    "1930-1969" = "gray40",
#    "1970-1999" = "red",
#    "2000-2025" = "blue"
# )

# enso_line_types <- c(
#    "LaNina"  = "dotted",
#    "Neutral" = "solid",
#    "ElNino"  = "dashed"
# )

# enso_combine_plot <- ggplot(
#    avg_swe_period_enso,
#    aes(
#       x = WaterMonth,
#       y = SWE_cm,
#       color = Period,
#       linetype = ENSO_Class,
#       group = interaction(Period, ENSO_Class)
#    )
# ) +
#    geom_line(linewidth = 1.1) +
#    scale_color_manual(values = period_colors) +
#    scale_linetype_manual(values = enso_line_types) +
#    theme_minimal(base_size = 14) +
#    theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
#    labs(
#       title = "Average SWE by Water Month (Colored by Period, Linetype by ENSO)",
#       x = "Month (Water Year)",
#       y = "Snow Water Equivalent (cm)",
#       color = "Period",
#       linetype = "ENSO Class"
#    )

# ggsave(
#    filename = file.path(output_path, "SWE_by_ENSO_Class_Periods_combine.png"),
#    plot = enso_combine_plot,
#    width = 10,
#    height = 8,
#    dpi = 300,
#    bg = "white"
# )

