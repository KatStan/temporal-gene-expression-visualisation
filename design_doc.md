---
output: 
  html_document:
    toc: true
    toc_float: true
    toc_depth: 3
    css: styles.css
title: 'Design document: Temporal gene expression visualisation app'

    
---


**Author:** Katarina Stankovic

## Overview and objectives

**Purpose:** Imagine you have an experiment that requires you to follow the gene expression levels over time. An example would be developing a protocol for stem cell differentiation and you collect gene expression data (bulk RNA-seq) in certain timepoints (e.g. 5 timepoints), over the course of the protocol. You will repeat this a few times, let's say 3 times. This leaves you with 5\*3 bulk RNA-seq samples and the questions: \
1) does this protocol behave the same way at the gene expression level?\
2) how is each gene behaving over the course of the protocol?

This app allows for a quick **visual** comparison of any gene's expression patterns you are interested in, across time and in all repeats of the protocol, simultaneously.

**Target users:** \
Scientists, research assistants, PhD students, bioinformaticians, etc. whoever acquires temporal bulk RNA-seq data from a protocol repeated several times and wants quick insights to make better decisions in optimising the protocol.

**Objectives:** \

- Enables visualisation of one dynamically, user selected, gene's expression values across all time points and repeats of a protocol\
- Accommodate ambiguous gene annotations through individual or aggregated gene ID expression. \
- Provide access to gene and protocol repeat metadata, with downloadable visualisations.

**Scope:** \
First version: \

- only gives a heatmap as a visualisation \
- works on preloaded data \

Next version will have: \

- a toggle view that allows a heatmap, or a line chart, or both side by side, with individual downloading features \
- an upload dataset functionality, to explore your own data

## User requirements

The app allows users to swiftly see a gene's behaviour over the time of a protocol, across all repetitions of the protocol. No code writing is expected.

The users should be able to select a gene from a list that dynamically displays the visualisation with data that corresponds to the selected gene.

Requirements:\

- shall select only one row from displayed list of gene IDs with metadata\
- shall search and filter for a gene from the displayed list based on all columns present (gene name and associated metadata)\
- shall see a heatmap after selecting a gene, either immediately if its gene name maps to a single gene ID, or after selecting an expression option if its gene name maps to multiple gene ID
- if the selected gene has a name that maps into multiple gene IDs, user will have the option of selecting whether they wish to see the gene ID values, or an aggregated expression value calculated across all gene IDs sharing the gene name of the selected table row
- shall be able to download heatmap as image as soon as heatmap is visible\
- shall see a table of searchable and filterable protocol repeat metadata, regardless of gene selection

## User interface design

**Overall layout:**

The top will hold the title.  \
Underneath the top:  
- The left panel will hold a searchable and filterable gene table containing metadata. Below it, a radio button selection will conditionally show only when a gene is selected that has multiple IDs to the gene name, with a question mark tooltip that on hover shows a more detailed explanation of what this represents. \
- The main panel holds the visualisation(s) and download button(s) below \
The lower panel contain the metadata on repeat protocols.

##### **Wireframe:** {.tabset}

  
###### Initial layout
![](static/design_doc_images/wireframe/initial_layout.png) 


###### Select gene
A gene with a unique gene name is selected:  

![](static/design_doc_images/wireframe/selected_gene.png)

