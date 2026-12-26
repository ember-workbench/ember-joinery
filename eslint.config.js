import js from '@eslint/js'
import tseslint from 'typescript-eslint'
import ember from 'eslint-plugin-ember/recommended'
import prettier from 'eslint-config-prettier'
import globals from 'globals'

export default tseslint.config(
  {
    ignores: [
      '**/dist/**',
      '**/dist-jig/**',
      '**/declarations/**',
      '**/*.d.ts',
      '**/.upstream/**',
      '**/.generated/**',
      'parity-report/**',
      '.claude/**',
      'docs/**',
      'examples/**',
      // The guide's shells, copied in by scripts/copy-shells.mjs: docs-app lints the originals.
      'test-app/app/shells/**',
      'test-app/app/stories/shells/**',
      'test-app/config/**',
      'docs-app/config/**',
      '**/*.cjs',
      // The shared Ember Workbench footer: the kit and its component, written by its script.
      'scripts/workbench-footer/**',
      'scripts/release-kit/**',
      'docs-app/app/components/workbench-footer.gts',
      'docs-app/app/components/workbench-header.gts',
    ],
  },
  js.configs.recommended,
  ...tseslint.configs.recommended,
  ember.configs.base,
  ember.configs.gts,
  {
    files: ['**/*.{ts,gts}'],
    languageOptions: { parser: ember.parser, globals: globals.browser },
    rules: {
      '@typescript-eslint/consistent-type-imports': 'error',
      '@typescript-eslint/no-explicit-any': 'off',
      '@typescript-eslint/no-unused-vars': [
        'error',
        { argsIgnorePattern: '^_', varsIgnorePattern: '^_' },
      ],
    },
  },
  {
    files: ['packages/*/src/**/*.{ts,gts}'],
    rules: {
      'no-restricted-syntax': [
        'error',
        {
          selector: "BinaryExpression > UnaryExpression[operator='typeof']",
          message: 'Check types with @sindresorhus/is (isString, isFunction, …), not typeof.',
        },
      ],
    },
  },
  {
    files: ['**/*.mjs', 'eslint.config.js', 'scripts/**'],
    languageOptions: { globals: globals.node },
  },
  prettier,
)
