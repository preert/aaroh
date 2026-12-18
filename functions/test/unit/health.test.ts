import assert from 'node:assert/strict';
import { test } from 'node:test';

import { healthPayload } from '../../src/health';

test('health payload reports the service as ok', () => {
  const payload = healthPayload();
  assert.equal(payload.status, 'ok');
  assert.equal(payload.service, 'aaroh-functions');
  assert.match(payload.checkedAt, /^\d{4}-\d{2}-\d{2}T/);
});

test('health payload uses the clock it is given', () => {
  const at = new Date('2026-12-18T00:00:00.000Z');
  assert.equal(healthPayload(at).checkedAt, at.toISOString());
});
