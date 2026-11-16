#' Get a BART trip
#'
#' When orig equals dest, no train is needed. The rider stays outside the gates.
#'
#' @param orig Starting station code, such as "MLBR".
#' @param dest Destination station code.
#' @param arrive_by Arrival deadline, such as "8:45am".
#' @param date Travel date in month/day/year format.
#' @param key BART API key. Uses the public key by default.
#' @returns One row with orig and dest (text), depart and arrive (Pacific
#'   date-times), minutes (travel time), fare (adult Clipper dollars), and
#'   transfers (number of train changes).
#' @examples
#' \dontrun{
#' bart_trip("MLBR")
#' }
#' @export
bart_trip <- function(orig, dest = "DBRK", arrive_by = "8:45am",
                      date = "11/18/2026", key = "MW9S-E7SL-26DU-VV8V") {
  if (!is.character(orig) || length(orig) != 1 || is.na(orig) || orig == "") {
    stop("orig must be a single nonempty string")
  }

  if (orig == dest) {
    time <- lubridate::mdy_hm(paste(date, arrive_by), tz = "America/Los_Angeles")
    return(tibble::tibble(
      orig = orig, dest = dest, depart = time, arrive = time,
      minutes = 0, fare = 0, transfers = 0L
    ))
  }

  res <- httr2::request("https://api.bart.gov/api/sched.aspx") |>
    httr2::req_url_query(cmd = "arrive", orig = orig, dest = dest,
                        date = date, time = arrive_by, b = 0, a = 0,
                        key = key, json = "y") |>
    httr2::req_perform()
  data <- httr2::resp_body_json(res, simplifyVector = TRUE)
  trip <- data$root$schedule$request$trip

  depart <- paste(trip$`@origTimeDate`, trip$`@origTimeMin`)
  arrive <- paste(trip$`@destTimeDate`, trip$`@destTimeMin`)
  fares <- trip$fares$fare
  fare <- fares$`@amount`[fares$`@class` == "clipper"]

  tibble::tibble(
    orig = trip$`@origin`,
    dest = trip$`@destination`,
    depart = lubridate::mdy_hm(depart, tz = "America/Los_Angeles"),
    arrive = lubridate::mdy_hm(arrive, tz = "America/Los_Angeles"),
    minutes = as.numeric(trip$`@tripTime`),
    fare = as.numeric(fare),
    transfers = nrow(trip$leg) - 1L
  )
}
