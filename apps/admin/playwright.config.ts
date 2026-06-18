import { defineConfig, devices } from '@playwright/test';

const apiPort = process.env.API_PORT ?? '3005';
const adminPort = process.env.ADMIN_PORT ?? '3001';

export default defineConfig({
  testDir: './e2e',
  fullyParallel: false,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  workers: 1,
  globalSetup: require.resolve('./e2e/global-setup'),
  use: {
    baseURL: `http://localhost:${adminPort}`,
    trace: 'on-first-retry',
  },
  projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'] } }],
  webServer: [
    {
      command: 'npm run build && node dist/src/main.js',
      cwd: '../api',
      url: `http://localhost:${apiPort}/api/v1/health`,
      reuseExistingServer: !process.env.CI,
      timeout: 180000,
      env: {
        DATABASE_URL:
          process.env.DATABASE_URL ??
          'postgresql://fuelmate:fuelmate@localhost:5432/fuelmate?schema=public',
        REDIS_URL: process.env.REDIS_URL ?? 'redis://localhost:6379',
        JWT_SECRET: process.env.JWT_SECRET ?? 'test-secret',
        PORT: apiPort,
      },
    },
    {
      command: 'npm run build && npm run start',
      url: `http://localhost:${adminPort}`,
      reuseExistingServer: !process.env.CI,
      timeout: 180000,
      env: {
        NEXT_PUBLIC_API_URL: `http://localhost:${apiPort}/api/v1`,
        PORT: adminPort,
      },
    },
  ],
});
