# add_record_NFL <- function(raw_dt){
#   
#   return(rec_dt)
# }
# 
as.double.factor <- function(x) {as.numeric(levels(x))[x]}


factorize_simp_NFL <- function(new_dt){
  
  br0 <- c(0, 2.5, 3.5, 4.5)
  new_dt$down_g <- cut(new_dt$down, breaks = br0, include.lowest = TRUE,
                        labels = c("1.5", "3", "4"))
  
  br1 <- c(0, 3, 12, 100)
  new_dt$ydtogo_g <- cut(new_dt$ydstogo, breaks = br1, include.lowest = TRUE,
                          labels = c("1.5", "7.5", "15"))
  
  br2 <- c(0, 5, 20, 35, 70, 100)
  new_dt$yds_g <- cut(new_dt$yardline_100, breaks = br2, include.lowest = TRUE,
                       labels = c("2.5", "12.5", "27.5", "50", "80"))
  
  br3 <- c(0, 30, 60, 120, 180, 300)
  new_dt$time_g <- cut(new_dt$clock, breaks = br3, include.lowest = TRUE,
                        labels = c("15", "45", "90", "150", "240"))
  
  br4 <- c(-100, -13.5, -9.5, -6.5, -2.5, -0.5, 0.5, 2.5, 6.5, 9.5, 13.5, 100)
  new_dt$score_g <- cut(new_dt$pos_scorediff, breaks = br4, include.lowest = TRUE,
                         labels = c("-15", "-10", "-7", "-3", "-1", "0", "1", "3", "7", "10", "15"))
  
  br5 <- c(-50, -2.5, 2.5, 50)
  new_dt$spread_g <- cut(new_dt$pos_spread, breaks = br5, include.lowest = TRUE,
                          labels = c("-4", "0", "4"))
  
  return(new_dt)
}

subjectivize_NFL <- function(raw_dt){
  
  subj_dt <- raw_dt
  subj_dt$home_win <- ifelse(subj_dt$home_score > subj_dt$away_score, 1, 0)
  subj_dt$home_final_scorediff <- subj_dt$home_score - subj_dt$away_score
  subj_dt$cond <- ifelse(subj_dt$home_team==subj_dt$posteam, TRUE, FALSE)
  
  subj_dt_final <- subj_dt[c("yardline_100","game_seconds_remaining","down","ydstogo","score_differential")]
  subj_dt_final$pos_TO <- ifelse(subj_dt$cond, subj_dt$home_timeouts_remaining, subj_dt$away_timeouts_remaining)
  subj_dt_final$def_TO <- ifelse(subj_dt$cond, subj_dt$away_timeouts_remaining, subj_dt$home_timeouts_remaining)
  subj_dt_final$pos_spread <- ifelse(subj_dt$cond, subj_dt$spread_line, -subj_dt$spread_line)
  
  subj_dt_final$pos_win <- ifelse(subj_dt$cond, subj_dt$home_win, !subj_dt$home_win)
  
  subj_dt_final$final_scorediff <- ifelse(subj_dt$cond, subj_dt$home_final_scorediff, -subj_dt$home_final_scorediff)
  
  names(subj_dt_final)[names(subj_dt_final) == "game_seconds_remaining"] <- "clock"
  names(subj_dt_final)[names(subj_dt_final) == "score_differential"] <- "pos_scorediff"
  
  return(subj_dt_final)
}
