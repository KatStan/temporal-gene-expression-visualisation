################################################################################
#'                      Single Selection Table Module
#' 
#' Shows information in table with a filter and pagination (n=6) enabled,
#' single-selection is enabled
#' 
#' Returns selected row (not id, the actual information of that row)
#' 
#' Implemented with DT
#'  
################################################################################



table_single_selection_UI <- function(id) {
  tagList(
    DT::DTOutput(NS(id,"dataTable"))
  )
}

# renders the selection table and returns the accessed row info
table_single_selection_server <- function(id, selection_table) {
  moduleServer(id, function(input, output, session) {
    output$dataTable <- DT::renderDT({
      DT::datatable(selection_table,
                    rownames = FALSE,
                    filter = "top",
                    selection = "single",
                    options = list(
                      pageLength = 6, 
                      class = "compact"
                    )
      )
    })
    
    gene_info <- reactive({
      # waiting for the gene to be selected
      req(input$dataTable_rows_selected)
      selection_table[input$dataTable_rows_selected,]
    })
    
    
  })
}