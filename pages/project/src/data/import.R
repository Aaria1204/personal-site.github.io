################################################################
# Script Name: import.R
# Author: Aaria Chandwani
# GitHub: aaria1204
# Date Created: 2026-12-05
#
# Purpose: This script converts the original Zillow CSV downloads
# into .Rds files saved in pages/project/data/.
#
################################################################

################################################################
# Note: When sourcing script files, if you do not want objects
# available in this script, use the source() function along with
# the local = TRUE argument. By default, source() will make
# objects available in the current environment.

################################################################################
# Load necessary libraries/source any functions
library(tidyverse)
library(here)

################################################################################
# File paths
csv_dir <- here("pages", "project", "RawData")   # original Zillow downloads
raw_dir <- here("pages", "project", "data")      # raw .Rds output

################################################################################
# Files to convert (output name = pattern at start of Zillow file name)
files <- c(
  zori_zip            = "^Zip_zori",
  zori_county         = "^County_zori",
  new_listings_metro  = "^Metro_new_listings",
  renter_income_metro = "^Metro_new_renter_income",
  zordi_metro         = "^Metro_zordi"
)

################################################################################
# Read each CSV and save as .Rds
iwalk(files, function(pattern, name) {
  file <- list.files(csv_dir, pattern = pattern, full.names = TRUE)[1]
  read_csv(file, show_col_types = FALSE) %>%
    saveRDS(file.path(raw_dir, paste0(name, ".Rds")))
  message("Saved ", name, ".Rds")
})

################################################################################
# End of script
