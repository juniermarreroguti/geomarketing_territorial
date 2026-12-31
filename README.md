# Geomarketing & Inteligência Territorial — Painel de Priorização de Expansão Comercial
<p align="justify">

A abertura de unidades físicas, franquias ou pontos de atendimento costuma concentrar capital em praças intuitivas ou historicamente conhecidas, o que eleva o risco de canibalização entre operações e de alocação ineficiente de CAPEX. Este projeto apresenta um protótipo interativo em R/Shiny (v2.0) voltado à expansão comercial B2B e B2C — com recorte inicial de demonstração sobre 18 regiões no eixo Sertãozinho–Ribeirão Preto (SP) — para comparar territórios, ponderar atratividade e selecionar carteiras de entrada sob restrição orçamentária.

## Demonstração
[▶ Assistir ao vídeo de demonstração (MP4)]

https://github.com/user-attachments/assets/fb17a7d6-146a-48e2-98ef-a91caf010bb0



## Camada analítica
Na camada analítica, o script parte de uma base sintética reproduzível (`set.seed(2026)`) com variáveis demográficas, socioeconômicas, competitivas e de investimento inicial (`populacao`, `renda_media`, `escolaridade_sup_pct`, `densidade_hab_km2`, `lojas_concorrentes` e `custo_entrada_mil`). Os indicadores de renda, população e escolaridade são normalizados na escala de 0 a 100 por amplitude mínima-máxima, enquanto a saturação é limitada a 100% e o potencial de consumo mensal é estimado como `populacao * renda_media * 0.35` (em R$ milhões). Em tempo de execução, o usuário ajusta os pesos de renda e população (normalizados pela soma reativa), incorpora um termo fixo de escolaridade (`0.15 * idx_educ`) e aplica uma penalidade proporcional à saturação para obter o `score_potencial` (0–100). A priorização de carteira utiliza uma heurística gulosa ordenada por eficiência (`score_potencial / custo_entrada_mil * 100`) dentro de um orçamento configurável entre R$ 500 mil e R$ 3,5 milhões.

## Arquitetura
A arquitetura do `geomarketing_territorial.R` concentra-se em um único fluxo reativo em R (`shiny` e `bslib` com tema Bootswatch `zephyr` e `page_navbar`), estruturado em preparação de dados, tema visual, interface com barra lateral de controles e três visões principais: **Mapa Estratégico** (cartões de KPI e mapa `leaflet` com camadas alternáveis e destaque de borda para regiões prioritárias), **Otimização & Alocação** (gráfico de barras comparativo em `highcharter`, resumo de saldo orçamentário e tabela da carteira selecionada) e **Perfil Sociodemográfico** (gráfico de bolhas renda vs. escolaridade e colunas de consumo estimado).


## Informações gerais
* **Status e dados:** Protótipo de demonstração sem validação em produção; os números exibidos provêm de simulação sintética e não substituem bases oficiais do IBGE ou estudos de viabilidade financeira.

* **Como executar:** Instale e carregue as dependências via `pacman` (`shiny`, `bslib`, `leaflet`, `highcharter`, `dplyr`, `tidyr`, `tibble`, `purrr`) e execute `shinyApp(ui = ui, server = server)`.


* **Próximos passos de integração:** [Repositório no GitHub](https://github.com/juniermarreroguti/geomarketing_territorial), bases censitárias oficiais (como IBGE — setores censitários, renda e população via pacotes como `censobr` ou downloads diretos) e levantamento georreferenciado de concorrência (bases públicas, mapas ou cadastros próprios) e critérios de CAPEX (reforma, estoque inicial e taxas), payback alvo de até 24 meses e restrições operacionais (raio mínimo entre unidades, logística de abastecimento e exigências regulatórias).

</p>
