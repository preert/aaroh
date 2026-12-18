'use client';

import { collection, getDocs } from 'firebase/firestore';
import { fetchSignInMethodsForEmail } from 'firebase/auth';
import { useEffect, useState } from 'react';

import { getFirebase } from '../lib/firebase-client';

type Status = 'checking' | 'reachable' | 'unreachable' | 'off';

/**
 * Live proof (task 0.8) that the client SDK reaches the local emulator
 * suite: any answer from the auth emulator counts as reachable, and the
 * Firestore deny-all rules answering `permission-denied` counts too —
 * only transport errors mean unreachable.
 */
export function EmulatorStatus() {
  const [auth, setAuth] = useState<Status>('checking');
  const [firestore, setFirestore] = useState<Status>('checking');

  useEffect(() => {
    let cancelled = false;
    const client = getFirebase();

    if (!client.config.useEmulators) {
      setAuth('off');
      setFirestore('off');
      return;
    }

    (async () => {
      try {
        await fetchSignInMethodsForEmail(client.auth, 'probe@aaroh.test');
        if (!cancelled) setAuth('reachable');
      } catch (error) {
        const code = (error as { code?: string }).code;
        if (!cancelled) {
          setAuth(code === 'auth/network-request-failed' ? 'unreachable' : 'reachable');
        }
      }

      try {
        await getDocs(collection(client.db, '_health'));
        if (!cancelled) setFirestore('reachable');
      } catch (error) {
        const code = (error as { code?: string }).code;
        if (!cancelled) {
          setFirestore(code === 'permission-denied' ? 'reachable' : 'unreachable');
        }
      }
    })();

    return () => {
      cancelled = true;
    };
  }, []);

  if (auth === 'off' || firestore === 'off') {
    return (
      <p data-testid="emulator-status">
        Emulators: off — run with NEXT_PUBLIC_USE_EMULATORS=1 to use the local
        suite.
      </p>
    );
  }

  return (
    <ul data-testid="emulator-status">
      <li>
        Auth emulator: <strong data-testid="auth-status">{auth}</strong>
      </li>
      <li>
        Firestore emulator: <strong data-testid="firestore-status">{firestore}</strong>
      </li>
    </ul>
  );
}
