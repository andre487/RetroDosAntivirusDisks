import contextlib
import json
import os
import pathlib
import re
import shutil
import struct
import subprocess
import tempfile
import time
import zipfile

ROOT = pathlib.Path(__file__).resolve().parents[1]
IMAGE = "disk.img@@32256"
BASE = ROOT / "dist/BASE.IMG"


def run(*args):
    return subprocess.check_output(args)


def prepare():
    shutil.copyfile(BASE, "boot.img")
    run("unzip", "-q", ROOT / "dist/FPROTDOS.ZIP")
    os.rename("F-PROT", "FPROT")
    # Add reports only on the disposable images.
    auto = run("mtype", "-i", "boot.img", "::AUTOEXEC.BAT")
    assert b"doskey" not in auto.lower()
    pathlib.Path("START.BAT").write_bytes(auto + (
        "chcp > C:\\PAGE.TXT\r\ndrives > C:\\DRIVES.TXT\r\ndir C:\\TEST > C:\\DIR.TXT\r\n"
        "call SCAN {args}\r\necho TEST-END\r\n"
    ).encode())
    scan = run("mtype", "-i", "boot.img", "::SCAN.BAT")
    pathlib.Path("SCAN.BAT").write_bytes(scan.replace(
        b"/HARD /OLD", b"/HARD /OLD /LIST /REPORT=C:\\LOG.TXT"))
    run("mcopy", "-oi", "boot.img", "SCAN.BAT", "::")
    with open("disk.img", "wb") as disk:
        disk.truncate(32 << 20)
        partition(disk, 0, 6, 63, 65473)
    run("mformat", "-i", IMAGE, "-H", "63", "-h", "16", "-s", "63", "-T", "65473", "::")
    run("mcopy", "-si", IMAGE, "FPROT", "::")
    run("mmd", "-i", IMAGE, "::TEST")
    # Verify archive depth using a harmless DOS utility inside nine ZIP files.
    data = run("mtype", "-i", "boot.img", "::DRIVES.COM")
    for level in range(9):
        with zipfile.ZipFile("NEST.ZIP", "w", zipfile.ZIP_DEFLATED) as archive:
            archive.writestr("A.ZIP" if level else "DEMO.COM", data)
        data = pathlib.Path("NEST.ZIP").read_bytes()
    run("mcopy", "-i", IMAGE, "NEST.ZIP", "::TEST/")
    shutil.copyfile("disk.img", "blank.img")


def partition(disk, offset, kind, start, sectors, slot=0):
    disk.seek(offset + 450 + slot * 16)
    disk.write(struct.pack("<B3xII", kind, start, sectors))
    disk.seek(offset + 510)
    disk.write(b"\x55\xaa")


def logical_drive(cp):
    start = os.path.getsize("disk.img") // 512
    sectors = 131072
    with open("disk.img", "r+b") as disk:
        disk.truncate((start + sectors) * 512)
        partition(disk, 0, 0x0F, start, sectors, slot=1)
        partition(disk, start * 512, 0x0C, 63, sectors - 63)
    offset = (start + 63) * 512
    run("mformat", "-i", f"disk.img@@{offset}", "-F", "-H", str(start + 63),
        "-T", str(sectors - 63), "-v", "LOGICAL", "::")
    with open("disk.img", "r+b") as disk:
        disk.seek(offset)
        boot = disk.read(512)
        reserved, count = struct.unpack_from("<HB", boot, 14)
        size = struct.unpack_from("<I", boot, 36)[0]
        root = offset + (reserved + count * size) * 512
        disk.seek(root + 11)
        assert disk.read(1) == b"\x08"
        # Deliberately read a CP866 volume with CP437 selected.
        name = {737: "ΔΟΚΙΜΗ", 850: "DATA"}.get(cp, "РЕЗЕРВ $ДОС")
        label = name.ljust(11).encode(f"cp{866 if cp == 437 else cp}")
        assert len(label) == 11
        disk.seek(root)
        if cp == 850:
            disk.write(label + b"\x29")  # Volume, archive and read-only.
            disk.seek(offset + 71)
            disk.write(b"NO NAME    ")
        elif cp == 855:
            disk.write(b"\0")  # Only the boot sector retains the label.
            disk.seek(offset + 71)
            disk.write(label)
        else:
            disk.write(label + b"\x28")  # Volume label with archive bit.


