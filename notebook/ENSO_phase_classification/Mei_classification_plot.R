library(httr)
library(data.table)
library(lubridate)
library(dplyr)
library(tidyr)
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
   ) %>%
   mutate(WaterYear = ifelse(Month >= 10, Year + 1, Year)) %>%
   filter(WaterYear <= 2025)



mei <- read.table("/Users/Isawen/Desktop/Hydro/task8/meiv2.data",
                  header = FALSE,
                  sep = "",
                  skip = 1,
                  nrows = 47,
                  strip.white = TRUE)

colnames(mei) <- c("Year", month.abb)

mei_djf <- mei %>%
   pivot_longer(cols = Jan:Dec, names_to = "Month", values_to = "MEI") %>%
   filter(Month %in% c("Dec", "Jan", "Feb")) %>%
   mutate(
      DJF_Year = if_else(Month == "Dec", Year + 1L, Year)  # Dec 归到下一年的 DJF
   ) %>%
   group_by(DJF_Year) %>%
   summarise(MEI_DJF_mean = mean(MEI, na.rm = TRUE), .groups = "drop") %>%
   rename(Year = DJF_Year) %>%
   mutate(
      ENSO_Class = case_when(
         MEI_DJF_mean >= 0.5  ~ "ElNino",
         MEI_DJF_mean <= -0.5 ~ "LaNina",
         TRUE ~ "Neutral"
      )
   )

daily_mei <- daily %>%
   filter(WaterYear >= 1970 & WaterYear < 2025)

mei_djf <- mei_djf %>%
   filter(Year >= 1970 & Year < 2025)

daily_mei <- daily_mei %>%
   mutate(
      Period = case_when(
         WaterYear >= 1970 & WaterYear <= 1999 ~ "1970–1999",
         WaterYear >= 2000 & WaterYear <= 2025 ~ "2000–2025"
      )
   )

daily_mei <- left_join(daily_mei, mei_djf %>% select(Year, ENSO_Class), by = "Year")


water_months <- c(10, 11, 12, 1, 2, 3, 4, 5, 6, 7, 8, 9)
month_labels <- c("Oct", "Nov", "Dec", "Jan", "Feb", "Mar", 
                  "Apr", "May", "Jun", "Jul", "Aug", "Sep")

avg_swe_period_mei <- daily_mei %>%
   filter(!is.na(Period), !is.na(ENSO_Class)) %>%
   mutate(WaterMonth = factor(Month, levels = water_months, labels = month_labels, ordered = TRUE)) %>%
   group_by(Period, ENSO_Class, WaterMonth) %>%
   summarise(SWE = mean(SWE, na.rm = TRUE), .groups = "drop")

output_path <- "~/Desktop/Hydro/task8"
dir.create(output_path, recursive = TRUE, showWarnings = FALSE)


enso_plot <- ggplot(avg_swe_period_mei, aes(x = WaterMonth, y = SWE, color = ENSO_Class, linetype = ENSO_Class, group = ENSO_Class)) +
   geom_line(size = 1.2) +
   facet_wrap(~Period, ncol = 1) +
   scale_color_manual(values = c("LaNina" = "blue", "Neutral" = "black", "ElNino" = "red")) +
   scale_linetype_manual(values = c("LaNina" = "dotted", "Neutral" = "solid", "ElNino" = "dashed")) +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
   labs(
      title = "Average SWE by Water Month and MEI Class (1979–2025, 30-Year Periods )",
      x = "Month (Water Year)",
      y = "Snow Water Equivalent (cm)",
      color = "ENSO Class",
      linetype = "ENSO Class"
   )

ggsave(
   filename = file.path(output_path, "SWE_by_ENSO_Class_Periods_1979_2025.png"),
   plot = enso_plot,
   width = 10,
   height = 8,
   dpi = 300,
   bg = "white"
)
