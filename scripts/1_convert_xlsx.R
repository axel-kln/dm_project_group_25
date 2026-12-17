library(here)
library(readxl)
library(readr)

dir.create(here("data", "derived"), showWarnings = FALSE)

fichiers <- c("data-1", "data-2", "data-3", "data-4", "data-5",
              "data-6", "data-7", "data-8", "data-9", "data_EPCI")

for (f in fichiers) {
  x <- read_xlsx(here("data", "raw", paste0(f, ".xlsx")), skip = 3, guess_max = 40000,
                 na = c("N/A - division par 0", "N/A - résultat non disponible"))
  names(x) <- gsub("_x000d_\\s*", " ", names(x))
  write_csv(x, here("data", "derived", paste0(f, ".csv")))
}

table_communes <- read_xlsx(here("data", "raw", "table-appartenance-geo-communes-2026.xlsx"), skip = 5)
write_csv(table_communes, here("data", "derived", "table-appartenance-geo-communes-2026.csv"))
rm(x, f, fichiers, table_communes)

