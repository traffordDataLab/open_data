# English indices of deprivation 2025: Data by LSOA #

# Last updated: 2026-12-11 - To output Trafford's data as CSV and GeoJSON choropleths for each index/domain.

# Source: Ministry of Housing, Communities and Local Government
# Publisher URL: https://www.gov.uk/government/statistics/announcements/english-indices-of-deprivation-2025
# Licence: Open Government Licence 3.0

library(tidyverse) ; library(janitor) ; library(sf)

df <- read_csv("https://assets.publishing.service.gov.uk/media/68ff5daabcb10f6bf9bef911/File_7_IoD2025_All_Ranks_Scores_Deciles_Population_Denominators.csv") %>% 
  clean_names() %>% 
  select(area_code = 1, area_name = 2, la_code = 3, la_name = 4, 5:34) %>% 
  gather(variable, value, -area_code, -area_name, -la_code, -la_name) %>% 
  mutate(measure = case_when(str_detect(variable, "score") ~ "score", 
                             str_detect(variable, "decile") ~ "decile", 
                             str_detect(variable, "rank") ~ "rank"),
         index_domain = case_when(str_detect(variable, "index_of_multiple_deprivation") ~ "Index of Multiple Deprivation",
                                  str_detect(variable, "employment") ~ "Employment Deprivation",
                                  str_detect(variable, "education") ~ "Education, Skills and Training Deprivation",
                                  str_detect(variable, "health") ~ "Health Deprivation and Disability",
                                  str_detect(variable, "crime") ~ "Crime",
                                  str_detect(variable, "barriers") ~ "Barriers to Housing and Services",
                                  str_detect(variable, "living") ~ "Living Environment Deprivation",
                                  str_detect(variable, "idaci") ~ "Income Deprivation Affecting Children",
                                  str_detect(variable, "idaopi") ~ "Income Deprivation Affecting Older People",
                                  TRUE ~ "Income Deprivation")) %>%
  select(area_code, area_name, la_code, la_name, measure, value, index_domain) %>%
  spread(measure, value) %>%
  mutate(area_type = "Lower-layer Super Output Area (2021)",
         la_type = "Local Authority District (2024)",
         deprivation_data_year = 2025) %>%
  select(area_code, area_name, area_type, la_code, la_name, la_type, deprivation_data_year, index_domain, decile, rank, score) %>%
  arrange(area_name, index_domain)
    
write_csv(df, "indices_of_deprivation_2025_lsoa.csv")


# Filter just Trafford's data and create CSV
df_trafford <- df %>%
    filter(la_name == "Trafford")

write_csv(df_trafford, "indices_of_deprivation_2025_lsoa_trafford.csv")


# Prepare the Trafford LSOA data for joining to the spatial data file
df_trafford_to_join <- df_trafford %>%
    select(area_code, deprivation_data_year, index_domain, decile, rank, score)


# Load in Trafford LSOAs spatial file
sf_trafford_lsoa <- st_read("https://www.trafforddatalab.io/spatial_data/lsoa/2021/trafford_lsoa_generalised.geojson")


# Function to create choropleths for each index/domain
create_choropleth <- function (index) {
    sf_choro <- left_join(sf_trafford_lsoa,
                          df_trafford_to_join %>% filter(index_domain == index)) %>%
        mutate(fill = 
                   case_when(
                       decile == 1 ~ "#453B52",
                       decile == 2 ~ "#454F69",
                       decile == 3 ~ "#3F657E",
                       decile == 4 ~ "#317B8D",
                       decile == 5 ~ "#239296",
                       decile == 6 ~ "#26A898",
                       decile == 7 ~ "#43BD93",
                       decile == 8 ~ "#6AD189",
                       decile == 9 ~ "#98E37D",
                       decile == 10 ~ "#CAF270",),
               `fill-opacity` = 0.8,
               stroke = "#fff",
               `stroke-width` = 1,
               `stroke-opacity` = 1
               )
    
    return(sf_choro)
}


# Create the choropleth files for each index/domain
st_write(create_choropleth("Barriers to Housing and Services"), "iod2025_barriers_to_housing_and_services_lsoa_trafford.geojson")
st_write(create_choropleth("Crime"), "iod2025_crime_lsoa_trafford.geojson")
st_write(create_choropleth("Education, Skills and Training Deprivation"), "iod2025_education_skills_and_training_lsoa_trafford.geojson")
st_write(create_choropleth("Employment Deprivation"), "iod2025_employment_deprivation_lsoa_trafford.geojson")
st_write(create_choropleth("Health Deprivation and Disability"), "iod2025_health_deprivation_and_disability_lsoa_trafford.geojson")
st_write(create_choropleth("Income Deprivation"), "iod2025_income_deprivation_lsoa_trafford.geojson")
st_write(create_choropleth("Income Deprivation Affecting Children"), "iod2025_income_deprivation_affecting_children_lsoa_trafford.geojson")
st_write(create_choropleth("Income Deprivation Affecting Older People"), "iod2025_income_deprivation_affecting_older_people_lsoa_trafford.geojson")
st_write(create_choropleth("Index of Multiple Deprivation"), "iod2025_index_of_multiple_deprivation_lsoa_trafford.geojson")
st_write(create_choropleth("Living Environment Deprivation"), "iod2025_living_environment_deprivation_lsoa_trafford.geojson")
