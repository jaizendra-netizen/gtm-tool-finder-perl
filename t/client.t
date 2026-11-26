use strict;
use warnings;
use Test::More;
use FindBin;
use lib "$FindBin::Bin/../lib";
use GtmToolFinder;

# Live tests against the public API (no key needed).
my $c = GtmToolFinder->new;

my ($e, $total) = $c->search(q => 'enrichment', limit => 5);
ok($total > 0, 'search returns a total');
ok(@$e <= 5, 'limit respected');
ok((grep { $_->{url} =~ m{^https://www\.onegtmlab\.dev/tool-directory} } @$e) == @$e, 'urls point at the directory');

my ($cmp, $ct) = $c->search(kind => 'comparison', limit => 3);
is(scalar @$cmp, 3, 'kind filter, 3 rows');
ok($ct >= 90, 'at least 90 comparisons');
ok((grep { $_->{kind} eq 'comparison' } @$cmp) == 3, 'all comparisons');

is($c->get_entry('attio')->{name}, 'Attio', 'get_entry');
eval { $c->get_entry('no-such-entry-xyz') };
like($@, qr/not found/, 'unknown id dies with not found');

ok((grep { $_->{slug} eq 'crm' } @{ $c->categories }), 'categories include crm');

my $all = $c->all(kind => 'glossary');
my (undef, $gt) = $c->search(kind => 'glossary', limit => 1);
is(scalar @$all, $gt, 'all() follows pagination');

eval { $c->search(kind => 'nope') };
like($@, qr/kind must be/, 'bad kind rejected');
eval { $c->search(limit => 500) };
like($@, qr/limit/, 'bad limit rejected');

done_testing;
