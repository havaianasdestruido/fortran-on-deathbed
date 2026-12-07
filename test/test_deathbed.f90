module test_deathbed
  use testdrive, only: check, error_type, new_unittest, unittest_type
  use deathbed, only: banner, deathbed_name, deathbed_version
  implicit none (type, external)
  private

  public :: collect_deathbed

contains

  subroutine collect_deathbed(testsuite)
    type(unittest_type), allocatable, intent(out) :: testsuite(:)

    testsuite = [ &
      new_unittest("version is set", test_version), &
      new_unittest("banner combines name and version", test_banner) &
    ]
  end subroutine collect_deathbed

  subroutine test_version(error)
    type(error_type), allocatable, intent(out) :: error

    call check(error, len_trim(deathbed_version) > 0, .true., "deathbed_version must not be empty")
    if (allocated(error)) return
    call check(error, deathbed_version, "0.0.1")
  end subroutine test_version

  subroutine test_banner(error)
    type(error_type), allocatable, intent(out) :: error

    call check(error, banner(), deathbed_name // " " // deathbed_version)
  end subroutine test_banner

end module test_deathbed
