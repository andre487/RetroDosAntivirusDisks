import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { setTimeout as sleep } from "node:timers/promises";
import { V86 } from "v86";

const root = process.cwd();
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), "dos-names-"));
const run = (cmd, ...args) => execFileSync(cmd, args, { cwd: tmp });
const pages = fs.readFileSync("pages.txt", "utf8").trim().split("\n");
const image = "disk.img@@32256";

function prepare() {
    fs.copyFileSync("dist/BASE.IMG", tmp + "/boot.img");
    run("unzip", "-q", root + "/dist/FPROTCF.ZIP");
    fs.renameSync(tmp + "/F-PROT", tmp + "/FPROT");
    // Exercise the shipped SCAN wrapper, with a report only on the disposable disk.
    const read = name => run("mtype", "-i", "boot.img", "::" + name).toString();
    fs.writeFileSync(tmp + "/AUTOEXEC.BAT", read("AUTOEXEC.BAT") +
        "chcp > C:\\PAGE.TXT\r\ndrives > C:\\DRIVES.TXT\r\ndir C:\\TEST > C:\\DIR.TXT\r\ncall SCAN C\r\necho TEST-END\r\n");
    fs.writeFileSync(tmp + "/SCAN.BAT", read("SCAN.BAT").replace(
        "/HARD /OLD", "/HARD /OLD /LIST /REPORT=C:\\LOG.TXT"));
    run("mcopy", "-oi", "boot.img", "AUTOEXEC.BAT", "SCAN.BAT", "::");
    // FAT16 partition starting at LBA 63, matching mformat below.
    const disk = Buffer.alloc(32 << 20);
    disk[450] = 6;
    disk.writeUInt32LE(63, 454);
    disk.writeUInt32LE(disk.length / 512 - 63, 458);
    disk.writeUInt16LE(0xaa55, 510);
    fs.writeFileSync(tmp + "/disk.img", disk);
    run("mformat", "-i", image, "-H", "63", "-h", "16", "-s", "63", "-T", "65473", "::");
    run("mcopy", "-si", image, "FPROT", "::");
    run("mmd", "-i", image, "::TEST");
    fs.copyFileSync(tmp + "/disk.img", tmp + "/blank.img");
}

// Add an extended partition with one logical FAT32 volume after C:.
function withLogicalDrive(primary, cp) {
    const start = primary.length / 512;
    const sectors = 131072;
    const disk = Buffer.alloc(primary.length + sectors * 512);
    primary.copy(disk);
    const ebr = disk.subarray(primary.length);
    disk[466] = 0x0f;
    disk.writeUInt32LE(start, 470);
    disk.writeUInt32LE(sectors, 474);
    ebr[450] = 0x0c;
    ebr.writeUInt32LE(63, 454);
    ebr.writeUInt32LE(sectors - 63, 458);
    ebr.writeUInt16LE(0xaa55, 510);
    fs.writeFileSync(tmp + "/disk.img", disk);
    const offset = (start + 63) * 512;
    run("mformat", "-i", "disk.img@@" + offset, "-F", "-H", String(start + 63),
        "-T", String(sectors - 63), "-v", "LOGICAL", "::");
    const result = fs.readFileSync(tmp + "/disk.img");
    const fat = result.subarray(offset);
    const root = (fat.readUInt16LE(14) + fat[16] * fat.readUInt32LE(36)) * 512;
    assert.equal(fat[root + 11], 8);
    const label = execFileSync("iconv", ["-f", "UTF-8", "-t", "CP" + (cp === 437 ? 866 : cp)],
        { input: (cp === 737 ? "ΔΟΚΙΜΗ" : "РЕЗЕРВ $ДОС").padEnd(11) });
    assert.equal(label.length, 11);
    if (cp !== 855) {
        fat[root + 11] |= 0x20;
        label.copy(fat, root);
    } else {
        label.copy(fat, 71);
        fat[root] = 0; // Only the boot sector retains the label.
    }
    return result;
}

function boot(floppy, disk) {
    const vm = new V86({
        wasm_path: "tests/node_modules/v86/build/v86.wasm",
        bios: { url: "tests/seabios.bin" }, vga_bios: { url: "tests/vgabios.bin" },
        fda: { url: floppy }, hda: disk && { buffer: disk.buffer },
        boot_order: 0x321, memory_size: 32 << 20, autostart: true
    });
    const key = n => vm.keyboard_send_scancodes(n < 0 ? [42, -n, 128-n, 170] : [n, n+128]);
    async function wait(text) {
        for (let i = 0; i < 600; i++) {
            if (vm.screen_adapter?.get_text_screen().join("\n").includes(text)) return;
            await sleep(50);
        }
        throw Error("Missing " + text + "\n" + vm.screen_adapter.get_text_screen().join("\n"));
    }
    return { vm, key, wait };
}

