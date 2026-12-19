# Clear workspace
rm(list = ls())
# Show my working folder
getwd()                 

# Check that the LD-pruned PLINK dataset files exist
list.files("data", pattern = "pruned")    

# Load required packages
library(readr)
library(dplyr)
library(ggplot2)

# Perform PCA using PLINK on the QC-filtered and LD-pruned dataset
system("wsl plink1.9 --bfile data/cattle_hd_pruned --cow --allow-no-sex --nonfounders --pca --out data/plinkPCA")

# Import the PCA eigenvalues and eigenvectors
eigenValues <- read_delim("data/plinkPCA.eigenval", delim = " ", col_names = FALSE)
eigenVectors <- read_delim("data/plinkPCA.eigenvec", delim = " ", col_names = FALSE)

# Calculate the percentage of variation explained by each principal component
eigen_percent <- round((eigenValues / sum(eigenValues)) * 100, 2)

# Display the percentages of variation explained by the first five principal components
eigen_percent[1:5, 1]


# Import the selected breed information and group classifications
groups <- read_csv("config/breeds_selected.csv", show_col_types = FALSE)

# Attach breed group classifications to the PCA results
eigenVectors <- eigenVectors %>%
  left_join(groups, by = c("X1" = "breed"))

# Check for individuals without a matching group classification
sum(is.na(eigenVectors$group))

# Count the number of individuals included in the PCA results
nrow(eigenVectors)

# Assign colour to each breed
breed_colours <- c(
  # Nigerian breeds (circles)
  "Adamawa_Gudali_Nigeria" = "#E41A1C",  # red
  "Bunaji_Nigeria"         = "#FF7F00",  # orange
  "Red_bororo_Nigeria"     = "#984EA3",  # purple
  "Sokoto_Gudali_Nigeria"  = "#F781BF",  # pink
  "Yakanaji_Nigeria"       = "#4DAF4A",  # green
  "Muturu_Nigeria"         = "#00B8B8",  # teal
  # International dairy (triangles)
  "Holstein-Fresian"       = "#000000",  # black
  "Jersey"                 = "#A65628",  # brown
  # Reference breeds (squares)
  "Nelore"                 = "#56B4E9",  # sky blue
  "Gir"                    = "#E6AB02",  # gold
  "N'Dama_Guinea"          = "#00008B"   # navy
)


# Create a PCA scatter plot using the first two principal components
p_pca <- ggplot(eigenVectors, aes(x = X3, y = X4, colour = X1, shape = group)) +
  geom_point(size = 3.2, alpha = 0.85) +
  scale_colour_manual(values = breed_colours, breaks = names(breed_colours)) +
  scale_shape_manual(values = c("Nigerian" = 16, "International dairy" = 17, "Reference" = 15)) +
  labs(title = "PCA of Nigerian, international dairy and reference cattle",
       x = paste0("Principal component 1 (", eigen_percent[1, 1], " %)"),
       y = paste0("Principal component 2 (", eigen_percent[2, 1], " %)"),
       colour = "Breed", shape = "Group") +
  theme_minimal()


# Display the PCA plot
p_pca


# Save the PCA plot as a high-resolution PNG image
p_pca
ggsave("results/pca_pc1_pc2_colour.png", p_pca, width = 10, height = 7, dpi = 300)


#### PCA of Nigerian breeds only ####

# List the Nigerian animals (breed = X1, animal ID = X2)
nig_keep <- eigenVectors %>% filter(group == "Nigerian") %>% select(X1, X2)

# Save the list, so PLINK knows which animals to keep
write.table(nig_keep, "results/keep_nigerian.txt", quote = FALSE, row.names = FALSE, col.names = FALSE)

# Run PCA on those animals only
system("wsl plink1.9 --bfile data/cattle_hd_pruned --cow --allow-no-sex --nonfounders --keep results/keep_nigerian.txt --pca --out data/plinkPCA_nigerian")


# Import the eigenvectors (each animal's PC scores) from the Nigerian-only PCA
nig_vec <- read_delim("data/plinkPCA_nigerian.eigenvec", delim = " ", col_names = FALSE)

# Import the eigenvalues (how much variation each PC captures)
nig_val <- read_delim("data/plinkPCA_nigerian.eigenval", delim = " ", col_names = FALSE)

# Convert the eigenvalues to percentages
nig_percent <- round((nig_val / sum(nig_val)) * 100, 2)

# Display the percentages for the first five PCs
nig_percent[1:5, 1]

# Create the scatter plot of PC1 against PC2, coloured by breed
p_nig <- ggplot(nig_vec, aes(x = X3, y = X4, colour = X1)) +
  geom_point(size = 3.5, alpha = 0.85) +
  scale_colour_manual(values = breed_colours) +
  labs(title = "PCA of Nigerian cattle breeds only",
       x = paste0("Principal component 1 (", nig_percent[1, 1], " %)"),
       y = paste0("Principal component 2 (", nig_percent[2, 1], " %)"),
       colour = "Breed") +
  theme_minimal()

# Display the plot
p_nig

# Save the plot as a high-resolution PNG in the results folder
ggsave("results/pca_nigerian_only.png", p_nig, width = 9, height = 6, dpi = 300)



##### PCA of the five Nigerian zebu breeds only (Muturu removed)####

# List the Nigerian zebu animals excluding Muturu
zebu_keep <- eigenVectors %>%
  filter(group == "Nigerian", X1 != "Muturu_Nigeria") %>%
  select(X1, X2)

# Save the list so PLINK knows which animals to keep
write.table(zebu_keep, "results/keep_zebu.txt", quote = FALSE, row.names = FALSE, col.names = FALSE)

# Run PCA on those animals only
system("wsl plink1.9 --bfile data/cattle_hd_pruned --cow --allow-no-sex --nonfounders --keep results/keep_zebu.txt --pca --out data/plinkPCA_zebu")

# Import the eigenvectors and eigenvalues
zebu_vec <- read_delim("data/plinkPCA_zebu.eigenvec", delim = " ", col_names = FALSE)
zebu_val <- read_delim("data/plinkPCA_zebu.eigenval", delim = " ", col_names = FALSE)

# Convert the eigenvalues to percentages and show the first five
zebu_percent <- round((zebu_val / sum(zebu_val)) * 100, 2)
zebu_percent[1:5, 1]

# Plot PC1 against PC2, coloured by breed
p_zebu <- ggplot(zebu_vec, aes(x = X3, y = X4, colour = X1)) +
  geom_point(size = 3.5, alpha = 0.85) +
  scale_colour_manual(values = breed_colours) +
  labs(title = "PCA of Nigerian zebu breeds (Muturu excluded)",
       x = paste0("Principal component 1 (", zebu_percent[1, 1], " %)"),
       y = paste0("Principal component 2 (", zebu_percent[2, 1], " %)"),
       colour = "Breed") +
  theme_minimal()

# Display plot
p_zebu

# Save the plot as a high-resolution PNG in the results folder
ggsave("results/pca_zebu_only.png", p_zebu, width = 9, height = 6, dpi = 300)



