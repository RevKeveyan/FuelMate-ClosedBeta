import { test, expect } from '@playwright/test';

async function loginAsAdmin(page: import('@playwright/test').Page) {
  await page.goto('/');
  await page.getByPlaceholder('Email').fill('admin@test.com');
  await page.getByPlaceholder('Password').fill('Admin123456');
  await page.getByRole('button', { name: 'Login' }).click();
  await page.waitForURL('**/dashboard');
}

test.describe('Stage 13: Dashboard', () => {
  test('admin sees dashboard metrics', async ({ page }) => {
    await loginAsAdmin(page);
    await expect(page.getByRole('heading', { name: 'Dashboard' })).toBeVisible();
    await expect(page.getByText('users')).toBeVisible({ timeout: 15000 });
    await expect(page.getByText('stations')).toBeVisible();
  });
});
