devtools::load_all()
library(dplyr)

stations <- bart_stations()
trips <- lapply(stations$abbr, bart_trip) |>
  bind_rows()
commutes <- left_join(stations, trips, by = c("abbr" = "orig"))

usethis::use_data(commutes, overwrite = TRUE)
