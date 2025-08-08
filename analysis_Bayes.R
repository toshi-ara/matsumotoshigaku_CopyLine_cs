#!/usr/bin/env Rscript

library(readr)
library(dplyr)
library(rstan)

options(mc.cores = parallel::detectCores())
rstan_options(auto_write = TRUE)
rstan_options(threads_per_chain = 1)


filename <- "time_data.csv"
dir_result <- "result"

WIDTH <- 8
HEIGHT <- 8


#####################################
## make folder for results
#####################################
dir.create(dir_result, recursive = TRUE, showWarnings = FALSE)


#####################################
## Preparation
#####################################

dat <- read_csv(filename, show_col_types = FALSE) |>
    mutate(Group = factor(Group),
           group_id = as.numeric(Group))

stan_data <- list(
    N = nrow(dat),
    G = length(unique(dat$Group)),
    J = length(unique(dat$Subject)),
    Group = dat$group_id,
    ID = dat$Subject,
    Value = dat$Time
)


## model
mod1 <- stan_model(file = "model.stan")


#####################################
## sampling
#####################################

fit <- sampling(
    mod1,
    data = stan_data,
    iter = 11000,
    warmup = 1000,
    thin = 10,
    chains = 4,
    seed = 123
)

pars1 <- c(
    "mu", "sigma_alpha", "sigma",
    "diff_12", "diff_13", "diff_23",
    "ratio_12", "ratio_13", "ratio_23"
)

pars2 <- c(
    "mu",
    "diff_12", "diff_13", "diff_23",
    "ratio_12", "ratio_13", "ratio_23"
)



sink(paste(dir_result, "result_Bayes.txt", sep = "/"))
print(fit, pars = pars1)
sink()


p_trace1 <- stan_trace(fit, inc_warmup = TRUE, pars = pars2)
p_trace2 <- stan_trace(fit, inc_warmup = FALSE, pars = pars2)
p_density <- stan_dens(fit, pars = pars2)


cairo_pdf(filename = paste(dir_result, "fig_Bayes.pdf", sep = "/"),
          width = WIDTH, height = HEIGHT, onefile = TRUE)
print(p_trace1)
print(p_trace2)
print(p_density)
dev.off()


# params <- rstan::extract(fit, pars2)

