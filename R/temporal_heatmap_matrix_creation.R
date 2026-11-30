#' Creating temporal heatmap matrix
#'
#' From a named numeric that contains all the gene expression values, across all
#' protocol repeats and all times, you want to show it as a heatmap so that each
#' row is a time course and you can follow the progression of a gene's value 
#' over time, in each repeat. This function makes the matrix that will be given
#' to the heatmap plotting function (see examples for a matrix example).  
#'
#' @param single_gene_values - dataframe of gene values
#' @param coldata - DFrame, the return type of SummarizedExperiment::colData
#'
#' @returns dataframe with named rows (tc ids) and cols (time offsets) 
#' @export
#'
#' @examples 
#' temporal_heatmap_matrix_creation(
#' SummarizedExperiment::assays(se)$log2_tpm["Gene_A",] %>% as.data.frame(),
#' SummarizedExperiment::colData(se)
#'  )
#'           0         1         5        7        10
#' 1 10.116391  9.819578 10.843903 10.68368 11.804847
#' 2  9.012159 10.491076  8.814921 11.70787  8.850264
#' 3 10.991782 10.714107 11.195777 12.17459 10.400769
#' 4 10.426708  9.972208 11.108858 11.79432  9.238939
temporal_heatmap_matrix_creation <- function(single_gene_values, coldata) {
  # make into tibble with samples names and gene values as two columns
  single_gene_assay_tibble <- single_gene_values %>% 
    pivot_longer(everything(), names_to = "sample_id", values_to = "value") 
  
  # join gene values to sample info, by sample id
  all_info <- coldata %>% as.data.frame %>% 
    dplyr::inner_join(single_gene_assay_tibble, 
                      by = "sample_id")
  
  # convert into matrix tc x time_offset, with ages temporally ordered within tc
  # values are gene expr values in that tc at that age
  # col and row names are time offsets and tc ids
  all_info %>% dplyr::select(tc_id, time_offset, value) %>% 
    pivot_wider(names_from = time_offset, values_from = value) %>%
    tibble::column_to_rownames(var = "tc_id")
}