# The start of every page's title and narration in a range:   perl tools/comic/pages.pl 1960 1982 400
use strict; use JSON::PP; use FindBin; local $/;
open my $f, '<', "$FindBin::Bin/../../references/comic/index.json" or die "no index yet: run tools/comic/panels.sh once\n";
my ($a, $b, $w) = @ARGV; $w ||= 230; my %t; binmode STDOUT, ':utf8';
for (@{ decode_json(<$f>) }) {
	next if $_->{p} < $a || $_->{p} > $b; next unless $_->{h} eq 'title' || $_->{h} eq 'narration';
	(my $c = $_->{c}) =~ s/<[^>]+>//g; $c =~ s/\s+/ /g; $t{$_->{p}} .= $_->{h} eq 'title' ? "[$c] " : "$c ";
}
print "$_ " . substr($t{$_}, 0, $w) . "\n" for sort { $a <=> $b } keys %t;
