##### NFL simplest WP app - Benjamin Menashe

library(shiny)
library(shinyTime)

# Define UI for application
shinyUI(fluidPage(

    # Application title
    titlePanel("NFL Win Probability App"),

    # Input information
    sidebarLayout(
        sidebarPanel(
            h5("This model works best for the last 5 minutes in the game."),
            h5("Please fill in the game situation:"),
            timeInput("time", "Time Left in Game", strptime("00:01:30", "%T")),
            numericInput("yardline_100", "Yardline (Distance from Endzone)",50),
            numericInput("down", "Down",1),
            numericInput("ydstogo", "Yards To Go for 1st Down",10),
            numericInput("pos_score", "Possesion Team Score",21),
            numericInput("def_score", "Defending Team Score",21),
            numericInput("pos_TO", "Possesion Team Timeouts",3),
            numericInput("def_TO", "Defending Team Timeouts",3),
            numericInput("pos_spread", "Possesion Team Spread",0.5),
            submitButton("Submit")
        ),

        # Show model outputs
        mainPanel(
            tabsetPanel(
                tabPanel("Predictions",
                         h1("The predicted outcome for the possesion team is:"),
                         h3("Logistic Model:"),
                         textOutput("log_model"),
                         
                         h3("Bayesian Logistic Model:"),
                         textOutput("bayes_model"),
                         
                         h3("Linear Score Model:"),
                         textOutput("lin_model"),
                         
                         h3("Simple Probability Model:"),
                         textOutput("simp_model"),
                         
                         h3("Linear Probability Model:"),
                         textOutput("prob_model"),
                         
                         h3("nflfastR Model:"),
                         textOutput("nfl_model")
                ),
                
                tabPanel("Instructions",
                         h5("Please fill in the game situation details and click 'Submit' to see the model predictions."),
                         strong("Time Left in Game:"), "the remaining time on the clock. The format is 00:[min]:[sec].", br(),
                         strong("Yardline:"), "the yardline measured as distance from the endzone.", br(),
                         strong("Down & Yards to Go:"), "the current down and yards needed for a 1st down.", br(),
                         strong("Possesion & Defending Team Score:"), "the respective current score for each team.", br(),
                         strong("Possesion & Defending Team Timeouts:"), "the respective number of timeouts left for each team.", br(),
                         strong("Possesion Team Spread:"), "the point spread relative to the possesion team coming into the game. If the possesion team was favored to win, the number should positive. If the possesion team was favored to lose, the number should be negative."),
                
                tabPanel("Info",
                         h2("App Description"),
                         "This app is designed to estimate the outcome of NFL games during the last 5 minutes. This app used all data from the last 5 minutes of each NFL game for 20 seasons (years 2000-2020) and computed different prediction models using various different methods. Each model predicts the outcome for the team in possesion, WIN or LOSE, and some models additionally provide a numerical probability or confidence estimate.", br(),
                         "The models used in this app will also be part of a calibration contest using the 2021 season as a benchmark. Each model's prediction for each play in the last 5 minutes of each game will be recorded and evaluated. The model which performs best will be declared the winner of the contest.", br(),
                         h2("Model Specifications"),
                         strong("Logistic Model"),
                         "This model used a logistic regression with a 2-level predictor variable, WIN/LOSE. This model allows up to 5-way interaction effects for the predicting variables.", br(),
                         strong("Bayesian Logistic Model"),
                         "This model used a logistic regression with a 2-level predictor variable, WIN/LOSE, with the coefficients starting from a t-distribution prior and updating with the training data. This model allows up to 65-way interaction effects for the predicting variables.", br(),
                         strong("Linear Score Model"),
                         "This model used a linear regression to predict the final score differential between the possession team and the defending team. The model predicts a WIN if the predicted score is positive, a LOSE otherwise. This model allows up to 5-way interaction effects for the predicting variables.", br(),
                         strong("Simple Probability Model"), 
                         "This model used a grouped the data, using break points for each variable, and a probability estimator to create conditional probability distributions for each histogram bin. A linear regression was fit on the grouped data. This model now groups the novel predicting data to use as factor variables and predicts a probability of winning. If this predicted probability exceeds 0.5, this model will predict a WIN.",  br(),
                         strong("Linear Probability Model"),
                         "This model used the conditional probability distributions from the Simple Probabilty Model and the respective linear model, but uses the actual numerical values of the predicting data instead of grouping them into categorical factors, in order to predict the probability of winning. If this predicted probability exceeds 0.5, this model will predict a WIN.", br(),
                         strong("nflfastR Model"),
                         "This model uses the 'calculate_win_probability' function from the nflfastR data package, using a vegas-weighted prediction.",
                         h2("Copyright Info"),
                         "All rights to this app and models belong to Benjamin Menashe, with the exception of the NFLfastR model which belongs to the nflfastR package developed by Sebastian Carl and Ben Baldwin. Permission is hereby granted, free of charge, to any person obtaining a copy of this app, to use it without restriction, including without limitation the rights to copy, modify, merge, publish, and/or distribute, subject to the following condition: The above copyright notice and this permission notice shall be included in all copies or substantial portions of its use.",
                         )
            )
        )
    )
))
