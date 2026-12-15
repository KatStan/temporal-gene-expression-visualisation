library(shiny)
library(tidyverse)

# set config environment 
# Sys.setenv(R_CONFIG_ACTIVE = ..)
current_config <- config::get()


# You can create a separate R script (.R file) for the module in the R/ 
# subdirectory of your application. It will automatically be sourced (as of 
# Shiny 1.5.0) when the application is loaded.


# app data initialisation ---------------------------------------------
se <- readRDS(current_config$dataset)
gene_table <- as.data.frame(SummarizedExperiment::rowData(se))
tc_metadata <- se@metadata

# UI -----------------------------------------------------------------

ui <- bslib::page_fluid(
  bslib::card(
      bslib::card_header(
        class = "bg-dark text-white d-flex align-items-center",
        h4("Temporal gene expression visualisation", class = "m-0"),
        div(
          class = "ms-auto",
          actionButton("how_to", "How to Use"),
          actionButton("dev_docs", "Developer Docs",
                       onclick ="window.open('https://katstan.github.io/temporal-gene-expression-visualisation', '_blank')"),
          actionButton("source_code_github", "App Code", 
                       icon = icon("github"),
                       onclick ="window.open('https://github.com/KatStan/temporal-gene-expression-visualisation', '_blank')")
        )
      )
    ),

  titlePanel("Choose your gene, get a logTPM view over time!"),
  fluidRow(style = "margin-bottom: 35px;"),
  fluidRow(
    column(4, table_single_selection_UI("geneTable")), 
    column(1),
    column(5, temporal_heatmap_UI("heatmap")), 
    column(2)
  ),
  fluidRow(
    style = "min-height: 95px;",
    column(1),
    column(3, uiOutput("condRadioGeneIDName")),
    column(2),
    column(4, conditional_download_button_UI("condDownloadButton")), 
    column(2)
  ),

  fluidRow(
    column(1),
    column(10, table_readonly_UI("infoTable")), 
    column(1)
  )
)

# Server ------------------------------------------------------------------

server <- function(input, output) {
  
  # how-to modal message -------------------------------------------
  observe({ 
    showModal( 
      modalDialog( 
        title = "How to Use the App", 
        easy_close = TRUE, 
        HTML(how_to_instructions),
        size = "l" 
      ) 
    ) 
  }) |> 
    bindEvent(input$how_to) 
  
  
  # gene table for selection -------------------------------
  gene_info <- table_single_selection_server("geneTable", gene_table)
  
  gene_qualifier <- reactive({
    gene_info()[,"gene_id"]
  })
  
  gene_name <- reactive({
    gene_info()[,"gene_name"]
  })
  
  gene_values <- reactive({
    gene_ids <- gene_table %>% filter(gene_name == gene_name()) %>%
      dplyr::pull(gene_id)
    SummarizedExperiment::assays(se)$log_tpm[gene_ids,] %>% as.data.frame()
  })
  
  
  # radio button for determining heatmap matrix ------------------------------
  # if gene_name is not unique, user selects what it plots, just that specific
  # gene id, or all gene_id of the gene_name TPM values (summed together per t)
  output$condRadioGeneIDName <- renderUI({
    req((gene_values() %>% nrow) > 1) 
    tagList(
      radioButtons( 
        inputId = "radio_gene_id_name", 
        label = tags$span(
          "Plot values of gene ID or gene name?",
          bslib::tooltip(
            bsicons::bs_icon("question-circle"),
            "The selected gene name is associated with multiple gene IDs in the 
            annotation source. Choose whether to visualise expression for the 
            selected gene ID individually or to aggregate expression (sum TPMs,
            then log transform) across all gene IDs sharing the selected gene name.",
            id = "tip",
            placement = "right"
          )
        ), 
        choices = list( 
          "Gene ID" = "id", 
          "Gene name" = "name"
        ),
        selected = character(0)
      )
    )
  })
  
  # final gene values for plotting ---------------------------------------------
  single_gene_values <- reactive({
    if((gene_values() %>% nrow) == 1) {
      gene_values()
    }
    else {
      req(input$radio_gene_id_name)
      switch (input$radio_gene_id_name,
        "id" = gene_values()[gene_qualifier(),] %>% as.data.frame(),
        "name" = aggregate_TPM_values(gene_values)
      )
    }
  })
  
  
  # temporal heatmap ---------------------------------------------------------
  heatmap_matrix <- reactive({
    temporal_heatmap_matrix_creation(single_gene_values(), 
                                     SummarizedExperiment::colData(se))})
  
  plot_title <- reactive(paste0("Logtpm of ", gene_name(), " over time"))
  
  heatmap_plot <- temporal_heatmap_server("heatmap", 
                                          heatmap_matrix = heatmap_matrix, 
                                          title = plot_title,
                                          row_ann = list(
                                            Gender = tc_metadata$timecourse$subject_gender,
                                            Race = tc_metadata$timecourse$subject_race,
                                            col = list(
                                            Gender = c("Female" = "yellow", 
                                                       "Male" = "lightblue"),
                                            Race = c("Caucasian" = "green", 
                                                     "African_American" = "orange", 
                                                     "Hispanic" = "pink",
                                                     "Asian" = "purple")
                                                  )
                                            ),
                                          legend_name = "Expression (logTPM)"
                                          )                                            


  # metadata table for reading ------------------------------
  table_readonly_Server("infoTable", tc_metadata$timecourse)
  
  
  # download button -----------------------------------------
  file_name <- reactive(paste0("temporal_heatmap_log_tpm_", gene_name(), ".png"))
  conditional_download_button_server("condDownloadButton", 
                            heatmap_plot, 
                            file_name, 
                            button_label = "Download logTPM heatmap")
  
}

# Run the application 
shinyApp(ui = ui, server = server)

