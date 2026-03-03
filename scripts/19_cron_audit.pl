#!/usr/bin/env perl
#Use with care - Made in Luxembourg - facundobarrera.me
use strict;
use warnings;

my $use_color = -t STDOUT;
my $R = $use_color ? "\e[0m" : "";
my $Y = $use_color ? "\e[33m" : "";
my $B = $use_color ? "\e[34m" : "";

print "${B}[info]${R} Cron risk audit\n";
my @entries = `cat /etc/crontab /etc/cron.d/* 2>/dev/null`;
my $risks = 0;
for my $line (@entries) {
  next if $line =~ /^\s*#/ || $line =~ /^\s*$/;
  my @f = split /\s+/, $line;
  next if @f < 7;
  my $cmd = join(" ", @f[6..$#f]);
  my ($bin) = $cmd =~ m{^\s*([/\w\.\-]+)};
  next unless defined $bin && -e $bin;
  my $mode = (stat($bin))[2] & 07777;
  if ($mode & 0002) {
    $risks++;
    printf "${Y}[RISK]${R} world-writable target %04o %s | %s", $mode, $bin, $line;
  }
}
print "${B}[info]${R} risky_entries=$risks\n";
