'use client';

import { type FormEvent, useState } from 'react';

/**
 * Staff sign-in stub (task 0.8). The real flow — email/password with MFA —
 * arrives with tasks 1.5 (accounts) and 2.1 (login, 2FA, roles); this stub
 * only proves the route, the form and the wiring exist.
 */
export default function SignInPage() {
  const [message, setMessage] = useState('');

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setMessage(
      'This is a stub: staff sign-in (email/password + MFA) lands in tasks 1.5 and 2.1.',
    );
  }

  return (
    <main>
      <h1>Staff sign-in</h1>
      <p>For publisher editors, reviewers and admins.</p>

      <form onSubmit={handleSubmit}>
        <label htmlFor="email">
          Email
          <input
            id="email"
            name="email"
            type="email"
            autoComplete="username"
            required
          />
        </label>
        <label htmlFor="password">
          Password
          <input
            id="password"
            name="password"
            type="password"
            autoComplete="current-password"
            required
          />
        </label>
        <button type="submit">Sign in</button>
      </form>

      {message && (
        <p data-testid="stub-message" role="status">
          {message}
        </p>
      )}
    </main>
  );
}
