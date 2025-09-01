library(rvest)
library(tidyselect)
library(xml2)
library(tidyverse)
library(purrr)
library(readr)




################################################################################

extract_rating <- function(rating_text) {
  as.integer(sub(".*?(\\d) out of 5.*", "\\1", rating_text))
}

all_reviews <- tibble()

for (i in 1:5){
  url <- paste0("https://www.trustpilot.com/review/ubereats.com?page=", i)
  page <- read_html(url)
  
  


timedates <- page %>%
  html_nodes("time") %>%
  html_attr("datetime") %>%
  as_datetime() 

ratings <- page %>%
  html_nodes("img.CDS_StarRating_starRating__614d2e") %>%
  html_attr("alt") %>%
  # This is removing some random ratings that overlapped with what we want.
  .[grepl("Rated", .)] %>%
  # This is the helper function from above.
  extract_rating()

reviews <- tibble(
  time_date = timedates, 
  rating = ratings
)

all_reviews <- bind_rows(all_reviews, reviews)
}

all_reviews

