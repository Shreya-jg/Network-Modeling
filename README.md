# Multi-Modal Dynamic Network Modeling: Bridging Relational Events and Longitudinal Surveys

An empirical statistical network modeling project using **Dynamic Network Actor Models (DyNAMs)** in R (`goldfish`) to examine how fine-grained digital behavioral traces (time-stamped phone calls) interact with discrete longitudinal survey panels (self-reported friendships) and spatial/demographic attributes.

---

## 1. Research Objective & Motivation
Social networks operate across multiple temporal modalities:
* **Digital behavioral traces** capture high-frequency, continuous interpersonal events (e.g., phone calls, messages).
* **Longitudinal survey panels** capture slower-moving, cognitive perceptions of durable relationships (e.g., friendship nominations).

Analyzing either layer in isolation risks conflating short-term communication bursts with stable social ties. Using the **MIT Social Evolution** dataset (Madan et al., 2012), this project separates actor-level **interaction timing** (rate) from **partner selection** (choice) to test two core hypotheses:
1. **Temporal Decay:** Short-term relational history (a 7-day rolling window) explains partner selection significantly better than unweighted cumulative interaction history.
2. **Cross-Modal Dependence:** Survey-reported friendship ties exert a strong, independent positive effect on interpersonal call selection even after controlling for short-term call inertia, reciprocity, and spatial proximity.

---

## 2. Theoretical & Methodological Framework
Following **Stadtfeld & Block (2017)**, Dynamic Network Actor Models decompose continuous-time relational event streams into two conditionally independent actor-oriented processes:
1. **Rate Sub-Model:** Models *when* an actor \(i\) initiates an outgoing communication event via an exponential waiting-time distribution governed by actor activity covariates.
2. **Choice Sub-Model:** Given that actor \(i\) initiates a call at time \(t\), models *whom* actor \(i\) selects as receiver \(j\) via a multinomial logit choice function conditioned on the current network state \(x(t)\):

\[P(i \rightarrow j \mid x(t), \beta) = \frac{\exp(\beta^\top s(i, j, x(t)))}{\sum_{k \neq i} \exp(\beta^\top s(i, k, x(t)))}\]

To evaluate temporal granularity, I compare nested Choice specifications using **Log-Likelihood**, **AIC**, and **BIC**:
* **Model 1 (Cumulative Baseline):** Unweighted cumulative call inertia and reciprocity.
* **Model 2 (7-Day Windowed):** Time-windowed call inertia and reciprocity (\(\Delta t = 604,800\text{ s}\)).
* **Model 3 (Cross-Modal Full):** Combines 7-day windowed call effects with time-varying survey friendship ties (`tie(friendship_net)`), shared dormitory floor (`same(floor)`), and academic cohort homophily (`same(gradeType)`).

---

## 3. Key Results & Model Comparison

| Choice Sub-Model Specification | Log-Likelihood | AIC | BIC |
| :--- | :---: | :---: | :---: |
| **Model 1:** Cumulative Call History | -697.31 | 1398.62 | 1406.79 |
| **Model 2:** 7-Day Windowed Call History | -690.39 | 1384.77 | 1392.94 |
| **Model 3:** Full Cross-Modal (7-Day Traces + Survey) | -616.92 | 1243.83 | 1264.25 |

### Parameter Estimates (Full Cross-Modal Model)
![DyNAM Choice Sub-Model Forest Plot](C:\Users\hp\Documents\R course\Multi-Modal Dynamic Network Modeling Relational Events & Longitudinal Surveys\plots)

* **Temporal Decay ($\Delta\text{AIC} = -13.85$):** Restricting call inertia and reciprocity to a 7-day rolling window improves model fit over cumulative call history, confirming that recent conversational momentum drives immediate partner selection.
* **Cross-Modal Alignment ($\Delta\text{AIC} = -140.94$):** Self-reported survey friendships (`tie(friendship_net)`, $\hat{\beta} \approx 2.07$) remain a strong, independent predictor of phone call selection alongside 7-day call inertia ($\hat{\beta} \approx 4.48$), 7-day reciprocity ($\hat{\beta} \approx 0.72$), and academic cohort homophily ($\hat{\beta} \approx 0.66$).
* **Spatial Substitution Effect:** Sharing the same dormitory floor (`same(floor)`) is statistically indistinguishable from zero (95% CI crosses 0), suggesting that immediate physical proximity substitutes for phone-based communication.

---

## 4. Repository Structure
```text
├── 01_data_prep.R               # Constructs nodesets, dynamic survey networks, and dependent call events
├── 02_dynam_modeling.R          # Estimates Rate and nested Choice DyNAM specifications (cumulative vs. 7-day)
├── 03_diagnostics_and_plots.R   # Computes AIC/BIC comparison tables and generates forest plots
├── plots/
│   ├── dynam_forest_plot.png    # Parameter estimates with 95% CIs
│   └── model_comparison.csv     # Goodness-of-fit summary table
└── README.md
```

---

## 5. How to Reproduce
1. Clone this repository and open R/RStudio in the project root directory.
2. Install required packages if not already installed:
   ```r
   install.packages(c("goldfish", "dplyr", "ggplot2"))
   ```
3. Run the diagnostic pipeline (which automatically sources data preparation and model estimation):
   ```r
   source("03_diagnostics_and_plots.R")
   ```

---

## 6. References & Future Extensions
* **Stadtfeld, C., & Block, P. (2017).** Interactions, Actors, and Time: Dynamic Network Actor Models for Relational Events. *Sociological Science*, 4, 318–352.
* **Stadtfeld, C., Gil-Pallares, M. E., & Amati, V. (2026).** Joint Modeling of Dynamic Social Network Data Collected Online and Offline with an Application to Friendship and Social Media Ties.
* **Uzaheta, A., Amati, V., & Stadtfeld, C. (2023).** Random effects in dynamic network actor models. *Network Science*, 11(2), 249–266.

**Next Steps:** Extend this uni-directional framework (Surveys $\rightarrow$ Calls) into a bidirectional co-evolution model that estimates how high-frequency relational event bursts update latent friendship ties across discrete survey waves.
