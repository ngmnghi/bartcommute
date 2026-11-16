#' Get BART stations
#'
#' @param key BART API key. Defaults to BART's public key.
#' @returns A tibble with one row per station. The columns are abbr, name,
#'   city, county (strings), and lat and lon (numbers in degrees).
#' @examples
#' \dontrun{
#' bart_stations()
#' }
#' @export
bart_stations <- function(key = "MW9S-E7SL-26DU-VV8V") {
  res <- httr2::request("https://api.bart.gov/api/stn.aspx") |>
    httr2::req_url_query(cmd = "stns", key = key, json = "y") |>
    httr2::req_perform()
  data <- httr2::resp_body_json(res, simplifyVector = TRUE)
  stations <- data$root$stations$station

  tibble::tibble(
    abbr = stations$abbr,
    name = stations$name,
    city = stations$city,
    county = stations$county,
    lat = as.numeric(stations$gtfs_latitude),
    lon = as.numeric(stations$gtfs_longitude)
  )
}
