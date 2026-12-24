/** A file's text with LF endings and one final newline, so neither counts as a change. */
export const normalize = text => text.replace(/\r\n/g, '\n').replace(/\n*$/, '\n')

const CONTEXT = 3

/** The lengths of the longest common subsequence of each pair of tails of `a` and `b`. */
function lcsTable(a, b) {
  const lcs = Array.from({ length: a.length + 1 }, () => new Uint32Array(b.length + 1))
  for (let i = a.length - 1; i >= 0; i--)
    for (let j = b.length - 1; j >= 0; j--)
      lcs[i][j] = a[i] === b[j] ? lcs[i + 1][j + 1] + 1 : Math.max(lcs[i + 1][j], lcs[i][j + 1])
  return lcs
}

/** Every line as [' ' | '-' | '+', text, line in a, line in b]. */
function diffLines(a, b) {
  const lcs = lcsTable(a, b)
  const lines = []
  let i = 0
  let j = 0
  while (i < a.length && j < b.length) {
    if (a[i] === b[j]) lines.push([' ', a[i], i++, j++])
    // Removals before additions, as diff(1) prints them.
    else if (lcs[i + 1][j] >= lcs[i][j + 1]) lines.push(['-', a[i], i++, j])
    else lines.push(['+', b[j], i, j++])
  }
  while (i < a.length) lines.push(['-', a[i], i++, j])
  while (j < b.length) lines.push(['+', b[j], i, j++])
  return lines
}

/** The text of one hunk: its header, then its lines. */
function hunkText(hunk) {
  const aCount = hunk.filter(([op]) => op !== '+').length
  const bCount = hunk.filter(([op]) => op !== '-').length
  // An empty side starts at the line before it (`-0,0` for a new file), as diff(1) writes it.
  const aStart = hunk[0][2] + (aCount ? 1 : 0)
  const bStart = hunk[0][3] + (bCount ? 1 : 0)
  const body = hunk.map(([op, text]) => `${op}${text}\n`).join('')
  return `@@ -${aStart},${aCount} +${bStart},${bCount} @@\n${body}`
}

/**
 * A unified diff of `yours` against `theirs`, with three lines of context, or '' when they are
 * the same. A plain LCS over lines: component files are a few hundred lines at most.
 */
export function unifiedDiff(name, yours, theirs, label = 'new') {
  if (normalize(yours) === normalize(theirs)) return ''
  const a = yours === '' ? [] : normalize(yours).split('\n').slice(0, -1)
  const b = normalize(theirs).split('\n').slice(0, -1)
  const lines = diffLines(a, b)
  const changed = lines.flatMap(([op], k) => (op === ' ' ? [] : [k]))
  let out = `--- ${name} (yours)\n+++ ${name} (${label})\n`
  for (let k = 0; k < changed.length;) {
    const start = Math.max(0, changed[k] - CONTEXT)
    let end = changed[k]
    while (k < changed.length && changed[k] <= end + 2 * CONTEXT) end = changed[k++]
    out += hunkText(lines.slice(start, end + CONTEXT + 1))
  }
  return out
}
