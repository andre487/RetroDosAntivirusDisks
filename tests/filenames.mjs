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

async function check(cp, layout, names) {
    const index = pages.findIndex(row => row.startsWith(cp + " ") && row.includes(" " + layout + " "));
    assert.ok(index >= 0);
    fs.copyFileSync(tmp + "/blank.img", tmp + "/disk.img");
    fs.writeFileSync(tmp + "/mtoolsrc", "default_codepage=" + cp + "\n");
    process.env.MTOOLSRC = tmp + "/mtoolsrc";
    if (cp === 866) run("mlabel", "-i", image, "::RUSSIAN DOS");
    for (const name of names) run("mcopy", "-i", image, "FPROT/316F.NEW", "::TEST/" + name);
    const disk = fs.readFileSync(tmp + "/disk.img");
    const vm = new V86({
        wasm_path: "tests/node_modules/v86/build/v86.wasm",
        bios: { url: "tests/seabios.bin" }, vga_bios: { url: "tests/vgabios.bin" },
        fda: { url: tmp + "/boot.img" }, hda: { buffer: disk.buffer },
        boot_order: 0x321, memory_size: 32 << 20, autostart: true
    });
    const key = n => vm.keyboard_send_scancodes([n, n + 128]);
    async function wait(text) {
        for (let i = 0; i < 600; i++) {
            if (vm.screen_adapter?.get_text_screen().join("\n").includes(text)) return;
            await sleep(50);
        }
        throw Error("Missing " + text + "\n" + vm.screen_adapter.get_text_screen().join("\n"));
    }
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
    prepare();
    await check(866, "RU", ["ЗВУКИ.WAV", "ЁЖИК.EXE", "Длинное русское имя.wav", "ЯРЛЫК.LNK"]);
    await check(855, "RU", ["ЗВУКИ.WAV", "Русский текст.txt"]);
    await check(437, "US", ["SAMPLE.EXE", "Long name.txt"]);
    await check(850, "GR", ["GRÜN.TXT", "Schöne Grüße.txt"]);
    await check(852, "PL", ["ŁÓDŹ.TXT", "Zażółć gęślą.txt"]);
} finally {
    fs.rmSync(tmp, { recursive: true, force: true });
}