###### Multiple gene IDs
A selected gene name is associated with multiple gene IDs (see [Data and processing](#sec-data-proc)); the expression-choice radio buttons are displayed:  

![](static/design_doc_images/wireframe/selected_gene_name_with_multiple_ids.png)

###### Hover tooltip
Tooltip explaining the individual versus aggregated expression options:


![](static/design_doc_images/wireframe/tooltip_hover_explaning_id_vs_name.png)


###### Selected option
An expression option has been selected and the corresponding heatmap is displayed:

![](static/design_doc_images/wireframe/selected_id_vs_name.png)

##### {.unlisted .unnumbered}


**Inputs:** \

- Gene table: single-selectable table that showcases gene name and metadata, all searchable and filterable. The table columns will be all the columns in the main data's row metadata (see [Data and processing](#sec-data-proc)), that hold all the genes present in the data. The table will be paginated, allowing the user to see the next genes by advancing to the next page, and the default amount listed is 6, and has the option to be changed.

- Conditional selection gene ID vs gene name: a conditional radio button with the options "Gene ID" and "Gene Name", that will determine what values are used in the plot. The radio button will only show when the selected gene row holds a gene name that is not unique in the table (see [Data and processing](#sec-data-proc)). Next to the question "Plot values of gene ID or gene name?", there will be a tooltip explaining why the tooltip has showed up and what each button selection leads to, saying: "The selected gene name is associated with multiple gene IDs in the annotation source. Choose whether to visualise expression for the selected gene ID individually or to aggregate expression (sum TPMs, then log transform) across all gene IDs sharing the selected gene name.". The radio button has no default value. Only after a value has been selected, will a plot be displayed. When changing the gene, the radio button will not hold the previous value, but will treat the new selected row as a new gene to evaluate.



**Outputs:** \

- Title: "Choose your gene, get a logTPM view over time!" \

- Temporal gene visualisation: heatmap whose rows are protocol repeats, columns that are samples ordered temporally. The rows will be named by the protocol ID on the left, the columns by the offset from the beginning of the protocol on the bottom. The data is not scaled, and there is only protocol repeat (row) hierarchical clustering with a dendrogram visible. Row labels identify the protocol repeats. The plot title will be: "Logtpm of {gene_name} over time". There will be a legend present on the right for the heatmap gradient named "Expression (logTPM)", and a legend for metadata annotation. Metadata annotation will only be for the rows, showing information about the subjects/repeats. \

- Download button: The downloaded PNG shall reproduce the currently displayed heatmap (including title and legends) to be downloaded as .png. Default filename will be "temporal\_{visual-type}\_log_tpm\_{gene_name}.png",  \

- Protocol repeat metadata table: Each protocol repeat has its own metadata e.g. protocol ID, date/time when the protocol started, who executed the protocol, any materials/flask/tube IDs used etc. All of this is tabular data that will be displayed as a searchable, filterable table. It shall be scrollable vertically.

## Data and processing {#sec-data-proc}

**Data sources:**\
For version 1, there will be a pre-provided dataset in the form of  SummarizedExperiment in the app's directory that will be loaded into the R environment by this app. The object comes from a specific cleaning script. The app will not modify the object.

**Key variables:**\
The layout of the SummarizedExperiment is as follows:

![](static/design_doc_images/se_layout.png)


**Data mapping**:\

The SummarizedExperiment *se* holds one assay (row-named and col-named matrix) named *logTPM*, whose rows represent genes and columns represent specific samples. Also, *se* holds *colData* and *rowData*, row-named and col-named matrices representing metadata on, respectively, genes and samples. It also has experiment-wide metadata stored in a named list called *metadata*, where the timecourse specific metadata is in *metadata\$timecourse*. A timecourse is defined as a chronologically ordered list of samples from one subject/protocol repeat, where a row in *metadata\$timecourse* describes one timecourse (subject/protocol repeat). The data is guaranteed to have the same number of timepoints at the same time offsets for all subjects (repeats), without missing values and each unique time offset corresponds to exactly one sample per protocol repeat. \
Specifics: 

- Each cell in *logTPM* assay represents a $log_{10}(x+0.1)$, where x is the original TPM value of gene expression for that gene(row) and sample(column) \
- rowData represents metadata on the genes (assay rows) and are connected to the assay via the same rownames \ 
- colData represents metadata on the samples (assay columns) and are connected to the assay via rownames(colData) = colnames(assay) \
- Protocol repeat metadata table (output) will show the whole metadata$timecourse \
- Gene table (input) will show the whole rowData \
- Conditional radio button:  
  - Each row in the gene table represents a gene ID and its associated gene name, where gene ID-gene name pairs are unique, but not all gene names are unique. A gene name can have multiple gene IDs, due to ambiguous annotations from the annotation source, including cases where genes at different genomic locations have been assigned the same name. This leads to ambiguity as to what the user wishes to visualise. \
  - When a user selects a gene that has a nonunique name, the user can choose whether to plot the values of the corresponding gene ID, or an aggregated value of all gene IDs of the selected gene name. Aggregation is performed independently for each sample as follows: \
    - For each sample, the corresponding logTPM values are first transformed back into TPM values using $TPM=10^x-0.1$. These TPM values are summed across all gene IDs that have the same selected gene name, and then the sum is transformed further: $log_{10}(TPM_{sum} + 0.1)$. Aggregation is performed independently for each sample. Only after the transformation should these values be plotted. Do not sum logTPM values directly. \
- Each heatmap cell represents the logTPM expression value for the selected gene ID or the aggregated expression across matching gene IDs, for one sample. \
- Expression values are displayed without additional scaling or transformation. \
- Heatmap rows represent protocol repeats, row labels identify the protocol repeats; columns represent samples ordered numerically by time offset \
- The relationship between samples, timepoints and protocol repeats is defined in colData of a specific sample. Each sample belongs to one individual i.e. timecourse denoted with tc_id in both colData and metadata$timecourse. The timing of sample collection is found in *time_offset* as a numeric value representing how much time has passed since the beginning of the protocol, expressed in hours. \ 
- Heatmap row names come from tc_id, column names from *time_offset* \
- Metadata annotation shown on heatmap will be information found in *subject_gender* and *subject_race*, row annotations associated with protocol repeats


## Server and reactive logic
```

| User action or condition          | App behaviour                          |
|-----------------------------------|----------------------------------------|
| No gene selected                  | Heatmap and download button are        |
|                                   | hidden.                                |
|-----------------------------------|----------------------------------------|
| User selects a gene associated    | Heatmap is generated and displayed.    |
| with one gene ID                  |                                        |
|-----------------------------------|----------------------------------------|
| User selects a gene associated    | Expression-choice radio buttons        |
| with multiple gene IDs            | appear. The heatmap remains hidden     |
|                                   | until the user makes a choice.         |
|-----------------------------------|----------------------------------------|
| User selects an expression option | Heatmap and download button are        |
|                                   | displayed, using the selected          |
|                                   | expression option.                     |
|-----------------------------------|----------------------------------------|
| User selects a different gene     | The previous expression choice is      |
|                                   | hidden, and the app evaluates the      |
|                                   | new gene selection.                    |
|-----------------------------------|----------------------------------------|
| User clicks the download button   | The currently displayed heatmap is     |
|                                   | downloaded as a PNG file.              |
|-----------------------------------|----------------------------------------|

```
**Reactive dependencies:**\

- a selection of the gene via row selection of gene table determines whether an additional user choice (radio button selection) is needed. \
- the visualisation and download functionality are displayed once all required selections have been made and the visualisation has been generated successfully \
- the change in gene selection results in an immediate change/update to the visualisation \
- when no gene is selected (default landing page state), no visualisation nor download button are present

**Error handling:**\

- As the data has been cleaned before arriving to the app, no gene should cause a problem

## Technical architecture

**R and package requirements:**\
The application will be developed in R using the Shiny framework.

The app will use SummarizedExperiment to access the preprocessed gene expression data. The SummarizedExperiment is loaded once at application startup and reused across user sessions. Additional packages will be selected for heatmap generation, searchable and filterable tables, and PNG export. 

- R: 4.5.2\
- shiny: 1.14.0\
- ComplexHeatmap
- DT: 0.34.0

**File structure:**\
app/  \
├── app.R \
├── R/   \
│   └── aggregate_TPM_values.R \
│   └── get-data.R \
│   └── module_button_conditional.R \
│   └── module_table_readonly.R  \
│   └── module_table_single_selection.R \
│   └── module_temporal_heatmap.R \
│   └── temporal_heatmap_matrix_creation.R \
├── data/    \
│   └── GSE186805/  \
│   └── test_se_bulk_rna.rds  \
├── static/ \
│   └── design_doc_images/  \
├── renv/ \
├── renv.lock \
├── design_doc.Rmd \
├── README.md \



**Deployment environment:**\
The initial version will be developed and tested locally.

The final deployment environment will be Posit Connect Cloud, with GitHub Actions for automated deployment.

**Performance requirements:**\

For the expected dataset size (up to 60,000 genes and 30 samples), gene selection, heatmap generation and PNG export should complete within acceptable response times. Performance will be evaluated using the actual dataset during testing. Specific response-time targets will be established if testing identifies a need for them.

The dataset will be loaded when the app starts, rather than reloaded each time a gene is selected.



## Testing and acceptance criteria

**Definition of done:**\

- Initial screen will load with the title, gene table and protocol repeats metadata only \
- gene table will have 6 rows showing initially, with the options of changing that number, searching and filtering appropriately responding \
- only one row is selectable at a time in the gene table\
- protocol repeats metadata will be scrollable vertically, with search and filter appropriately responding\
- on selecting the gene (a row) that has a unique gene name, the heatmap shows, along with the button for the option to download the .png with the default naming for the file showing\
- on selecting the gene (a row) that does not have a unique gene name, a radio button with 2 choices and a label with a tooltip providing more information appears, with no preselected value, and no visualisation displayed \
- the heatmap shows the correct values associated with the selected gene and conditional aggregation choice, has time offsets temporally ordered and has time offsets on the bottom and protocol ids as row names on the left, with a legend for the heatmap gradient, named "Expression (logTPM)" and row metadata annotation, with row clustering and a dendrogram visible \
- on selecting another gene, the heatmap changes to the appropriate gene, or clears the radio button selection and heatmap

## Future improvements

Next version(s) will: \

- a toggle view will allow a heatmap, or a line chart, or both side by side, with individual downloading features \
- have an upload dataset functionality, to explore your own data

