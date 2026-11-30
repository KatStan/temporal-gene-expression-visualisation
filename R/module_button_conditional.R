
conditional_download_button_UI <- function(id){
	tagList(
		uiOutput(NS(id,"condDownloadButton"))
	)
}

# button shows up when there is a plot to download
# this is specific for a Complex Heatmap plot download
# ToDo: have an argument be a drawing function to be called in content(file)
conditional_download_button_server <- function(id, plot, file_name, button_label) {
	stopifnot(is.reactive(plot))
	stopifnot(is.reactive(file_name))
	stopifnot(!is.reactive(button_label))
	
	moduleServer(id, function(input, output, session) {
		output$condDownloadButton <- renderUI({
			req(plot())
			downloadButton(NS(id, "downloadHm"), button_label)
		})
  
		output$downloadHm <- downloadHandler(

			filename = function() { file_name() },
			content = function(file) {
				png(file, width = 1600, height = 1200, res = 200)
				ComplexHeatmap::draw(plot())  
				dev.off()
			}
		)
	})
}


