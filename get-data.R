################################################################################
#' Accessing 
#' https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE186805
#' Bulk Rna seq every 4h in 24h (6 timepoints), 11 healthy individuals
#' Illumina NovaSeq 6000 (Homo sapiens)
#' Human oral mucosa samples
#' Paper: https://pubmed.ncbi.nlm.nih.gov/34221066/
#'
#' Supplementary files include TPMs from Salmon 
#' Series Matrix file contains metadata around the samples
################################################################################

library(tidyverse)

################################ Acquire Data ##################################

# The Series Matrix file containing info on the samples themselves
GSE186805_metadata <- GEOquery::getGEO('GSE186805')

# The (supplementary) data including the TPMs returned from Salmon 
suppl_data_status <- GEOquery::getGEOSuppFiles(GEO='GSE186805',
                                               baseDir = "data/")

# Load the TPM data, here that is the first listed filepath
tpm_data <- readr::read_csv(suppl_data_status$filepath[1],)


############################# Clean TPM Data ###################################


# Check and clean as necessary:
tpm_data %>% colnames() 
# [1] "...1"      "Symbol"    "201832C01" "201832C02"

tpm_data %>% dplyr::select(c("...1", "Symbol")) %>% head() 
# ...1              Symbol
# <chr>             <chr> 
#   1 ENSG00000210196.2 MT-TP 
#   2 ENSG00000198727.2 MT-CYB


# Rename 
tpm_data <- tpm_data %>% dplyr::rename(gene_id = "...1" ,
                                       gene_name = "Symbol")

non_sample_colnames <- c("gene_id", "gene_name")
sample_colnames <- tpm_data %>% colnames() %>% setdiff(non_sample_colnames)


# Are the TPMs logged? Check via sum per column adding up to 1mil and max <100
# I report log in the app, so log transform if necessary

colSums(tpm_data[sample_colnames[3:5]])
# 201832C03 201832C04 201832C05 
# 999999.9 1000000.2 1000000.7

max(tpm_data[sample_colnames])
# 354342

# Matching publication analysis: log10 only the tpm data, correction const 0.1 
log_tpm_data <- log10(tpm_data[sample_colnames]+0.1)

# add back the info columns
log_tpm_data <- tpm_data[non_sample_colnames] %>% 
                    dplyr::bind_cols(log_tpm_data) 

###################### Clean Metadata ##########################################

# Is the metadata in a nice state?
class(GSE186805_metadata)
# [1] "list"
length(GSE186805_metadata)
# [1] 1

GSE186805_metadata <- GSE186805_metadata[[1]]

raw_metadata_df <- Biobase::pData(GSE186805_metadata)

# Add new col of time offset corresponding to timepoints 1..6, as each timepoint
# represents a 4h mark in 24h 
# Add column of 0 4 8 12 16 20 corresponding to 1..6
raw_metadata_df <- raw_metadata_df %>% 
  dplyr::mutate(time_offset = (as.numeric(`time point:ch1`) -1) * 4) 
                            

###################### Make SummarizedExperiment ###############################

#' SummarizedExperiment Design choices:
#' - assay(s) will be gene_id x samples; rownames = gene_id, colnames = sample_id
#' - 1 assay:  (can be expanded in future)
#' - logtpm
#' 
#' - rowData: gene_id (also as rownames), 
#'            gene_name 
#'            gene_type 
#'            
#' - colData: 
#' necessary: 
#'            sample_id (also as rownames),
#'            tc_id: tc_id it belongs to, "subject:ch1" holds the ID
#' optional i.e. anything else the data has, for GSE186805 we will include:
#'            "geo_accession"
#'            "type"
#'             "channel_count"
#'             "source_name_ch1"       
#'             "organism_ch1"           
#'             "characteristics_ch1"    
#'             "characteristics_ch1.1"
#'             "characteristics_ch1.2"  
#'             "characteristics_ch1.3"  
#'             "characteristics_ch1.4"  
#'             "characteristics_ch1.5"  
#'             "molecule_ch1"           
#'             "extract_protocol_ch1"   
#'             "extract_protocol_ch1.1" 
#'             "taxid_ch1"              
#'             "data_processing"        
#'             "data_processing.1"      
#'             "data_processing.2"      
#'             "data_processing.3"     
#'             "data_processing.4"      
#'             "data_processing.5"      
#'             "data_processing.6"      
#'             "data_processing.7"      
#'             "platform_id"          
#'             "data_row_count"         
#'             "instrument_model"       
#'             "library_selection"      
#'             "library_source"         
#'             "library_strategy"      
#'             "relation"               
#'             "relation.1"             
#'             "supplementary_file_1"   
#'             "age:ch1"                
#'             "gender:ch1"            
#'             "organ:ch1"              
#'             "race:ch1"               
#'             "subject:ch1" - is renamed to necessary tc_id        
#'             "time point:ch1"   
#'             time_offset
#'              
#' - metadata: tc_id: populated via "subject:ch1"
#'             subject_age: populated via age:ch1 
#'             subject_gender: populated via gender:ch1   
#'             subject_race: populated via race:ch1
#'             sample_site: populated via organ:ch1 
#'             source: populated via source_name_ch1
#'             organism: populated via organism_ch1 
#'             age_ordered_sample_ids
#'             