async function checkMenu(mode) {
    const { vm, key, wait } = boot("dist/BASE.IMG");
    try {
        await wait("3 - CompactFlash via SystemSoft");
        await wait("4 - CompactFlash via CFATA");
        await wait("5 - IDE CD-ROM");
        key(mode + 1);
        if (mode === 4) {
            await wait("CFATA unavailable");
            key(28);
        }
        await wait("CP866       Cyrillic Russian");
        if (mode === 4) {
            key(72);
            await wait("Crimean Tatar with Hryvnia");
        }
        key(28);
        await wait({3: "CARDINFO /V", 4: "UR on CP30033 types Crimean Tatar", 5: "DIR R:\\FPROT"}[mode]);
        await wait("command history");
        if (mode !== 4) return;
        await wait("Using 8.3 names");
        // Type SCAN /? using the physical keys, then open the on-disk README.
        for (const code of [31, 46, 30, 49, 57, 53, -53, 28]) { key(code); await sleep(40); }
        await wait("Boot menu 3 - CompactFlash via SystemSoft");
        await wait("Boot menu 4 - CompactFlash via CFATA");
        await wait("Boot menu 5 - IDE CD-ROM: SCAN R");
        for (const code of [19, 18, 30, 32, 50, 18, 28]) { key(code); await sleep(40); }
        await wait("3  CompactFlash via SystemSoft");
        await wait("4  CompactFlash via CFATA");
        await wait("5  IDE CD-ROM");
    } finally {
        await vm.destroy();
    }
}

async function check(cp, layout, names) {
    const index = pages.findIndex(row => row.startsWith(cp + " ") && row.includes(" " + layout + " "));
    assert.ok(index >= 0);
    fs.copyFileSync(tmp + "/blank.img", tmp + "/disk.img");
    fs.writeFileSync(tmp + "/mtoolsrc", "default_codepage=" + cp + "\n");
    process.env.MTOOLSRC = tmp + "/mtoolsrc";
    if (cp === 866) run("mlabel", "-i", image, "::RUSSIAN DOS");
    for (const name of names) run("mcopy", "-i", image, "FPROT/316F.NEW", "::TEST/" + name);
    let disk = fs.readFileSync(tmp + "/disk.img");
    if ([866, 855, 437, 737].includes(cp)) disk = withLogicalDrive(disk, cp);
    const { vm, key, wait } = boot(tmp + "/boot.img", disk);
    try {
        await wait("Local C");
        key(28);
        await wait("Code page   Character set");
        await wait("For Russian Windows 95/98 choose option 1 (CP866).");
        await wait("CP866       Cyrillic Russian");
        for (let i = 0; i < index; i++) {
            key(80);
            await sleep(35);
        }
        await wait(`${index + 1}   CP${cp} `);
        if (cp === 855) await wait("Cyrillic South Slavic");
        key(28);
        await wait("TEST-END");
        fs.writeFileSync(tmp + "/disk.img", disk);
    } finally {
        await vm.destroy();
    }
    const decode = bytes => execFileSync("iconv", ["-f", "CP" + cp, "-t", "UTF-8"],
        { input: bytes, encoding: "utf8" });
    const drives = decode(run("mtype", "-i", image, "::DRIVES.TXT"));
    assert.match(drives, /A: +DUALSCAN +1424 KiB/);
    assert.match(drives, /B: +(Not ready|Floppy alias)/);
    assert.match(drives, cp === 866 ? /C: +RUSSIAN DOS +31 MiB/ : /C: +- +31 MiB/);
    if (cp === 737) assert.match(drives, /D: +ΔΟΚΙΜΗ +62 MiB/);
    if (cp === 866) assert.match(drives, /D: +РЕЗЕРВ \$ДОС +62 MiB/);
    if (cp === 855) assert.match(drives, /D: +РЕЗЕРВ \$ДОС\* +62 MiB/);
    // Reading CP866 bytes under CP437 must still print the complete row.
    if (cp === 437) assert.match(drives, /D: +.{7}\$.{3} +62 MiB/);
    assert.ok(decode(run("mtype", "-i", image, "::PAGE.TXT")).includes("current codepage is " + cp + "."));
    const listing = decode(run("mtype", "-i", image, "::DIR.TXT"));
    const report = decode(run("mtype", "-i", image, "::LOG.TXT"));
    assert.doesNotMatch(report, /Error on scanning/i);
    for (const name of names) {
        assert.ok(listing.includes(name), listing);
        const alias = decode(run("mshortname", "-i", image, "::TEST/" + name)).trim().split("/").pop();
        assert.ok(report.includes("C:\\TEST\\" + alias), report + "\nExpected " + alias);
    }
    console.log("CP" + cp, names.join(", "));
}

try {
    for (const mode of [3, 4, 5]) await checkMenu(mode);
    prepare();
    await check(866, "RU", ["ЗВУКИ.WAV", "ЁЖИК.EXE", "Длинное русское имя.wav", "ЯРЛЫК.LNK"]);
    await check(855, "RU", ["ЗВУКИ.WAV", "Русский текст.txt"]);
    await check(437, "US", ["SAMPLE.EXE", "Long name.txt"]);
    await check(737, "GK", ["ΔΟΚΙΜΗ.TXT"]);
    await check(850, "GR", ["GRÜN.TXT", "Schöne Grüße.txt"]);
    await check(852, "PL", ["ŁÓDŹ.TXT", "Zażółć gęślą.txt"]);
} finally {
    fs.rmSync(tmp, { recursive: true, force: true });
}
