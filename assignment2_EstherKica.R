#### MINING DATA FROM DATABASES AND OTHER SOURCES ####
#ESTHER KICA
#B27293
#M24B38/010
#1. CONNECTING R TO A DATABASE MANAGEMENT SYSTEM:

#calling out the neccassary libraries
library(DBI)
library(dbplyr)
library(duckdb)
library(readxl)
library(tidyverse)

#setting my working directory
setwd("C:/Users/USER/OneDrive/Documents/Big_data")

# Create Assignment2 directory (if it doesn’t exist)
if(!dir.exists("assignment2")) dir.create("assignment2")

#2. CONNECT TO AN IN-DIRECTORY DUCKDB SERVER
con <- dbConnect(duckdb::duckdb(), dbdir = "C:/Users/USER/OneDrive/Documents/Big_data/assignment2/assignment2.duckdb")

#3. IMPORT 10 DATASETS 
#verifying the files are in the folder
list.files("assignment2")

# Assuming your files are named dataset1.csv, dataset2.csv, ..., dataset10.csv which they are

# List all CSVs in Assignment2 folder
files <- list.files("Assignment2", pattern = "*.csv", full.names = TRUE)

for (i in seq_along(files)) {
  file <- files[i]
  table_name <- paste0("dataset", i)   # dataset1 ... dataset10
  
  message("Importing: ", basename(file), " as table: ", table_name)
  
  # Try DuckDB's CSV reader first
  tryCatch(
    {
      duckdb_read_csv(
        con,
        files = file,
        name = table_name,
        header = TRUE,
        sep = ","
      )
    },
    error = function(e) {
      message("  ⚠️ DuckDB failed on ", basename(file), " — falling back to readr::read_csv()")
      
      # Use readr to load and then push into DuckDB
      df <- read_csv(file, show_col_types = FALSE)
      dbWriteTable(con, table_name, df, overwrite = TRUE)
    }
  )
}

# i tried this method but it kept on eliminating the last dataset because it had foreign symbols that were not accounted for as csv
#for (i in 1:11) {
# duckdb_read_csv(
#   con,
#  files = paste0("assignment2/dataset", i, ".csv"),
# name = paste0("dataset", i),
#header = TRUE,
#sep = ",",
#quote = "",              # treat quotes as normal characters
#ignore_errors = TRUE     # skip bad rows
#)
#}

#4. VERIFY ALL DATASETS ARE IN "Assignment2"
dbListTables(con)

#5. MINE DATA FOR MISSING VALUES
missing_summary <- list()
for (i in 1:10) {
  tbl_name <- paste0("dataset", i)
  df <- dbReadTable(con, tbl_name)
  missing_summary[[tbl_name]] <- colSums(is.na(df))
}
missing_summary

#6. GENERATE DESCRIPTIVE STATISTICS FOR ONE VARIABLE FROM EACH DATASET
desc_stats <- list()
for (i in 1:10) {
  tbl_name <- paste0("dataset", i)
  df <- dbReadTable(con, tbl_name)
  
  # Pick the first numeric variable
  num_var <- df |> select(where(is.numeric)) |> colnames() |> head(1)
  
  if (length(num_var) > 0) {
    desc_stats[[tbl_name]] <- summary(df[[num_var]])
  } else {
    desc_stats[[tbl_name]] <- "No numeric variable found"
  }
}
desc_stats

#7. CLOSE CONNECTION
dbDisconnect(con, shutdown = TRUE)