# make assay -------------------------------------------------------------
log_assay <- log_tpm_data %>% column_to_rownames("gene_id") %>%
  dplyr::select(!c("gene_name")) 

stopifnot(has_rownames(log_assay))

# make tc metadata -------------------------------------------------------

tc_metadata_without_ordered_samples <- raw_metadata_df %>% 
  tibble::remove_rownames() %>%
  dplyr::select(`subject:ch1`,
                `age:ch1`,
                `gender:ch1`,
                `race:ch1`,
                `organ:ch1`,
                source_name_ch1,
                organism_ch1) %>%
  dplyr::rename(tc_id = `subject:ch1`,
                subject_age = `age:ch1`,
                subject_gender = `gender:ch1`,
                subject_race = `race:ch1`,
                sample_site = `organ:ch1`,
                source = source_name_ch1,
                organism = organism_ch1) %>%
  dplyr::distinct()
  
# acquire a concatenated string of sample IDs that belong to one tc, ordered
# by time offset
ordered_samples <- raw_metadata_df %>% 
  tibble::remove_rownames() %>%
  dplyr::select(all_of(c("title",
                         "subject:ch1",
                         "time_offset"))) %>%
  arrange("subject:ch1", time_offset) %>%
  group_by(`subject:ch1`) %>%
  summarise(
    age_ordered_sample_ids = paste(title, collapse = ", "),
    .groups = "drop"
  )

tc_metadata <- tc_metadata_without_ordered_samples %>% 
  left_join(ordered_samples, by = join_by(tc_id == `subject:ch1`))

stopifnot(!has_rownames(tc_metadata))

metadata <- list()
metadata$timecourse <- tc_metadata

# make coldata -----------------------------------------------------------
coldata <- raw_metadata_df %>% remove_rownames() %>% 
  dplyr::rename(sample_id = title,
                tc_id = `subject:ch1`) %>% 
  dplyr::select(!c("status",
                    "submission_date",
                    "last_update_date") &
                   !starts_with("contact"))

rownames(coldata) <- coldata[,"sample_id"]

stopifnot(rownames(coldata) == colnames(log_assay))

# make rowdata ------------------------------------------------------------
rowdata_genes <- log_tpm_data %>% as.data.frame() %>%
  dplyr::select(all_of(non_sample_colnames))

# Add protein-coding info 

# check annotated genome version used in workflow
unique(raw_metadata_df["data_processing.4"])
#GSM5661379 Salmon (v0.13.1) using GRCh38 GENCODE transcripts (v25)

# As biomart is no longer supported, will use gtf file of v25
# Since I don't know if they used the main or superset gene annotation,
# I will acquire both, find all those gene IDs mentioned *only* in the superset
# and check whether they exist in the rowdata
# If they do exist, they used the superset, otherwise, use main annotation gtf
url_gtf_v25_main <- "https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_25/gencode.v25.annotation.gtf.gz"
gtf_v25_main <- rtracklayer::readGFF(url_gtf_v25_main)

url_gtf_v25_superset <- "https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_25/gencode.v25.chr_patch_hapl_scaff.annotation.gtf.gz"
gtf_v25_superset <- rtracklayer::readGFF(url_gtf_v25_superset)

unique_gtf_v25_superset <- gtf_v25_superset["gene_id"] %>% unique
unique_gtf_v25_main <- gtf_v25_main["gene_id"] %>% unique

# row IDs of all unique gene ID rows of the superset that are not in the main
gene_row_ids_of_interest <- !(unique_gtf_v25_superset$gene_id %in% unique_gtf_v25_main$gene_id)
# actual gene IDs that are only in the superset
gene_ids_of_interest <- unique_gtf_v25_superset$gene_id[gene_row_ids_of_interest]

# let's select for them in our data
# with a control gene ID added, that I positively know is in there
control_id <- "ENSG00000198786.2"
rowdata_genes$gene_id[rowdata_genes$gene_id %in% c(gene_ids_of_interest, control_id)]
# [1] "ENSG00000198786.2"

# No gene IDs specific to the superset are in the rowdata, so using main anno

# extract only genes from gtf (there are e.g. exons with the same gene id)
gtf_v25_main_genes <- gtf_v25_main %>% dplyr::select(all_of(c("type",
                                                             "gene_id", 
                                                             "gene_type"))) %>%
                                        dplyr::filter(type == "gene")
  
rowdata <- rowdata_genes %>% left_join(gtf_v25_main_genes, by = "gene_id") %>%
  dplyr::select(-type)

rownames(rowdata) <- rowdata[,"gene_id"]

stopifnot(rownames(rowdata) == rownames(log_assay))

 

# combine it all together --------------------------------------------------
se <-
  SummarizedExperiment::SummarizedExperiment(
    assays = list(log_tpm = log_assay),
    rowData = rowdata,
    colData = coldata,
    metadata = metadata
  )

saveRDS(se, "data/test_se_bulk_rna.rds")












