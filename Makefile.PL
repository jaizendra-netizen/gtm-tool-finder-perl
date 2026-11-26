use ExtUtils::MakeMaker;
WriteMakefile(
    NAME => 'GtmToolFinder',
    VERSION_FROM => 'lib/GtmToolFinder.pm',
    ABSTRACT => 'Client for the free GTM Tool Finder API (OneGTMLab GTM tool directory)',
    LICENSE => 'mit',
    EXE_FILES => ['bin/gtm-tool-finder'],
    PREREQ_PM => { 'HTTP::Tiny' => 0.056, 'JSON::PP' => 2.0 },
);
