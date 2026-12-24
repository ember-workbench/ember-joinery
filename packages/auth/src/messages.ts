import type { Message } from '@ember-joinery/primitives/i18n'

/**
 * Every string `@ember-joinery/auth` shows or announces itself, in English, for a translation
 * catalog. An argument (`@title`, `@description`) still beats each one.
 */
export const messages = {
  signInTitle: { id: 'joinery.auth.signInTitle', message: 'Sign in' },
  signInPasskeyDescription: {
    id: 'joinery.auth.signInPasskeyDescription',
    message: 'Use your passkey, or your user name and password.',
  },
  signInPasswordDescription: {
    id: 'joinery.auth.signInPasswordDescription',
    message: 'Enter your user name and password.',
  },
  signInRedirectDescription: {
    id: 'joinery.auth.signInRedirectDescription',
    message: 'You go to the sign-in page of {provider}, then come back here.',
  },
  withPasskey: { id: 'joinery.auth.withPasskey', message: 'Sign in with a passkey' },
  waitingForPasskey: {
    id: 'joinery.auth.waitingForPasskey',
    message: 'Waiting for your passkey. Follow the prompt of your browser or password manager.',
  },
  orPassword: {
    id: 'joinery.auth.orPassword',
    message: 'Or use your password',
    description: 'The text of the separator between the passkey button and the password fields.',
  },
  username: { id: 'joinery.auth.username', message: 'User name' },
  password: { id: 'joinery.auth.password', message: 'Password' },
  submit: { id: 'joinery.auth.submit', message: 'Sign in' },
  signingIn: { id: 'joinery.auth.signingIn', message: 'Signing in' },
  continueWith: { id: 'joinery.auth.continueWith', message: 'Continue with {provider}' },
  returnsTo: { id: 'joinery.auth.returnsTo', message: 'After sign-in you go back to {path}.' },
  invalid: {
    id: 'joinery.auth.invalid',
    message: 'The user name or password is not correct.',
  },
  rateLimited: { id: 'joinery.auth.rateLimited', message: 'Too many tries.' },
  rateLimitedWait: {
    id: 'joinery.auth.rateLimitedWait',
    message: 'Try again in {minutes} minutes, or use your passkey.',
  },
  rateLimitedNoPasskey: {
    id: 'joinery.auth.rateLimitedNoPasskey',
    message: 'Try again in {minutes} minutes.',
  },
  networkError: {
    id: 'joinery.auth.networkError',
    message: 'The sign-in did not complete. Try again.',
  },
  passkeysTitle: { id: 'joinery.auth.passkeysTitle', message: 'Passkeys' },
  passkeysDescription: {
    id: 'joinery.auth.passkeysDescription',
    message:
      'A passkey signs you in with Face ID, Touch ID or your password manager. You need no password.',
  },
  noPasskey: { id: 'joinery.auth.noPasskey', message: 'You have no passkey.' },
  noPasskeyHelp: {
    id: 'joinery.auth.noPasskeyHelp',
    message: 'Add one now. Then you can sign in on this device with no password.',
  },
  passkeyNotAdded: { id: 'joinery.auth.passkeyNotAdded', message: 'No passkey was added.' },
  passkeyNotAddedHelp: {
    id: 'joinery.auth.passkeyNotAddedHelp',
    message: 'You closed the prompt, or the time ran out. Try again.',
  },
  addPasskey: { id: 'joinery.auth.addPasskey', message: 'Add a passkey' },
  addingPasskey: {
    id: 'joinery.auth.addingPasskey',
    message: 'Follow the prompt of your browser',
  },
  removePasskey: { id: 'joinery.auth.removePasskey', message: 'Remove' },
  removeNamedPasskey: {
    id: 'joinery.auth.removeNamedPasskey',
    message: 'Remove {name}',
    description: "The name of a passkey row's Remove button for a screen reader.",
  },
  passkeyAdded: { id: 'joinery.auth.passkeyAdded', message: 'Added {date}' },
  passkeyLastUsed: { id: 'joinery.auth.passkeyLastUsed', message: 'Last used {date}' },
  passkeyNotUsed: { id: 'joinery.auth.passkeyNotUsed', message: 'Not used yet' },
  passkeyNew: { id: 'joinery.auth.passkeyNew', message: 'New' },
  callbackWorking: {
    id: 'joinery.auth.callbackWorking',
    message: 'Signing you in.',
  },
  callbackFailed: { id: 'joinery.auth.callbackFailed', message: 'Sign-in did not complete' },
  callbackProvider: {
    id: 'joinery.auth.callbackProvider',
    message: '{provider} said: “{text}”.',
  },
  callbackStale: {
    id: 'joinery.auth.callbackStale',
    message: 'This sign-in link is old or was used before. Start again.',
  },
  tryAgain: { id: 'joinery.auth.tryAgain', message: 'Try again' },
  goHome: { id: 'joinery.auth.goHome', message: 'Go to the home page' },
  signInButton: { id: 'joinery.auth.signInButton', message: 'Sign in' },
  signOut: { id: 'joinery.auth.signOut', message: 'Sign out' },
  passkeysItem: { id: 'joinery.auth.passkeysItem', message: 'Passkeys' },
  signedInWith: { id: 'joinery.auth.signedInWith', message: 'Signed in with a {method}' },
  sessionLoading: { id: 'joinery.auth.sessionLoading', message: 'Checking your session' },
  signedOutElsewhere: {
    id: 'joinery.auth.signedOutElsewhere',
    message: 'You signed out in another tab.',
  },
  signedOutElsewhereHelp: {
    id: 'joinery.auth.signedOutElsewhereHelp',
    message: 'Sign in again to continue.',
  },
} satisfies Record<string, Message>
