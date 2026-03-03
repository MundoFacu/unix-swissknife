#!/usr/bin/env perl
#Use with care - Made in Luxembourg - facundobarrera.me
use strict;
use warnings;

my $use_color = -t STDOUT;
my $R = $use_color ? "\e[0m" : "";
my $G = $use_color ? "\e[32m" : "";
my $Y = $use_color ? "\e[33m" : "";
my $B = $use_color ? "\e[34m" : "";

print "${B}[info]${R} SSH failed login analysis\n";
my @lines = `journalctl --since "24 hours ago" -u ssh --no-pager 2>/dev/null`;
@lines = `grep -h "Failed password" /var/log/auth.log* 2>/dev/null` unless @lines;

my (%by_ip, %by_user);
for my $l (@lines) {
  $by_ip{$1}++ if $l =~ /from\s+([0-9.]+)/;
  $by_user{$1}++ if $l =~ /for\s+(?:invalid user\s+)?(\S+)/;
}

print "${Y}[warn]${R} failed_events=", scalar(@lines), "\n";
print "Top source IPs:\n";
my $count = 0;
for my $ip (sort { $by_ip{$b} <=> $by_ip{$a} } keys %by_ip) {
  printf "%5d %s\n", $by_ip{$ip}, $ip;
  last if ++$count >= 20;
}

print "Top targeted usernames:\n";
for my $u (sort { $by_user{$b} <=> $by_user{$a} } keys %by_user) {
  printf "%5d %s\n", $by_user{$u}, $u;
}

print "${G}[ok]${R} analysis complete\n";
