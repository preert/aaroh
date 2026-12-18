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
  storagePort,
  storageRules,
} from './env';

let env: RulesTestEnvironment;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: demoProjectId,
    storage: {
      rules: storageRules(),
      host: emulatorHost,
      port: storagePort,
    },
  });
});

after(async () => {
  await env.cleanup();
});

// Baseline deny-all rules for Storage (docs/TODO.md task 0.7). The object is
// uploaded with rules off first, so a later rejection proves the rules deny
// it rather than the object being missing.

/** Structural view of the Storage reference we upload through. */
interface UploadableRef {
  put(data: Uint8Array): {
    then(
      onFulfilled: () => void,
      onRejected: (error: unknown) => void,
    ): unknown;
  };
}

/** ref.put() returns an UploadTask (thenable, not a Promise): wrap it. */
function upload(ref: UploadableRef, bytes: Uint8Array): Promise<unknown> {
  return new Promise((resolve, reject) => {
    ref.put(bytes).then(() => resolve(undefined), reject);
  });
}

const pdfBytes = new Uint8Array([0x25, 0x50, 0x44, 0x46]); // %PDF

test('an unauthenticated download of an existing object is denied', async () => {
  let stored = false;
  await env.withSecurityRulesDisabled(async (ctx) => {
    const ref = ctx.storage().ref('packs/chapter-1.pdf');
    await upload(ref, pdfBytes);
    stored = await ref.getDownloadURL().then(
      () => true,
      () => false,
    );
  });
  assert.equal(stored, true);

  const ref = env.unauthenticatedContext().storage().ref('packs/chapter-1.pdf');
  await assertFails(ref.getDownloadURL());
});

test('an unauthenticated upload is denied', async () => {
  const ref = env.unauthenticatedContext().storage().ref('packs/evil.pdf');
  await assertFails(upload(ref, pdfBytes));
});
