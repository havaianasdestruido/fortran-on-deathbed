program test_foundation
  implicit none

  if (2 + 2 /= 4) error stop "basic test harness is not working"
  print '(a)', "Foundation test passed."
end program test_foundation
