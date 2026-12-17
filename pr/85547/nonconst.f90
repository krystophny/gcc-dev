program nonconst
  implicit none
  character(:), allocatable :: w
  integer :: k = 6
  w = "xyz"
  call show ([character(len=k) :: w, "q"])
  call show ([character(len=k) :: "xyz", "q"])
contains
  subroutine show (a)
    character(len=*), intent(in) :: a(:)
    print '(a,i0,a,a,a)', "len=", len(a), " [", a(1), "]"
  end subroutine show
end program nonconst
