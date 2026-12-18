import assert from 'node:assert/strict';
import { test } from 'node:test';

import { resolveFirebaseConfig } from '../../lib/firebase-config';

test('emulator mode uses the demo project and local emulator ports', () => {
  const config = resolveFirebaseConfig({ NEXT_PUBLIC_USE_EMULATORS: '1' });

  assert.equal(config.useEmulators, true);
  assert.equal(config.projectId, 'demo-aaroh');
  assert.equal(config.authEmulatorUrl, 'http://127.0.0.1:9099');
  assert.equal(config.firestoreHost, '127.0.0.1');
  assert.equal(config.firestorePort, 8080);
});

test('emulator ports can be overridden by env', () => {
  const config = resolveFirebaseConfig({
    NEXT_PUBLIC_USE_EMULATORS: '1',
    NEXT_PUBLIC_AUTH_EMULATOR_URL: 'http://localhost:19099',
    NEXT_PUBLIC_FIRESTORE_EMULATOR_PORT: '18080',
  });

  assert.equal(config.authEmulatorUrl, 'http://localhost:19099');
  assert.equal(config.firestorePort, 18080);
});

test('production mode reads the real project config and never touches emulators', () => {
  const config = resolveFirebaseConfig({
    NEXT_PUBLIC_FIREBASE_PROJECT_ID: 'aaroh0211',
    NEXT_PUBLIC_FIREBASE_API_KEY: 'a-real-key',
  });

  assert.equal(config.useEmulators, false);
  assert.equal(config.projectId, 'aaroh0211');
  assert.equal(config.apiKey, 'a-real-key');
  assert.equal(config.authEmulatorUrl, undefined);
  assert.equal(config.firestorePort, undefined);
});

test('unset env falls back to safe placeholder values', () => {
  const config = resolveFirebaseConfig({});

  assert.equal(config.useEmulators, false);
  assert.equal(config.projectId, 'demo-aaroh');
  assert.equal(config.apiKey, 'placeholder-not-a-real-key');
});
