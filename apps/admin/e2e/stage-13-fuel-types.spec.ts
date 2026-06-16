import { test, expect } from '@playwright/test';

async function loginAsAdmin(page: import('@playwright/test').Page) {
  await page.goto('/');
  await page.getByPlaceholder('Email').fill('admin@test.com');
  await page.getByPlaceholder('Password').fill('Admin123456');
  await page.getByRole('button', { name: 'Login' }).click();
  await page.waitForURL('**/dashboard');
}

test.describe('Stage 13: Fuel Types', () => {
  test('admin can view and create fuel type', async ({ page }) => {
    await loginAsAdmin(page);
    await page.goto('/fuel-types');
    await expect(page.getByRole('heading', { name: 'Fuel Types' })).toBeVisible();
    await expect(page.getByText('AI-95')).toBeVisible({ timeout: 15000 });

    const code = `PW-${Date.now()}`;
    await page.getByPlaceholder('Code').fill(code);
    await page.getByPlaceholder('Name (EN)').fill('Playwright Fuel');
    await page.getByRole('button', { name: 'Create' }).click();
    await expect(page.getByText(code)).toBeVisible({ timeout: 10000 });
  });
});
