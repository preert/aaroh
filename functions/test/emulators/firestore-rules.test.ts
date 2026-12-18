import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';
import {
  assertFails,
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

// Baseline deny-all rules (docs/TODO.md task 0.7). Phase 1 opens exactly the
// paths the threat model needs, one tested rule at a time.

test('an unauthenticated read of an existing document is denied', async () => {
  // Put the document in place with rules off, so the rejection below can only
  // come from the rules and not from a missing document.
  let stored = false;
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await db.doc('papers/paper-1').set({ title: 'proof' });
    stored = (await db.doc('papers/paper-1').get()).exists;
  });
  assert.equal(stored, true);

  const db = env.unauthenticatedContext().firestore();
  await assertFails(db.doc('papers/paper-1').get());
});

test('an unauthenticated collection list is denied', async () => {
  const db = env.unauthenticatedContext().firestore();
  await assertFails(db.collection('papers').get());
});

test('an authenticated write is denied', async () => {
  const db = env.authenticatedContext('teacher-1').firestore();
  await assertFails(db.collection('papers').doc('paper-1').set({ title: 'x' }));
});

test('an unauthenticated create is denied', async () => {
  const db = env.unauthenticatedContext().firestore();
  await assertFails(db.collection('papers').doc('new-paper').set({ title: 'x' }));
});
