#####  3) Diagnostics and plots #######

# Compare nested models via Log-Likelihood, AIC, and BIC, and export a forest plot of parameter estimates for the repository README.

library(ggplot2)
source("2) DyNAM Modeling.R")

if (!dir.exists("plots")) dir.create("plots")

# 1) Model Comparison Table (Log-Likelihood, AIC, BIC)

comparison_table <- data.frame(
  Model = c(
    "Model 1: Cumulative Call History",
    "Model 2: 7-Day Windowed Call History",
    "Model 3: Full Cross-Modal (7-Day Traces + Survey)"
  ),
  LogLik = c(
    as.numeric(logLik(fit_choice_cumul)),
    as.numeric(logLik(fit_choice_window)),
    as.numeric(logLik(fit_choice_full))
  ),
  AIC = c(
    AIC(fit_choice_cumul),
    AIC(fit_choice_window),
    AIC(fit_choice_full)
  ),
  BIC = c(
    BIC(fit_choice_cumul),
    BIC(fit_choice_window),
    BIC(fit_choice_full)
  )
)

print(comparison_table)

write.csv(comparison_table, "plots/model_comparison.csv", 
          row.names = FALSE)


# 2) Extract Coefficients & 95% CIs for Forest Plot

coef_df <- as.data.frame(summary(fit_choice_full)$coefMat)
coef_df$Effect <- c(
  "Inertia (7-Day Calls)",
  "Reciprocity (7-Day Calls)",
  "Survey Friendship Tie",
  "Same Dormitory Floor",
  "Same Academic Cohort"
)


# 3) Generate and Save Forest Plot

forest_plot <- ggplot(coef_df, aes(x = Estimate, 
                      y = reorder(Effect, Estimate))) +
  
  geom_vline(xintercept = 0, linetype = "dashed", 
             color = "gray50", linewidth = 0.8) +
  
  geom_errorbar(
    aes(xmin = Estimate - 1.96 * `Std. Error`, 
        xmax = Estimate + 1.96 * `Std. Error`),
    orientation = "y",
    width = 0.2,
    color = "#2b5c8f",
    linewidth = 0.9
  ) +
  
  geom_point(size = 3.5, color = "#1f4e78") +
  labs(
    title = 
"DyNAM Choice Sub-Model: Drivers of Interpersonal Phone Calls",
    subtitle = "Log-odds estimates with 95% confidence intervals  (MIT Social Evolution Data)",
    x = "Parameter Estimate (Log-Odds)",
    y = NULL,
    caption = "Estimated via goldfish in R | Windowed effects = 7 days (604,800s)"
  ) +
  
  theme_minimal(base_size = 11) +
  
  theme(
    plot.title.position = "plot",
    plot.title = element_text(face = "bold", size = 12),
    plot.subtitle = element_text(size = 10, color = "gray30"),
    plot.caption = element_text(size = 8.5, color = "gray40"),
    panel.grid.minor = element_blank()
  )

print(forest_plot)
ggsave("plots/dynam_forest_plot.png", plot = forest_plot, 
       width = 8, height = 4.5, dpi = 300)


