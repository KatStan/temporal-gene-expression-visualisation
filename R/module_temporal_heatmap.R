temporal_heatmap_UI <- function(id) {
  tagList(
    plotOutput(NS(id, "heatmap"), height = "500px")
  )
}



# has output$ for rendering plot and returns the ComplexHeatmap object
# row_ann is a list of arguments for ComplexHeatmap::rowAnnotation
temporal_heatmap_server <- function(id, heatmap_matrix, title, row_ann, legend_name){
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
        show_heatmap_legend = TRUE, #
        # scale = "none",
        # cellwidth = 45, 
        # cellheight = 20,
        # fontsize = 14, 
        left_annotation = do.call(
          ComplexHeatmap::rowAnnotation,
          row_ann
          ),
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