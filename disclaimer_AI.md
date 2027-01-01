*Concernant l'usage de l'IA dans le document `exploration.qmd` (fichier de 
brouillon), c'est le même que dans `report.qmd`. Je n'ai donc pas créé de partie 
spécifique dans ce document pour ce brouillon.*

--------------------------------------------------------------------------------

### Phase 1

#### Tools

Claude Sonnet 5.5 Moyen (gratuit)

#### What AI was used for

Pour donner les détails sur les données (façon dont elles ont été récoltées, 
institutions, etc.).

#### How the results were checked

En regardant, de façon rapide, les détails des fichiers Excel (qui contiennent 
des feuilles avec les informations sur les données).

#### Representative prompts

Exemple : "Peux-tu me fournir pour chacun des fichiers Excel une description 
détaillée des données ?"

--------------------------------------------------------------------------------

### Script 1

#### Tools

Claude Opus 5.5 Moyen (payant - abonnement Pro)

#### What AI was used for

L'IA a écrit la boucle pour convertir les fichiers Excel en CSV (à la suite du 
feedback).

#### How the results were checked

Grâce aux objets A à J (avec Z qui remplace F), j'ai ouvert dans RStudio les 
fichiers CSV pour m'assurer que leur contenu était inchangé.

#### Representative prompts

Exemple : "J'ai déjà le script pour ouvrir les bases de données (phase_2), 
j'aimerais que tu en crées un pour enregistrer au format CSV ces bases dans un 
sous-dossier du dossier 'data'"

--------------------------------------------------------------------------------

### Script 2

#### Tools

Claude Opus 5.5 Moyen (payant - abonnement Pro)

#### What AI was used for

L'IA m'a fourni de l'aide pour deux choses : la fonction `substr()` pour la 
création de l'indicatrice `DROM_COM` et la fonction `write_csv()` pour 
enregistrer les modifications des bases de données.

#### How the results were checked

J'ai vérifié visuellement l'indicatrice `DROM_COM` ainsi que les fichiers CSV 
créés via les objets K et L.

#### Representative prompts

Exemple : "Je veux créée une indicatrice pour les DROM, comment faire pour ne
sélectionner que ces communes ?"

--------------------------------------------------------------------------------

### Script 3

#### Tools

Claude Opus 5.5 Moyen (payant - abonnement Pro)

#### What AI was used for

L'IA a rédigé la boucle en totalité, pour écrire la source des variables de 
l'Observatoire des Territoires à partir des fichiers AST que j'ai créés pour la 
reproductibilité des données.

#### How the results were checked

J'ai vérifié pour une vingtaine de variables dans le tableau en comparant avec 
les feuilles 'Indic...' présentes dans les bases sous format Excel.

#### Representative prompts

Exemples : 

- "Puisque les fichiers AST contiennent les infos sur les bases de données, 
est-ce qu'il est possible d'automatiser de rendu des détails ?"

- "Dans ce cas, je préfère mettre la boucle dans un script R séparé pour créer 
directement une base contenant les détails de chaque variables"

--------------------------------------------------------------------------------

### Phase 2

#### Tools

Claude Opus 5.5 Moyen (payant - abonnement Pro)

#### What AI was used for

L'IA m'a permis de créer la variable `acces_soins` notamment grâce à 
`as.numeric` (la variable `Typologie communale de l'accessibilité aux soins de 
premier recours en France 2021` étant du texte, quand je récupérais le premier 
terme, il apparaissait dans `acces_soins` au format texte également).

Pour 'Appendix 1' : le chunk `typst` a été écrit par l'IA car la mise en page de 
l'annexe 1 n'était pas belle donc il a fallu diminuer la taille d'écriture ainsi 
qu'annuler la justification du texte. Pour cette annexe, l'IA a également été 
utilisée sur le paramètre `tbl-colwidths` qui a permis d'adapter la largeur des 
colonnes du tableau.

Face au problème de la variable des ménages dont la famille principale est 
monoparentale, c'est l'IA qui m'a conseillé d'utiliser les autres variables pour 
obtenir une approximation (cependant, la vérification sur le site de l'INSEE 
vient bien de moi).

Corrections orthographiques (pas de modifications, que ce soit ajout ou retrait 
d'informations par rapport à ce que j'avais écrit conformément aux consignes).

#### How the results were checked

Relecture du document HTML.

Pour l'annexe 1, la vérification s'est faite en observant le rendering `typst`.

#### Representative prompts

Exemples : 

- "Corrige mes fautes d'orthographes dans phase_2 SANS RIEN MODIFIER DE 
CE QUE J'AI ECRIS"

