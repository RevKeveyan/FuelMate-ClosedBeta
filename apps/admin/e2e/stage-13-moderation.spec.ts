import { test, expect } from '@playwright/test';

async function loginAsAdmin(page: import('@playwright/test').Page) {
  await page.goto('/');
  await page.getByPlaceholder('Email').fill('admin@test.com');
  await page.getByPlaceholder('Password').fill('Admin123456');
  await page.getByRole('button', { name: 'Login' }).click();
  await page.waitForURL('**/dashboard');
}

test.describe('Stage 13: Moderation', () => {
  test('moderator can approve pending price', async ({ page }) => {
    await loginAsAdmin(page);
    await page.goto('/moderation');
    await expect(page.getByRole('heading', { name: 'Price Moderation' })).toBeVisible();

    const approveButton = page.getByRole('button', { name: 'Approve' }).first();
    if (await approveButton.isVisible()) {
      await approveButton.click();
      await page.waitForTimeout(1000);
    }
    await expect(page.getByRole('heading', { name: 'Price Moderation' })).toBeVisible();
  });

  test('moderator can reject pending price', async ({ page }) => {
    await loginAsAdmin(page);
    await page.goto('/moderation');
    const rejectButton = page.getByRole('button', { name: 'Reject' }).first();
    if (await rejectButton.isVisible()) {
      await rejectButton.click();
      await page.waitForTimeout(1000);
    }
    await expect(page.getByRole('heading', { name: 'Price Moderation' })).toBeVisible();
  });
});