@contextlib.contextmanager
def boot(disk=False):
    args = ["qemu-system-i386", "-display", "none", "-qmp", "stdio", "-boot", "a",
            "-m", "32", "-drive", f"file={'boot.img' if disk else BASE},if=floppy,id=fda,format=raw,readonly=on"]
    if disk:
        args.extend(["-drive", "file=disk.img,format=raw,if=ide"])
    with subprocess.Popen(args, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True) as vm:
        def command(name, **kwargs):
            print(json.dumps({"execute": name, "arguments": kwargs}), file=vm.stdin, flush=True)
            for line in vm.stdout:
                reply = json.loads(line)
                if "event" not in reply:
                    assert "return" in reply, reply
                    return
            raise RuntimeError("QEMU exited")

        def key(keys):
            for k in keys.split():
                command("human-monitor-command", **{"command-line": f"sendkey {k} 20"})
                time.sleep(0.05)

        def wait(*strings):
            for _ in range(300):
                command("pmemsave", val=0xB8000, size=4000, filename="screen")
                screen = pathlib.Path("screen").read_bytes()[::2].decode("cp437")
                if all(s in screen for s in strings):
                    return screen
                time.sleep(0.1)
            raise AssertionError((strings, screen))

        try:
            assert "QMP" in json.loads(vm.stdout.readline())
            command("qmp_capabilities")
            yield key, wait, command
        finally:
            command("quit")


def check_menu(mode, scan_keys="s c a n ret"):
    with boot() as (key, wait, command):
        wait("FreeDOS - Offline antivirus scanner")
        wait("3 - CompactFlash via SystemSoft", "4 - CompactFlash via CFATA", "5 - IDE CD-ROM")
        key(str(mode))
        if mode == 4:
            wait("CFATA unavailable")
            key("ret")
        wait("CP866       Cyrillic Russian")
        if mode == 4:
            key("up")
            wait("Crimean Tatar with Hryvnia")
        key("ret")
        if mode == 2:
            for name in ("DATA1", "DATA2", "DATA3", "BASE"):
                wait(f"Insert {name} in A:")
                command("blockdev-change-medium", device="fda", format="raw",
                        filename=str(BASE.with_name(name + ".IMG")))
                key("ret")
            screen = wait("Type SCAN or SCAN X to start.", "A:\\>")
            assert "Checking F-PROT" not in screen
            key("s c a n spc d ret")
            wait("Boot menu 2 - RAM disk: SCAN or SCAN X")
            key(scan_keys)
            wait("Checking F-PROT 3.16f and definitions on X:", "CRC32 OK")
            return
        tip = {3: "CARDINFO /V", 4: "UR on CP30033 types Crimean Tatar", 5: "DIR R:\\FPROT"}
        wait(tip[mode], "command history")
        if mode != 4:
            return
        wait("Using 8.3 names")
        key("s c a n spc slash shift-slash ret")
        wait("Boot menu 3 - CompactFlash via SystemSoft", "Boot menu 4 - CompactFlash via CFATA",
             "Boot menu 5 - IDE CD-ROM: SCAN R", "Verify the source drive letter")
        key("up spc x")
        wait("A:\\>scan /? x")
        key("esc r e a d m e ret")
        wait("3  CompactFlash via SystemSoft", "4  CompactFlash via CFATA", "5  IDE CD-ROM")


