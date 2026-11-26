# gtm-tool-finder-perl

A Perl module and command-line tool for the free, read-only
[GTM Tool Finder API](https://gtm-tool-finder-api.jaizendra.workers.dev), which serves the public
[OneGTMLab GTM tool directory](https://www.onegtmlab.dev/tool-directory): API reviews of sales and marketing tools,
head-to-head comparisons and plain-English glossary terms. No API key. Core modules only (`HTTP::Tiny`, `JSON::PP`);
HTTPS needs `IO::Socket::SSL`, which ships with most Perl installs.

## Use

```perl
use GtmToolFinder;
my $c = GtmToolFinder->new;

my ($entries, $total) = $c->search(q => 'enrichment', kind => 'tool', limit => 5);
print "$_->{name}  $_->{url}\n" for @$entries;

my $attio = $c->get_entry('attio');          # dies with "not found" for an unknown id
my $cats  = $c->categories;                  # slug, name, url, tool_count
my $every_comparison = $c->all(kind => 'comparison');   # follows 100-per-page pagination
```

## Command line

```bash
perl bin/gtm-tool-finder apollo
perl bin/gtm-tool-finder --kind comparison --limit 5 clay
perl bin/gtm-tool-finder --categories
perl bin/gtm-tool-finder --get attio --json
```

## Test

```bash
prove -l t/
```

The tests call the live API, so they need an internet connection.

Built by [OneGTMLab](https://www.onegtmlab.dev), a GTM engineering agency. MIT licensed.
