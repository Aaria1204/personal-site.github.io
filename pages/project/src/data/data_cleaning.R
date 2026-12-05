################################################################################
# Script Name: data_cleaning.R
# Author: Aaria Chandwani
# GitHub: aaria1204
# Date Created: 2026-12-05
#
# Purpose: This script filters the raw Zillow data to New York City and
# comparison regions from January 2021 onward, reshapes the monthly columns
# into rows, and saves cleaned .Rds files.
#
################################################################################
# Load necessary libraries/source any functions
library(dplyr)
library(tidyr)
library(here)

################################################################################
# read raw data with {here} for path management
zori_county         <- readRDS(here("pages", "project", "data", "zori_county.Rds"))
zori_zip            <- readRDS(here("pages", "project", "data", "zori_zip.Rds"))
new_listings_metro  <- readRDS(here("pages", "project", "data", "new_listings_metro.Rds"))
renter_income_metro <- readRDS(here("pages", "project", "data", "renter_income_metro.Rds"))
zordi_metro         <- readRDS(here("pages", "project", "data", "zordi_metro.Rds"))

################################################################################
# helper: reshape month columns into rows and keep 2021 onward

reshape_zillow <- function(data) {
  data |>
    pivot_longer(matches("^\\d{4}-"), names_to = "date", values_to = "value") |>
    mutate(date = as.Date(date)) |>
    filter(date >= as.Date("2021-01-01"), !is.na(value))
}

################################################################################
# regions to keep

nyc_counties <- c("New York County", "Kings County", "Queens County",
                  "Bronx County", "Richmond County")

metros <- c("New York, NY", "Boston, MA", "Chicago, IL",
            "Philadelphia, PA", "Los Angeles, CA", "United States")

################################################################################
# clean data

# county rents: NYC boroughs, nearby suburbs, comparison cities
zori_county_cleaned <-
  zori_county |>
  filter(
    (State == "NY" & RegionName %in% c(nyc_counties, "Nassau County", "Westchester County")) |
      (State == "MA" & RegionName == "Suffolk County") |
      (State == "IL" & RegionName == "Cook County") |
      (State == "PA" & RegionName == "Philadelphia County") |
      (State == "CA" & RegionName == "Los Angeles County")
  ) |>
  reshape_zillow()

# zip rents: NYC only
zori_zip_cleaned <-
  zori_zip |>
  filter(State == "NY", CountyName %in% nyc_counties) |>
  reshape_zillow()

# metro files: NYC and comparison metros
new_listings_metro_cleaned  <- new_listings_metro  |> filter(RegionName %in% metros) |> reshape_zillow()
renter_income_metro_cleaned <- renter_income_metro |> filter(RegionName %in% metros) |> reshape_zillow()
zordi_metro_cleaned         <- zordi_metro         |> filter(RegionName %in% metros) |> reshape_zillow()

################################################################################
# save cleaned data as .Rds file with {here} for path management

saveRDS(zori_county_cleaned,
        here("pages", "project", "data", "cleaned", "zori_county_cleaned.Rds"))
saveRDS(zori_zip_cleaned,
        here("pages", "project", "data", "cleaned", "zori_zip_cleaned.Rds"))
saveRDS(new_listings_metro_cleaned,
        here("pages", "project", "data", "cleaned", "new_listings_metro_cleaned.Rds"))
saveRDS(renter_income_metro_cleaned,
        here("pages", "project", "data", "cleaned", "renter_income_metro_cleaned.Rds"))
saveRDS(zordi_metro_cleaned,
        here("pages", "project", "data", "cleaned", "zordi_metro_cleaned.Rds"))

################################################################################
# End of script
