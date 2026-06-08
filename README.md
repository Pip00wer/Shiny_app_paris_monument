# Monuments de Paris — Application Shiny

Application web interactive développée en **R Shiny** pour explorer le patrimoine historique de Paris et de la petite couronne, calculer des itinéraires entre monuments et découvrir les services à proximité (restaurants, stations Vélib').

Projet universitaire — Louis Daviet.

## Fonctionnalités

### Itinéraire
- Sélection d'un monument de départ et d'arrivée
- Calcul de trajet **piéton** ou **vélo** (OSRM)
- Visualisation sur carte Leaflet avec buffer configurable (10 à 500 m)
- Liste des monuments croisés le long du parcours
- En mode vélo : stations Vélib' les plus proches du départ (données temps réel)

### Exploration
- Choix d'un monument comme point central
- Recherche de restaurants dans un périmètre (50 à 500 m)
- Filtres par type d'établissement et cuisine (données OpenStreetMap)
- Clic sur un restaurant → affichage de l'itinéraire piéton depuis le monument

### Guide utilisateur
- Documentation intégrée, sources de données et stack technique

## Stack technique

| Domaine | Packages / outils |
|---------|-------------------|
| Interface | `shiny`, `shinycssloaders`, `DT` |
| Géospatial | `sf`, `leaflet`, `osrm` |
| Données | `dplyr`, `tidyverse`, `httr`, `jsonlite` |
| Préparation | `quarto`, `janitor`, `rvest` |
| Style | CSS custom (`www/style.css`), Font Awesome |

## Sources de données

| Jeu | Source |
|-----|--------|
| Monuments nationaux | [data.gouv.fr](https://www.data.gouv.fr) — Ministère de la Culture |
| Immeubles protégés (MH) | API OpenData Culture — Île-de-France |
| Fréquentation | `data/raw/frequentation-des-monuments-nationaux.csv` |
| Coordonnées GPS | `data/raw/liste-coordonnees-gps-des-monuments.csv` |
| Restaurants | OpenStreetMap via OpenDataSoft |
| Vélib' | API OpenData Vélib Métropole (temps réel) |
| Fonds de carte | Fichiers géographiques `data/geo/` |

## Structure

```
projet_shiny_daviet_louis/
├── app.R                  # Application Shiny (UI + server)
├── function.R             # Fonctions métier et chargement des données
├── monument.qmd           # Notebook Quarto — préparation des données
├── monument.html          # Export HTML du notebook
├── www/
│   └── style.css          # Styles de l'application
├── data/
│   ├── raw/               # Données brutes (CSV)
│   ├── stg/               # Données intermédiaires (.RDS) — générées par monument.qmd
│   └── geo/               # Fonds de carte (.RDS)
└── README.md
```

## Installation

**Prérequis :** R ≥ 4.2, [Quarto](https://quarto.org/) (pour la préparation des données)

```r
install.packages(c(
  "shiny", "shinycssloaders", "leaflet", "sf", "tidyverse",
  "httr", "jsonlite", "osrm", "DT", "janitor", "rvest", "xml2"
))
```

## Lancement

### 1. Préparer les données

Exécuter le notebook Quarto pour générer les fichiers `.RDS` dans `data/stg/` et `data/geo/` :

```bash
quarto render monument.qmd
```

Ou ouvrir `monument.qmd` dans RStudio et exécuter les cellules.

### 2. Lancer l'application

```r
shiny::runApp("app.R")
```

Ou depuis RStudio : ouvrir `app.R` → **Run App**.

L'application est accessible sur [http://127.0.0.1:3838](http://127.0.0.1:3838).

## Déploiement

L'application peut être déployée sur [shinyapps.io](https://www.shinyapps.io/) ou [Posit Connect](https://posit.co/products/enterprise/connect/).  
S'assurer que les fichiers `.RDS` de `data/stg/` et `data/geo/` sont inclus dans le déploiement.

Lien vers l'application : https://pip00wer.shinyapps.io/appshiny/
## Auteur

Louis Daviet
