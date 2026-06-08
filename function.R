library(shiny)
library(shinycssloaders)
library(leaflet)
library(sf)
library(tidyverse)
library(httr)
library(jsonlite)
library(osrm)
library(DT)

df <- readRDS("data/stg/monument.RDS")
bpe_finale_avec_geo <- readRDS("data/stg/bpe_finale_avec_geo.RDS")
bpe_finale <- readRDS("data/stg/bpe_finale.RDS")
restau <- readRDS("data/stg/restau.RDS")
map_com <- readRDS("data/stg/map_com4.RDS")
map_dep <- readRDS("data/geo/map_dep.RDS")
map_ept <- readRDS("data/geo/map_ept.RDS")

# Icône personnalisée pour les monuments
monument_icon <- makeIcon(
  iconUrl = "https://cdn-icons-png.flaticon.com/512/684/684908.png",
  # icône monument
  iconWidth = 24,
  iconHeight = 24
)
# Icône pour les Vélib' (ou juste un cercle coloré)
velib_icon <- makeIcon(
  iconUrl = "https://cdn-icons-png.flaticon.com/512/684/684908.png",
  # ou une icône vélo
  iconWidth = 12,
  iconHeight = 12
)


carte1 <- function(data, iti, buffer, mode = "foot") {
  m <- leaflet() %>%
    addTiles() %>%
    addProviderTiles('Esri.WorldTopoMap') %>%
    addMarkers(
      data = {{data}},
      label = ~ nom,
      icon = monument_icon,
      popup = ~ popup,
      popupOptions = popupOptions(
        maxWidth = 300,
        maxHeight = 200,
        autoPan = TRUE,
        closeButton = TRUE
      ),
      group = "Monuments"
    )
  
  if (mode=="bike") {
    m <- m %>%
      addMarkers(
        data = Velib,
        label = ~ name,
        popup = ~ popup,
        popupOptions = popupOptions(
          maxWidth = 300,
          maxHeight = 200,
          autoPan = TRUE,
          closeButton = TRUE
        ),
        icon = velib_icon,
        group = "Vélib"
      )
  }
  
  m <- m %>%
    addPolylines(
      data = {{iti}},
      color = "blue",
      weight = 4,
      group = "Itinéraire"
    ) %>%
    addPolygons(
      data = buffer,
      col = "red",
      weight = 1
    )
  
  # Ajuster la vue sur l'itinéraire
  coords <- sf::st_coordinates(iti)
  lng_range <- range(coords[, "X"])
  lat_range <- range(coords[, "Y"])
  
  m <- m %>% fitBounds(
    lng1 = lng_range[1],
    lat1 = lat_range[1],
    lng2 = lng_range[2],
    lat2 = lat_range[2]
  )
  
  # N'afficher le contrôle de couche Vélib que si c'est activé
  if (mode=="bike") {
    m <- m %>%
      addLayersControl(
        overlayGroups = c("Vélib"),
        options = layersControlOptions(collapsed = FALSE)
      )
  }
  
  return(m)
}


monuments_autour <- function(tour) {
  tab <- df[st_intersects(df, tour, sparse = FALSE), ]
  tab <- tab %>%
    select(nom, com) %>%
    rename ("Monument" = nom, "Commune" = com) %>%
    st_drop_geometry()
  return(tab)
}

calcul_tour <- function(iti, dist) {
  tour <- st_buffer(x = iti,
                    dist = dist,
                    nQuadSegs = 100)
  return(tour)
}

calculIti <- function(dep, arr, mode = "car") {
  dep_point <- df[df$nom == {{dep}}, ]
  arr_point <- df[df$nom == {{arr}}, ]
  
  if (nrow(dep_point) == 0 || nrow(arr_point) == 0) {
    stop("Départ ou arrivée introuvable dans df.")
  }
  
  iti <- osrmRoute(src = dep_point,
                   dst = arr_point,
                   osrm.profile = {{mode}})
  return(iti)
}
renderInfoBlocks <- function(iti) {
  # Extraire les données
  distance <- if (!is.null(iti$distance))
    round(iti$distance, 2)
  else
    NA
  duration <- if (!is.null(iti$duration))
    round(iti$duration, 1)
  else
    NA
  
  # Créer les blocs avec CSS
  div(class = "info-blocks",
      block("Distance (km)", distance),
      block("Durée (min)", duration))
}

# Fonction auxiliaire pour chaque bloc
block <- function(title, value) {
  div(
    class = "info-block",
    span(class = "info-block-title", title),
    div(class = "info-block-value", value)
  )
}

