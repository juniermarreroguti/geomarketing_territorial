# ============================================================
# GEOMARKETING & INTELIGÊNCIA TERRITORIAL
# Painel de Priorização de Expansão Comercial
# Versão: 2.0 — Interface Executiva
# Base sintética para demonstração
# ============================================================


# ==========================
# 0. PACOTES
# ==========================

if (!require("pacman")) install.packages("pacman")

pacman::p_load(
  shiny,
  bslib,
  leaflet,
  highcharter,
  dplyr,
  tidyr,
  tibble,
  purrr
)


# ==========================
# 1. BASE SINTÉTICA
# ==========================

set.seed(2026)

regioes_base <- tibble(
  regiao_id = sprintf("REG-%02d", 1:18),
  
  nome = c(
    "Centro - Sertãozinho",
    "Jardim Alvorada",
    "Cruz das Posses",
    "Distrito Industrial I",
    "Jardim Paraíso",
    "Vila Garcia",
    "Ribeirão Shopping (Sul)",
    "Centro - Ribeirão Preto",
    "Ribeirânia",
    "Ipiranga",
    "Campos Elíseos",
    "Bonfim Paulista",
    "Jardim Paulista",
    "Quintino Facci",
    "Lagoinha",
    "Jardim Botânico",
    "Nova Aliança",
    "Vila Virgínia"
  ),
  
  municipio = c(
    rep("Sertãozinho", 6),
    rep("Ribeirão Preto", 12)
  ),
  
  lat = c(
    -21.1378, -21.1245, -21.1750,
    -21.1480, -21.1190, -21.1420,
    -21.2110, -21.1775, -21.1980,
    -21.1580, -21.1630, -21.2580,
    -21.1850, -21.1390, -21.1910,
    -21.2180, -21.2190, -21.1890
  ),
  
  lon = c(
    -47.9903, -47.9810, -48.0340,
    -48.0050, -48.0010, -47.9720,
    -47.8120, -47.8103, -47.7850,
    -47.8260, -47.8020, -47.8200,
    -47.7950, -47.8080, -47.7750,
    -47.7980, -47.8160, -47.8230
  ),
  
  populacao = round(runif(18, 12000, 68000), -2),
  
  renda_media = round(runif(18, 2200, 9800), 0),
  
  escolaridade_sup_pct = round(runif(18, 12, 62), 1),
  
  densidade_hab_km2 = round(runif(18, 1800, 9500), 0),
  
  lojas_concorrentes = sample(0:7, 18, replace = TRUE),
  
  custo_entrada_mil = round(runif(18, 180, 650), 0)
  
) %>%
  
  mutate(
    
    idx_renda =
      (renda_media - min(renda_media)) /
      (max(renda_media) - min(renda_media)) * 100,
    
    idx_pop =
      (populacao - min(populacao)) /
      (max(populacao) - min(populacao)) * 100,
    
    idx_educ =
      (escolaridade_sup_pct - min(escolaridade_sup_pct)) /
      (max(escolaridade_sup_pct) - min(escolaridade_sup_pct)) * 100,
    
    idx_saturacao = round(
      pmin(
        100,
        (lojas_concorrentes /
           max(lojas_concorrentes)) * 100
      ),
      1
    ),
    
    potencial_consumo_mi = round(
      (populacao * renda_media * 0.35) / 1e6,
      2
    )
  )


# ==========================
# 2. TEMA PROFISSIONAL
# ==========================

