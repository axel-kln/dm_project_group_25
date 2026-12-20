library(here)
library(jsonlite)
library(dplyr)
library(readr)

fichiers <- c("data_1", "data_2", "data_3", "data_4", "data_5",
              "data_6", "data_7", "data_8", "data_9", "data_EPCI",
              "type_COM", "type_EPCI")

indicateurs <- tibble()

for (f in fichiers) {
  catalogue <- fromJSON(unz(here("data", "reproducibility", paste0(f, ".ast")), "catalog.json"))
  indicateurs <- bind_rows(indicateurs,
                           catalogue$state1$indics_a |> 
                             mutate(file = f) |> 
                             select(file, any_of(c("lib_indicateur", "f1lib", "source", "serie"))))
}

indicateurs <- indicateurs |> 
  select(file, lib_indicateur, f1lib, source, serie)

write_csv(indicateurs, here("data", "derived", "indicateurs.csv"))

rm(fichiers, f, catalogue, indicateurs)