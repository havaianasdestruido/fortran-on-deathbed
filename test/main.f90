program tester
  use, intrinsic :: iso_fortran_env, only: error_unit
  use testdrive, only: new_testsuite, run_testsuite, testsuite_type
  use test_deathbed, only: collect_deathbed
  implicit none (type, external)

  integer :: stat, i
  type(testsuite_type), allocatable :: testsuites(:)
  character(len=*), parameter :: fmt = '("#", *(1x, a))'

  stat = 0

  testsuites = [ &
    new_testsuite("deathbed", collect_deathbed) &
  ]

  do i = 1, size(testsuites)
    write (error_unit, fmt) "Testing:", testsuites(i)%name
    call run_testsuite(testsuites(i)%collect, error_unit, stat)
  end do

  if (stat > 0) then
    write (error_unit, '(i0, 1x, a)') stat, "test(s) failed!"
    error stop
  end if
end program tester
