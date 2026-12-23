// Writes a version into a built iytty.exe, over the space iytty/win/version.iyi leaves for it:
// `node tools/stamp.mjs iytty.exe 1.2.3`. semantic-release knows the version only after the
// build, and calls `prepare` with it before the program is uploaded.
import { readFileSync, writeFileSync } from "node:fs";

const MARK = "iytty-version:";
const ROOM = 24;

export function stamp(file, version) {
  const exe = readFileSync(file);
  const at = exe.indexOf(MARK);
  if (at < 0 || exe.indexOf(MARK, at + 1) >= 0) throw new Error(`${file} has not one place for its version`);
  if (!/^[\x21-\x7e]+$/.test(version) || version.length > ROOM) throw new Error(`no room for the version ${version}`);
  exe.write(version.padEnd(ROOM), at + MARK.length, "latin1");
  writeFileSync(file, exe);
}

export function prepare({ path }, { nextRelease }) {
  stamp(path, nextRelease.version);
}

if (process.argv[1]?.endsWith("stamp.mjs")) stamp(process.argv[2], process.argv[3]);
