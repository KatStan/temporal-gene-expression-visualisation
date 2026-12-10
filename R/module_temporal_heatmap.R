################################################################################
#'                      Heatmap Visualisation Module
#' 
#' Creates ComplexHeatmap object from heatmap matrix for plotting and visualises
#' as heatmap plot with row clustering (no column clustering)
#' Row annotation is supported by optionally passing a list of key-value pair 
#' arguments for ComplexHeatmap::rowAnnotation
#'
#' Returns ComplexHeatmap object (e.g. downloading)
#'  
################################################################################


temporal_heatmap_UI <- function(id) {
  tagList(
    plotOutput(NS(id, "heatmap"), height = "500px")
  )
}



# has output$ for rendering plot and returns the ComplexHeatmap object
# row_ann is a list of arguments for ComplexHeatmap::rowAnnotation
temporal_heatmap_server <- function(id, heatmap_matrix, title, row_ann=NULL, legend_name){
  stopifnot(is.reactive(heatmap_matrix))
  stopifnot(is.reactive(title))
  
  moduleServer(id, function(input, output, session) {
    # heatmap of selected gene
    heatmap_plot <- reactive({
      req(heatmap_matrix())
      
      ComplexHeatmap::Heatmap(
        as.matrix(heatmap_matrix()),
        cluster_rows = TRUE,
        show_row_names = TRUE,
        cluster_columns = FALSE,
        show_heatmap_legend = TRUE, 
        left_annotation = if (!is.null(row_ann)) 
          do.call(ComplexHeatmap::rowAnnotation, row_ann),
        column_title = title(),
        column_title_gp = grid::gpar(fontsize = 18),
        name = legend_name,
        heatmap_legend_param = list(title_position = "lefttop-rot")
      )
    })
    
    output$heatmap <- renderPlot({
      heatmap_plot()
      
    })
    
    heatmap_plot
  })
}