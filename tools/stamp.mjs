// Writes a version into a built iytty.exe, over the space iytty/win/version.iyi leaves for it
// and the one in its properties (iytty/win/iytty.rc):
// `node tools/stamp.mjs iytty.exe 1.2.3`. semantic-release knows the version only after the
// build, and calls `prepare` with it before the program is uploaded.
import { createHash } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";
import { basename } from "node:path";

const MARK = "iytty-version:";
const ROOM = 24;
// In the properties: FileVersion and ProductVersion as text, and the start of the block with
// both as numbers (VS_FIXEDFILEINFO).
const TEXT = Buffer.from("dev".padEnd(ROOM), "utf16le");
const NUMBERS = Buffer.from("bd04effe00000100", "hex");

export function stamp(file, version) {
  const exe = readFileSync(file);
  const places = (what, count) => {
    const all = [];
    for (let at = exe.indexOf(what); at >= 0; at = exe.indexOf(what, at + 1)) all.push(at);
    if (all.length !== count) throw new Error(`${file} has ${all.length} places for its version, not ${count}`);
    return all;
  };
  const [, major, minor, patch] = version.match(/^(\d+)\.(\d+)\.(\d+)/) ?? [];
  if (!patch || !/^[\x21-\x7e]+$/.test(version) || version.length > ROOM) throw new Error(`no room for the version ${version}`);
  const [said] = places(Buffer.from(MARK), 1);
  const texts = places(TEXT, 2);
  const [numbers] = places(NUMBERS, 1);
  exe.write(version.padEnd(ROOM), said + MARK.length, "latin1");
  for (const at of texts) exe.write(version.padEnd(ROOM, "\0"), at, "utf16le");
  // Of each four numbers Windows has the second first, and the last before the third.
  for (const at of [numbers + 8, numbers + 16]) [minor, major, 0, patch].forEach((n, i) => exe.writeUInt16LE(Number(n), at + 2 * i));
  writeFileSync(file, exe);
  // Beside it what iytty/win/update.iyi compares a download with.
  writeFileSync(`${file}.sha256`, `${createHash("sha256").update(exe).digest("hex")}  ${basename(file)}\n`);
}

export function prepare({ path }, { nextRelease }) {
  stamp(path, nextRelease.version);
}

if (process.argv[1]?.endsWith("stamp.mjs")) stamp(process.argv[2], process.argv[3]);
