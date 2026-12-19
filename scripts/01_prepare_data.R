# Clear workspace
rm(list = ls())

# Show my working folder
getwd()

# List the files in my data folder
list.files("data")

# Convert the data from plink txt format to plink binary format.
system("wsl plink1.9 --cow --allow-no-sex --file data/cattle_hd --not-chr 0 --make-bed --out data/cattle_hd_all")

# Load required packages
library(readr)
library(dplyr)

# Import the breed information table and remove rows with missing IDs
breeds <- read_tsv("data/breeds_table.txt", col_types = "ccc") %>%
  filter(!is.na(id))

# Inspect first six rows
head(breeds)

# Check the number of individual
nrow(breeds)

# Import plink individual information (.fam)
fam <- read_table("data/cattle_hd_all.fam",
                  col_names = c("FID", "IID", "PID", "MID", "SEX", "PHENO"),
                  col_types = "cccccc")

# Match individual IDs with their corresponding breed information
ids <- fam %>%
  select(FID, IID) %>%
  left_join(breeds %>% select(id,breed), by = c("IID" = "id"))

# Check for individuals with missing breed information
sum(is.na(ids$breed))

# Count number of individual in each breed
table(ids$breed)

# Replace spaces in breed names with underscores
ids$breed <- gsub(" ", "_", ids$breed)

# Create the updated individual ID file
write.table(data.frame(ids$FID, ids$IID, ids$breed, ids$IID),
            "results/update_ids.txt",
            quote = FALSE, row.names = FALSE, col.names = FALSE)

# Update PLINK individual IDs and generate labelled binary files
system("wsl plink1.9 --cow --allow-no-sex --bfile data/cattle_hd_all --update-ids results/update_ids.txt --make-bed --out data/cattle_hd_labelled")

# Define the cattle breeds selected for analysis and their groups
selected <- tribble(
  ~breed,                                ~group,
  "Adamawa_Gudali_Nigeria",              "Nigerian",
  "Bunaji_Nigeria",                      "Nigerian",
  "Red_bororo_Nigeria",                  "Nigerian",
  "Sokoto_Gudali_Nigeria",               "Nigerian",
  "Yakanaji_Nigeria",                    "Nigerian",
  "Muturu_Nigeria",                      "Nigerian",
  "Holstein-Fresian",                    "International dairy",
  "Jersey",                              "International dairy",
  "Nelore",                             "Reference",
  "Gir",                                 "Reference",
  "N'Dama_Guinea",                        "Reference",
)


# Save the selected breed information as a CSV file
write_csv(selected, "config/breeds_selected.csv")

# Identify the animals belonging to the selected breeds
keep <- ids %>%
  inner_join(selected, by = "breed") %>%
  select(breed, IID)

# Create a PLINK keep file and extract the selected animals
write.table(keep, "results/keep_selected.txt",
            quote = FALSE, row.names = FALSE, col.names = FALSE)

system("wsl plink1.9 --cow --allow-no-sex --bfile data/cattle_hd_labelled --keep results/keep_selected.txt --make-bed --out data/cattle_hd_selected")

# Count the number of selected animals
nrow(keep)

# Safety check: the six Nigerian breeds (106), Holstein and Jersey (91),
# and the three reference breeds (86) should total 283 animals
stopifnot(nrow(keep) == 283)








