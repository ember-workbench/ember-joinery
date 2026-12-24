/** The value of an attribute that is `true`, or not there. */
export const trueWhen = (on: boolean): 'true' | undefined => (on ? 'true' : undefined)

/** The value of an attribute that is always there: `true` or `false`. */
export const trueOrFalse = (on: boolean): 'true' | 'false' => (on ? 'true' : 'false')
