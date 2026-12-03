## ST 558 - Final API
## Kayla Nowak

#----------------------
# Model Set-up
#----------------------
library(tidyverse)
library(tidymodels)
library(tree)

#Load Pre-formatted Data 
load("mxmh.RData")


#Best-Overall Model
best_rec <-
  recipe(music_effects2 ~ ., data = mxmh) |>
  update_role(anxiety, depression, insomnia, ocd, new_role = "cohort") |>
  step_dummy(all_nominal_predictors()) |>
  step_normalize(age, hours_per_day)

best_mod <- decision_tree(tree_depth = 4,
                          cost_complexity = 0.0000000001 ) |>
  set_engine("rpart") |>
  set_mode("classification")

best_wfl <- workflow() |>
  add_recipe(best_rec) |>
  add_model(best_mod)

best_fit <- best_wfl |>
  fit(mxmh)


#----------------------
# API Portion
#----------------------
library(plumber)

#* @apiTitle ST 558 - Final Project
#* @apiDescription API for best model prediction and info

#* Echo back info on request
#* @get /info
function() {
  paste0("Kayla Nowak: https://kayla-nowak.github.io/ST558_Final/ST558_ModelBuilding.html")
}


#* Return the predicted outcome
#* @param age Predictor for age
#* @param hours_per_day Predictor for daily listening
#* @param fav_genre Predictor for favorite genre
#* @param while_working Predictor for listening while working
#* @param exploratory Predictor for exploratory listening habits
#* @param foreign_languages Predictor for foreign language listening habits
#* @param musician Predictor for musician status
#* @get /pred
function(age = 25,
         hours_per_day = 3, 
         fav_genre = "Rock",
         while_working = "Yes",
         exploratory = "Yes",
         foreign_languages = "Yes",
         musician = "No") {
  
  #create dataframe new record based on the query
  new_data <- data.frame(
    age = as.numeric(age),
    hours_per_day = as.numeric(hours_per_day),
    fav_genre = str_to_sentence(fav_genre),
    while_working = str_to_sentence(while_working),
    exploratory = str_to_sentence(exploratory),
    foreign_languages = str_to_sentence(foreign_languages),
    musician = str_to_sentence(musician),
    anxiety = NA, depression = NA, insomnia = NA, ocd = NA
  )
  
  #predict with model
  prob <- predict(best_fit, new_data, type="prob") |> round(2)
  pick <- predict(best_fit, new_data)
  
  #API return
  paste0("Prediction = ", pull(pick), ", with predicted probability of Improved = ", prob[2] )
  
}


#----------------------
# API Test Calls:
#----------------------

# http://127.0.0.1:40568/info

# http://127.0.0.1:40568/pred

# http://127.0.0.1:3319/pred?age=25&hours_per_day=12&fav_genre=Classical&while_working=Yes&exploratory=Yes&foreign_languages=Yes&musician=No

