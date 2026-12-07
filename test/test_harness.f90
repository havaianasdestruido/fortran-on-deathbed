!> Minimal zero-dependency test harness for Fortran-On-Deathbed.
module test_harness
  use, intrinsic :: iso_fortran_env, only: error_unit, output_unit
  implicit none (type, external)
  private

  public :: test_suite_t

  type :: test_suite_t
    integer :: passed = 0
    integer :: failed = 0
  contains
    procedure :: assert_true
    procedure, private :: assert_equal_char
    procedure, private :: assert_equal_int
    generic :: assert_equal => assert_equal_char, assert_equal_int
    procedure :: report
  end type test_suite_t
contains
  subroutine assert_true(self, condition, label)
    class(test_suite_t), intent(inout) :: self
    logical, intent(in) :: condition
    character(len=*), intent(in) :: label

    if (condition) then
      self%passed = self%passed + 1
      write (output_unit, '(a)') "[PASS] " // label
    else
      self%failed = self%failed + 1
      write (error_unit, '(a)') "[FAIL] " // label
    end if
  end subroutine assert_true

  subroutine assert_equal_char(self, actual, expected, label)
    class(test_suite_t), intent(inout) :: self
    character(len=*), intent(in) :: actual
    character(len=*), intent(in) :: expected
    character(len=*), intent(in) :: label

    if (len(actual) == len(expected) .and. actual == expected) then
      self%passed = self%passed + 1
      write (output_unit, '(a)') "[PASS] " // label
    else
      self%failed = self%failed + 1
      write (error_unit, '(a)') "[FAIL] " // label // &
        ' (expected "' // expected // '", got "' // actual // '")'
    end if
  end subroutine assert_equal_char

  subroutine assert_equal_int(self, actual, expected, label)
    class(test_suite_t), intent(inout) :: self
    integer, intent(in) :: actual
    integer, intent(in) :: expected
    character(len=*), intent(in) :: label

    if (actual == expected) then
      self%passed = self%passed + 1
      write (output_unit, '(a)') "[PASS] " // label
    else
      self%failed = self%failed + 1
      write (error_unit, '(a, i0, a, i0, a)') "[FAIL] " // label // &
        " (expected ", expected, ", got ", actual, ")"
    end if
  end subroutine assert_equal_int

  subroutine report(self)
    class(test_suite_t), intent(in) :: self

    write (output_unit, '(a, i0, a, i0, a)') &
      "Summary: ", self%passed, " passed, ", self%failed, " failed."
    if (self%failed > 0) then
      error stop 1
    end if
  end subroutine report
end module test_harness
