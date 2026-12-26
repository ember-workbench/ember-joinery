/** The value of an ARIA or data attribute that is `true`, or not there. */
export const trueWhen = (on: boolean | undefined): 'true' | undefined => (on ? 'true' : undefined)
