program deathbed_cli
  use, intrinsic :: iso_fortran_env, only: output_unit
  use deathbed, only: banner
  implicit none (type, external)

  write (output_unit, '(a)') banner()
end program deathbed_cli
