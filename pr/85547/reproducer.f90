program r
    implicit none
    character(:), allocatable :: s
    s = "short"
    call show([character(len=256) :: s])
contains
    subroutine show(lines)
        character(len=*), intent(in) :: lines(:)
        print '(a,i0,a,a,a)', "len=", len(lines), " [", trim(lines(1)), "]"
    end subroutine show
end program r
