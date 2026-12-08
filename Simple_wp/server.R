#
# This is the server logic of a Shiny web application. You can run the
# application by clicking 'Run App' above.
#
# Find out more about building applications with Shiny here:
#
#    http://shiny.rstudio.com/
#

library(shiny)
library(nflfastR)
mdl_log <- readRDS("mdl_log.rds")
mdl_bayes <- readRDS("mdl_bayes.rds")
mdl_lin <- readRDS("mdl_lin.rds")
mdl_simp <- readRDS("mdl_simp.rds")
mdl_prob <- readRDS("mdl_prob.rds")

# Define server logic required to draw a histogram
shinyServer(function(input, output) {
    
    # regular data to use
    new_dt <- reactive({data.frame(yardline_100 = input$yardline_100,
                         clock = as.numeric(format(input$time, "%M"))*60 + as.numeric(format(input$time, "%S")),
                         down = input$down,
                         ydstogo = input$ydstogo,
                         pos_TO = input$pos_TO,
                         def_TO = input$def_TO,
                         pos_spread = input$pos_spread,
                         pos_scorediff = input$pos_score - input$def_score)
    })
    
    # special data to use for mdl_simp
    simp_dt <- reactive({data.frame(
        down_g = cut(new_dt()$down, breaks = c(0, 2.5, 3.5, 4.5), include.lowest = TRUE,
                             labels = c("1.5", "3", "4")),
        ydtogo_g = cut(new_dt()$ydstogo, breaks = c(0, 3, 12, 100), include.lowest = TRUE,
                               labels = c("1.5", "7.5", "15")),
        yds_g = cut(new_dt()$yardline_100, breaks = c(0, 5, 20, 35, 70, 100), include.lowest = TRUE,
                            labels = c("2.5", "12.5", "27.5", "50", "80")),
        time_g = cut(new_dt()$clock, breaks = c(0, 30, 60, 120, 180, 300), include.lowest = TRUE,
                             labels = c("15", "45", "90", "150", "240")),
        score_g = cut(new_dt()$pos_scorediff, breaks = c(-100, -13.5, -9.5, -6.5, -2.5, -0.5, 0.5, 2.5, 6.5, 9.5, 13.5, 100), include.lowest = TRUE,
                              labels = c("-15", "-10", "-7", "-3", "-1", "0", "1", "3", "7", "10", "15")),
        spread_g = cut(new_dt()$pos_spread, breaks = c(-50, -2.5, 2.5, 50), include.lowest = TRUE,
                               labels = c("-4", "0", "4"))
    )
    })
    
    # special data to use for nflfastR
    nfl_dt <- reactive({
        tibble::tibble(
            "receive_2h_ko" = 0,
            "home_team" = "SEA",
            "posteam" = "SEA",
            "score_differential" = input$pos_score - input$def_score,
            "half_seconds_remaining" = 0,
            "game_seconds_remaining" = as.numeric(format(input$time, "%M"))*60 + as.numeric(format(input$time, "%S")),
            "spread_line" = input$pos_spread,
            "down" = input$down,
            "ydstogo" = input$ydstogo,
            "yardline_100" = input$yardline_100,
            "posteam_timeouts_remaining" = input$pos_TO,
            "defteam_timeouts_remaining" = input$def_TO
        )
        
    })
    
    # Logistic model    
    log_pred <- reactive({
        predict(mdl_log, new_dt(), type="response")
    })
    output$log_model <- renderText({
        c(ifelse(log_pred()>0.5, "Win", "Lose"), as.character(round(log_pred(),4)))
    })
    
    # Bayesian model
    bayes_pred <- reactive({
        predict(mdl_bayes, new_dt(), type="response")
    })
    output$bayes_model <- renderText({
        c(ifelse(bayes_pred()>0.5, "Win", "Lose"), as.character(round(bayes_pred(),4)))
    })
    
    # Linear Score model
    lin_pred <- reactive({
        sign(predict(mdl_lin, new_dt()))
    })
    output$lin_model <- renderText({
        ifelse(lin_pred() > 0, "Win", "Lose")
    })
    
    # Simple Probability Model
    simp_pred <- reactive({
        predict(mdl_simp, simp_dt())
    })
    output$simp_model <- renderText({
        c(ifelse(simp_pred()>0.5, "Win", "Lose"), as.character(round(simp_pred(),4)))
    })
    
    # Linear Probability Model
    prob_pred <- reactive({
        predict(mdl_prob, new_dt())
    })
    output$prob_model <- renderText({
        c(ifelse(prob_pred()>0.5, "Win", "Lose"), as.character(round(prob_pred(),4)))
    })
    
    # nflfastR Model
    nfl_pred <- reactive({
        nflfastR::calculate_win_probability(nfl_dt())$vegas_wp
    })
    output$nfl_model <- renderText({
        c(ifelse(nfl_pred()>0.5, "Win", "Lose"), as.character(round(nfl_pred(),4)))
    })
})
