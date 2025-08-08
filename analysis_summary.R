#!/usr/bin/env Rscript

library(readxl)
library(dplyr)
library(tidyr)
library(ggplot2)
library(ggforce)


filename <- "time_data.xlsx"
dir_result <- "result"


WIDTH <- 9
HEIGHT <- 5

WIDTH_PNG <- WIDTH * 120
HEIGHT_PNG <- HEIGHT * 120



#####################################
## make folder for results
#####################################
dir.create(dir_result, recursive = TRUE, showWarnings = FALSE)


#################
## data processing
#################
dat <- read_xlsx(filename) |>
    mutate(Group = factor(Group))



#################
## plot
#################
set.seed(1234)
p <- ggplot(dat, aes(Group, Time, group = Group)) +
    stat_summary(fun = "mean", width = 0.4, geom = "crossbar", color = "gray40") +
    geom_sina(jitter_y = FALSE, maxwidth = 0.2, alpha = 0.7) +
    labs(y = "Time (sec)") +
    scale_y_continuous(limits = c(0, NA),
                       breaks = scales::breaks_pretty()) +
    facet_wrap(~ Subject, nrow = 2)


.theme <- list(
    theme_bw(),
    theme(
        axis.text = element_text(size = 12, color = "black"),
        axis.title = element_text(size = 16),
        panel.grid.major.x = element_blank(),
        panel.grid.minor = element_blank(),
        strip.text = element_text(size = 12),
        strip.background = element_rect(fill = "transparent"),
        plot.title = element_text(size = 18),
        legend.position = "bottom",
        legend.text = element_text(size = 14),
        legend.title = element_text(size = 14)
    )
)

cairo_pdf(filename = paste(dir_result, "fig_time.pdf", sep = "/"),
          width = WIDTH, height = HEIGHT)
print(p + .theme)
dev.off()

png(file = paste(dir_result, "fig_time.png", sep = "/"),
    res = 125, width = WIDTH_PNG, height = HEIGHT_PNG)
print(p + .theme)
dev.off()



#################
## analysis
#################

res_summary <- dat |>
    group_by(Subject, Group) |>
    summarise(n = length(Time),
              Mean = mean(Time),
              SD = sd(Time))

write.csv(res_summary, row.names = FALSE,
          file = paste(dir_result, "result_summary.csv", sep = "/"))

