// agent-kit TypeScript pack: architecture rules (npm i -D dependency-cruiser).
// Edit the paths to match the project, then make the gate non-optional (`deps:` in .agent/gates).
/** @type {import('dependency-cruiser').IConfiguration} */
module.exports = {
  forbidden: [
    { name: "no-circular", severity: "error", from: {}, to: { circular: true } },
    {
      name: "domain-is-pure",
      comment: "Domain code must not depend on UI, API or infrastructure layers.",
      severity: "error",
      from: { path: "^src/domain" },
      to: { path: "^src/(ui|api|infra)" },
    },
    {
      name: "no-deep-feature-imports",
      comment: "Cross-feature imports go through the feature's index.ts.",
      severity: "error",
      from: { path: "^src/features/([^/]+)/" },
      to: { path: "^src/features/([^/]+)/.+", pathNot: ["^src/features/$1/", "^src/features/[^/]+/index\\.ts$"] },
    },
    {
      name: "not-to-dev-dep",
      severity: "error",
      from: { path: "^src", pathNot: "\\.(test|spec)\\.ts$" },
      to: { dependencyTypes: ["npm-dev"] },
    },
  ],
  options: {
    doNotFollow: { path: "node_modules" },
    tsConfig: { fileName: "tsconfig.json" },
    tsPreCompilationDeps: true,
  },
};
