library(httr)
library(data.table)
library(lubridate)
library(dplyr)
library(ggplot2)

url <- "https://data.cig.uw.edu/picea/mauger/misc/snotel_pixel/access1.0_RCP45/Pixel.Skookum_Creek"
response <- GET(url)
lines <- unlist(strsplit(content(response, "text"), "\n"))
header <- unlist(strsplit(lines[1], "\\s+"))
df <- read.table(text = paste(lines[-1], collapse = "\n"), header = FALSE, sep = "", fill = TRUE)
colnames(df) <- header

df$Date <- as.Date(df$Date, format = "%m/%d/%Y-%H:%M")
df$Year <- year(df$Date)
df$Month <- month(df$Date)
df$DayOfYear <- yday(df$Date)

daily <- df %>%
   group_by(Date, Year, Month, DayOfYear) %>%
   summarise(
      SWE = mean(Swq, na.rm = TRUE),
      Tair = mean(Tair, na.rm = TRUE),
      Precip = sum(`Precip(m)`, na.rm = TRUE),
      .groups = "drop"
   )

winter_stats <- daily %>%
   filter(Month %in% c(12, 1, 2)) %>%
   mutate(WinterYear = ifelse(Month == 12, Year + 1, Year)) %>%
   group_by(WinterYear) %>%
   summarise(
      Winter_Tair = mean(Tair, na.rm = TRUE),
      Winter_Precip = sum(Precip, na.rm = TRUE),
      .groups = "drop"
   ) %>%
   rename(Year = WinterYear)

winter_stats <- winter_stats %>%
   mutate(
      Tair_rank = ntile(Winter_Tair, 3),
      Precip_rank = ntile(Winter_Precip, 3),
      Class = case_when(
         Tair_rank == 3 & Precip_rank == 1 ~ "Warm-Dry",
         Tair_rank == 1 & Precip_rank == 3 ~ "Cold-Wet",
         TRUE ~ "Neutral"
      )
   )

daily_classed <- left_join(daily, winter_stats %>% select(Year, Class), by = "Year") %>%
   filter(!is.na(Class))

water_months <- c(10, 11, 12, 1, 2, 3, 4, 5, 6, 7, 8, 9)
month_labels <- c("Oct", "Nov", "Dec", "Jan", "Feb", "Mar", 
                  "Apr", "May", "Jun", "Jul", "Aug", "Sep")

avg_swe_by_class_month <- daily_classed %>%
   mutate(WaterMonth = factor(Month, levels = water_months, labels = month_labels, ordered = TRUE)) %>%
   group_by(WaterMonth, Class) %>%
   summarise(SWE = mean(SWE, na.rm = TRUE), .groups = "drop")

ggplot(avg_swe_by_class_month, aes(x = WaterMonth, y = SWE, color = Class, linetype = Class, group = Class)) +
   geom_line(size = 1.2) +
   scale_color_manual(values = c("Cold-Wet" = "blue", "Neutral" = "black", "Warm-Dry" = "red")) +
   scale_linetype_manual(values = c("Cold-Wet" = "dotted", "Neutral" = "solid", "Warm-Dry" = "dashed")) +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
   labs(
      title = "Average SWE by Water Month and Winter Category",
      x = "Month (Water Year)",
      y = "Snow Water Equivalent (cm)",
      color = "Winter Class",
      linetype = "Winter Class"
   )

output_path <- "~/Desktop/Hydro/task6"
dir.create(output_path, recursive = TRUE, showWarnings = FALSE)

ggsave(
   filename = file.path(output_path, "SWE_by_Ranking.png"),
   plot = last_plot(),
   width = 10,
   height = 6,
   dpi = 300,
   bg = "white"
)

