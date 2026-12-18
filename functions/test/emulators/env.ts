import { readFileSync } from 'node:fs';
import path from 'node:path';

/** Shared setup for the emulator test files (task 0.7). */
export const demoProjectId = process.env.GCLOUD_PROJECT ?? 'demo-aaroh';

/** Keep in sync with the emulator ports in firebase.json. */
export const emulatorHost = '127.0.0.1';
export const firestorePort = 8080;
export const storagePort = 9199;

const repoRoot = path.resolve(__dirname, '..', '..', '..');

export function firestoreRules(): string {
  return readFileSync(path.join(repoRoot, 'firestore.rules'), 'utf8');
}

export function storageRules(): string {
  return readFileSync(path.join(repoRoot, 'storage.rules'), 'utf8');
}
