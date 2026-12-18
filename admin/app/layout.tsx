import type { Metadata } from 'next';
import Link from 'next/link';
import type { ReactNode } from 'react';

import './globals.css';

export const metadata: Metadata = {
  title: 'Aaroh Admin',
  description: 'Question-paper publishing panel for Aaroh (GSEB Std 12)',
};

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en">
      <body>
        <header className="site-header">
          <Link href="/" className="brand">
            Aaroh Admin
          </Link>
          <nav>
            <Link href="/sign-in">Staff sign-in</Link>
          </nav>
        </header>
        {children}
      </body>
    </html>
  );
}
