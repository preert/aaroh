/**
 * Firebase configuration for the admin panel, resolved from Next.js
 * `NEXT_PUBLIC_*` env vars.
 *
 * The `runtimeEnv` object holds static `process.env.NEXT_PUBLIC_*` reads on
 * purpose: Next.js only inlines statically referenced NEXT_PUBLIC_ variables
 * into the browser bundle, and the resolver stays a pure, unit-testable
 * function by taking its env as an argument.
 *
 * Never commit real values — see `.env.example` (task 0.8).
 */
const runtimeEnv = {
  NEXT_PUBLIC_USE_EMULATORS: process.env.NEXT_PUBLIC_USE_EMULATORS,
  NEXT_PUBLIC_FIREBASE_PROJECT_ID: process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID,
  NEXT_PUBLIC_FIREBASE_API_KEY: process.env.NEXT_PUBLIC_FIREBASE_API_KEY,
  NEXT_PUBLIC_FIREBASE_APP_ID: process.env.NEXT_PUBLIC_FIREBASE_APP_ID,
  NEXT_PUBLIC_AUTH_EMULATOR_URL: process.env.NEXT_PUBLIC_AUTH_EMULATOR_URL,
  NEXT_PUBLIC_FIRESTORE_EMULATOR_PORT:
    process.env.NEXT_PUBLIC_FIRESTORE_EMULATOR_PORT,
};

export interface AdminFirebaseConfig {
  /** Point the client SDK at the local emulator suite. */
  useEmulators: boolean;
  projectId: string;
  apiKey: string;
  appId: string;
  /** Set only in emulator mode. */
  authEmulatorUrl?: string;
  firestoreHost?: string;
  firestorePort?: number;
}

type Env = Partial<Record<keyof typeof runtimeEnv, string>>;

export function resolveFirebaseConfig(env: Env = runtimeEnv): AdminFirebaseConfig {
  const useEmulators = env.NEXT_PUBLIC_USE_EMULATORS === '1';

  const base = {
    projectId: env.NEXT_PUBLIC_FIREBASE_PROJECT_ID ?? 'demo-aaroh',
    apiKey: env.NEXT_PUBLIC_FIREBASE_API_KEY ?? 'placeholder-not-a-real-key',
    appId: env.NEXT_PUBLIC_FIREBASE_APP_ID ?? '1:000000000000:web:0000000000000000000000',
  };

  if (useEmulators) {
    return {
      ...base,
      useEmulators: true,
      authEmulatorUrl: env.NEXT_PUBLIC_AUTH_EMULATOR_URL ?? 'http://127.0.0.1:9099',
      firestoreHost: '127.0.0.1',
      firestorePort: Number(env.NEXT_PUBLIC_FIRESTORE_EMULATOR_PORT ?? 8080),
    };
  }

  return { ...base, useEmulators: false };
}