def check(cp, layout, names, args="C"):
    start = pathlib.Path("START.BAT").read_bytes()
    pathlib.Path("AUTOEXEC.BAT").write_bytes(start.replace(b"{args}", args.encode()))
    run("mcopy", "-oi", "boot.img", "AUTOEXEC.BAT", "::")
    pages = (ROOT / "pages.txt").read_text().splitlines()
    index = next(i for i, row in enumerate(pages)
                 if row.startswith(f"{cp} ") and f" {layout} " in row)
    shutil.copyfile("blank.img", "disk.img")
    config = pathlib.Path("mtoolsrc").resolve()
    config.write_text(f"default_codepage={cp}\n")
    os.environ["MTOOLSRC"] = str(config)
    if cp == 866:
        run("mlabel", "-i", IMAGE, "::RUSSIAN DOS")
    for name in names:
        run("mcopy", "-i", IMAGE, "FPROT/316F.NEW", "::TEST/" + name)
    if cp in (866, 855, 437, 737, 850):
        logical_drive(cp)
    with boot(disk=True) as (key, wait, _):
        wait("Local C")
        key("ret")
        wait("Code page   Character set", "For Russian filenames choose option 1 (CP866).",
             "CP866       Cyrillic Russian")
        key("down " * index)
        wait(f"{index + 1}   CP{cp} ")
        if cp == 855:
            wait("Cyrillic South Slavic")
        key("ret")
        wait("TEST-END")

    def read(name):
        return run("mtype", "-i", IMAGE, "::" + name + ".TXT").decode(f"cp{cp}")

    drives = read("DRIVES")
    assert re.search(r"A: +DUALSCAN +1424 KiB", drives), drives
    assert re.search(r"B: +(Not ready|Floppy alias)", drives), drives
    primary = "RUSSIAN DOS" if cp == 866 else "-"
    assert re.search(f"C: +{primary} +31 MiB", drives), drives
    if cp == 850:
        assert re.search(r"D: +DATA +62 MiB", drives), drives
    if cp in (866, 855, 437, 737):
        label = "ΔΟΚΙΜΗ" if cp == 737 else "РЕЗЕРВ $ДОС"
        if cp == 437:
            label = label.encode("cp866").decode("cp437")
        if cp == 855:
            label += "*"
        assert re.search(f"D: +{re.escape(label)} +62 MiB", drives), drives
    assert f"current codepage is {cp}." in read("PAGE")
    listing, report = read("DIR"), read("LOG")
    assert "error on scanning" not in report.lower(), report
    assert "Action: Report only" in report
    switches = next(line for line in report.splitlines() if line.startswith("Switches:")).split()
    assert "/PACKED" in switches and "/OLD" in switches
    quick = "/QUICK" in args.upper()
    extra = "/EXTRA" in args.upper()
    assert ("Files: Attempt to identify files" if quick else 'Files: "Dumb" scan of all files') in report
    for option in ("/AI", "/COLLECT"):
        assert (option in switches) == extra
    if extra:
        assert "->DEMO.COM" in report
    else:
        limit = next(line for line in report.splitlines() if "maximum archive level exceeded" in line)
        assert limit.count("->A.ZIP") == (1 if quick else 5), limit
    for name in names:
        assert name in listing, listing
        alias = run("mshortname", "-i", IMAGE, "::TEST/" + name).decode(f"cp{cp}").strip().split("/")[-1]
        assert "C:\\TEST\\" + alias in report, (alias, report)
    print(f"CP{cp}", *names)


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as tmp:
        os.chdir(tmp)
        for mode in (2, 3, 4, 5):
            check_menu(mode)
        check_menu(2, "s c a n spc x ret")
        prepare()
        check(866, "RU", ["ЗВУКИ.WAV", "ЁЖИК.EXE", "Длинное русское имя.wav", "ЯРЛЫК.LNK"])
        check(855, "RU", ["ЗВУКИ.WAV", "Русский текст.txt"])
        check(437, "US", ["SAMPLE.EXE", "Long name.txt"], "C /quick")
        check(737, "GK", ["ΔΟΚΙΜΗ.TXT"], "/ExTrA")
        check(850, "GR", ["GRÜN.TXT", "Schöne Grüße.txt"])
        check(852, "PL", ["ŁÓDŹ.TXT", "Zażółć gęślą.txt"])
