program test_foundation
  implicit none

  character(len=*), parameter :: greeting = "Hello, Pages!"

  if (trim(greeting) /= "Hello, Pages!") then
    error stop "foundation smoke test failed"
  end if

  print '(a)', "foundation smoke test passed"
end program test_foundation
