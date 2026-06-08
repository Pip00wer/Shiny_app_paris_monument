# Chargement des fonctions personnalisées et des données nécessaires
source('function.R')

# Interface utilisateur
ui <- fluidPage(
  # Inclusion du fichier CSS externe
  tags$head(
    tags$link(rel = "stylesheet", type = "text/css", href = "style.css")
  ),
  
  # Header fixe
  div(
    class = "header-container",
    img(src = "https://parisjetaime.com/public/images/otcp/logo.svg?ver=1750322548", alt = "Paris je t'aime")
  ),
  
  # Container principal
  div(
    class = "main-container",
    tabsetPanel(
      id = "main_tabs",
      type = "tabs",
      
      # ONGLET ITINERAIRE
      tabPanel(
        title = tagList(icon("route", "fa-fw"), "Itinéraire"),
        value = "itineraire",
        
        div(
          class = "tab-pane",
          h3(icon("map-signs"), " Calcul d'itinéraire"),
          
          fluidRow(column(
            6, div(
              class = "info-card",
              shinycssloaders::withSpinner(leafletOutput("maCarte", height = 450), color = "#e3002c")
            )
          ), column(
            6,
            div(class = "info-card", h4(icon("info-circle"), " Informations"), uiOutput("infos_iti")),
            uiOutput("tables_velib_monument")
          )),
          
          div(
            class = "info-card",
            h4(icon("cogs"), " Paramètres de l'itinéraire"),
            fluidRow(
              column(
                3,
                selectInput(
                  "depart",
                  label = tagList(icon("play"), " Départ"),
                  choices = sort(df$nom),
                  selected = "Statue de Jeanne d'Arc"
                )
              ),
              column(
                1,
                br(),
                actionButton(
                  "btn_swap",
                  icon("exchange-alt"),
                  title = "Inverser départ et arrivée",
                  style = "border-radius: 50%; width: 40px; height: 40px;"
                )
              ),
              column(
                3,
                selectInput(
                  "arrive",
                  label = tagList(icon("stop"), " Arrivée"),
                  choices = df$nom,
                  selected = "Obélisque Louis XV"
                )
              ),
              column(
                2,
                selectInput(
                  "mode",
                  label = tagList(icon("walking"), " Mode"),
                  choices = c("Piéton" = "foot", "Vélo" = "bike"),
                  selected = "foot"
                )
              ),
              column(
                2,
                selectInput(
                  "tour",
                  label = tagList(icon("search"), " Rayon (m)"),
                  choices = c(10, 50, 100, 500),
                  selected = 50
                )
              ),
              column(
                1,
                br(),
                actionButton("btn_calcul", tagList(icon("calculator"), " Calculer"), class = "btn btn-danger btn-block")
              )
            )
          )
        )
      ),
      
      # ONGLET EXPLORATION
      tabPanel(
        title = tagList(icon("map", "fa-fw"), "Exploration"),
        value = "exploration",
        
        div(
          class = "tab-pane",
          h3(icon("search-location"), " Exploration autour d'un monument"),
          
          fluidRow(column(
            8, div(
              class = "info-card",
              shinycssloaders::withSpinner(leafletOutput("carte2", height = 450), color = "#e3002c")
            )
          ), column(
            4,
            div(
              class = "info-card",
              h4(icon("list"), "Restaurants à proximité"),
              DT::dataTableOutput("tableRestau")
            ),
            div(
              class = "info-card",
              h4(icon("info-circle"), "Infos Itinéraire"),
              uiOutput("itineraire_restau")
            )
          )),
          
          div(
            class = "info-card",
            h4(icon("sliders-h"), " Paramètres d'exploration"),
            fluidRow(
              column(
                3,
                selectInput(
                  "monument",
                  label = tagList(icon("monument"), " Sélectionner un monument"),
                  choices = sort(df$nom),
                  selected = "Statue de Jeanne d'Arc"
                )
              ),
              column(
                3,
                selectInput(
                  "distance",
                  label = tagList(icon("ruler"), " Périmètre de recherche"),
                  choices = c(
                    "50 m" = 50,
                    "100 m" = 100,
                    "250 m" = 250,
                    "500 m" = 500
                  ),
                  selected = 100
                )
              ),
              column(
                3,
                selectInput(
                  "type_restau",
                  label = tagList(icon("utensils"), "Type de restaurant"),
                  choices = c("Tous", sort(unique(restau$Type))),
                  selected = "Tous"
                )
              ),
              column(
                3,
                selectInput(
                  "cuisine_restau",
                  label = tagList(icon("utensils"), "Type de cuisine"),
                  choices = c("Tous", sort(unique(restau$Cuisine))),
                  selected = "Tous"
                )
              )
            )
          )
        )
      ),
      
      # ONGLET DOCUMENTATION
      tabPanel(
        title = tagList(icon("book", "fa-fw"), "Guide utilisateur"),
        value = "documentation",
        
        div(
          class = "tab-pane",
          
          # Introduction
          div(
            class = "info-card doc-header",
            h2(
              icon("monument", style = "margin-right: 15px;"),
              "Application Monuments de Paris"
            ),
            p(
              "Explorez les monuments historiques de Paris et sa petite couronne, calculez des itinéraires et découvrez les restaurants à proximité."
            )
          ),
          
          # Guide d'utilisation
          div(
            class = "info-card doc-section",
            h3(icon("compass"), " Guide d'utilisation"),
            
            # Onglet Itinéraire
            div(
              class = "guide-section guide-itineraire",
              h4(icon("route"), " Onglet Itinéraire"),
              tags$ul(
                tags$li(
                  "Sélectionnez un point de départ et d'arrivée parmi les monuments disponibles"
                ),
                tags$li("Choisissez votre mode de transport : piéton ou vélo"),
                tags$li(
                  "Définissez le rayon de recherche (10m à 500m) pour trouver d'autres monuments le long du parcours"
                ),
                tags$li(
                  "Utilisez le bouton d'inversion pour échanger départ et arrivée rapidement"
                ),
                tags$li(
                  "Consultez les informations détaillées : distance, durée du trajet"
                ),
                tags$li(
                  "En mode vélo : visualisez les stations Vélib les plus proches du point de départ"
                )
              )
            ),
            
            # Onglet Exploration
            div(
              class = "guide-section guide-exploration",
              h4(icon("search-location"), " Onglet Exploration"),
              tags$ul(
                tags$li("Choisissez un monument comme point central d'exploration"),
                tags$li("Définissez un périmètre de recherche (50m à 500m)"),
                tags$li(
                  "Filtrez les restaurants par type (brasserie, café, etc.) et par cuisine"
                ),
                tags$li("Consultez la liste interactive des restaurants trouvés"),
                tags$li(
                  "Cliquez sur un restaurant dans la liste pour afficher l'itinéraire depuis le monument"
                )
              )
            )
          ),
          
          # Fonctionnalités
          div(
            class = "info-card doc-section",
            h3(icon("cogs"), " Fonctionnalités principales"),
            
            fluidRow(column(
              4, div(
                class = "feature-card feature-mapping",
                icon("map-marked-alt"),
                h5("Cartographie interactive"),
                p(
                  "Visualisation des monuments et itinéraires sur cartes Leaflet avec fonds OpenStreetMap"
                )
              )
            ), column(
              4, div(
                class = "feature-card feature-velib",
                icon("bicycle"),
                h5("Intégration Vélib"),
                p(
                  "Données en temps réel des stations Vélib avec disponibilité des vélos mécaniques/électriques"
                )
              )
            ), column(
              4, div(
                class = "feature-card feature-restaurant",
                icon("utensils"),
                h5("Recherche de restaurants"),
                p(
                  "Base de données complète avec filtres par type de cuisine et catégorie d'établissement"
                )
              )
            ))
          ),
          
          # Sources des données
          div(
            class = "info-card doc-section",
            h3(icon("database"), " Sources des données"),
            
            div(
              class = "data-source-grid",
              
              div(
                class = "data-source-card",
                h5(icon("monument"), " Immeubles protégés"),
                p(strong("Source : "), "Ministère de la Culture"),
                p(
                  strong("Contenu : "),
                  "Immeubles protégés au titre des Monuments Historiques"
                ),
                p(strong("Périmètre : "), "Paris et petite couronne (75, 92, 93, 94)")
              ),
              
              div(
                class = "data-source-card",
                h5(icon("monument"), " Monuments nationaux"),
                p(strong("Source : "), "Ministère de la Culture"),
                p(
                  strong("Contenu : "),
                  "Liste des coordonnées GPS des monuments nationaux"
                ),
                p(strong("Périmètre : "), "Paris et petite couronne (75, 92, 93, 94)")
              ),
              
              div(
                class = "data-source-card",
                h5(icon("bicycle"), " Stations Vélib"),
                p(strong("Source : "), "Vélib Métropole OpenData"),
                p(
                  strong("Contenu : "),
                  "Localisation et disponibilité en temps réel"
                ),
                p(strong("Mise à jour : "), "Données actualisées à chaque session")
              ),
              
              div(
                class = "data-source-card",
                h5(icon("utensils"), " Restaurants"),
                p(strong("Source : "), "Restauration - France - données OSM"),
                p(
                  strong("Contenu : "),
                  "Établissements de restauration géolocalisés"
                ),
                p(
                  strong("Classification : "),
                  "Type d'établissement et cuisine proposée"
                )
              )
            )
          ),
          
          # Technologies utilisées
          div(
            class = "info-card doc-section",
            h3(icon("code"), " Technologies utilisées"),
            
            fluidRow(column(
              6,
              h5(icon("r-project"), " Packages R"),
              tags$ul(
                class = "tech-list",
                tags$li(code("shiny"), " - Interface utilisateur réactive"),
                tags$li(code("sf"), " - Manipulation de données spatiales"),
                tags$li(code("osrm"), " - Calcul d'itinéraires routiers"),
                tags$li(code("leaflet"), " - Cartographie interactive"),
                tags$li(code("DT"), " - Tableaux interactifs"),
                tags$li(code("dplyr"), " - Manipulation de données"),
                tags$li(code("httr/jsonlite"), " - Accès aux APIs")
              )
            ), column(
              6,
              h5(icon("palette"), " Frontend & Style"),
              tags$ul(
                class = "tech-list",
                tags$li("CSS personnalisé"),
                tags$li("Design responsive avec Flexbox/Grid"),
                tags$li("Icônes FontAwesome intégrées avec Shiny"),
              )
            ))
          ),
          
          # À propos
          div(
            class = "info-card doc-footer",
            h3(icon("info-circle"), " À propos de cette application"),
            p(
              "Cette application a été développée pour faciliter l'exploration du patrimoine historique parisien. ",
              "L'objectif est de rendre accessible l'information ",
              "sur les monuments historiques tout en proposant des outils pratiques de navigation urbaine."
            )
          )
        )
      )
    )
  )
)

