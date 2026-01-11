library(ggplot2)
library(dplyr)
library(tidyr)
library(stringr)

data_path <- "~/Desktop/Hydro/dataset"
output_path_single <- "~/Desktop/Hydro/graphs/single"
output_path_compare <- "~/Desktop/Hydro/graphs/compare"  

file_list <- list.files(path = data_path, pattern = "*.csv", full.names = TRUE)
water_year_order <- c(10, 11, 12, 1, 2, 3, 4, 5, 6, 7, 8, 9)
month_labels <- c("Oct", "Nov", "Dec", "Jan", "Feb", "Mar", 
                  "Apr", "May", "Jun", "Jul", "Aug", "Sep")

data_list <- list()
for (file in file_list) {
   df <- read.csv(file)
   
   file_name <- basename(file)
   model_name <- sub("_RCP[0-9]+_MonthlyAvg.csv", "", file_name) 
   scenario <- ifelse(grepl("RCP45", file_name), "RCP45", "RCP85")

   colnames(df) <- str_replace(colnames(df), "^X", "")

   df$Month <- as.integer(df$Month)
   data_long <- pivot_longer(df, cols = -Month, names_to = "Decade", values_to = "Value")
   
   data_long <- data_long %>%
      mutate(Value = as.numeric(Value)) %>% 
      filter(!is.na(Value))

   data_long <- data_long %>%
      mutate(WaterMonth = factor(Month, levels = water_year_order, labels = month_labels, ordered = TRUE))

   data_long$model <- model_name
   data_long$scenario <- scenario
   data_list[[file_name]] <- data_long
   
   plot <- ggplot(data_long, aes(x = WaterMonth, y = Value, color = Decade, group = Decade)) +
      geom_line(size = 1) +  
      geom_point(size = 2) +  
      labs(title = paste("Monthly Data -", model_name, "(", scenario, ")"),
           x = "Month (Water Year)",
           y = "Value",
           color = "Decade") +
      theme_minimal() +
      theme(panel.background = element_rect(fill = "white", color = "white"),
            plot.background = element_rect(fill = "white", color = "white"))
   
   ggsave(filename = file.path(output_path_single, paste0(model_name, "_", scenario, ".png")), 
          plot = plot, width = 8, height = 6, dpi = 300, bg = "white")
   
   print(paste("Saved plot:", model_name, scenario))
}

data_all <- bind_rows(data_list)

model_scenarios <- data_all %>%
   select(model, scenario) %>%
   distinct() %>%
   group_by(model) %>%
   summarise(count = n(), .groups = "drop") %>%
   filter(count == 2) 

valid_models <- model_scenarios$model

for (model in valid_models) {
   model_data <- data_all %>% filter(model == !!model)
   
   print(paste("Processing comparison for model:", model))

   plot <- ggplot(model_data, aes(x = WaterMonth, y = Value, color = Decade, linetype = scenario, group = interaction(Decade, scenario))) +
      geom_line(size = 1) +
      geom_point(size = 2) +  
      labs(title = paste("Comparison of RCP Scenarios -", model),
           x = "Month (Water Year)",
           y = "Value",
           color = "Decade",
           linetype = "Scenario") +
      theme_minimal() +
      theme(panel.background = element_rect(fill = "white", color = "white"),
            plot.background = element_rect(fill = "white", color = "white"),
            text = element_text(size = 14)) +  
      scale_linetype_manual(values = c("RCP45" = "solid", "RCP85" = "dashed"))  

   ggsave(filename = file.path(output_path_compare, paste0(model, "_comparison.png")), 
          plot = plot, width = 10, height = 6, dpi = 300, bg = "white")
   
   print(paste("Saved comparison plot:", model))
}
