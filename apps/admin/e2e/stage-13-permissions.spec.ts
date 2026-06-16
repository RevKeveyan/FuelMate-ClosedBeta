import { test, expect } from '@playwright/test';

test.describe('Stage 13: Permissions', () => {
  test('non-admin user sees dashboard error', async ({ page }) => {
    await page.goto('/');
    await page.getByPlaceholder('Email').fill('user@test.com');
    await page.getByPlaceholder('Password').fill('User123456');
    await page.getByRole('button', { name: 'Login' }).click();
    await page.waitForURL('**/dashboard');
    await expect(page.getByText('Failed to load dashboard')).toBeVisible({ timeout: 15000 });
  });
});
