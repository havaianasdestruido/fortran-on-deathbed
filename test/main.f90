!> Phase 00 smoke test suite for Fortran-On-Deathbed.
program test_main
  use deathbed, only: DEATHBED_VERSION, version_string
  use test_harness, only: test_suite_t
  implicit none (type, external)

  type(test_suite_t) :: suite

  call suite%assert_true(len(DEATHBED_VERSION) > 0, "DEATHBED_VERSION is non-empty")
  call suite%assert_equal(version_string(), DEATHBED_VERSION, "version_string matches DEATHBED_VERSION")
  call suite%assert_equal(version_string(), "0.0.1", "version_string returns 0.0.1")
  call suite%assert_equal(len(version_string()), len(DEATHBED_VERSION), "version_string length matches")

  call suite%report()
end program test_main
