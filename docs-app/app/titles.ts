/** Words the sidebar spells its own way: in capitals, or as a platform writes its name. */
const ACRONYMS: Record<string, string> = {
  api: 'API',
  dom: 'DOM',
  hud: 'HUD',
  ios: 'iOS',
  ipados: 'iPadOS',
  macos: 'macOS',
  otp: 'OTP',
  pwa: 'PWA',
  rtl: 'RTL',
  ui: 'UI',
}

/**
 * A page or section's name in the sidebar, in title case as on ui.shadcn.com:
 * `alert-dialog` → "Alert Dialog", `input-otp` → "Input OTP". A section's `index` page is its
 * "Overview".
 */
export function title(name: string): string {
  const bare = name.replace(/\.(g[jt]s\.)?md$/, '')
  if (bare === 'index') return 'Overview'
  return bare
    .split('-')
    .filter(Boolean)
    .map(word => ACRONYMS[word] ?? word.charAt(0).toUpperCase() + word.slice(1))
    .join(' ')
}
