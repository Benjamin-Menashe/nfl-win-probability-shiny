# NFL 4th-Quarter Win Probability Engine (R Shiny)

Interactive R Shiny application and statistical modeling pipeline comparing five 4th-quarter win probability models trained on **21 seasons (`2000–2020`)** of [`nflfastR`](https://www.nflfastr.com/) play-by-play data against `nflfastR`'s built-in `wp` benchmark.

## Modeling Scope
- **Data:** All 4th-quarter plays with `< 5:00` remaining (`game_seconds_remaining < 300`) from the `2000–2020` NFL seasons, transformed into possession-team perspective (`yardline_100`, `clock`, `down`, `ydstogo`, `pos_scorediff`, `pos_TO`, `def_TO`, `pos_spread`).
- **Five Model Families (`build_data.R`):**
  1. **Logistic Regression (`mdl_log`):** High-order interaction binomial GLM (`glm(pos_win ~ (.)^5, family = binomial)`).
  2. **Bayesian Logistic Regression (`mdl_bayes`):** Regularized Bayesian GLM (`arm::bayesglm(pos_win ~ (.)^6, family = binomial)`).
  3. **Linear Final-Score Model (`mdl_lin`):** Predicts final possession-team score differential (`lm(final_scorediff ~ (.)^5)`).
  4. **Binned Empirical WP (`mdl_simp`):** Regression over Laplace-smoothed (`(w + 1) / (n + 2)`) categorical game-state bins (`lm(wp ~ (.)^3)`).
  5. **Continuous Empirical WP (`mdl_prob`):** Regression mapping empirical bin midpoints back to continuous game-state features (`lm(wp ~ (.)^5)`).
- **Benchmark:** Side-by-side comparison in the Shiny UI against `nflfastR`'s pre-trained win probability estimator.

## Repository Structure

```text
├── build_data.R           # Downloads 2000–2020 nflfastR PBP data, fits all 5 models, saves .rds artifacts
├── functions_NFL.R        # Possession-perspective feature engineering & binning helpers
└── Simple_wp/
    ├── ui.R               # Interactive game-situation controls (score, clock, field position, timeouts, spread)
    ├── server.R           # Loads fitted .rds models and computes live win probability comparisons
    └── functions_NFL.R    # App helper utilities
```

## Quick Start

1. **Install required R packages:**
   ```r
   install.packages(c("shiny", "nflfastR", "dplyr", "tidyverse", "arm"))
   ```
2. **Fit and save the 5 models locally** *(model `.rds` binaries are omitted from Git due to size)*:
   ```bash
   Rscript build_data.R
   ```
3. **Launch the Shiny app:**
   ```r
   shiny::runApp("Simple_wp")
   ```
