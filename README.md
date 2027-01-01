Le sous-dossier ".\data\derived" (contenant les données nettoyées) est fourni 
dans le repository mais sinon, il est possible de le recréer en lançant les 
scripts 1 à 3 dans l'ordre (dossier .\scripts). Le dossier `.\scripts` contient 
les trois scripts à lancer pour transformer et nettoyer les bases de données de 
XLSX à CSV (script 1), pour reconstruire la base de données de travail (nommée 
`communes_c2s.csv` dans le répertoire et `data` dans le code) ainsi que la base 
des communes perdues (script 2), et pour construire la table des indicateurs 
contenant la source, l'année et d'autres informations sur les variables 
importées depuis l'Observatoire des Territoires (script 3). 

Concernant la reproductibilité de l'export des données de l'Observatoire des 
Territoires, elle est désormais possible grâce aux fichiers AST dans le 
sous-dossier `.\data\reproducibility`. Les détails sur la façon de reproduire 
l'export sont fournis dans le document de la Phase 2.

Le dossier `_extensions` contient l'extension nécessaire pour compter 
automatiquement le nombre de mots dans le rapport.

`phase_1.docx` : élément final de la phase 1 du projet.

`phase_2.qmd` : document Quarto contenant le rendu de la phase 2 ainsi que les 
modifications réalisées à la suite du feedback.

`exploration.qmd` : il s'agit d'un document de brouillon préalable à l'écriture 
du rapport et des slides.

`report.qmd` : rapport final du projet.

`slides.qmd` : slides pour la soutenance orale.

`disclaimer_AI.md` : il s'agit de la déclaration sur l'usage de l'IA (uniquement 
utilisée pour le code et la correction de la langue) tout au long du projet.

Liste des packages utilisés : 
- `here`
- `vroom`
- `readr`
- `readxl`
- `dplyr`
- `tidyr`
- `ggplot2`
- `jsonlite`
- `car`
- `lmtest`
- `sandwich`