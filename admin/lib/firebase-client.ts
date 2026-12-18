import { getApp, getApps, initializeApp, type FirebaseApp } from 'firebase/app';
import { connectAuthEmulator, getAuth, type Auth } from 'firebase/auth';
import { connectFirestoreEmulator, getFirestore, type Firestore } from 'firebase/firestore';

import { resolveFirebaseConfig, type AdminFirebaseConfig } from './firebase-config';

interface FirebaseClient {
  app: FirebaseApp;
  auth: Auth;
  db: Firestore;
  config: AdminFirebaseConfig;
}

// Cached on globalThis so Next.js dev hot-reload never connects the emulators
// twice (a second connectAuthEmulator on the same instance throws).
const globalStore = globalThis as typeof globalThis & {
  __aarohAdminFirebase?: FirebaseClient;
};

/**
 * Initialises the Firebase client SDK once, pointing it at the local
 * emulator suite when emulator mode is on.
 *
 * Browser-only: call this from an effect, never during SSR/prerender.
 */
export function getFirebase(): FirebaseClient {
  const cached = globalStore.__aarohAdminFirebase;
  if (cached) return cached;

  const config = resolveFirebaseConfig();
  const app = getApps().length
    ? getApp()
    : initializeApp({
        apiKey: config.apiKey,
        projectId: config.projectId,
        appId: config.appId,
      });

  const auth = getAuth(app);
  const db = getFirestore(app);

  if (config.useEmulators) {
    connectAuthEmulator(auth, config.authEmulatorUrl ?? 'http://127.0.0.1:9099', {
      disableWarnings: true,
    });
    connectFirestoreEmulator(
      db,
      config.firestoreHost ?? '127.0.0.1',
      config.firestorePort ?? 8080,
    );
  }

  const client = { app, auth, db, config };
  globalStore.__aarohAdminFirebase = client;
  return client;
}
