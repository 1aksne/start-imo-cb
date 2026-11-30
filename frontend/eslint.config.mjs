import { globalIgnores } from "eslint/config";
import nextVitals from "eslint-config-next/core-web-vitals";
import nextTs from "eslint-config-next/typescript";
import prettierConfig from "eslint-config-prettier";

const eslintConfig = [
  ...nextVitals,
  ...nextTs,
  globalIgnores([".next/**", "out/**", "build/**", "next-env.d.ts"]),
  // Personal rules
  {
    rules: {
      "no-console": ["warn", { allow: ["warn", "error"] }], // Forbbiden forgotten console.log()
      "@typescript-eslint/no-unused-vars": ["error", { argsIgnorePattern: "^_" }], // Reports variables declared but never used
      "@typescript-eslint/no-explicit-any": "warn", // Discourage utilisation of type "any"
    },
  },
  prettierConfig,
];

export default eslintConfig;
