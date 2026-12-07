!> Root module for Fortran-On-Deathbed (Phase 00 foundation).
module deathbed
  implicit none (type, external)
  private

  character(len=*), parameter, public :: DEATHBED_VERSION = "0.0.1"

  public :: version_string
contains
  !> Return the framework version string.
  pure function version_string() result(ver)
    character(len=:), allocatable :: ver

    ver = DEATHBED_VERSION
  end function version_string
end module deathbed
