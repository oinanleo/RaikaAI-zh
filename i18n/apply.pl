#!/usr/bin/perl
# RaikaAI 汉化脚本：把 i18n/dict.tsv 里的英文文案换成中文，就地改上游的 Kotlin 源码。
# 用法: perl apply.pl <上游仓库根目录>
use strict;
use warnings;
use utf8;

my $root = shift // '.';
my $dir  = "$root/app/src/main/java";
my $here = $0;
$here =~ s{/[^/]+$}{};

my %dict;
open my $d, '<:encoding(UTF-8)', "$here/dict.tsv" or die "no dict: $!";
while (<$d>) {
    chomp;
    my ($en, $zh) = split /\t/, $_, 2;
    next unless defined $zh;
    $dict{$en} = $zh;
}

my @files = `find "$dir" -name '*.kt'`;
my ($changed, $repl) = (0, 0);
for my $f (@files) {
    chomp $f;
    open my $fh, '<:encoding(UTF-8)', $f or next;
    local $/;
    my $src = <$fh>;
    close $fh;
    my $orig = $src;
    for my $en (sort { length($b) <=> length($a) } keys %dict) {
        my $n = () = $src =~ /\Q"$en"\E/g;
        next unless $n;
        $src =~ s/\Q"$en"\E/"$dict{$en}"/g;
        $repl += $n;
    }
    if ($src ne $orig) {
        open my $o, '>:encoding(UTF-8)', $f or die $!;
        print $o $src;
        close $o;
        $changed++;
    }
}

# 特例 1：角色列表的筛选条。状态值保持英文，只改显示的文字
my $cs = "$dir/com/raikaai/app/ui/characters/CharactersScreen.kt";
if (-f $cs) {
    open my $fh, '<:encoding(UTF-8)', $cs or die;
    local $/;
    my $s = <$fh>;
    close $fh;
    my $before = $s;
    $s =~ s{text = filter,}{text = when (filter) {
                                                    "All" -> "全部"
                                                    "Active" -> "活跃"
                                                    "Custom" -> "自定义"
                                                    "Presets" -> "预设"
                                                    else -> filter
                                                },};
    if ($s ne $before) {
        open my $o, '>:encoding(UTF-8)', $cs or die;
        print $o $s;
        close $o;
        print "patched CharactersScreen filter chips\n";
    }
}

# 特例 2：改用独立包名，和官方版共存
my $bg = "$root/app/build.gradle.kts";
if (-f $bg) {
    open my $fh, '<:encoding(UTF-8)', $bg or die;
    local $/;
    my $s = <$fh>;
    close $fh;
    my $before = $s;
    $s =~ s/applicationId = "com\.raikaai\.app"/applicationId = "com.raikaai.app.zh"/;
    if ($s ne $before) {
        open my $o, '>:encoding(UTF-8)', $bg or die;
        print $o $s;
        close $o;
        print "patched applicationId -> com.raikaai.app.zh\n";
    }
}

# 特例 3：小部件按钮文字 + 桌面快捷方式的标签
my $wg = "$root/app/src/main/res/layout/widget_raikaai.xml";
if (-f $wg) {
    open my $fh, '<:encoding(UTF-8)', $wg or die;
    local $/;
    my $s = <$fh>;
    close $fh;
    my $before = $s;
    $s =~ s/android:text="Ask"/android:text="提问"/;
    if ($s ne $before) {
        open my $o, '>:encoding(UTF-8)', $wg or die;
        print $o $s;
        close $o;
    }
}
my $mf = "$root/app/src/main/AndroidManifest.xml";
if (-f $mf) {
    open my $fh, '<:encoding(UTF-8)', $mf or die;
    local $/;
    my $s = <$fh>;
    close $fh;
    my $before = $s;
    $s =~ s/android:label="Ask RaikaAI"/android:label="问 RaikaAI"/;
    if ($s ne $before) {
        open my $o, '>:encoding(UTF-8)', $mf or die;
        print $o $s;
        close $o;
    }
}

# 特例 3：strings.xml 整体换成中文版
if (-f "$here/strings.xml") {
    open my $in, '<:encoding(UTF-8)', "$here/strings.xml" or die;
    local $/;
    my $s = <$in>;
    close $in;
    open my $o, '>:encoding(UTF-8)', "$root/app/src/main/res/values/strings.xml" or die $!;
    print $o $s;
    close $o;
}

print "files changed: $changed, replacements: $repl\n";
