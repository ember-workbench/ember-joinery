/** The value of a cookie as the page holds it, or `undefined` when there is none. */
export function cookieValue(name: string, doc: Document | undefined): string | undefined {
  const prefix = `${name}=`
  return doc?.cookie
    .split(';')
    .map(cookie => cookie.trim())
    .find(cookie => cookie.startsWith(prefix))
    ?.slice(prefix.length)
}

/** The object that a cookie keeps as JSON. Empty when there is none, or it is not JSON. */
export function savedInCookie(name: string, doc: Document | undefined): Record<string, unknown> {
  const value = cookieValue(name, doc)
  if (value === undefined) return {}
  try {
    return (JSON.parse(decodeURIComponent(value)) as Record<string, unknown> | null) ?? {}
  } catch {
    return {}
  }
}
