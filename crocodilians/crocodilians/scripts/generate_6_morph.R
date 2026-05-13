# This R script generate XML files using merged morphological data.


# Set working directory to repository location
setwd("/mnt/crocodilian-conditioned-analysis/crocodilians/crocodilians/xml_files")
files = c("templates/template_6_morph.xml", "templates/template_6_morph_strict.xml")
births = c("0.5", "0.83912635","0.08860713","0.50080508") #default, runif(3)
deaths = c("0.25","0.1311225","0.1380910","0.1454198")  # default, runif(3)
samplings = c("0.007", "0.00003022694", "0.04206516", "0.008312619") # default, runif(3, min=0, max=0.05)
origins <- c("202.8032", "262.4311", "235.4920", "316.4661")# runif(min=83.6, max = 320)

singleRho <- "1."
singleRemoval <- "0.0"
for (ind in 1:length(births)){
for (file in files){
  if (file == "templates/template_6_morph.xml"){
    strict = FALSE
  }
  else {
    strict = TRUE
  }
# Want to generate both constant and skyline XML files
rates <- c("const", "skyline")
# Want to generate separate XML for skyline intervals that are equal and chronostratigraphic
times_type <- c("even", "geo")
# Initial value for diversification parameters, repeated for each skyline interval if analysis is not constant
singleBirth <- births[ind]
singleDeath <- deaths[ind]
singleSampling <- samplings[ind]
origin = origins[ind]

j <- 1
const_complete <- 0
while (j < length(times_type) + 1) {
  i <- 1
  # Change the times vector if you wish to conduct analysis with different skyline interval boundaries.
  if (times_type[j] == "even") {
    times <- c("0", "25", "50", "75", "100")
  } else {
    times <- c("0", "2.58", "23.04", "66.00", "100.5")
  }
  repeats <- length(times)

  while (i < length(rates) + 1) {
    temp <- readLines(file)
    rate <- rates[i]
    temp <- gsub(pattern = "<insertType/>", replace = rate, x = temp)
    cat("rate = ", rate, "\n")

    if (rate == "const" && const_complete == 0) {
      temp <- gsub(pattern = "<insertTimes/>", "", x = temp)

      temp <- gsub(pattern = "<insertSpeciationPackage/>", replace = ":sr.speciation", x = temp)
      temp <- gsub(pattern = "<insertOrigin/>", replace = origin, x = temp)
      temp <- gsub(pattern = "<insertBirth/>", replace = singleBirth, x = temp)
      temp <- gsub(pattern = "<insertDeath/>", replace = singleDeath, x = temp)
      temp <- gsub(pattern = "<insertSampling/>", replace = singleSampling, x = temp)

      temp <- gsub(pattern = "<insertRho/>", replace = singleRho, x = temp)
      temp <- gsub(pattern = "<insertModel/>", replace = "sr.speciation.SRangesBirthDeathModel", x = temp)
      temp <- gsub(pattern = "<insertRemoval/>", replace = singleRemoval, x = temp)
      temp <- gsub(pattern = "<insertParams/>", replace = 'conditionOnRhoSampling="true"', x = temp)
      if (strict){
      writeLines(temp, con = paste0("generated_xml/",rate, "_6_morph_strict_", ind, ".xml"))
      }
      else {
              writeLines(temp, con = paste0("generated_xml/",rate, "_6_morph_", ind, ".xml"))

      }
      const_complete <- 1
    }
    if (rate == "skyline") {
      temp <- gsub(pattern = "<insertTimes/>", replace = paste0("(", paste(times, collapse = "_"), ")"), x = temp)
      temp <- gsub(pattern = "<insertSpeciationPackage/>", replace = ":sr.speciation\n\t:ssr.speciation", x = temp)
      temp <- gsub(pattern = "<insertOrigin/>", replace = origin, x = temp)
      temp <- gsub(pattern = "<insertBirth/>", replace = paste(rep(singleBirth, repeats), collapse = " "), x = temp)
      temp <- gsub(pattern = "<insertDeath/>", replace = paste(rep(singleDeath, repeats), collapse = " "), x = temp)
      temp <- gsub(pattern = "<insertSampling/>", replace = paste(rep(singleSampling, repeats), collapse = " "), x = temp)

      temp <- gsub(pattern = "<insertRho/>", replace = singleRho, x = temp)
      temp <- gsub(pattern = "<insertModel/>", replace = "SRangesBirthDeathSkylineModel", x = temp)
      temp <- gsub(pattern = "<insertRemoval/>", replace = paste(rep(singleRemoval, repeats), collapse = " "), x = temp)

      temp <- gsub(pattern = "diversificationRate", replace = "netDiversification", x = temp)
      temp <- gsub(pattern = "turnover", replace = "turnOver", x = temp)
      temp <- gsub(pattern = "turnover", replace = "turnOver", x = temp)
      temp <- gsub(pattern = "<insertParams/>", replace = paste0('conditionOnSurvival="true" intervalTimes="', paste(times, collapse = " "), '"'), x = temp)
      if (strict){
              writeLines(temp, con = paste0("generated_xml/",rate, "_", times_type[j], "_6_morph_strict_", ind, ".xml"))
      }
      else {
      writeLines(temp, con = paste0("generated_xml/",rate, "_", times_type[j], "_6_morph_", ind, ".xml"))
      }
    }
    i <- i + 1
  }
  j <- j + 1
}
}
}