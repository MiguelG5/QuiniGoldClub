module.exports = {
  root: true,
  env: {
    es6: true,
    node: true,
  },
  parser: "@babel/eslint-parser",
  parserOptions: {
    ecmaVersion: 2022,
    sourceType: "script",
    requireConfigFile: false,
  },
  extends: ["eslint:recommended", "plugin:prettier/recommended"],
  rules: {
    quotes: ["error", "double"],
    "max-len": ["error", { code: 120 }],
    "comma-dangle": ["error", "always-multiline"],
    "object-curly-spacing": ["error", "always"],
    indent: ["error", 2],
    "no-trailing-spaces": "error",
    "padded-blocks": ["error", "never"],
    "eol-last": ["error", "always"],
    "no-undef": "off", // Desactivar temporalmente
  },
};
