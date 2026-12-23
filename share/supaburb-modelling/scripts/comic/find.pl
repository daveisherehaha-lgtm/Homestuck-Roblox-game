# Which pages of Homestuck mention something:   perl tools/comic/find.pl '(?i)magic chest' 25
# Page numbers are the ones in homestuck.com's addresses. The index stays in references/comic (not in git): tools/comic/panels.sh gets it.
use strict; use JSON::PP; use FindBin; local $/;
open my $f, '<', "$FindBin::Bin/../../references/comic/index.json" or die "no index yet: run tools/comic/panels.sh once\n";
my ($re, $n) = ($ARGV[0], $ARGV[1] || 90); my $c = 0; binmode STDOUT, ':utf8';
for my $e (@{ decode_json(<$f>) }) {
	next unless $e->{c} =~ /$re/;
	(my $t = $e->{c}) =~ s/<[^>]+>//g; $t =~ s/\s+/ /g;
	my $i = $t =~ /$re/ ? $-[0] : 0;
	print "$e->{p} " . substr($t, $i > 70 ? $i - 70 : 0, 170) . "\n"; last if ++$c >= $n;
}
print "== $c\n";
