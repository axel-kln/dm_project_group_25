library(here)
library(vroom)
library(readr)
library(dplyr)

table_communes <- vroom(here("data", "derived", "table-appartenance-geo-communes-2026.csv"), 
                        col_types = cols(.default = col_character()))

taux_c2s <- vroom(here("data", "raw", "beneficiaires_CNAM_01-01-2023_Iris_csv", "data_CNAM2023_COM.csv"))

revenus_communes <- vroom(here("data", "raw", "revenu-des-francais-a-la-commune-1765372688826.csv")) |> 
  select(-`[DEC] Rapport interdécile D9/D1`)

type_COM <- vroom(here("data", "raw", "type_com.csv"), skip = 2, col_types = cols(
  Code = col_character(),
  Libellé = col_character(),
  `Typologie diversité des ruralités (Commune)` = col_double(),
  `Grille communale de densité en 7 niveaux` = col_double()
))
type_EPCI <- vroom(here("data", "raw", "type_epci.csv"), skip = 2, col_types = cols(
  Code = col_character(),
  Libellé = col_character(),
  `Typologie diversité des ruralités (EPCI)` = col_double(),
  `Grille intercommunale de densité en 3 niveaux` = col_character()
))

data_1 <- vroom(here("data", "derived", "data-1.csv"))
data_2 <- vroom(here("data", "derived", "data-2.csv"))
data_3 <- vroom(here("data", "derived", "data-3.csv"))
data_4 <- vroom(here("data", "derived", "data-4.csv"))
data_5 <- vroom(here("data", "derived", "data-5.csv"))
data_6 <- vroom(here("data", "derived", "data-6.csv"))
data_7 <- vroom(here("data", "derived", "data-7.csv"))
data_8 <- vroom(here("data", "derived", "data-8.csv"))
data_9 <- vroom(here("data", "derived", "data-9.csv"))
data_EPCI <- vroom(here("data", "derived", "data_EPCI.csv"), col_types = cols(Code = col_character()))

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
  mutate(rural_EPCI = if_else(`Grille intercommunale de densité en 3 niveaux` == "3- Rural", 1, 0))

data <- data |> 
  mutate(DROM_COM = if_else(substr(CODGEO, 1, 2) == "97", 1, 0)) |> 
  relocate(DROM_COM, .before = CODEPCI)

data <- data |> 
  mutate(P_0_24ans = ((C_17 + C_1824)/C)*100) |> 
  relocate(P_0_24ans, .after = C) |> 
  mutate(P_25_59ans = ((C_2549 + C_5059)/C)*100) |> 
  relocate(P_25_59ans, .after = P_0_24ans) |>
  mutate(P_60_etplus = ((C_6074 + C_75)/C)*100) |> 
  relocate(P_60_etplus, .after = P_25_59ans)

data <- data |> 
  mutate(risque = if_else(
    `Communes soumises à un aléa ou un risque naturel ou technologique 2026 Nucléaire_COM` == 1 |
      `Communes soumises à un aléa ou un risque naturel ou technologique 2026 Risque industriel_COM` == 1 | 
      `Communes soumises à un aléa ou un risque naturel ou technologique 2026 Émission en surface de gaz de mine` == 1 |
      `Communes soumises à un aléa ou un risque naturel ou technologique 2026 Radon_COM` == 1 | 
      `Communes soumises à un aléa ou un risque naturel ou technologique 2026 Phénomène atmosphérique_COM` == 1 | 
      `Communes soumises à un aléa ou un risque naturel ou technologique 2026 Pollution des eaux_COM` == 1 | 
      `Communes soumises à un aléa ou un risque naturel ou technologique 2026 Feu de forêt_COM` == 1,
    1, 0)) |> 
  relocate(risque, .after = `Nombre d'Arrêtés de Catastrophes Naturelles publiés au J.O. Total_COM`)

data <- data |> 
  mutate(acces_soins = as.numeric(substr(`Typologie communale de l'accessibilité aux soins de premier recours en France 2021`, 1, 1))) |> 
  mutate(acces_eleve = if_else(acces_soins %in% c(6, 7), 1, 0),
         acces_moyen = if_else(acces_soins %in% c(4, 5), 1, 0),
         acces_faible = if_else(acces_soins %in% c(1, 2, 3), 1, 0)) |> 
  relocate(acces_faible, .after = `Typologie communale de l'accessibilité aux soins de premier recours en France 2021`) |> 
  relocate(acces_moyen, .after = acces_faible) |> 
  relocate(acces_eleve, .after = acces_moyen) |> 
  select(!acces_soins)

data <- data |> 
  mutate(structures_sante = ((`Nombre de commerces, services et équipements 2025 Centre de santé_EPCI` + 
                                `Nombre de commerces, services et équipements 2025 Maison de santé pluridisciplinaire_EPCI` +
                                `Nombre de commerces, services et équipements 2025 Médecin généraliste_EPCI` +
                                `Nombre de commerces, services et équipements 2025 Chirurgien dentiste_EPCI` +
                                `Nombre de commerces, services et équipements 2025 Infirmier_EPCI` +
                                `Nombre de commerces, services et équipements 2025 Pharmacie_EPCI`) /
                               `Population au dernier recensement 2023_EPCI`) * 10000) |> 
  relocate(structures_sante, .after = `Nombre de France services 2026_EPCI`)

data <- data |> 
  mutate(mono_et_autres = 100 - 
           `Part des ménages d'une seule personne 2023_COM` - 
           `Part des ménages dont la famille principale est formée d'un couple sans enfant 2023_COM` - 
           `Part des ménages dont la famille principale est formée d'un couple avec enfant(s) 2023_COM`) |> 
  relocate(mono_et_autres, .after = `Part des ménages dont la famille principale est une famille monoparentale 2023_COM`)

write_csv(data, here("data", "derived", "communes_c2s.csv"))
# enregistrement dans le DOSSIER 'data' du fichier 'communes_c2s' qui correpond au FICHIER 'data' dans ma 'phase_2'


communes_perdues <- taux_c2s |> 
  anti_join(data, by = join_by(CODGEO)) |> 
  select(CODGEO) |> 
  mutate(arrondissement = substr(CODGEO, 1, 3) %in% c("751", "132", "693"))

write_csv(communes_perdues, here("data", "derived", "communes_perdues.csv"))

K <- vroom(here("data", "derived", "communes_perdues.csv"))
L <- vroom(here("data", "derived", "communes_c2s.csv"))

rm(data_1, data_2, data_3, data_4, data_5, data_6, data_7, data_8, data_9, data_COM, data_EPCI,
   revenus_communes, table_communes, taux_c2s, type_COM, type_EPCI, communes_perdues, K, L)

