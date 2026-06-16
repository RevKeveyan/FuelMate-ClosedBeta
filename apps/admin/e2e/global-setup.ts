import { execSync } from 'child_process';
import * as path from 'path';

export default async function globalSetup() {
  const apiRoot = path.resolve(__dirname, '../../api');
  const env = {
    ...process.env,
    DATABASE_URL:
      process.env.DATABASE_URL ??
      'postgresql://fuelmate:fuelmate@localhost:5432/fuelmate?schema=public',
    REDIS_URL: process.env.REDIS_URL ?? 'redis://localhost:6379',
    JWT_SECRET: process.env.JWT_SECRET ?? 'test-secret',
  };

  execSync('npx prisma migrate deploy', { cwd: apiRoot, stdio: 'inherit', env });
  execSync(
    'npx prisma db execute --schema prisma/schema.prisma --file prisma/postgis.sql',
    { cwd: apiRoot, stdio: 'inherit', env },
  );
  execSync('npx prisma db seed', { cwd: apiRoot, stdio: 'inherit', env });
}
