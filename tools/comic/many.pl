# Several searches of the comic in one reading of it:   perl tools/comic/many.pl 5 '(?i)grimoire' '(?i)skulltop' ...   (at most 5 hits each)
use strict; use JSON::PP; use FindBin; local $/;
open my $f, '<', "$FindBin::Bin/../../references/comic/index.json" or die "no index yet: run tools/comic/panels.sh once\n";
my $n = shift @ARGV; my @re = map { qr/$_/ } @ARGV; my @hits = map { [] } @re; binmode STDOUT, ':utf8';
for my $e (@{ decode_json(<$f>) }) {
	(my $t = $e->{c}) =~ s/<[^>]+>/ /g; $t =~ s/\s+/ /g;
	for my $k (0 .. $#re) {
		next if @{ $hits[$k] } >= $n or $t !~ $re[$k];
		push @{ $hits[$k] }, "$e->{p} " . substr($t, $-[0] > 80 ? $-[0] - 80 : 0, 240);
	}
}
for my $k (0 .. $#re) { print "### $ARGV[$k]\n", map { "$_\n" } @{ $hits[$k] } }
