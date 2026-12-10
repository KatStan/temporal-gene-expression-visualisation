################################################################################
#'                      Conditional Button Module
#' 
#' Conditional download button as the button renders only when there is a plot 
#' ready for download
#' 
#' Currently, the module expects a ComplexHeatmap plot, but will support more
#' plotting objects
#' ToDo: have a drawing function argument be called in content(file) to
#' enable support for different visualisation objects 
#'  
################################################################################


conditional_download_button_UI <- function(id){
	tagList(
		uiOutput(NS(id,"condDownloadButton"))
	)
}

# button shows up when there is a plot to download
# this is specific for a Complex Heatmap plot download
# ToDo: have an argument be a drawing function to be called in content(file)
# file_name is reactive as it contains info of the specific visual being 
# downloaded
conditional_download_button_server <- function(id, plot, file_name, button_label) {
	stopifnot(is.reactive(plot))
	stopifnot(is.reactive(file_name))
	stopifnot(!is.reactive(button_label))
	
	moduleServer(id, function(input, output, session) {
		output$condDownloadButton <- renderUI({
			req(plot())
			downloadButton(NS(id, "downloadVis"), button_label)
		})
  
		output$downloadVis <- downloadHandler(

			filename = function() { file_name() },
			content = function(file) {
				png(file, width = 1600, height = 1200, res = 200)
				ComplexHeatmap::draw(plot())  
				dev.off()
			}
		)
	})
}


