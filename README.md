# Population Structure of Nigerian Cattle Breeds Compared with International Dairy Breeds: a PCA of Published SNP Data

A re-analysis of published genome-wide SNP data.

Main finding: PCA separates European dairy taurines, Asian zebu and African taurine; the Nigerian zebu breeds cluster together, with Muturu (taurine) clearly apart, and Adamawa Gudali and Yakanaji showing the most within-breed spread.

## Aim
To describe the population structure of Nigerian cattle breeds in relation to international dairy breeds and reference breeds of known ancestry, using principal component analysis (PCA) of publicly available BovineHD SNP genotypes.

## Data
- **Source:** Bahbahani et al. (2017), *Frontiers in Genetics* 8:68, https://doi.org/10.3389/fgene.2017.00068
- **Dataset:** Dryad, https://doi.org/10.5061/dryad.38jp6 (CC0, public domain)
- **Genotypes:** Illumina BovineHD, about 778k SNPs (UMD3.1), PLINK .ped/.map format, 454 animals in the original dataset
- **Raw data are not included in this repository.** Download them from Dryad (see "How to reproduce").

### Animals analysed (283 of 454)

| Group | Breed | Animals |
|---|---|---|
| Nigerian | Adamawa Gudali | 23 |
| Nigerian | Bunaji | 22 |
| Nigerian | Red Bororo | 22 |
| Nigerian | Sokoto Gudali | 19 |
| Nigerian | Yakanaji | 12 |
| Nigerian | Muturu | 8 |
| International dairy | Holstein-Friesian | 59 |
| International dairy | Jersey | 32 |
| Reference | Nelore (Asian zebu) | 34 |
| Reference | Gir (Asian zebu) | 28 |
| Reference | N'Dama (African taurine) | 24 |

Wadara (2 animals) and Azawak (1) were excluded because of very small sample size. The East African breeds in the original dataset were excluded because they are outside the scope of this project. The reference breeds anchor the interpretation: Asian zebu, African taurine and European dairy taurine.

## Methods

**Software:** PLINK 1.9 (run in WSL/Ubuntu on Windows) and R with the readr, dplyr and ggplot2 packages.

1. **Data preparation** (`scripts/01_prepare_data.R`): converted to PLINK binary format, removed SNPs with unknown chromosome position, attached breed labels from the dataset's lookup table, and kept the 283 selected animals.
2. **Quality control and LD pruning** (`scripts/02_qc_ld.R`): autosomes only; SNP missingness below 5%; animal missingness below 10%; minor allele frequency of at least 1%. Of 735,297 autosomal SNPs, 13,674 were removed for missingness and 14,609 for low frequency, leaving 707,014 SNPs; no animals were removed (genotyping rate 0.9957). LD pruning used a window of 50 SNPs, a step of 5 SNPs and an r² threshold of 0.2, keeping 79,702 SNPs.
3. **PCA** (`scripts/03_pca.R`): PLINK `--pca` (20 components) on all 283 animals, then on the 106 Nigerian animals, then on the 98 Nigerian zebu animals (Muturu excluded). Plotted in R.

## Results

### PCA
Principal component analysis (PCA) was performed in PLINK 1.9 on 283 animals and 79,702 autosomal SNPs remaining after quality control and linkage-disequilibrium pruning. Percentages of variation are expressed relative to the first 20 components calculated by PLINK. The PCA of all animals (Figure 1) separated three major groups: European dairy taurines (Holstein and Jersey), Asian zebu references (Nelore and Gir), and the African taurine N'Dama, with PC1 and PC2 explaining 32.12% and 17.20% respectively. The five Nigerian zebu breeds clustered together, away from Holstein and Jersey, and the zebu breeds Nelore and Gir overlapped closely. Because these large between-group differences dominate PC1 and PC2, two further PCAs were run on subsets. The Nigerian-only PCA (106 animals, Figure 2) separated Muturu from the zebu breeds along PC1 (21.57%), consistent with Muturu being a taurine breed. Excluding Muturu (98 animals, Figure 3), Bunaji, Red Bororo and Sokoto Gudali overlapped strongly, whereas Adamawa Gudali and Yakanaji showed greater within-breed spread, extending along PC1 and PC2 respectively (7.87% and 7.01%). These patterns may reflect admixture, relatedness or substructure.

![Figure 1: PCA of all 283 animals: Nigerian, international dairy and reference breeds. Muturu points appear to be hidden beneath N'Dama points.](results/pca_pc1_pc2_colour.png)

![Figure 2: PCA of the 106 Nigerian animals, showing Muturu separated from the zebu breeds](results/pca_nigerian_only.png)

![Figure 3: PCA of the 98 Nigerian zebu animals (Muturu excluded)](results/pca_zebu_only.png)

## Limitations
- Muturu has only 8 animals and Yakanaji only 12, so results for these breeds are less reliable.
- Sample sizes differ between breeds.
- The BovineHD chip was designed mainly from taurine breeds, so some ascertainment bias is possible, especially for zebu and African breeds.
- Only six Nigerian breeds are represented, and the animals were not sampled for this project.
- PCA percentages are relative to the first 20 components, not to total genetic variation.
- Ancestry proportions, heterozygosity and Fst were not estimated, so the interpretation of the Adamawa Gudali and Yakanaji spread remains tentative.
- This is a re-analysis of published data with a different question from the original paper. It does not replace the original study.

## Repository structure
```
scripts/   R scripts, numbered in the order they are run
config/    breeds_selected.csv (breeds used and their groups)
results/   figures and tables
data/      not uploaded (raw genotype files are too large)
```

## How to reproduce
1. Download the dataset from Dryad (https://doi.org/10.5061/dryad.38jp6).
2. Create a folder named `data/` in the project, place the genotype files in it, and rename them `cattle_hd.ped` and `cattle_hd.map`.
3. Save the breed lookup table from the Dryad README as `data/breeds_table.txt` (tab-separated, with the columns id, sex and breed).
4. Install R, PLINK 1.9 and the readr, dplyr and ggplot2 packages. The scripts call PLINK as `wsl plink1.9` (Windows with WSL); on Linux or macOS, replace `wsl plink1.9` with `plink1.9` or `plink`.
5. Open the project in RStudio and run the scripts in `scripts/` in numerical order.


## Reference
Bahbahani H, et al. (2017). Signatures of selection for environmental adaptation and zebu x taurine hybrid fitness in East African Shorthorn Zebu. *Frontiers in Genetics* 8:68. https://doi.org/10.3389/fgene.2017.00068