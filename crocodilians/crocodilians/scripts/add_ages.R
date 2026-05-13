# Set working directory to repository location
setwd("/mnt/crocodilian-conditioned-analysis/crocodilians/crocodilians")
library("dplyr")
library("tidyverse")
library("readxl")
options(digits = 8)
set.seed(123)
# Read in stratigraphic range data from Excel file
crocsSR <- read_excel("Updated dataset - crocodiles.xlsx", sheet = 3, range = cell_cols("A:N"))
crocsSR$Extant <- as.factor(crocsSR$Extant)
# Overlapping_Full is true if the observations have the same age uncertainty interval
crocsSR$Overlapping_Full <- ifelse(crocsSR$Overlapping_Full == "Y", TRUE, FALSE)
# Overlapping_Partial is true if the observations have overlapping but non-identical age uncertainty intervals
crocsSR$Overlapping_Partial <- ifelse(crocsSR$Overlapping_Partial == "Y", TRUE, FALSE)
# Extant or extinct species
crocsSR$Extant <- ifelse(crocsSR$Extant == "Y", TRUE, FALSE)
set.seed(123)
taxon_str <- ""
sampling_dates_str <- ""
sampling_taxon_str <- ""
sd <- 0

for (i in 1:nrow(crocsSR)) {
  last <- NA
  first <- NA
  temp <- NA
  last_low <- NA
  last_high <- NA
  first_low <- NA
  first_high <- NA
  if (!(is.na(crocsSR$Taxon[i]))) {
    first_low <- crocsSR$First_low[i]
    first_high <- crocsSR$First_high[i]
    first <- runif(1, min = first_low, max = first_high)
    if (crocsSR$Occurrences[i] == 2) {
      last_low <- crocsSR$Last_low[i]
      last_high <- crocsSR$Last_high[i]
      last <- runif(1, min = last_low, max = last_high)
      cat(crocsSR$Taxon[i], " ", first, " ", last, "\n")
      if(first < last) {
        temp <- last
        last <- first
        first <- temp
        first_low <- crocsSR$Last_low[i]
        first_high <- crocsSR$Last_high[i]
        last_low <- crocsSR$First_low[i]
        last_high <- crocsSR$First_high[i]
      } 
    }
    # Multiple occurrences with the same bounds. Keep min / max but swap order of initial values if needed
   
    

    taxon <- gsub(" ", "_", crocsSR$Taxon[i])

    taxon_str <- paste0(taxon_str, taxon, "_first = ", first, ",\n")
    sampling_dates_str <- paste0(
      sampling_dates_str, '<samplingDates id="samplingDate', sd,
      '" spec="sa.evolution.tree.SamplingDate" taxon="@',
      taxon, '_first" lower="', first_low, '" upper="',
      first_high, '"/>\n'
    )
    sampling_taxon_str <- paste0(sampling_taxon_str, '<taxon id="', taxon, '_first" spec="Taxon"/>\n')
    sd <- sd + 1
    if (crocsSR$Occurrences[i] == 2) {
      taxon_str <- paste0(taxon_str, taxon, "_last = ", last, ",\n")
      sampling_dates_str <- paste0(
        sampling_dates_str, '<samplingDates id="samplingDate', sd,
        '" spec="sa.evolution.tree.SamplingDate" taxon="@',
        taxon, '_last" lower="', last_low, '" upper="',
        last_high, '"/>\n'
      )
      sampling_taxon_str <- paste0(sampling_taxon_str, '<taxon id="', taxon, '_last" spec="Taxon"/>\n')
      sd <- sd + 1
    }
  }
}

# Write age data into gaps in initial template for partioned data
temp <- readLines("xml_files/templates/template_no_ages.xml")
temp <- gsub(
pattern = "<insertTaxa/>",
replace = substr(taxon_str, 1, nchar(taxon_str) - 2), x = temp
)
temp <- gsub(
pattern = "<insertSamplingTaxon/>",
replace = sampling_taxon_str, x = temp
)
temp <- gsub(
pattern = "<insertSamplingDates/>",
replace = sampling_dates_str, x = temp
)
# Save to template with ages.
writeLines(temp, con = paste0("xml_files/templates/template.xml"))

temp <- readLines("xml_files/templates/template_no_ages_strict.xml")
temp <- gsub(
pattern = "<insertTaxa/>",
replace = substr(taxon_str, 1, nchar(taxon_str) - 2), x = temp
)
temp <- gsub(
pattern = "<insertSamplingTaxon/>",
replace = sampling_taxon_str, x = temp
)
temp <- gsub(
pattern = "<insertSamplingDates/>",
replace = sampling_dates_str, x = temp
)
# Save to template with ages.
writeLines(temp, con = paste0("xml_files/templates/template_strict.xml"))

# Repeat process for merged data.
temp <- readLines("xml_files/templates/template_no_ages_6_morph.xml")
temp <- gsub(
pattern = "<insertTaxa/>",
replace = substr(taxon_str, 1, nchar(taxon_str) - 2), x = temp
)
temp <- gsub(
pattern = "<insertSamplingTaxon/>",
replace = sampling_taxon_str, x = temp
)
temp <- gsub(
pattern = "<insertSamplingDates/>",
replace = sampling_dates_str, x = temp
)
# Save to template with ages.
writeLines(temp, con = paste0("xml_files/templates/template_6_morph.xml"))

temp <- readLines("xml_files/templates/template_no_ages_6_morph_strict.xml")
temp <- gsub(
pattern = "<insertTaxa/>",
replace = substr(taxon_str, 1, nchar(taxon_str) - 2), x = temp
)
temp <- gsub(
pattern = "<insertSamplingTaxon/>",
replace = sampling_taxon_str, x = temp
)
temp <- gsub(
pattern = "<insertSamplingDates/>",
replace = sampling_dates_str, x = temp
)
# Save to template with ages.
writeLines(temp, con = paste0("xml_files/templates/template_6_morph_strict.xml"))
cat("DONE\n")
