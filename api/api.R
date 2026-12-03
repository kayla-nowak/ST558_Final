## ST 558 - Final API
## Kayla Nowak

#----------------------
# Model Set-up
#----------------------
library(tidyverse)
library(tidymodels)
library(tree)

#Load Pre-formatted Data 
#load("data/mxmh.RData") 
load("mxmh.RData")


#Best-Overall Model
rf_rec <-
  recipe(music_effects2 ~ ., data = mxmh) |>
  update_role(anxiety, depression, insomnia, ocd, new_role = "cohort") |>
  step_dummy(all_nominal_predictors()) |>
  step_normalize(age, hours_per_day)

rf_mod <- rand_forest(mtry=1) |>
  set_engine("ranger") |>
  set_mode("classification")

rf_wfl <- workflow() |>
  add_recipe(rf_rec) |>
  add_model(rf_mod)

rf_fit <- rf_wfl |>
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
    list("Kayla Nowak: https://kayla-nowak.github.io/ST558_Final/ST558_ModelBuilding.html")
}


#* Return the predicted outcome
#* @param age Predictor for age
#* @param hours_per_day Predictor for daily listening
#* @param while_working Predictor for listening while working
#* @param exploratory Predictor for exploratory listening habits
#* @param foreign_languages Predictor for foreign language listening habits
#* @param musician Predictor for musician status
#* @post /pred
function(age = 25,
         hours_per_day = 3, 
         while_working = "Yes",
         exploratory = "Yes",
         foreign_languages = "Yes",
         musician = "No") {
  
  new_data <- data.frame(
    age = as.numeric(age),
    hours_per_day = as.numeric(hours_per_day),
    while_working = str_to_sentence(while_working),
    exploratory = str_to_sentence(exploratory),
    foreign_languages = str_to_sentence(foreign_languages),
    musician = str_to_sentence(musician)
  )
 
  list(length(new_data))

}

# Programmatically alter your API
#* @plumber
function(pr) {
    pr %>%
        # Overwrite the default serializer to return unboxed JSON
        pr_set_serializer(serializer_unboxed_json())
}
