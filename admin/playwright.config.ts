import { defineConfig } from '@playwright/test';

/**
 * Smoke suite (task 0.8): runs against the local emulator suite — start it
 * with
 *   firebase emulators:exec --only auth,firestore --project demo-aaroh \
 *     "npm --prefix admin run test:e2e"
 * which also builds and starts this config's server with emulator mode on.
 *
 * The server is a production build on purpose: `next dev` (Turbopack) does
 * not hydrate reliably under this toolchain, while `next build` + `next
 * start` does — and a smoke test should exercise what we ship.
 */
export default defineConfig({
  testDir: './tests',
  timeout: 30_000,
  use: {
    baseURL: 'http://127.0.0.1:3100',
  },
  webServer: {
    command: 'npm run build && npm run start',
    url: 'http://127.0.0.1:3100',
    reuseExistingServer: !process.env.CI,
    timeout: 180_000,
    env: {
      // Inlined into the client bundle at build time (NEXT_PUBLIC_*).
      NEXT_PUBLIC_USE_EMULATORS: '1',
    },
  },
  projects: [{ name: 'chromium', use: { browserName: 'chromium' } }],
});
