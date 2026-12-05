# bartcommute
Nghi Nguyen

## Overview

This package uses the [BART
API](https://api.bart.gov/docs/overview/index.aspx) to compare commutes
to Berkeley. I wanted to see which stations would work for a 9:00 am
class and how much five days of commuting would cost.

[Read the illustrated analysis](https://ngmnghi.github.io/bartcommute/)

## Installation

``` r
remotes::install_github("ngmnghi/bartcommute")
```

The functions use
BART’s public key, so no key setup is needed.

## Usage

``` r
library(bartcommute)
bart_stations()
```

    # A tibble: 50 × 6
       abbr  name                         city          county         lat   lon
       <chr> <chr>                        <chr>         <chr>        <dbl> <dbl>
     1 12TH  12th St./Oakland City Center Oakland       alameda       37.8 -122.
     2 16TH  16th St./Mission             San Francisco sanfrancisco  37.8 -122.
     3 19TH  19th St./Oakland             Oakland       alameda       37.8 -122.
     4 24TH  24th St./Mission             San Francisco sanfrancisco  37.8 -122.
     5 ANTC  Antioch                      Antioch       Contra Costa  38.0 -122.
     6 ASHB  Ashby                        Berkeley      alameda       37.9 -122.
     7 BALB  Balboa Park                  San Francisco sanfrancisco  37.7 -122.
     8 BAYF  Bay Fair                     San Leandro   alameda       37.7 -122.
     9 BERY  Berryessa/North San Jose     San Jose      Santa Clara   37.4 -122.
    10 CAST  Castro Valley                Castro Valley alameda       37.7 -122.
    # ℹ 40 more rows

``` r
bart_trip("MLBR")
```

    # A tibble: 1 × 7
      orig  dest  depart              arrive              minutes  fare transfers
      <chr> <chr> <dttm>              <dttm>                <dbl> <dbl>     <int>
    1 MLBR  DBRK  2026-11-18 07:31:00 2026-11-18 08:31:00      60  6.95         0

This example leaves Millbrae at 7:31 am and reaches Downtown Berkeley at
8:31 am. It takes 60 minutes, costs \$6.95, and has no transfers. The
times are Pacific time. The adult fare comes from the `clipper` row in
`fares`; `@clipper` is the senior/disabled fare. The [BART trip
planner](https://www.bart.gov/planner) also showed \$6.95 when checked
on November 13, 2026.

``` r
head(commutes)
```

    # A tibble: 6 × 12
      abbr  name                  city  county   lat   lon dest  depart             
      <chr> <chr>                 <chr> <chr>  <dbl> <dbl> <chr> <dttm>             
    1 12TH  12th St./Oakland Cit… Oakl… alame…  37.8 -122. DBRK  2026-11-18 08:32:00
    2 16TH  16th St./Mission      San … sanfr…  37.8 -122. DBRK  2026-11-18 08:13:00
    3 19TH  19th St./Oakland      Oakl… alame…  37.8 -122. DBRK  2026-11-18 08:34:00
    4 24TH  24th St./Mission      San … sanfr…  37.8 -122. DBRK  2026-11-18 08:11:00
    5 ANTC  Antioch               Anti… Contr…  38.0 -122. DBRK  2026-11-18 07:27:00
    6 ASHB  Ashby                 Berk… alame…  37.9 -122. DBRK  2026-11-18 08:41:00
    # ℹ 4 more variables: arrive <dttm>, minutes <dbl>, fare <dbl>, transfers <int>

## Analysis

Which stations could I live near and still make a 9:00 am class, and
what would the commute cost each week?

The saved data covers all 50 stations for November 18, 2026, arriving by
8:45 am. This leaves 15 minutes to walk to class. It was collected on
November 13 using one station-list request and 49 trip requests.
Downtown Berkeley needs no request because no train is needed. The
collection code is in `data-raw/commutes.R`. Saving the data lets this
analysis run offline, and the file is under 5 MB.

``` r
commutes <- commutes |>
  mutate(weekly_cost = fare * 2 * 5)
```

``` r
stations_sf <- st_as_sf(commutes, coords = c("lon", "lat"), crs = 4326)

ggplot(stations_sf) +
  geom_sf(aes(color = minutes)) +
  labs(color = "Minutes")
```

![BART stations colored by scheduled minutes to Downtown Berkeley on
November 18, 2026.](man/figures/README-station-map-1.png)

Stations near Berkeley generally have shorter trips. These 25 stations
are within 30 minutes, including Downtown Berkeley:

``` r
commutes |>
  filter(minutes <= 30) |>
  arrange(minutes) |>
  select(name, minutes, weekly_cost, transfers) |>
  knitr::kable()
```

| name                              | minutes | weekly_cost | transfers |
|:----------------------------------|--------:|------------:|----------:|
| Downtown Berkeley                 |       0 |         0.0 |         0 |
| Ashby                             |       2 |        25.5 |         0 |
| North Berkeley                    |       2 |        25.5 |         0 |
| El Cerrito Plaza                  |       5 |        25.5 |         0 |
| MacArthur                         |       5 |        25.5 |         0 |
| 19th St./Oakland                  |       9 |        25.5 |         0 |
| El Cerrito del Norte              |       9 |        25.5 |         0 |
| 12th St./Oakland City Center      |      11 |        25.5 |         0 |
| Rockridge                         |      12 |        25.5 |         1 |
| Richmond                          |      13 |        25.5 |         0 |
| Lake Merritt                      |      14 |        25.5 |         0 |
| West Oakland                      |      16 |        26.5 |         1 |
| Orinda                            |      18 |        32.5 |         1 |
| Fruitvale                         |      19 |        30.0 |         0 |
| Coliseum                          |      22 |        34.0 |         0 |
| Embarcadero                       |      23 |        53.0 |         1 |
| Lafayette                         |      23 |        41.0 |         1 |
| Montgomery St.                    |      24 |        53.0 |         1 |
| Powell St.                        |      26 |        53.0 |         1 |
| San Leandro                       |      26 |        40.5 |         0 |
| Civic Center/UN Plaza             |      28 |        53.0 |         1 |
| Walnut Creek                      |      28 |        46.0 |         1 |
| 16th St./Mission                  |      30 |        54.5 |         1 |
| Bay Fair                          |      30 |        44.0 |         0 |
| Pleasant Hill/Contra Costa Centre |      30 |        48.0 |         1 |

Weekly cost is the one-way fare times 2 trips a day times 5 days. It
does not include discounts, parking, or buses.

``` r
ggplot(commutes, aes(x = minutes, y = weekly_cost, color = factor(transfers))) +
  geom_point() +
  labs(x = "Commute time (minutes)", y = "Weekly cost ($)", color = "Transfers")
```

![Weekly adult Clipper cost versus scheduled travel time, colored by
number of transfers.](man/figures/README-time-cost-1.png)

Longer trips usually cost more, but the airport stations stand out:

``` r
commutes |>
  filter(abbr %in% c("OAKL", "SFIA", "SHAY", "MLBR")) |>
  select(name, minutes, weekly_cost, transfers) |>
  knitr::kable()
```

| name                                      | minutes | weekly_cost | transfers |
|:------------------------------------------|--------:|------------:|----------:|
| Millbrae                                  |      60 |        69.5 |         0 |
| Oakland International Airport (OAK)       |      38 |       113.5 |         1 |
| San Francisco International Airport (SFO) |      55 |       126.0 |         1 |
| South Hayward                             |      38 |        51.5 |         0 |

Oakland Airport and SFO cost more than their travel times suggest. For
example, Oakland Airport and South Hayward both take 38 minutes, but
cost \$113.50 and \$51.50 a week. [BART adds airport
surcharges](https://www.bart.gov/guide/faq), so time alone does not
explain the fare.

All stations have a scheduled option that works with the 8:45 am
deadline, including no train ride from Downtown Berkeley. From the map
and cost plot, I would pick Ashby, North Berkeley, or El Cerrito Plaza.
They take 2, 2, and 5 minutes, all cost \$25.50 a week, and need no
transfers. These are scheduled times for one day. Delays, getting to the
station, and walking to class could make the real commute longer.

## Testing

Typical inputs:

- Stations have the right columns and types.
- A Millbrae trip has the right columns, types, and times.

Edge cases:

- Millbrae has no transfer and Dublin has a transfer.
- Downtown Berkeley needs no train.

Errors:

- `orig` must be one string.
- An unknown station gives an error.

The Downtown Berkeley test first failed with `HTTP 400`. The fix returns
zero minutes, fare, and transfers when the start and destination are the
same. Departure and arrival are equal. This means no train ride and
staying outside the fare gates. The test now passes. API tests skip when
offline.

``` r
devtools::test()
```

    [ FAIL 0 | WARN 0 | SKIP 0 | PASS 30 ]

``` r
devtools::check()
```

    0 errors ✔ | 0 warnings ✔ | 0 notes ✔


## Data credits

Schedule and fare data come from the San Francisco Bay Area Rapid Transit District. The saved snapshot describes November 18, 2026. [BART Developer License Agreement](https://www.bart.gov/schedules/developers/developer-license-agreement)

Course material adapted from [UC Berkeley STAT 133, Fall 2026](https://stat133.berkeley.edu/fall-2026/), under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
