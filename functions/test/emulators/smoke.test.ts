import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';
import {
  initializeTestEnvironment,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';

import {
  demoProjectId,
  emulatorHost,
  firestorePort,
  firestoreRules,
} from './env';

let env: RulesTestEnvironment;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: demoProjectId,
    firestore: {
      rules: firestoreRules(),
      host: emulatorHost,
      port: firestorePort,
    },
  });
});

after(async () => {
  await env.cleanup();
});

// The 0.7 done-when: "an emulator smoke test passes and a rules test proves
// an unauthenticated read is denied" — this is the smoke half.

test('emulator smoke: a write with rules off is read back', async () => {
  let roundTripped = false;
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await db.doc('smoke/roundtrip').set({ flavor: 'dev', step: 1 });
    const snap = await db.doc('smoke/roundtrip').get();
    roundTripped = snap.exists && snap.get('flavor') === 'dev';
  });
  assert.equal(roundTripped, true);
});
