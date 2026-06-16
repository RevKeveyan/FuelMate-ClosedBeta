process.env.DATABASE_URL =
  process.env.DATABASE_URL ??
  'postgresql://fuelmate:fuelmate@localhost:5432/fuelmate?schema=public';
process.env.REDIS_URL = process.env.REDIS_URL ?? 'redis://localhost:6380';
process.env.JWT_SECRET = process.env.JWT_SECRET ?? 'test-secret';
process.env.JWT_ACCESS_TTL = process.env.JWT_ACCESS_TTL ?? '15m';
process.env.JWT_REFRESH_TTL_DAYS = process.env.JWT_REFRESH_TTL_DAYS ?? '30';
process.env.NODE_ENV = 'test';
