# 2026 November 30 Concepts in Parasitology Genomics II materials

To access the slides that accompanies this workshop: [Slides for Workshop](https://kirstymccann.github.io/2026_CiP_pfal_outbreak_slides/Population_Genomics_Workshop_slides.html#/title-slide)


## Contents
- `metadata_samples.txt` - this file contains the name of the dataset samples and information recording the collection site, country and if there are any drug resistant mutations present.
- `SEA_180snp_DR.vcf` - Southeast Asia dataset
- `AFR_180snp.vcf` - African datatset

## Disclaimer

**Simulated data and scenario for teaching only.** The scenario is fictional and is not evidence of an actual outbreak or malaria-free status in the stated location. The genotype and resistance datasets are synthetic; conclusions must not be applied to public health decisions.

## The Scenario

In early 2026, an unexpected cluster of approximately 200 *Plasmodium falciparum* malaria cases was reported in a simulated district of Namibia that had previously achieved malaria-free status in 2019. The district attracts international tourists, while cross-border movement, particularly from Angola, also creates opportunities for importation. Surveillance teams are investigating three hypotheses:

- **Local resurgence:** parasites persisting or circulating locally.
- **Regional importation:** introduction from neighbouring African populations.
- **Long-distance importation:** introduction from outside Africa.

To investigate, all cases were genotyped using a global **180-SNP barcode**, providing a compact yet highly informative set of markers for population structure, relatedness, and transmission inference.

The team genotyped 200 Namibian outbreak samples and reference samples from Africa and Southeast Asia using a common 180-SNP barcode. You have two VCF files and sample metadata. Which genetic evidence supports or challenges each hypothesis?

Genetic similarity can support a hypothesis about ancestry, but cannot independently establish the direction of parasite movement or the place of infection. Discuss travel history, sampling bias, and unsampled populations.

## How to use this workshop?

**1. Clone this repository**
- Open Terminal (Mac/Linux) or PowerShell (Windows), then run:
- git clone https://github.com/KirstyMcCann/2026Nov30_Concepts_in_Parasitology_GenomicsII_materials.git
- Then move into the project folder:
- cd 2026Nov30_Concepts_in_Parasitology_GenomicsII_materials

OR

**Option 2 — download as ZIP**

- Go to the GitHub repository page
- Click Code (green button)
- Click Download ZIP
- Extract the ZIP file locally


**2. Install Required Software**
- You will need at least:
  - R (version 4.2 or later): [https://cran.r-project.org/]
  - RStudio Desktop: [https://posit.co/download/rstudio-desktop/]

**3. Install Required R Packages**

Start RStudio

The required packages are:
- rmarkdown — running the workshop document
- knitr — executing and displaying R code chunks
- ggplot2 — data visualisation
- ape — phylogenetic analysis and neighbour-joining trees
- adegenet — population genetic analyses, including DAPC

Recommended installation method
- Open the workshop project folder.
- Locate and open setup.R.
- Click Source to run the entire script.
The script will check which packages are already installed and install any missing packages.

Alternative: manual installation
If you experience difficulties running setup.R, copy the following code into the RStudio Console:
install.packages(
  c("rmarkdown", "knitr", "ggplot2", "ape", "adegenet"),
  repos = "https://cloud.r-project.org"
)

**4. Check the Data Files**


All required input files are provided in the `data/` folder:

```
data/
├── metadata_samples.txt
├── SEA_180snp_DR.vcf
└── AFR_180snp_DR.vcf
```

These files contain simulated Plasmodium falciparum genotypes and associated sample metadata.

**Important**: Keep the original filenames and folder structure. The RMarkdown uses relative file paths to locate the data.

**5. Open and run the workshop**

1. Open RStudio and set the working directory to the workshop folder.
2. Open the workshop .Rmd file.
3. Run the code chunks sequentially using the green Run buttons.
4. You can also use Knit to generate an HTML report, although running individual chunks is recommended during the practical session.

**Troubleshooting**: If you encounter an error, check that you have run the preceding code chunks, installed the required packages, and opened the workshop from the correct working directory.

## **Credits**

Developed and maintained by Dr Kirsty McCann for teaching 2026 Concepts in Parasitology Course - Genomics II in R.