server <- function(input, output, session) {
  # PAGE ITINERAIRE
  calcul_started <- reactiveVal(FALSE)
  
  observeEvent(input$btn_calcul, {
    calcul_started(TRUE)
  })
  
  observeEvent(input$btn_swap, {
    current_depart <- input$depart
    current_arrive <- input$arrive
    
    updateSelectInput(session, "depart", selected = current_arrive)
    updateSelectInput(session, "arrive", selected = current_depart)
  })
  
  iti <- eventReactive(input$btn_calcul, {
    req(input$depart, input$arrive, input$mode, input$tour)
    calculIti(input$depart, input$arrive, input$mode)
  })
  
  buffer <- eventReactive(input$btn_calcul, {
    req(input$depart, input$arrive, input$mode, input$tour)
    calcul_tour(iti(), as.integer(input$tour))
  })
  
  output$infos_iti <- renderUI({
    if (!calcul_started()) {
      div(
        class = "waiting-message",
        icon("hand-point-right", class = "fa-2x"),
        "Configurez votre itinéraire et cliquez sur 'Calculer' pour voir les résultats."
      )
    } else {
      renderInfoBlocks(iti())
    }
  })
  
  # Table des monuments
  output$tab_monument <- DT::renderDataTable({
    df_monument <- monuments_autour(buffer())
    DT::datatable(
      df_monument,
      selection = "none",
      rownames = FALSE,
      options = list(
        paging = FALSE,
        searching = FALSE,
        ordering = FALSE,
        info = FALSE,
        scrollY = "250px",
        scrollX = TRUE,
        scrollCollapse = TRUE,
        dom = 't'
      )
    )
  })
  
  # Table des stations Vélib
  output$tab_velib <- DT::renderDataTable({
    df_velib <- stations_velib_plus_proches(input$depart, n = 2)
    DT::datatable(
      df_velib,
      selection = "none",
      rownames = FALSE,
      options = list(
        paging = FALSE,
        searching = FALSE,
        ordering = FALSE,
        info = FALSE,
        scrollY = "250px",
        scrollX = TRUE,
        scrollCollapse = TRUE,
        dom = 't'
      )
    )
  })
  
  output$tables_velib_monument <- renderUI({
    req(input$mode)
    if (input$mode == "bike") {
      fluidRow(column(6, div(
        class = "info-card",
        h4(icon("monument"), " Monuments"),
        DTOutput("tab_monument")
      )), column(6, div(
        class = "info-card",
        h4(icon("bicycle"), " Stations Velib proches"),
        DTOutput("tab_velib")
      )))
    } else {
      div(class = "info-card",
          h4(icon("monument"), " Monuments"),
          DTOutput("tab_monument"))
    }
  })
  
  output$maCarte <- renderLeaflet({
    if (!calcul_started()) {
      leaflet() %>%
        addTiles() %>%
        addProviderTiles('Esri.WorldTopoMap') %>%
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
        )
    } else {
      carte1(df, iti(), buffer(), mode = input$mode)
    }
  })
  
  # PAGE EXPLORATION
  # Créer le buffer géographique
  buff <- reactive({
    req(input$monument, input$distance)
    calcul_buffer(input$monument, as.integer(input$distance))
  })
  
  # Restaurants dans le buffer géographique
  restaus_in_area <- reactive({
    req(buff())
    restau_autour(tour = buff(), restau = restau)
  })
  
  # Mettre à jour les choix des filtres basés sur les restaurants dans la zone
  observe({
    req(restaus_in_area())
    data_zone <- restaus_in_area()
    types_disponibles <- sort(unique(data_zone$Type))
    current_type_selection <- input$type_restau
    new_type_selection <- if (!is.null(current_type_selection) &&
                              current_type_selection %in% c("Tous", types_disponibles)) {
      current_type_selection
    } else {
      "Tous"
    }
    updateSelectInput(
      session,
      "type_restau",
      choices = c("Tous", types_disponibles),
      selected = new_type_selection
    )
    
    # Appliquer le filtre Type pour déterminer les cuisines disponibles
    if (!is.null(input$type_restau) &&
        input$type_restau != "Tous") {
      data_zone <- data_zone[data_zone$Type == input$type_restau, ]
    }
    
    cuisines_disponibles <- sort(unique(data_zone$Cuisine))
    current_cuisine_selection <- input$cuisine_restau
    
    new_cuisine_selection <- if (!is.null(current_cuisine_selection) &&
                                 current_cuisine_selection %in% c("Tous", cuisines_disponibles)) {
      current_cuisine_selection
    } else {
      "Tous"
    }
    
    updateSelectInput(
      session,
      "cuisine_restau",
      choices = c("Tous", cuisines_disponibles),
      selected = new_cuisine_selection
    )
  })
  
  
  # Appliquer les filtres sur les restaurants dans la zone
  restaus_filtered <- reactive({
    req(restaus_in_area(),
        input$type_restau,
        input$cuisine_restau)
    
    data <- restaus_in_area()
    
    # Filtrer par type
    if (input$type_restau != "Tous") {
      data <- data %>% filter(Type == input$type_restau)
    }
    
    # Filtrer par cuisine
    if (input$cuisine_restau != "Tous") {
      data <- data %>% filter(Cuisine == input$cuisine_restau)
    }
    
    return(data)
  })
  
  output$carte2 <- renderLeaflet({
    req(buff(), restaus_filtered())
    
    # Cas où aucun restaurant n'est présent
    if (nrow(restaus_filtered()) == 0) {
      carte_buff_without_restau(buffer = buff())
    } else {
      # Cas normal : restaurants présents
      carte_buff(buffer = buff(), restaus_in_buffer = restaus_filtered())
    }
  })
  # La table interactive avec les restaurants
  output$tableRestau <- DT::renderDataTable({
    req(restaus_filtered())
    DT::datatable(
      st_drop_geometry(restaus_filtered()) %>%
        select(Nom, Type, Emporter, Cuisine),
      selection = 'single',
      options = list(
        pageLength = 5,
        searching = FALSE,
        dom = 'tp',
        scrollY = "250px",
        scrollX = TRUE,
        scrollCollapse = TRUE
      ),
      rownames = FALSE
    )
  })
  
  # Gérer la sélection d'une ligne dans la table pour le calcul de l'itinéraire
  observeEvent(input$tableRestau_rows_selected, {
    req(input$tableRestau_rows_selected)
    
    selected_row_index <- input$tableRestau_rows_selected
    restau_data <- restaus_filtered()[selected_row_index, ]
    monument_point <- df[df$nom == input$monument, ]
    
    iti_restau <- osrmRoute(src = monument_point,
                            dst = restau_data,
                            osrm.profile = "foot")
    
    leafletProxy("carte2") %>%
      clearGroup("itineraire_restau") %>%
      addPolylines(
        data = iti_restau,
        color = "blue",
        weight = 4,
        group = "itineraire_restau"
      ) %>%
      fitBounds(
        lng1 = min(st_coordinates(iti_restau)[, 1]),
        lat1 = min(st_coordinates(iti_restau)[, 2]),
        lng2 = max(st_coordinates(iti_restau)[, 1]),
        lat2 = max(st_coordinates(iti_restau)[, 2])
      )
    
    output$itineraire_restau <- renderUI({
      renderInfoBlocks(iti_restau)
    })
  })
}

shinyApp(ui, server)