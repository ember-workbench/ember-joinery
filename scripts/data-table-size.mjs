/*
 * The size of @ember-joinery/data-table in an app's production build, as gzip bytes. The plan
 * of the template form (docs/prd/2026-12-04-template-configuration, NFR-4) lets the template
 * form add at most 3 KB gzip to the package, with the default features.
 *
 * It builds the package's `dist` as an app's production build does: each module through
 * Babel, with `macroCondition(isDevelopingApp())` false and the templates compiled, then one
 * bundle with tree shaking, minified by the bundler of the test app's Vite. Imports of other
 * packages stay out of the bundle.
 */
import { readFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { dirname, join } from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'
import { gzipSync } from 'node:zlib'

const root = join(dirname(fileURLToPath(import.meta.url)), '..')

/** The package's `dist`, which `pnpm build` writes. */
export const DIST = join(root, 'packages/data-table/dist')

/**
 * The upstream shape alone, measured by `productionSize`: the gzip bytes of the package before
 * the template form (1.1.0), which are 2593, and the 114 of the grid that a `DataTable` with
 * `@table` and no block renders. The grid is not a part of the template form.
 */
export const UPSTREAM_SHAPE_GZIP = 2593 + 114

/** What the template form can add: 3 KB. */
export const LIMIT = 3 * 1024

const DEVELOPMENT = 'macroCondition(isDevelopingApp())'

/** The gzip bytes of a `dist` folder in an app's production build. */
export async function productionSize(dist = DIST) {
  const fromPackage = createRequire(join(root, 'packages/data-table/package.json'))
  const fromApp = createRequire(join(root, 'test-app/package.json'))
  const fromVite = createRequire(fromApp.resolve('vite'))
  const { rolldown } = await import(pathToFileURL(fromVite.resolve('rolldown')).href)
  const { minifySync } = await import(pathToFileURL(fromVite.resolve('rolldown/utils')).href)
  const babel = fromPackage('@babel/core')
  const templates = fromPackage.resolve('babel-plugin-ember-template-compilation')
  const compilerPath = fromApp.resolve('ember-source/ember-template-compiler/index.js')

  const production = {
    name: 'production',
    async transform(code, id) {
      if (!id.endsWith('.js')) return null
      const source = code.replaceAll(DEVELOPMENT, 'false')
      const result = await babel.transformAsync(source, {
        configFile: false,
        babelrc: false,
        filename: id,
        // The template compiler of the test app's ember-source.
        plugins: [[templates, { targetFormat: 'wire', compilerPath }]],
      })
      return { code: result.code }
    },
  }
  const bundle = await rolldown({
    input: join(dist, 'index.js'),
    plugins: [production],
    external: id => !id.startsWith('.') && !id.startsWith('/'),
    logLevel: 'silent',
  })
  const { output } = await bundle.generate({ format: 'es' })
  const code = output.map(chunk => chunk.code ?? '').join('\n')
  const minified = minifySync('data-table.js', code).code
  return gzipSync(minified, { level: 9 }).length
}

/** Whether the `dist` folder has development code that `productionSize` takes out. */
export function hasDevelopmentCode(dist = DIST) {
  return readFileSync(join(dist, 'components/data-table.js'), 'utf8').includes(DEVELOPMENT)
}
