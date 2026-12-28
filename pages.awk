BEGIN {
    print "@echo off"
    print "echo Up/Down to change, Enter to select, Esc for 8.3 names"
    print "set AVCP="
    print "set SHORT="
    print "A:\\PAGES.COM"
    file[1] = "KEYBOARD"
    for (i=2; i<=4; i++) file[i] = "KEYBRD" i
}
NR == FNR {
    # CPIDOS lists some pages again with abbreviated names in later font packs.
    if ($1 ~ /^[0-9]+$/ && $2 == "-" && !($1 in charset)) {
        cp = $1
        sub(/^[ ]*[0-9]+ - /, "")
        sub(/ \([0-9*]\).*/, "")
        charset[cp] = $0
    }
    next
}
{
    cp=$1; country=$2; font=$3; kb=$4; lib=$5
    sub(/^([^ ]+ ){5}/, "")
    if (!charset[cp] || length(charset[cp]) > 32 || length > 15 || FNR > 126 || lib > 4) exit 1
    shortname = index(lfn, " " cp " ") ? "" : "[8.3]"
    printf "{%d, \"\\r%2d   CP%-5s     %-32s  %-15s  %-5s$\"},\n", country, FNR, cp, charset[cp], $0, shortname > rows
    setup[FNR] = ":p" FNR "\nset AVCP=" cp "\nA:\\MODE.COM CON CP PREP=((" cp ") A:\\" font ".CPX)\nCHCP " cp "\nA:\\MODE.COM CON CP SELECT=" cp

    if (lib) {
        setup[FNR] = setup[FNR] "\nA:\\KEYB.EXE " kb "," cp ",A:\\" file[lib] ".SYS" (kb=="AR" ? " /ID:470" : "") "\nif errorlevel 1 goto failed"
        if (cp == 30033)
            setup[FNR] = setup[FNR] "\necho UR on CP30033 types Crimean Tatar. Use Shift+I for ASCII I."
        else if (kb ~ /^(AR|BL|BG|GK|IL|RU|UR)$/)
            setup[FNR] = setup[FNR] "\necho Alt+Right Shift for " $0 ", Alt+Left Shift for Latin."
    }
}
END {
    print "if errorlevel " 129+FNR " goto failed"
    print "if errorlevel 129 set SHORT=1"
    for (i=FNR; i; i--) print "if errorlevel " 128+i " goto p" i
    print "if errorlevel " FNR+1 " goto failed"
    for (i=FNR; i; i--) print "if errorlevel " i " goto p" i
    print "goto failed"
    for (i=1; i<=FNR; i++) print setup[i] "\ngoto done"
    print ":failed\necho Check code page and keyboard settings before entering filenames.\n:done"
}
