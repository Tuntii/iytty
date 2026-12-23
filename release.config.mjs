// semantic-release: run by the release job in .github/workflows/ci.yml. Commits follow
// Conventional Commits: feat and breaking changes make a minor release (before 1.0), fix and
// perf a patch, other types none. The notes are on the release; nothing is committed.

// `#` starts an issue reference only before a digit, so iyi's method names (`Term#feed`) in
// commit bodies are not read as issues.
const parserOpts = { issuePrefixes: [/#(?=\d)/] };

export default {
  branches: ["main"],
  plugins: [
    [
      "@semantic-release/commit-analyzer",
      { preset: "conventionalcommits", parserOpts, releaseRules: [{ breaking: true, release: "minor" }] },
    ],
    ["@semantic-release/release-notes-generator", { preset: "conventionalcommits", parserOpts }],
    // Before the program is uploaded: `iytty --version` is the release's.
    ["./tools/stamp.mjs", { path: "iytty.exe" }],
    [
      "@semantic-release/github",
      {
        // The second says which function an address in a crash.txt is in.
        assets: [{ path: "iytty.exe" }, { path: "iytty.pdb", label: "iytty.pdb, only for reading a crash.txt" }],
        successComment: false,
        failTitle: false,
      },
    ],
  ],
};
