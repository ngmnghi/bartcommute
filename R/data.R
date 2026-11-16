#' Morning commutes to Downtown Berkeley
#'
#' A snapshot for November 18, 2026, arriving by 8:45 am Pacific time.
#' Built with one station-list request and 49 trip requests. Downtown Berkeley
#' is a local zero-trip row and does not require an API request.
#'
#' @format A tibble with 50 rows and 12 columns:
#' \describe{
#'   \item{abbr}{Starting station abbreviation.}
#'   \item{name}{Starting station name.}
#'   \item{city}{Starting station city.}
#'   \item{county}{Starting station county, as supplied by BART.}
#'   \item{lat}{Starting station latitude, in degrees.}
#'   \item{lon}{Starting station longitude, in degrees.}
#'   \item{dest}{Destination abbreviation, DBRK.}
#'   \item{depart}{Departure date-time in America/Los_Angeles.}
#'   \item{arrive}{Arrival date-time in America/Los_Angeles.}
#'   \item{minutes}{Scheduled travel time in minutes.}
#'   \item{fare}{One-way adult Clipper fare in US dollars.}
#'   \item{transfers}{Number of train changes.}
#' }
#' @source BART API, <https://api.bart.gov/docs/overview/index.aspx>,
#'   retrieved November 13, 2026. See data-raw/commutes.R for collection code.
"commutes"
