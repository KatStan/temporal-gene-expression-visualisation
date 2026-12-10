################################################################################
#'                      Read-only Table Module
#' 
#' Shows information in table with a filter enabled and no pagination, just
#' vertical scrolling
#' 
#' Implemented with DT
#'  
################################################################################


table_readonly_UI <- function(id) {
  tagList(
    DT::DTOutput(NS(id,"infoTable"))
  )
} 

table_readonly_Server <- function(id, table_data) {
  moduleServer(id, function(input, output, session) {
    
    output$infoTable <- DT::renderDT({
      DT::datatable(
        table_data,
        rownames = FALSE,
        filter = "top",
        options = list(
          paging = FALSE, # Disable pagination
          scrollCollapse = TRUE,
          scrollY = "20vh",
          class = "compact",
          pageLength = 3
        )
      )
    })
    
  })
}