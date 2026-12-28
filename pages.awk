BEGIN {
    print "@echo off"
    print "echo Code page / keyboard - Up/Down to change, Enter for LFN, Esc for 8.3"
    print "set AVCP="
    print "set SHORT="
    print "A:\\PAGES.COM"
    file[1] = "KEYBOARD"
    for (i=2; i<=4; i++) file[i] = "KEYBRD" i
}
{
    cp=$1; country=$2; font=$3; kb=$4; lib=$5
    sub(/^([^ ]+ ){5}/, "")
    if (!index(lfn, " " cp " ")) $0 = $0 " [8.3]"
    if (length > 40 || NR > 126 || lib > 4) exit 1
    printf "{%d, \"\\r%2d  CP%-5s  %-40s       $\"},\n", country, NR, cp, $0 > rows
    setup[NR] = ":p" NR "\nset AVCP=" cp "\nA:\\MODE.COM CON CP PREP=((" cp ") A:\\" font ".CPX)\nCHCP " cp "\nA:\\MODE.COM CON CP SELECT=" cp
    if (kb=="RU" && cp!=866) setup[NR] = setup[NR] "\necho Russian Windows 95/98 normally uses CP866. Select the first entry for it."
    if (kb=="RU") setup[NR] = setup[NR] "\necho Latin input. Alt+Right Shift for Russian, Alt+Left Shift for Latin."
    if (lib) {
        setup[NR] = setup[NR] "\nA:\\KEYB.EXE " kb "," cp ",A:\\" file[lib] ".SYS" (kb=="AR" ? " /ID:470" : "") "\nif errorlevel 1 goto failed"
    }
}
END {
    print "if errorlevel " 129+NR " goto failed"
    print "if errorlevel 129 set SHORT=1"
    for (i=NR; i; i--) print "if errorlevel " 128+i " goto p" i
    print "if errorlevel " NR+1 " goto failed"
    for (i=NR; i; i--) print "if errorlevel " i " goto p" i
    print "goto failed"
    for (i=1; i<=NR; i++) print setup[i] "\ngoto done"
    print ":failed\necho Check code page and keyboard settings before entering filenames.\n:done"
}
