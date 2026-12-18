import Link from 'next/link';

import { EmulatorStatus } from '../components/EmulatorStatus';

export default function Home() {
  return (
    <main>
      <h1>Aaroh Admin</h1>
      <p>
        Publishing panel for publisher-approved question content (skeleton,
        task 0.8).
      </p>

      <h2>Backend</h2>
      <EmulatorStatus />

      <h2>Coming in Phase 2</h2>
      <ul className="placeholder-list">
        <li>Catalogue and question editing</li>
        <li>Import, review and publish queue</li>
        <li>
          <Link href="/sign-in">Staff sign-in</Link> (stub until task 1.5)
        </li>
      </ul>
    </main>
  );
}
