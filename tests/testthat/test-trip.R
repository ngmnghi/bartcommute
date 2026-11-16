test_that("a Millbrae trip has the right columns, types, and times", {
  skip_if_offline("api.bart.gov")
  trip <- bart_trip("MLBR")
  expect_equal(nrow(trip), 1)
  expect_named(trip, c("orig", "dest", "depart", "arrive", "minutes", "fare", "transfers"))
  expect_type(trip$orig, "character")
  expect_type(trip$dest, "character")
  expect_s3_class(trip$depart, "POSIXct")
  expect_s3_class(trip$arrive, "POSIXct")
  expect_type(trip$minutes, "double")
  expect_type(trip$fare, "double")
  expect_type(trip$transfers, "integer")

  deadline <- lubridate::mdy_hm("11/18/2026 8:45am", tz = "America/Los_Angeles")
  expect_true(all(trip$arrive <= deadline))
  expect_equal(trip$minutes, as.numeric(difftime(trip$arrive, trip$depart, units = "mins")))
  expect_true(all(trip$minutes > 0))
  expect_true(all(trip$fare > 0))
})

test_that("Millbrae has no transfer and Dublin has a transfer", {
  skip_if_offline("api.bart.gov")
  expect_equal(bart_trip("MLBR")$transfers, 0)
  expect_true(bart_trip("DUBL")$transfers >= 1)
})

test_that("Downtown Berkeley needs no train", {
  trip <- bart_trip("DBRK")
  expect_equal(trip$minutes, 0)
  expect_equal(trip$fare, 0)
  expect_equal(trip$transfers, 0)
  expect_equal(trip$depart, trip$arrive)
})

test_that("orig must be one string", {
  expect_error(bart_trip(123), "orig must be a single nonempty string")
  expect_error(bart_trip(c("MLBR", "DUBL")), "orig must be a single nonempty string")
})

test_that("an unknown station gives an error", {
  skip_if_offline("api.bart.gov")
  expect_error(bart_trip("XXXX"), "400")
})
