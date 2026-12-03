#' Creating aggregated gene values
#'
#' From a dataframe that contains all the log10(x+0.1) gene expression values, 
#' across all gene IDs that share the same gene name and all times, you want to 
#' aggregate all TPM values as if this were one gene, and return a log transformed
#' value suitable for plotting, per sample.  
#'
#' @param gene_values - dataframe of log transformed gene values
#'
#' @returns dataframe with 1 row, samples as columns 
#' @export
#'
#' @examples 
#' aggregate_TPM_values(gene_values)

aggregate_TPM_values <- function(gene_values) {
  stopifnot(is.reactive(gene_values))
  gene_values() %>% tibble::remove_rownames() %>% 
    # back to TPM values
    dplyr::mutate(across(everything(), \(x) 10^x-0.1 )) %>%
    # sum them all together, per sample (column)
    summarise(across(everything(), sum)) %>%
    # transform back 
    dplyr::mutate(across(everything(), \(x) log10(x+0.1) )) %>%
    as.data.frame()
}