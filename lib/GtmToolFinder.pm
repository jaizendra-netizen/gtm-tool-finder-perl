package GtmToolFinder;
use strict;
use warnings;
use HTTP::Tiny;
use JSON::PP ();

our $VERSION = '0.1.0';
our $BASE_URL = 'https://gtm-tool-finder-api.jaizendra.workers.dev';
our @KINDS = qw(tool category comparison glossary);

=head1 NAME

GtmToolFinder - client for the free GTM Tool Finder API (OneGTMLab GTM tool directory)

=head1 SYNOPSIS

  use GtmToolFinder;
  my $c = GtmToolFinder->new;
  my ($entries, $total) = $c->search(q => 'enrichment', kind => 'tool', limit => 5);
  print "$_->{name} $_->{url}\n" for @$entries;
  my $attio = $c->get_entry('attio');
  my $cats  = $c->categories;

Uses only core modules (HTTP::Tiny, JSON::PP). No API key. HTTPS needs IO::Socket::SSL.

=cut

sub new {
    my ($class, %o) = @_;
    my $self = bless {
        base => ($o{base_url} || $BASE_URL),
        http => HTTP::Tiny->new(agent => "gtm-tool-finder-perl/$VERSION", timeout => ($o{timeout} || 20)),
    }, $class;
    $self->{base} =~ s{/+$}{};
    return $self;
}

sub _get {
    my ($self, $path, %params) = @_;
    my $url = $self->{base} . $path;
    my @pairs = map { $_ . '=' . $self->{http}->www_form_urlencode({ x => $params{$_} }) =~ s/^x=//r } sort keys %params;
    $url .= '?' . join('&', @pairs) if @pairs;
    my $res = $self->{http}->get($url, { headers => { Accept => 'application/json' } });
    die "GtmToolFinder: not found: $path\n" if $res->{status} == 404;
    die "GtmToolFinder: HTTP $res->{status} for $path\n" unless $res->{success};
    return JSON::PP::decode_json($res->{content});
}

# search(q => ..., kind => ..., category => ..., limit => 20, offset => 0) -> (\@entries, $total)
sub search {
    my ($self, %a) = @_;
    my $limit = defined $a{limit} ? $a{limit} : 20;
    die "limit must be 1..100\n" if $limit < 1 || $limit > 100;
    if (defined $a{kind}) {
        die "kind must be one of @KINDS\n" unless grep { $_ eq $a{kind} } @KINDS;
    }
    my %p = (limit => $limit, offset => ($a{offset} || 0));
    for my $k (qw(q kind category)) { $p{$k} = $a{$k} if defined $a{$k} && length $a{$k} }
    my $body = $self->_get('/tools', %p);
    return ($body->{data}, $body->{total});
}

sub get_entry {
    my ($self, $id) = @_;
    return $self->_get('/tools/' . $self->{http}->www_form_urlencode({ x => $id }) =~ s/^x=//r);
}

sub categories { return $_[0]->_get('/categories')->{data} }

# all(kind => ...) -> every matching entry, following 100-per-page offset pagination
sub all {
    my ($self, %a) = @_;
    my (@out, $offset);
    $offset = 0;
    while (1) {
        my ($page, $total) = $self->search(%a, limit => 100, offset => $offset);
        push @out, @$page;
        $offset += @$page;
        last if !@$page || $offset >= $total;
    }
    return \@out;
}

1;
