##### NFL simplest WP - Benjamin Menashe

### load --------------------------------------------------------------------
library(nflfastR)
library(dplyr, warn.conflicts = FALSE)
library(tidyverse)
library(arm)
source("functions_NFL.R")

dtRaw <- nflfastR::load_pbp(2000:2020) %>%
  dplyr::filter(game_seconds_remaining < 300, qtr == 4, !is.na(down)) %>%
  dplyr::select(season,home_team, away_team, spread_line, posteam, defteam,
                yardline_100, game_seconds_remaining, down, ydstogo,
                home_timeouts_remaining, away_timeouts_remaining,
                total_home_score, total_away_score, score_differential,
                home_score, away_score,
                desc, play_type, wp) 

clean_dt_full <- subjectivize_NFL(dtRaw)


# group ----------------------------------------------------------------

dtGroup <- clean_dt_full

# convert to numbers
br0 <- c(0, 2.5, 3.5, 4.5)
dtGroup$down_g <- cut(dtGroup$down, breaks = br0, include.lowest = TRUE,
                      labels = c("1.5", "3", "4"))

br1 <- c(0, 3, 12, 100)
dtGroup$ydtogo_g <- cut(dtGroup$ydstogo, breaks = br1, include.lowest = TRUE,
                        labels = c("1.5", "7.5", "15"))

br2 <- c(0, 5, 20, 35, 70, 100)
dtGroup$yds_g <- cut(dtGroup$yardline_100, breaks = br2, include.lowest = TRUE,
                     labels = c("2.5", "12.5", "27.5", "50", "80"))

br3 <- c(0, 30, 60, 120, 180, 300)
dtGroup$time_g <- cut(dtGroup$clock, breaks = br3, include.lowest = TRUE,
                      labels = c("15", "45", "90", "150", "240"))

br4 <- c(-100, -13.5, -9.5, -6.5, -2.5, -0.5, 0.5, 2.5, 6.5, 9.5, 13.5, 100)
dtGroup$score_g <- cut(dtGroup$pos_scorediff, breaks = br4, include.lowest = TRUE,
                       labels = c("-15", "-10", "-7", "-3", "-1", "0", "1", "3", "7", "10", "15"))

br5 <- c(-50, -2.5, 2.5, 50)
dtGroup$spread_g <- cut(dtGroup$pos_spread, breaks = br5, include.lowest = TRUE,
                        labels = c("-4", "0", "4"))

sam <- dtGroup %>% group_by(down_g, ydtogo_g, time_g, yds_g, score_g, spread_g) %>% summarize(n = n(), w = sum(pos_win), wp = (w+1)/(n+2))

rm(br0,br1,br2,br3,br4,br5)


# Save data ------------------------------------------------------------------

save(dtRaw, file = "dtRaw.RData")
save(clean_dt_full, file = "clean_dt_full.RData")
save(sam, file = "group_ind.RData")

### Models ------------------------------------------------------------------

# new_dt <- clean_dt_full[1,]

# Logistic model ----------------------------------------------------------

clean_dt_log <- clean_dt_full[, -which(names(clean_dt_full) == "final_scorediff")]
mdl_log <- glm(pos_win ~ (.)^5, data = clean_dt_log, family = binomial(link="logit"))
# predict(mdl_log, new_dt, type="response")


# Bayesian Logistic model -------------------------------------------------

mdl_bayes <- bayesglm(pos_win ~ (.)^6, data = clean_dt_log, family = binomial(link="logit"))
# predict(mdl_bayes, new_dt, type="response")
rm(clean_dt_log)



# Linear Score Model ------------------------------------------------------
clean_dt_lin <- clean_dt_full[, -which(names(clean_dt_full) == "pos_win")]
mdl_lin <- lm(final_scorediff ~ (.)^5, data = clean_dt_lin)
# sign(sign(predict(mdl_lin, new_dt))+1)
rm(clean_dt_lin)


# Simple Probability model ------------------------------------------------
sam_dt <- sam
sam_dt$n <- NULL
sam_dt$w <- NULL
mdl_simp <- lm(wp ~ (.)^3, data = sam_dt)
#predict(mdl_simp,factorize_simp_NFL(new_dt))
rm(sam_dt)


# True Probability model --------------------------------------------------
sam_dt <- sam
sam_dt$down <- as.double.factor(sam$down_g)
sam_dt$ydstogo <- as.double.factor(sam$ydtogo_g)
sam_dt$clock <- as.double.factor(sam$time_g)
sam_dt$yardline_100 <- as.double.factor(sam$yds_g)
sam_dt$pos_scorediff <- as.double.factor(sam$score_g)
sam_dt$pos_spread <- as.double.factor(sam$spread_g)
sam_dt$n <- NULL
sam_dt$w <- NULL
sam_dt$down_g <- NULL
sam_dt$ydtogo_g <- NULL
sam_dt$time_g <- NULL
sam_dt$yds_g <- NULL
sam_dt$score_g <- NULL
sam_dt$spread_g <- NULL
mdl_prob <- lm(wp ~ (.)^5, data = sam_dt)
#predict(mdl_prob, new_dt)
rm(sam_dt)


### Save models -------------------------------------------------------------

saveRDS(mdl_log, "Simple_wp/mdl_log.rds")
saveRDS(mdl_bayes, "Simple_wp/mdl_bayes.rds")
saveRDS(mdl_lin, "Simple_wp/mdl_lin.rds")
saveRDS(mdl_simp, "Simple_wp/mdl_simp.rds")
saveRDS(mdl_prob, "Simple_wp/mdl_prob.rds")


# checkpoint that everything worked
print("All done!")
