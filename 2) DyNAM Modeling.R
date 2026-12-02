###### DyNAM (Dynamic Network Actor Models) Modeling ######

# Estimate and compare three nested DyNAM Choice specifications:
# (1) Cumulative Call Inertia, 
# (2) 7-Day Windowed Call Inertia, and 
# (3) Cross-Modal Model integrating longitudinal survey       friendships.

source("1) Data_Prep.R")

# Define 7 days in seconds (7 * 24 * 60 * 60 = 604,800)
seven_days_sec <- 604800
                

# RATE SUB-MODEL (Timing of call initiation) 
rate_model <- calls_dep ~ 1 +
              outdeg(calls_net, weighted = TRUE) +
              outdeg(friendship_net)
                
fit_rate <- estimate(rate_model, model = "DyNAM", 
                     subModel = "rate")
                
                
# CHOICE SUB-MODEL 1: Cumulative Endogenous History 
# Tests whether all prior calls equally drive receiver selection

choice_cumul <- calls_dep ~ inertia(calls_net) +
                  recip(calls_net)
                
fit_choice_cumul <- estimate(choice_cumul, model = "DyNAM",                       subModel = "choice")
                

# CHOICE SUB-MODEL 2: 7-Day Windowed Endogenous History 
# Tests temporal decay: do recent calls (within 7 days) explain choice better than cumulative lifetime call history?
                
choice_window <- calls_dep ~
                  inertia(calls_net, window = seven_days_sec) +
                  recip(calls_net, window = seven_days_sec)
                
fit_choice_window <- estimate(choice_window, model = "DyNAM",                       subModel = "choice")
                

# CHOICE SUB-MODEL 3: Cross-Modal Full Model (Traces + Survey                         Waves)
# Combines short-term digital traces (7-day window) with longitudinal survey friendship ties and spatial/demographic homophily
                
choice_full <- calls_dep ~
                  inertia(calls_net, window = seven_days_sec) +
                  recip(calls_net, window = seven_days_sec) +
                  tie(friendship_net) +          
  # Cross-modal effect: Survey friendship -> Call
  
                  same(actors$floor) +          
  # Spatial proximity (shared dormitory floor)
  
                  same(actors$gradeType)         
  # Homophily (same academic cohort)
                

fit_choice_full <- estimate(choice_full, model = "DyNAM",                         subModel = "choice")
                

# Print model summaries
summary(fit_rate)
summary(fit_choice_full)  
                
                