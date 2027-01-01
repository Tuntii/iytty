// semantic-release: run by the release job in .github/workflows/ci.yml. Commits follow
// Conventional Commits: feat and breaking changes make a minor release (before 1.0), fix and
// perf a patch, other types none. The notes are on the release; nothing is committed.

// `#` starts an issue reference only before a digit, so iyi's method names (`Term#feed`) are not
// read as issues.
const parserOpts = { issuePrefixes: [/#(?=\d)/] };

// Of these scopes nothing is in the program: `fix(test)` makes no release and is not in the notes.
const inside = "test|ci|docs|site";
const presetConfig = {
  ignoreCommits: `^\\w+\\((${inside})\\)`,
  // For the first line of a commit, where the preset looks for them itself.
  issuePrefixes: parserOpts.issuePrefixes.map((p) => p.source),
};

export default {
  // `beta` makes 0.31.0-beta.1 and so on, a pre-release on GitHub: `releases/latest`, which updates
  // ask, leaves it out.
  branches: ["main", { name: "beta", prerelease: true }],
  plugins: [
    [
      "@semantic-release/commit-analyzer",
      {
        preset: "conventionalcommits",
        parserOpts,
        releaseRules: [{ breaking: true, release: "minor" }, { scope: `(${inside})`, release: false }],
      },
    ],
    ["@semantic-release/release-notes-generator", { preset: "conventionalcommits", parserOpts, presetConfig }],
    // Before the program is uploaded: `iytty --version` is the release's.
    ["./tools/stamp.mjs", { path: "iytty.exe" }],
    [
      "@semantic-release/github",
      {
        // The second is for `iytty --update`, and the third says which function an address in a
        // crash.txt is in.
        assets: [{ path: "iytty.exe" }, { path: "iytty.exe.sha256", label: "iytty.exe.sha256, read by updates" }, { path: "iytty.pdb", label: "iytty.pdb, only for reading a crash.txt" }],
        successComment: false,
        failTitle: false,
        // No commit means a person by `@word`. An invisible character after the @ keeps GitHub from
        // making it one, and the link that the preset made of it goes.
        releaseBodyTemplate: String.raw`<%= nextRelease.notes.replace(/\[@(.+?)\]\(.*?\)|@/g, "@\u200b$1") %>`,
      },
    ],
  ],
};