tema_app <- bs_theme(
  version = 5,
  bootswatch = "zephyr",
  bg = "#f4f6f9",
  fg = "#1e293b",
  primary = "#1e40af",
  secondary = "#64748b",
  success = "#15803d",
  danger = "#dc2626",
  info = "#0369a1",
  warning = "#d97706",
  base_font = font_google("Inter")
) %>%
  
  bs_add_rules("

    body {
      background-color: #f4f6f9;
      color: #1e293b;
    }

    .navbar {
      background: #ffffff !important;
      box-shadow: 0 2px 8px rgba(15,23,42,0.08);
    }

    .navbar-brand {
      font-weight: 800;
      color: #1e3a8a !important;
    }

    .card {
      background: #ffffff;
      border: 1px solid #e2e8f0;
      border-radius: 14px;
      box-shadow: 0 4px 14px rgba(15,23,42,0.05);
      margin-bottom: 15px;
    }

    .card-header {
      background: #ffffff;
      color: #1e293b;
      font-weight: 700;
      border-bottom: 1px solid #e2e8f0;
      padding: 16px 20px;
    }

    .sidebar {
      background: #ffffff;
      border-right: 1px solid #e2e8f0;
    }

    .form-label {
      font-weight: 600;
      color: #334155;
    }

    .form-select,
    .form-control {
      border-radius: 8px;
      border-color: #cbd5e1;
    }

    /* CARDS EXECUTIVOS */

    .bslib-value-box {
      min-height: 135px;
      border: none !important;
      border-radius: 14px !important;
      box-shadow: 0 4px 12px rgba(15,23,42,0.10) !important;
      overflow: hidden;
    }

    .bslib-value-box.bg-primary {
      background: #1e40af !important;
      color: #ffffff !important;
    }

    .bslib-value-box.bg-info {
      background: #0369a1 !important;
      color: #ffffff !important;
    }

    .bslib-value-box.bg-success {
      background: #15803d !important;
      color: #ffffff !important;
    }

    .bslib-value-box.bg-warning {
      background: #d97706 !important;
      color: #ffffff !important;
    }

    .bslib-value-box .value-box-title {
      color: #ffffff !important;
      font-size: 13px !important;
      font-weight: 600 !important;
      opacity: 1 !important;
    }

    .bslib-value-box .value-box-value {
      color: #ffffff !important;
      font-size: 27px !important;
      font-weight: 800 !important;
      opacity: 1 !important;
    }

    .bslib-value-box p,
    .bslib-value-box small {
      color: #ffffff !important;
      opacity: 1 !important;
    }

    .tab-content {
      padding-top: 15px;
    }

    table {
      color: #334155 !important;
    }

    thead th {
      background: #eff6ff !important;
      color: #1e3a8a !important;
      font-weight: 700;
    }

    .accordion-button {
      font-weight: 700;
      color: #1e3a8a;
    }

  ")


# ==========================
# 3. UI
# ==========================

ui <- page_navbar(
  
  title = "Geomarketing & Inteligência Territorial",
  
  theme = tema_app,
  
  fillable = TRUE,
  
  sidebar = sidebar(
    
    width = 295,
    
    bg = "#ffffff",
    
    h5(
      "PAINEL DE CONTROLE",
      style = "
        font-weight:800;
        color:#1e3a8a;
        margin-bottom:20px;
      "
    ),
    
    selectInput(
      "municipio",
      "Filtrar Município",
      choices = c(
        "Todos",
        "Sertãozinho",
        "Ribeirão Preto"
      ),
      selected = "Todos"
    ),
    
    selectInput(
      "metrica_mapa",
      "Camada do Mapa",
      choices = c(
        "Score de Potencial" = "score_potencial",
        "Renda Média (R$)" = "renda_media",
        "Saturação / Canibalização (%)" = "idx_saturacao"
      )
    ),
    
    accordion(
      
      open = "Pesos do Índice & Orçamento",
      
      accordion_panel(
        
        "Pesos do Índice & Orçamento",
        
        sliderInput(
          "peso_renda",
          "Peso Renda",
          min = 0,
          max = 1,
          value = 0.45,
          step = 0.05
        ),
        
        sliderInput(
          "peso_pop",
          "Peso População",
          min = 0,
          max = 1,
          value = 0.35,
          step = 0.05
        ),
        
        sliderInput(
          "penal_sat",
          "Penalidade Saturação",
          min = 0,
          max = 1,
          value = 0.30,
          step = 0.05
        ),
        
        hr(),
        
        sliderInput(
          "orcamento",
          "Orçamento de Expansão (R$ mil)",
          min = 500,
          max = 3500,
          value = 1600,
          step = 100
        )
      )
    ),
    
    hr(),
    
    p(
      "Protótipo de showcase com indicadores sintéticos inspirados em dados censitários. Não representa dados oficiais do IBGE.",
      style = "
        font-size:0.81rem;
        color:#64748b;
        line-height:1.5;
      "
    )
  ),
  
  
  # ==========================
  # ABA 1 — MAPA ESTRATÉGICO
  # ==========================
  
  nav_panel(
    
    title = "Mapa Estratégico",
    
    layout_column_wrap(
      
      width = 1/4,
      
      fill = FALSE,
      
      uiOutput("kpi_regioes"),
      
      uiOutput("kpi_consumo"),
      
      uiOutput("kpi_selecionadas"),
      
      uiOutput("kpi_roi_idx")
    ),
    
    card(
      
      full_screen = TRUE,
      
      card_header(
        "Distribuição Espacial de Indicadores e Potencial"
      ),
      
      leafletOutput(
        "mapa_geo",
        height = "460px"
      )
    )
  ),
  
  
  # ==========================
  # ABA 2 — OTIMIZAÇÃO
  # ==========================
  
  nav_panel(
    
    title = "Otimização & Alocação",
    
    layout_columns(
      
      col_widths = c(7, 5),
      
      card(
        
        full_screen = TRUE,
        
        card_header(
          "Ranking de Prioridade: Score vs Saturação"
        ),
        
        highchartOutput(
          "chart_ranking",
          height = "400px"
        )
      ),
      
      card(
        
        card_header(
          "Carteira Ótima dentro do Orçamento"
        ),
        
        uiOutput("resumo_alocacao"),
        
        tableOutput("tabela_alocacao")
      )
    )
  ),
  
  
  # ==========================
  # ABA 3 — PERFIL SOCIODEMOGRÁFICO
  # ==========================
  
  nav_panel(
    
    title = "Perfil Sociodemográfico",
    
    layout_columns(
      
      col_widths = c(6, 6),
      
      card(
        
        full_screen = TRUE,
        
        card_header(
          "Renda Média vs Escolaridade Superior (%)"
        ),
        
        highchartOutput(
          "chart_dispersao",
          height = "380px"
        )
      ),
      
      card(
        
        full_screen = TRUE,
        
        card_header(
          "Potencial de Consumo Mensal por Região (R$ mi)"
        ),
        
        highchartOutput(
          "chart_consumo",
          height = "380px"
        )
      )
    )
  )
)


# ==========================
# 4. SERVER
# ==========================

server <- function(input, output, session) {
  
  
  # ==========================
  # 4.1 CÁLCULO DOS INDICADORES
  # ==========================
  
  dados_calc <- reactive({
    
    df <- regioes_base
    
    if (input$municipio != "Todos") {
      
      df <- df %>%
        filter(municipio == input$municipio)
    }
    
    soma_pesos <- max(
      0.01,
      input$peso_renda + input$peso_pop
    )
    
    w_renda <- input$peso_renda / soma_pesos
    
    w_pop <- input$peso_pop / soma_pesos
    
    df <- df %>%
      
      mutate(
        
        score_bruto =
          (w_renda * idx_renda) +
          (w_pop * idx_pop) +
          (0.15 * idx_educ),
        
        score_potencial = round(
          pmax(
            0,
            pmin(
              100,
              score_bruto -
                (input$penal_sat * 0.45 * idx_saturacao)
            )
          ),
          1
        ),
        
        eficiencia = round(
          score_potencial / custo_entrada_mil * 100,
          2
        )
      ) %>%
      
      arrange(desc(eficiencia))
    
    
    # ----------------------------------
    # ALOCAÇÃO GULOSA
    # ----------------------------------
    
    custo_acum <- 0
    
    selecionada <- logical(nrow(df))
    
    for (i in seq_len(nrow(df))) {
      
      if (
        custo_acum + df$custo_entrada_mil[i] <=
        input$orcamento
      ) {
        
        selecionada[i] <- TRUE
        
        custo_acum <- custo_acum +
          df$custo_entrada_mil[i]
      }
    }
    
    df %>%
      
      mutate(
        
        status_aloc = ifelse(
          selecionada,
          "Prioritária",
          "Fora do Orçamento"
        )
      ) %>%
      
      arrange(desc(score_potencial))
  })
  
  
  # ==========================
  # 4.2 KPIs
  # ==========================
  
  output$kpi_regioes <- renderUI({
    
    df <- dados_calc()
    
    value_box(
      title = "Regiões Analisadas",
      value = nrow(df),
      theme = "primary"
    )
  })
  
  
  output$kpi_consumo <- renderUI({
    
    tot <- sum(
      dados_calc()$potencial_consumo_mi,
      na.rm = TRUE
    )
    
    value_box(
      title = "Potencial de Consumo",
      value = paste0(
        "R$ ",
        format(
          round(tot, 1),
          nsmall = 1,
          decimal.mark = ","
        ),
        " mi/mês"
      ),
      theme = "info"
    )
  })
  
  
  output$kpi_selecionadas <- renderUI({
    
    df_sel <- dados_calc() %>%
      filter(status_aloc == "Prioritária")
    
    custo_tot <- sum(
      df_sel$custo_entrada_mil,
      na.rm = TRUE
    )
    
    value_box(
      
      title = "Alocação Ótima",
      
      value = paste0(
        nrow(df_sel),
        " regiões"
      ),
      
      p(
        paste0(
          "Investimento: R$ ",
          format(
            custo_tot,
            big.mark = ".",
            decimal.mark = ","
          ),
          " mil"
        )
      ),
      
      theme = "success"
    )
  })
  
  
  output$kpi_roi_idx <- renderUI({
    
    df_sel <- dados_calc() %>%
      filter(status_aloc == "Prioritária")
    
    med_sc <- if (nrow(df_sel) > 0) {
      
      round(
        mean(df_sel$score_potencial, na.rm = TRUE),
        1
      )
      
    } else {
      
      0
    }
    
    value_box(
      
      title = "Score Médio Selecionado",
      
      value = paste0(
        med_sc,
        "/100"
      ),
      
      theme = "warning"
    )
  })
  
  
  # ==========================
  # 4.3 RESUMO DA ALOCAÇÃO
  # ==========================
  
  output$resumo_alocacao <- renderUI({
    
    df <- dados_calc()
    
    df_sel <- df %>%
      filter(status_aloc == "Prioritária")
    
    custo_total <- sum(
      df_sel$custo_entrada_mil,
      na.rm = TRUE
    )
    
    saldo <- input$orcamento - custo_total
    
    div(
      
      style = "
        background:#eff6ff;
        border:1px solid #bfdbfe;
        border-radius:10px;
        padding:12px;
        margin-bottom:15px;
      ",
      
      p(
        strong("Orçamento disponível: "),
        paste0(
          "R$ ",
          format(
            input$orcamento,
            big.mark = ".",
            decimal.mark = ","
          ),
          " mil"
        )
      ),
      
      p(
        strong("Investimento alocado: "),
        paste0(
          "R$ ",
          format(
            custo_total,
            big.mark = ".",
            decimal.mark = ","
          ),
          " mil"
        )
      ),
      
      p(
        strong("Saldo disponível: "),
        paste0(
          "R$ ",
          format(
            saldo,
            big.mark = ".",
            decimal.mark = ","
          ),
          " mil"
        )
      ),
      
      p(
        strong("Regiões selecionadas: "),
        nrow(df_sel)
      )
    )
  })
  
  
  # ==========================
  # 4.4 MAPA LEAFLET
  # ==========================
  
  output$mapa_geo <- renderLeaflet({
    
    df <- dados_calc()
    
    var_col <- input$metrica_mapa
    
    valores <- df[[var_col]]
    
    paleta_cores <- if (
      var_col == "idx_saturacao"
    ) {
      "YlOrRd"
    } else {
      "YlGnBu"
    }
    
    pal <- colorNumeric(
      palette = paleta_cores,
      domain = valores
    )
    
    leaflet(df) %>%
      
      addProviderTiles(
        providers$CartoDB.Positron
      ) %>%
      
      addCircleMarkers(
        
        lng = ~lon,
        
        lat = ~lat,
        
        radius = ~pmax(
          8,
          pmin(22, sqrt(populacao) / 11)
        ),
        
        fillColor = pal(valores),
        
        fillOpacity = 0.85,
        
        color = ~ifelse(
          status_aloc == "Prioritária",
          "#16a34a",
          "#ffffff"
        ),
        
        weight = ~ifelse(
          status_aloc == "Prioritária",
          3,
          1.5
        ),
        
        popup = ~paste0(
          
          "<b>", nome, "</b> (", municipio, ")",
          
          "<br>Status: <b>",
          status_aloc,
          "</b>",
          
          "<br>Score Potencial: ",
          score_potencial,
          "/100",
          
          "<br>Renda Média: R$ ",
          format(renda_media, big.mark = "."),
          
          "<br>População: ",
          format(populacao, big.mark = "."),
          
          "<br>Saturação: ",
          idx_saturacao,
          "%",
          
          "<br>Custo Entrada: R$ ",
          custo_entrada_mil,
          " mil"
        )
      ) %>%
      
      addLegend(
        
        position = "bottomright",
        
        pal = pal,
        
        values = valores,
        
        title = switch(
          
          var_col,
          
          "score_potencial" = "Score (0-100)",
          
          "renda_media" = "Renda (R$)",
          
          "idx_saturacao" = "Saturação (%)"
        ),
        
        opacity = 0.85
      )
  })
  
  
  # ==========================
  # 4.5 RANKING DE PRIORIDADE
  # ==========================
  
  output$chart_ranking <- renderHighchart({
    
    df <- dados_calc() %>%
      slice_head(n = 12) %>%
      arrange(score_potencial)
    
    highchart() %>%
      
      hc_chart(
        backgroundColor = "transparent",
        type = "bar"
      ) %>%
      
      hc_title(
        text = "Ranking das Regiões"
      ) %>%
      
      hc_xAxis(
        categories = as.character(df$nome),
        labels = list(style = list(color = "#334155"))
      ) %>%
      
      hc_yAxis(
        title = list(text = "Índice (0-100)"),
        max = 100,
        gridLineColor = "#eef2f6"
      ) %>%
      
      hc_tooltip(
        shared = TRUE
      ) %>%
      
      hc_plotOptions(
        bar = list(
          dataLabels = list(enabled = FALSE),
          borderRadius = 4
        )
      ) %>%
      
      hc_add_series(
        name = "Score Potencial",
        data = as.numeric(df$score_potencial),
        color = "#2563eb"
      ) %>%
      
      hc_add_series(
        name = "Saturação (%)",
        data = as.numeric(df$idx_saturacao),
        color = "#dc2626"
      ) %>%
      
      hc_legend(
        enabled = TRUE
      )
  })
  
  
  # ==========================
  # 4.6 TABELA DE ALOCAÇÃO
  # ==========================
  
  output$tabela_alocacao <- renderTable({
    
    df <- dados_calc() %>%
      
      filter(
        status_aloc == "Prioritária"
      ) %>%
      
      select(
        
        Região = nome,
        
        Score = score_potencial,
        
        `Custo (R$ mil)` = custo_entrada_mil,
        
        Eficiência = eficiencia
      )
    
    if (nrow(df) == 0) {
      
      return(
        data.frame(
          Informação =
            "Nenhuma região selecionada dentro do orçamento."
        )
      )
    }
    
    df
    
  },
  
  width = "100%",
  
  striped = TRUE,
  
  hover = TRUE,
  
  bordered = FALSE,
  
  spacing = "s",
  
  digits = 2
  )
  
  
  # ==========================
  # 4.7 DISPERSÃO SOCIODEMOGRÁFICA
  # ==========================
  
  output$chart_dispersao <- renderHighchart({
    
    df <- dados_calc()
    
    pts <- lapply(
      seq_len(nrow(df)),
      function(i) {
        
        list(
          
          x = as.numeric(df$renda_media[i]),
          
          y = as.numeric(df$escolaridade_sup_pct[i]),
          
          z = as.numeric(df$populacao[i]),
          
          name = as.character(df$nome[i])
        )
      }
    )
    
    highchart() %>%
      
      hc_chart(
        backgroundColor = "transparent",
        type = "bubble"
      ) %>%
      
      hc_title(
        text = "Perfil Socioeconômico"
      ) %>%
      
      hc_xAxis(
        title = list(text = "Renda Média (R$)"),
        gridLineColor = "#eef2f6"
      ) %>%
      
      hc_yAxis(
        title = list(text = "Escolaridade Superior (%)"),
        gridLineColor = "#eef2f6"
      ) %>%
      
      hc_tooltip(
        pointFormat = paste0(
          "<b>{point.name}</b><br>",
          "Renda: R$ {point.x}<br>",
          "Escolaridade: {point.y}%<br>",
          "População: {point.z}"
        )
      ) %>%
      
      hc_add_series(
        
        name = "Regiões",
        
        data = pts,
        
        color = "#0284c7",
        
        showInLegend = FALSE
      )
  })
  
  
  # ==========================
  # 4.8 POTENCIAL DE CONSUMO
  # ==========================
  
  output$chart_consumo <- renderHighchart({
    
    df <- dados_calc() %>%
      
      arrange(
        desc(potencial_consumo_mi)
      ) %>%
      
      slice_head(n = 10) %>%
      
      arrange(potencial_consumo_mi)
    
    highchart() %>%
      
      hc_chart(
        backgroundColor = "transparent",
        type = "column"
      ) %>%
      
      hc_title(
        text = "Potencial de Consumo por Região"
      ) %>%
      
      hc_xAxis(
        categories = as.character(df$nome),
        labels = list(
          rotation = -35,
          style = list(color = "#334155")
        )
      ) %>%
      
      hc_yAxis(
        title = list(
          text = "R$ Milhões / mês"
        ),
        gridLineColor = "#eef2f6"
      ) %>%
      
      hc_plotOptions(
        
        column = list(
          
          dataLabels = list(
            enabled = TRUE,
            format = "{point.y:.1f}"
          ),
          
          borderRadius = 5
        )
      ) %>%
      
      hc_add_series(
        
        name = "Consumo Estimado",
        
        data = as.numeric(df$potencial_consumo_mi),
        
        color = "#16a34a"
      )
  })
  
}


# ==========================
# 5. EXECUÇÃO
# ==========================

shinyApp(
  ui = ui,
  server = server
)