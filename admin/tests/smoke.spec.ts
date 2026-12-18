import { expect, test } from '@playwright/test';

test('home page loads and the client SDK reaches the emulators', async ({
  page,
}) => {
  await page.goto('/');

  await expect(page.getByRole('heading', { name: 'Aaroh Admin' })).toBeVisible();

  // Any answer from the emulators (including deny-all permission-denied)
  // proves the wiring; only transport errors fail this.
  await expect(page.getByTestId('auth-status')).toHaveText('reachable', {
    timeout: 15_000,
  });
  await expect(page.getByTestId('firestore-status')).toHaveText('reachable', {
    timeout: 15_000,
  });
});

test('staff sign-in stub accepts input and answers', async ({ page }) => {
  await page.goto('/sign-in');

  await expect(
    page.getByRole('heading', { name: 'Staff sign-in' }),
  ).toBeVisible();

  await page.getByLabel('Email').fill('editor@aaroh.test');
  await page.getByLabel('Password').fill('not-a-real-password');
  await page.getByRole('button', { name: 'Sign in' }).click();

  await expect(page.getByTestId('stub-message')).toContainText(
    'staff sign-in (email/password + MFA)',
  );
});
