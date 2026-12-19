# Clear workspace
rm(list = ls())

# Show my working folder
getwd()

# Check that the selected PLINK files exist
list.files("data", pattern = "selected")

# Run PLINK QC
system("wsl plink1.9 --cow --allow-no-sex --nonfounders --bfile data/cattle_hd_selected --autosome --geno 0.05 --mind 0.1 --maf 0.01 --make-bed --out data/cattle_hd_qc")

# Count the number of animals remaining after quality control
cat("Animals after QC:", nrow(read.table("data/cattle_hd_qc.fam")), "\n")

# Count the number of SNP markers remaining after quality control
cat("SNPs after QC:", length(readLines("data/cattle_hd_qc.bim")), "\n")

# Count the number of animals belonging to each breed
table(read.table("data/cattle_hd_qc.fam")$V1)

# Identify SNPs to retain through LD pruning
system("wsl plink1.9 --cow --allow-no-sex --nonfounders --bfile data/cattle_hd_qc --indep-pairwise 50 5 0.2 --out data/ld")

# Generate a pruned dataset containing the retained SNPs
system("wsl plink1.9 --cow --allow-no-sex --nonfounders --bfile data/cattle_hd_qc --extract data/ld.prune.in --make-bed --out data/cattle_hd_pruned")

# Count the number of animals and SNPs remaining after LD pruning
cat("Animals after pruning:", nrow(read.table("data/cattle_hd_pruned.fam")), "\n")
cat("SNPs after pruning:", length(readLines("data/cattle_hd_pruned.bim")), "\n")

# Create a results folder if it does not already exist
dir.create("results", showWarnings = FALSE)

# Copy PLINK log files into the results folder for documentation
file.copy(c("data/cattle_hd_qc.log", "data/ld.log", "data/cattle_hd_pruned.log"), "results", overwrite = TRUE)
