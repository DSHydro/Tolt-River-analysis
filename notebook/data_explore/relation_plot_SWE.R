library(httr)
library(data.table)
library(lubridate)
library(dplyr)
library(ggplot2)
library(viridis)

url <- "https://data.cig.uw.edu/picea/mauger/misc/snotel_pixel/access1.0_RCP45/Pixel.Skookum_Creek"
output_path <- "~/Desktop/Hydro/task6/relation"
dir.create(output_path, recursive = TRUE, showWarnings = FALSE)

resp <- GET(url)
raw_text <- content(resp, "text", encoding = "UTF-8")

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
df$Year <- year(df$Date)
df$Month <- month(df$Date)

df$Tair <- as.numeric(df$Tair)
df$Swq  <- as.numeric(df$Swq)
df$Precip_m <- as.numeric(df$`Precip(m)`)

daily <- df %>%
   group_by(Date, Year, Month) %>%
   summarise(
      Tair = mean(Tair, na.rm = TRUE),
      SWE_mm = 1000 * mean(Swq, na.rm = TRUE),
      Precip_mm = 1000 * sum(Precip_m, na.rm = TRUE),
      .groups = "drop"
   ) %>%
   mutate(
      WaterYear = ifelse(Month >= 10, Year + 1, Year),
      WaterMonth = factor(
         Month,
         levels = c(10,11,12,1,2,3,4,5,6,7,8,9),
         labels = c("Oct","Nov","Dec","Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep"),
         ordered = TRUE
      )
   )

max_swe <- daily %>%
   group_by(WaterYear) %>%
   summarise(Max_SWE_mm = max(SWE_mm, na.rm = TRUE), .groups = "drop")

winter_data <- daily %>%
   filter(Month %in% c(12, 1, 2)) %>%
   group_by(WaterYear) %>%
   summarise(
      Winter_Tair_C = mean(Tair, na.rm = TRUE),
      Winter_Precip_mm = sum(Precip_mm, na.rm = TRUE),
      .groups = "drop"
   )

spring_data <- daily %>%
   filter(Month %in% 3:5) %>%
   group_by(WaterYear) %>%
   summarise(
      Spring_Tair_C = mean(Tair, na.rm = TRUE),
      Spring_Precip_mm = sum(Precip_mm, na.rm = TRUE),
      .groups = "drop"
   )

merged <- max_swe %>%
   inner_join(winter_data, by = "WaterYear") %>%
   inner_join(spring_data, by = "WaterYear") %>%
   filter(complete.cases(.))

plot_dot_lm <- function(xvar, xlabel) {
   ggplot(merged, aes(x = .data[[xvar]], y = Max_SWE_mm, color = WaterYear)) +
      geom_point(size = 2, alpha = 0.9) +
      geom_smooth(method = "lm", se = FALSE, color = "black", linetype = "dashed", linewidth = 1) +
      scale_color_viridis_c(option = "plasma", direction = -1) +
      theme_minimal(base_size = 14) +
      labs(
         title = paste("Max SWE vs.", xlabel),
         x = xlabel,
         y = "Max SWE (mm)",
         color = "Water Year"
      )
}

plot1 <- plot_dot_lm("Winter_Tair_C", "Winter Temperature (°C)")
plot2 <- plot_dot_lm("Spring_Tair_C", "Spring Temperature (°C)")
plot3 <- plot_dot_lm("Winter_Precip_mm", "Winter Precipitation (mm)")
plot4 <- plot_dot_lm("Spring_Precip_mm", "Spring Precipitation (mm)")

ggsave(file.path(output_path, "MaxSWE_vs_Winter_Tair.png"), plot1, width = 8, height = 5, dpi = 300, bg = "white")
ggsave(file.path(output_path, "MaxSWE_vs_Spring_Tair.png"), plot2, width = 8, height = 5, dpi = 300, bg = "white")
ggsave(file.path(output_path, "MaxSWE_vs_Winter_Precip.png"), plot3, width = 8, height = 5, dpi = 300, bg = "white")
ggsave(file.path(output_path, "MaxSWE_vs_Spring_Precip.png"), plot4, width = 8, height = 5, dpi = 300, bg = "white")

