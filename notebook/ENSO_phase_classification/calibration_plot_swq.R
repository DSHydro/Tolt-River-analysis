library(dplyr)
library(tidyr)
library(ggplot2)
library(lubridate)
library(readr)
library(scales)
library(zoo)


df <- read_csv("~/Desktop/Hydro/task8/comparison_Pixel.Skookum_Creek_prism_delta_05.csv")
colnames(df)[1] <- "date"
df$date <- as.Date(df$date)

df <- df %>%
   mutate(
      Year = year(date),
      Month = month(date),
      Day = day(date),
      WaterYear = ifelse(Month >= 10, Year + 1, Year),
      WaterMonth = factor(Month, levels = c(10,11,12,1,2,3,4,5,6,7,8,9),
                          labels = c("Oct","Nov","Dec","Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep"),
                          ordered = TRUE),
      WaterYearDate = as.Date(ifelse(Month >= 10,
                                     paste0("2000-", sprintf("%02d", Month), "-", sprintf("%02d", Day)),
                                     paste0("2001-", sprintf("%02d", Month), "-", sprintf("%02d", Day)))),
      YearNorm = rescale(WaterYear, to = c(0.3, 1))  # for alpha shading
   )

# MEI
mei <- read.table("~/Desktop/Hydro/task8/meiv2.data",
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
      DJF_Year = if_else(Month == "Dec", Year + 1L, Year) 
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

df <- left_join(df, mei_djf %>% select(Year, ENSO_Class), by = "Year")

df_clean <- df %>%
   filter(!is.na(swq), !is.na(ENSO_Class)) %>%
   mutate(swq = ifelse(swq == 0, NA, swq))


output_path <- "~/Desktop/Hydro/task8/daily"
dir.create(output_path, recursive = TRUE, showWarnings = FALSE)

# Full time series
df_plot1 <- df_clean %>%
   filter(!is.na(swq), swq > 0)

plot1 <- ggplot(df_plot1, aes(x = date, y = swq, color = ENSO_Class)) +
   geom_line(size = 0.6, alpha = 0.7, na.rm = TRUE) +
   scale_color_manual(values = c("ElNino" = "red", "LaNina" = "blue", "Neutral" = "black")) +
   labs(
      title = "Daily Observed SWE (SWQ) by ENSO Class (1979–2023)",
      x = "Calendar Date",
      y = "Observed SWE (cm)",
      color = "ENSO Class"
   ) +
   theme_minimal(base_size = 14)
ggsave(file.path(output_path, "SWQ_all_years_continuous.png"), plot1, width = 12, height = 6, dpi = 300, bg = "white")

# NSO average smoothed daily SWE
template <- data.frame(WaterYearDate = seq(as.Date("2000-10-01"), as.Date("2001-09-30"), by = "1 day"))
enso_levels <- unique(df_clean$ENSO_Class)

swq_avg <- lapply(enso_levels, function(enso) {
   df_clean %>%
      filter(ENSO_Class == enso) %>%
      group_by(WaterYearDate) %>%
      summarise(SWQ = mean(swq, na.rm = TRUE), .groups = "drop") %>%
      right_join(template, by = "WaterYearDate") %>%
      arrange(WaterYearDate) %>%
      mutate(SWQ_smooth = zoo::rollmean(SWQ, k = 7, fill = NA), ENSO_Class = enso)
}) %>% bind_rows()

plot2 <- ggplot(swq_avg, aes(x = WaterYearDate, y = SWQ_smooth, color = ENSO_Class, linetype = ENSO_Class)) +
   geom_line(size = 1.2, na.rm = TRUE) +
   scale_color_manual(values = c("ElNino" = "red", "LaNina" = "blue", "Neutral" = "black")) +
   scale_linetype_manual(values = c("ElNino" = "dashed", "LaNina" = "dotted", "Neutral" = "solid")) +
   scale_x_date(date_labels = "%b", date_breaks = "1 month") +
   labs(title = "Average Daily Observed SWE (SWQ) by ENSO Class",
        x = "Month (Water Year)", y = "Average SWQ (cm)",
        color = "ENSO Class", linetype = "ENSO Class") +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave(file.path(output_path, "SWQ_daily_avg_by_ENSO_smoothed.png"), plot2, width = 12, height = 6, dpi = 300, bg = "white")

# All years aligned by water year with alpha fading
plot3 <- ggplot(df_clean, aes(x = WaterYearDate, y = swq, group = interaction(WaterYear, ENSO_Class))) +
   geom_line(aes(color = ENSO_Class, alpha = YearNorm), size = 0.7) +
   scale_color_manual(values = c("ElNino" = "red", "LaNina" = "blue", "Neutral" = "black")) +
   scale_alpha_continuous(range = c(0.3, 1), guide = "none") +
   scale_x_date(date_labels = "%b", date_breaks = "1 month") +
   labs(title = "Observed SWQ by ENSO Class and Water Year (Aligned)",
        subtitle = "Darker = More Recent Year",
        x = "Month (Water Year)", y = "SWQ (cm)", color = "ENSO Class") +
   theme_minimal(base_size = 14) +
   theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave(file.path(output_path, "SWQ_all_years_by_ENSO_WaterYear_alpha.png"), plot3, width = 12, height = 6, dpi = 300, bg = "white")
