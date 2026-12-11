// agent-kit TypeScript pack: ESLint flat config with type-aware typescript-eslint rules.
// Needs: npm i -D eslint @eslint/js typescript-eslint
// Project-owned once copied. Tighten over time; never loosen to get green.
import eslint from "@eslint/js";
import { defineConfig } from "eslint/config";
import tseslint from "typescript-eslint";

export default defineConfig(
  { ignores: ["dist/", "build/", "coverage/", ".next/", "node_modules/"] },
  eslint.configs.recommended,
  tseslint.configs.strictTypeChecked,
  tseslint.configs.stylisticTypeChecked,
  {
    linterOptions: { reportUnusedDisableDirectives: "error" },
    languageOptions: {
      parserOptions: { projectService: true, tsconfigRootDir: import.meta.dirname },
    },
    rules: {
      "@typescript-eslint/switch-exhaustiveness-check": "error",
      "@typescript-eslint/consistent-type-assertions": ["error", { assertionStyle: "never" }],
      "@typescript-eslint/ban-ts-comment": ["error", { "ts-expect-error": "allow-with-description" }],
      "@typescript-eslint/explicit-module-boundary-types": "error",
      "no-console": ["error", { allow: ["warn", "error"] }],
      eqeqeq: "error",
      // The TypeScript-native forbid list: push repeated agent mistakes here.
      "no-restricted-imports": [
        "error",
        {
          patterns: [
            { group: ["**/internal/**"], message: "Import the feature's public index.ts instead." },
          ],
          paths: [{ name: "lodash", message: "Use native array/object methods." }],
        },
      ],
      "no-restricted-syntax": [
        "error",
        { selector: "TSEnumDeclaration", message: "Use a union of string literals or an `as const` object." },
      ],
    },
  },
  {
    // Plain JS config files (eslint.config.mjs, .dependency-cruiser.cjs, ...) are not type-checked.
    files: ["**/*.{js,mjs,cjs}"],
    extends: [tseslint.configs.disableTypeChecked],
    languageOptions: { globals: { module: "writable", require: "readonly", process: "readonly" } },
  },
  {
    files: ["**/*.test.ts", "**/*.spec.ts", "tests/**"],
    rules: { "@typescript-eslint/consistent-type-assertions": "off" },
  },
);
