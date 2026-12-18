[![Latest Release](https://img.shields.io/github/v/release/KatStan/temporal-gene-expression-visualisation)](https://github.com/KatStan/temporal-gene-expression-visualisation/releases)

# Temporal gene expression visualisation
App created as part of my master's thesis with the goal of dynamically 
visualising any selected gene's expression over time, across multiple repeats.

**Purpose:** Imagine you have an experiment that requires you to follow the gene
expression levels over time. An example would be developing a protocol for stem 
cell differentiation and you collect gene expression data (bulk RNA-seq) in 
certain timepoints (e.g. 5 timepoints), over the course of the protocol. You 
will repeat this a few times, let's say 3 times. This leaves you with 5\*3 bulk 
RNA-seq samples and the questions: 
1) does this protocol behave the same way at the gene expression level?
2) how is each gene behaving over the course of the protocol?

This app allows for a quick **visual** comparison of any gene's expression 
patterns you are interested in, across time and in all repeats of the *same*
protocol, simultaneously.

## How to use
The app is hosted on Posit Connect Cloud and is accessible online [here](https://katarinas-temporal-gene-expression-visualisation.share.connect.posit.cloud/). To start, you can try searching for the CIART gene.  
The design doc is available online [here](https://katstan.github.io/temporal-gene-expression-visualisation/).

## On a personal note
This app was inspired by a common situation I had in my 1:1 supervisor meetings,
which was **not** including all the genes my supervisor might ask for on my static 
Powerpoint slides! I thought there had to be a better way to show my work in 
these short meetings, so I made an app where you could see the results for any
gene you wanted!

The app has been revamped for this repo, and in the process I've:  
- read the whole [mastering Shiny](https://mastering-shiny.org/) book from 
Hadley Wickham  
- written a design doc
- implemented R modules for reusability and scalability  
- automated deployment on Posit connect Cloud using GitHub Actions
- found out about GEOquery API and GEO's downtime 

## Data
The data chosen for the preview of this app is unrelated to my thesis work and 
is here solely as an example. The data comes from this work: 

Gu F, Gomez EC, Chen J, Buas MF, Schlecht NF, Hulme K, Kulkarni SV, Singh PK, 
O'Connor R, Ambrosone CB, Singh AK, Wang J. Genes Relevant to Tissue Response 
to Cancer Therapy Display Diurnal Variation in mRNA Expression in Human Oral 
Mucosa. J Circadian Rhythms. 2021 Jun 17;19:8. doi: 10.5334/jcr.213. 
PMID: 34221066; PMCID: PMC8231453.

The data cleaning steps I took and creation of my SummarizedExperiment object
similar to that in my thesis can be seen in the [get-data.R](get-data.R) script
