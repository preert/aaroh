import { onRequest } from 'firebase-functions/v2/https';

import { healthPayload } from './health';

/**
 * Liveness endpoint (scaffold, task 0.7). Nothing is deployed yet: deploying
 * requires the Blaze plan, which the owner deferred until the first Functions
 * deploy (docs/TODO.md task 0.7, decision 2026-12-18).
 */
export const health = onRequest((_request, response) => {
  response.status(200).json(healthPayload());
});
