!> Core entry point for Fortran-On-Deathbed (Phase 00 skeleton).
module deathbed
  implicit none (type, external)
  private

  character(len=*), parameter, public :: deathbed_name = "Fortran-On-Deathbed"
  character(len=*), parameter, public :: deathbed_version = "0.0.1"

  public :: banner

contains

  !> Return the framework name and version banner.
  pure function banner() result(text)
    character(len=:), allocatable :: text

    text = deathbed_name // " " // deathbed_version
  end function banner

end module deathbed
