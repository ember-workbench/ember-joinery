import js from '@eslint/js'
import tseslint from 'typescript-eslint'
import ember from 'eslint-plugin-ember/recommended'
import emberTemplates from 'eslint-plugin-ember/configs/template-lint-migration'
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
      // The set-up files of the examples. Their templates and tests (.gjs) are linted.
      'examples/**/*.{js,mjs}',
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
  ember.configs.gjs,
  // The rules of ember-template-lint, from eslint-plugin-ember.
  ...emberTemplates,
  {
    files: ['**/*.{gjs,gts}'],
    rules: {
      // An argument that holds a component has the name of a component (`@Part`, for `<@Part>`), and
      // the pages of the guide say `@block` for an example that is a block.
      'ember/template-no-capital-arguments': 'off',
      // A component that renders only its block is an API here (`<MenuPortal>`, `<As>`). The rule
      // also reports each later template in the same file.
      'ember/template-no-yield-only': 'off',
    },
  },
  {
    files: ['{docs-app,test-app,examples}/**/*.{gjs,gts}'],
    rules: {
      // These show and test components that have no styles of their own, so the template has the
      // styles: a size for the test to measure, a CSS variable, a <style> for an example.
      'ember/template-no-inline-styles': 'off',
      'ember/template-no-forbidden-elements': ['error', ['html', 'meta', 'script']],
      // The names of GitHub users in the examples of shadcn/ui start with an @ (`alt="@shadcn"`).
      'ember/template-no-potential-path-strings': 'off',
    },
  },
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
    files: ['test-app/tests/**/*.gts'],
    rules: {
      // The modifier of a part gives a button its type, and the tests check that it does.
      'ember/template-require-button-type': 'off',
      // The rule counts the landmarks of all the tests in a file together. The axe audit of each
      // test checks its own page.
      'ember/template-no-duplicate-landmark-elements': 'off',
    },
  },
  {
    files: ['examples/**/*.gjs'],
    languageOptions: { globals: globals.browser },
  },
  {
    files: ['**/*.mjs', 'eslint.config.js', 'scripts/**'],
    languageOptions: { globals: globals.node },
  },
  prettier,
)