- "Le render typst donne un truc moche, regarde la capture d'écran" (capture 
d'écran de mon ordinateur importée dans le chat)

-------------------------------------------------------------------------------

### Rapport

#### Tools

Claude Opus 5.6 Moyen (payant - abonnement Pro)

#### What AI was used for

\

*Codage :*

Dans le tableau `resume_data`, codage de la colonne "Communes de la CNAM 
retrouvées" ainsi que `epci_cnam`. 

Par la suite, j'ai utilisé l'IA pour le script de la matrice des coefficients de 
corrélation (l'IA a réalisé la totalité de ce script). 

C'est aussi l'IA qui m'a fourni la partie `nb_na` car `count()` ne fonctionnait 
pas. 

C'est également l'IA qui m'a rappelé la fonction `unique()` pour le tableau des 
DROM.

Enfin, c'est aussi l'IA qui a codé `function(modele)` ainsi que le tableau 
des contrôles.

Pour le code inline suivant, l'IA m'a aussi renseigné : 
``{r} round(coef(...)["..."], 3)``

\

*Méthode :*

Je m'en suis servi pour le tableau des coefficients de corrélation : je voulais 
d'abord supprimer toutes les communes avec des `NA` grâce à `na.omit()` mais je 
me suis rendu compte que le tableau ainsi créé ne se basait que sur un petit 
nombre d'observations (notamment à cause des 1 129 observations manquantes de 
`QPV`) et n'était donc pas représentatif. J'ai donc demandé à l'IA comment faire 
pour ne retirer que les observations avec des `NA` (deux à deux). L'IA m'a ainsi 
fourni : `use = "pairwise.complete.obs"` qui m'a débloqué.

C'est l'IA qui m'a signalé que mes observations ne sont pas indépendantes dans 
le modèle du fait de variables d'EPCI (plusieurs communes dans un même EPCI) 
donc elle/il m'a fourni les fonctions `coeftest` et `coefci` pour pouvoir 
calculer les écarts-types estimés corrigés.

\

*Mise en page :*

C'est également l'IA qui m'a aidé pour la mise en page, notamment avec : 

- l'ensemble des blocs ```{=typst}``` ;

- `::: {#appendix-count} :::` ; 

- `#| label: tbl-...` et `#| tbl-cap: ...` ; 

- `#| label: fig-...` et `#| fig-cap: ...` ; 

- `{{{< pagebreak >}}}` ; 

- `{{< include disclaimer_AI.md >}}` ;

- `knitr::kable()` ; 

- la table des matières (`toc` et `toc-title`).

L'en-tête du document a également été codé par l'IA : 

`filters:`
  
  `- at: pre-quarto`
  
  `path: _extensions/andrewheiss/wordcount/wordcount.lua`

`number-sections: true`

`execute:`
  
  `echo: false`

L'IA a aussi été utilisée pour la correction de l'orthographe.

#### How the results were checked

Pour la partie `nb_na`, j'ai compté pour `pauvrete` et pour `precarite_energie`, 
le nombre de `NA` dans la base de données (visuellement).

#### Representative prompts

Exemples : 

- "Il faut que je fasse une colonne avec le nombre d'observations que 
l'on retrouve par rapport à la base initiale. Aide-moi" ;

- "Comment faire pour ne retirer les NA qu'au cas par cas pour chaque 
coefficient de corrélation calculé comme sur SAS ou Stata ?" ;

- "Je fais comment pour que le tableau des coefs de corrélations apparaisse 
aussi dans le redering ?" ; 

- "On peut créer un tableau dans le corps du rapport avec le coefficient et les 
étoiles des variables d'accès pour les contrôles que j'avais énoncé (mettre 
chômage au lieu de pauvreté, mettre la part d'agriculteurs en enfin, pour DROM 
valant 0) ?".

-------------------------------------------------------------------------------

### Slides

#### Tools

Claude Opus 5.5 Moyen (payant - abonnement Pro)

#### What AI was used for

Pour la mise en page : 

- `embed-resources: true` ;

- `slide-number: true` ; 

- `{style="font-size: 0.7em;"}` ; 

- `{margin-top: -2.5em;"}` ; 

- `options(knitr.kable.NA = "")`.

Pour les graphiques (diapo 4) : 

- fonction `factor(..., levels = )` ; 

- `geom_vline(xintercept = 25, linetype = "dashed")`

- mise en page (`{layout-ncol=2}`, `fig-width`, `fig-height`, `base_size = 16`).

Pour le code : ``{r} length(coef(model)) - 1``.

#### How the results were checked

Puisque c'est principalement de la mise en page, il n'y a pas eu de vérification
à proprement parler.

#### Representative prompts

Exemples : 

- "Les colonnes de mon graphique ne sont pas dans le bon ordre même avec order_by, comment faire ?"

- "Comment mettre des espaces vides dans mon tableau au lieu des NA ?"

