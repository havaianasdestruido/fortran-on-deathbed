program test_foundation
  implicit none

  if (2 + 2 /= 4) error stop "integer arithmetic sanity check failed"
  print '(a)', "Foundation tests passed."
end program test_foundation
