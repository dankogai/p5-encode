#
# This test aims to detect (using CPAN Testers) platforms where the locale
# encoding detection doesn't work.
#

use strict;
use warnings;

use Test::More tests => 13;

use encoding ();
use Encode qw<find_encoding>;

my $locale_encoding = encoding::_get_locale_encoding;

SKIP: {
    defined $locale_encoding or skip 'no locale encoding found', 3;

    is(ref $locale_encoding, '', '_get_locale_encoding returns a scalar value');

    my $enc = find_encoding($locale_encoding);
    ok(defined $enc, 'encoding returned is supported')
	or diag("Encoding: ", explain($locale_encoding));
    isa_ok($enc, 'Encode::Encoding');
    eval { note($locale_encoding, ' => ', $enc->name); };
}

# The locale name is only parsed when langinfo() gives no known codeset.
SKIP: {
    eval { require POSIX; require I18N::Langinfo; 1 }
        or skip 'POSIX and I18N::Langinfo needed', 10;
    $^O eq 'MSWin32' and skip 'code page is used on Windows', 10;

    no warnings qw(redefine prototype);
    my $locale;
    local *I18N::Langinfo::langinfo = sub { 'no-such-codeset' };
    local *POSIX::setlocale         = sub { $locale };

    my @tests = (
        [ 'ja_JP'     => 'euc-jp' ],
        [ 'japanese'  => 'euc-jp' ],
        [ 'ko_KR'     => 'euc-kr' ],
        [ 'zh_CN'     => 'euc-cn' ],
        [ 'zh_TW'     => 'euc-tw' ],
        [ 'taiwanese' => 'euc-tw' ],
        # not one of the known names, so left alone
        [ 'ja_JPX'    => 'euc' ],
        [ 'notkorean' => 'euc' ],
        [ 'zh_CNX'    => 'euc' ],
        [ 'zh_TWX'    => 'euc' ],
    );
    for (@tests) {
        my ( $name, $expect ) = @$_;
        $locale = "$name.euc";
        is( encoding::_get_locale_encoding(), $expect, "locale $locale" );
    }
}
