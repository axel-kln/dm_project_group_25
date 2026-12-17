library(here)
library(vroom)
library(readr)
library(dplyr)

table_communes <- vroom(here("data", "derived", "table-appartenance-geo-communes-2026.csv"), 
                        col_types = cols(.default = col_character()))

taux_c2s <- vroom(here("data", "raw", "beneficiaires_CNAM_01-01-2023_Iris_csv", "data_CNAM2023_COM.csv"))

revenus_communes <- vroom(here("data", "raw", "revenu-des-francais-a-la-commune-1765372688826.csv"))

type_COM <- vroom(here("data", "raw", "type_com.csv"), skip = 2, col_types = cols(
  Code = col_character(),
  Libellé = col_character(),
  `Typologie diversité des ruralités (Commune)` = col_double(),
  `Grille communale de densité en 7 niveaux` = col_double(),
  .delim = ";"
))
type_EPCI <- vroom(here("data", "raw", "type_epci.csv"), skip = 2, col_types = cols(
  Code = col_character(),
  Libellé = col_character(),
  `Typologie diversité des ruralités (EPCI)` = col_double(),
  `Grille intercommunale de densité en 3 niveaux` = col_character(),
  .delim = ";"
))

data_1 <- vroom(here("data", "derived", "data-1.csv"), col_types = cols(Code = col_character()), guess_max = 40000)
data_2 <- vroom(here("data", "derived", "data-2.csv"), col_types = cols(Code = col_character()), guess_max = 40000)
data_3 <- vroom(here("data", "derived", "data-3.csv"), col_types = cols(Code = col_character()), guess_max = 40000)
data_4 <- vroom(here("data", "derived", "data-4.csv"), col_types = cols(Code = col_character()), guess_max = 40000)
data_5 <- vroom(here("data", "derived", "data-5.csv"), col_types = cols(Code = col_character()), guess_max = 40000)
data_6 <- vroom(here("data", "derived", "data-6.csv"), col_types = cols(Code = col_character()), guess_max = 40000)
data_7 <- vroom(here("data", "derived", "data-7.csv"), col_types = cols(Code = col_character()), guess_max = 40000)
data_8 <- vroom(here("data", "derived", "data-8.csv"), col_types = cols(Code = col_character()), guess_max = 40000)
data_9 <- vroom(here("data", "derived", "data-9.csv"), col_types = cols(Code = col_character()), guess_max = 40000)
data_EPCI <- vroom(here("data", "derived", "data_EPCI.csv"), col_types = cols(Code = col_character()), guess_max = 40000)

data_COM <- data_1 |> 
  inner_join(select(data_2, -Libellé), by = join_by(Code)) |> 
  inner_join(select(data_3, -Libellé), by = join_by(Code)) |> 
  inner_join(select(data_4, -Libellé), by = join_by(Code)) |> 
  inner_join(select(data_5, -Libellé), by = join_by(Code)) |> 
  inner_join(select(data_6, -Libellé), by = join_by(Code)) |> 
  inner_join(select(data_7, -Libellé), by = join_by(Code)) |> 
  inner_join(select(data_8, -Libellé), by = join_by(Code)) |> 
  inner_join(select(data_9, -Libellé), by = join_by(Code))

data_COM <- data_COM |> 
  rename(CODGEO = Code) |> 
  rename(LIBGEO = Libellé)
data_EPCI <- data_EPCI |> 
  rename(CODEPCI = Code) |> 
  rename(LIBEPCI = Libellé)
table_communes <- table_communes |> 
  rename(CODEPCI = EPCI)
revenus_communes <- revenus_communes |> 
  rename(`[DISP] Indice de Gini` = `[DISP] Iice de Gini`) |> 
  rename(`[DEC] Indice de Gini` = `[DEC] Iice de Gini`) |> 
  rename(`[DISP] dont part des indemnités de chômage (%)` = `[DISP] dont part des iemnités de chômage (%)`) |> 
  rename(`[DEC] dont part des indemnités de chômage (%)` = `[DEC] dont part des iemnités de chômage (%)`) |> 
  select(-`Nom géographique GMS`) |> 
  rename(CODGEO = `Code géographique`)
type_COM <- type_COM |> 
  rename(CODGEO = Code) |> 
  rename(LIBGEO = Libellé)
type_EPCI <- type_EPCI |> 
  rename(CODEPCI = Code) |> 
  rename(LIBEPCI = Libellé)

data <- taux_c2s |> 
  left_join(revenus_communes, by = join_by(CODGEO)) |>
  select(-c(NOTE, `Libellé géographique`)) |> 
  inner_join(data_COM, by = join_by(CODGEO)) |> 
  relocate(LIBGEO, .after = CODGEO) |> 
  inner_join(select(type_COM, -LIBGEO), by = join_by(CODGEO)) |> 
  inner_join(select(table_communes, CODGEO, CODEPCI), by = join_by(CODGEO)) |> 
  inner_join(data_EPCI, by = join_by(CODEPCI), suffix = c("_COM", "_EPCI")) |> 
  inner_join(select(type_EPCI, -LIBEPCI), by = join_by(CODEPCI))

data <- data |> 
  mutate(P_C2SNP = (C_C2SNP/C)*100) |> 
  mutate(P_C2SP = (C_C2SP/C)*100) |> 
  relocate(P_C2SNP, .after = C_C2SNP) |> 
  relocate(P_C2SP, .after = C_C2SP)

data <- data |> 
  mutate(rural_EPCI = if_else(`Grille intercommunale de densité en 3 niveaux` == "3- Rural - Rural", 1, 0))

data <- data |> 
  mutate(DROM_COM = if_else(substr(CODGEO, 1, 2) == "97", 1, 0)) |> 
  relocate(DROM_COM, .before = CODEPCI)

write_csv(data, here("data", "derived", "communes_c2s.csv"))


communes_perdues <- taux_c2s |> 
  anti_join(data, by = join_by(CODGEO)) |> 
  select(CODGEO)|> 
  mutate(arrondissement = substr(CODGEO, 1, 3) %in% c("751", "132") | substr(CODGEO, 1, 4) == "6938")

write_csv(communes_perdues, here("data", "derived", "communes_perdues.csv"))

rm(data_1, data_2, data_3, data_4, data_5, data_6, data_7, data_8, data_9, data_COM, data_EPCI,
   revenus_communes, table_communes, taux_c2s, type_COM, type_EPCI)