loadVelib <- function() {
  url <- "https://velib-metropole-opendata.smovengo.cloud/opendata/Velib_Metropole/station_status.json"
  response <- GET(url = url)
  DispoVelib <- fromJSON(rawToChar(response$content))
  DispoVelib <- DispoVelib$data$stations
  
  url <- "https://velib-metropole-opendata.smovengo.cloud/opendata/Velib_Metropole/station_information.json"
  response <- GET(url = url)
  GeoVelib <- fromJSON(rawToChar(response$content))
  GeoVelib <- GeoVelib$data$stations
  
  GeoFinal <- GeoVelib %>%
    select(station_id, name, lat, lon) %>%
    left_join(DispoVelib)
  
  GeoFinal <- GeoFinal %>%
    mutate(separeteCol = map(num_bikes_available_types, ~ colSums(.x, na.rm = TRUE))) %>%
    unnest_wider(separeteCol)
  
  Velib <- st_as_sf(GeoFinal, coords = c('lon', 'lat'), crs = 4326)
  
  Velib$popup <- paste0(
    "<b>Station : </b>",
    Velib$name,
    "<br>",
    "<b>Nombre de Vélib mécanique' : </b>",
    Velib$mechanical,
    "<br>",
    "<b>Nombre de Vélib électrique' : </b>",
    Velib$ebike,
    "<br>",
    "<b>Nombre de places : </b>",
    Velib$numDocksAvailable
  )
  
  return(Velib)
}
Velib <- loadVelib()

calcul_buffer <- function(monument, tour) {
  monument <- df[df$nom == monument, ]
  return(st_buffer(
    x = monument,
    dist = tour,
    nQuadSegs = 100
  ))
}
restau_autour <- function(tour, restau) {
  tab <- restau[st_intersects(restau, tour, sparse = FALSE), ] %>%
    select(Nom, Type, Emporter, Cuisine, popup)
  return(tab)
}

stations_velib_plus_proches <- function(monument_dep, n = 3) {
  monument_dep <- df[df$nom == monument_dep, ]
  distances <- st_distance(monument_dep, Velib)
  
  tab <- Velib %>%
    mutate(distance_m = round(as.numeric(distances)), 3) %>%
    slice_min(order_by = distance_m, n = n) %>%
    st_drop_geometry() %>%
    select(name, numBikesAvailable, mechanical, ebike, distance_m) %>%
    rename(
      "Station" = name,
      "Vélos dispo" = numBikesAvailable,
      "Mécaniques" = mechanical,
      "Électriques" = ebike,
      "Distance (m)" = distance_m
    )
  
  return(tab)
}

carte_buff <- function(buffer, restaus_in_buffer) {
  m <- leaflet() %>%
    addTiles() %>%
    addProviderTiles('Esri.WorldTopoMap') %>%
    
    # Groupe monuments
    addMarkers(
      data = df,
      label = ~ nom,
      icon = monument_icon,
      popup = ~ popup,
      popupOptions = popupOptions(
        maxWidth = 300,
        maxHeight = 200,
        autoPan = TRUE,
        closeButton = TRUE
      ),
      group = "Monuments"
    ) %>%
    
    # Ajout des restaurants filtrés
    addMarkers(
      data = restaus_in_buffer,
      label = ~ Nom,
      popup = ~ popup,
      popupOptions = popupOptions(
        maxWidth = 300,
        maxHeight = 200,
        autoPan = TRUE,
        closeButton = TRUE
      ),
      icon = velib_icon,
      group = "Restaurants"
    ) %>%
    
    addPolygons(data = buffer,
                col = "red",
                weight = 1)
  
  coords <- sf::st_coordinates(buffer)
  m %>% fitBounds(min(coords[, 1]), min(coords[, 2]), max(coords[, 1]), max(coords[, 2]))
}
carte_buff_without_restau <- function(buffer) {
  m <- leaflet() %>%
    addTiles() %>%
    addProviderTiles('Esri.WorldTopoMap') %>%
    
    # Groupe monuments
    addMarkers(
      data = df,
      label = ~ nom,
      icon = monument_icon,
      popup = ~ popup,
      popupOptions = popupOptions(
        maxWidth = 300,
        maxHeight = 200,
        autoPan = TRUE,
        closeButton = TRUE
      ),
      group = "Monuments"
    ) %>%
    
    addPolygons(data = buffer,
                col = "red",
                weight = 1)
  
  coords <- sf::st_coordinates(buffer)
  m %>% fitBounds(min(coords[, 1]), min(coords[, 2]), max(coords[, 1]), max(coords[, 2]))
}
