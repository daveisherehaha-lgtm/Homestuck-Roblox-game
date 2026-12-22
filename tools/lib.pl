use strict;
sub sl { local $/; open my $f,'<:raw',$_[0] or die $_[0]; my $s=<$f>; $s=~s/\r\n/\n/g; $s } sub sp { open my $f,'>:raw',$_[0]; print $f $_[1] }
sub rep { my($sref,$a,$b)=@_; my $n=()=$$sref=~/\Q$a\E/g; die "found $n times: ".substr($a,0,90) unless $n==1; $$sref=~s/\Q$a\E/$b/ }
1;
