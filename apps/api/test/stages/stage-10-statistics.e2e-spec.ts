import { INestApplication } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import request from 'supertest';
import { createTestApp } from '../helpers/app.factory';
import { authHeader, loginAs } from '../helpers/auth.helper';
import { disconnectSeedHelper } from '../helpers/seed.helper';

const prisma = new PrismaClient();

describe('Stage 10: Statistics (e2e)', () => {
  let app: INestApplication;
  let userToken: string;
  let carId: string;
  let emptyCarId: string;

  beforeAll(async () => {
    app = await createTestApp();
    const auth = await loginAs(app, 'user');
    userToken = auth.accessToken;

    const user = await prisma.user.findUnique({ where: { email: 'user@test.com' } });
    const car = await prisma.car.findFirst({
      where: { userId: user!.id, make: 'Toyota' },
    });
    carId = car!.id;

    const year = new Date().getFullYear();
    const currentYearCount = await prisma.fuelEntry.count({
      where: {
        carId: car!.id,
        filledAt: { gte: new Date(year, 0, 1) },
      },
    });
    if (currentYearCount === 0) {
      const fuelType = await prisma.fuelType.findUnique({ where: { code: 'AI-95' } });
      if (fuelType) {
        await prisma.fuelEntry.create({
          data: {
            userId: user!.id,
            carId: car!.id,
            fuelTypeId: fuelType.id,
            pricePerUnit: 500,
            quantity: 40,
            totalAmount: 20000,
            odometer: 130000,
            filledAt: new Date(year, new Date().getMonth(), 5),
          },
        });
      }
    }

    const emptyCar = await prisma.car.create({
      data: {
        userId: user!.id,
        make: 'EmptyStats',
        model: 'Car',
        isActive: false,
      },
    });
    emptyCarId = emptyCar.id;
  });

  afterAll(async () => {
    await prisma.car.delete({ where: { id: emptyCarId } }).catch(() => undefined);
    await app.close();
    await prisma.$disconnect();
    await disconnectSeedHelper();
  });

  it('GET /cars/:id/statistics returns year totals', async () => {
    const res = await request(app.getHttpServer())
      .get(`/api/v1/cars/${carId}/statistics`)
      .query({ period: 'year' })
      .set(authHeader(userToken))
      .expect(200);
    expect(res.body.period).toBe('year');
    expect(res.body.refuelCount).toBeGreaterThan(0);
    expect(res.body.totalSpent).toBeGreaterThan(0);
  });

  it('GET /cars/:id/statistics returns month totals', async () => {
    const res = await request(app.getHttpServer())
      .get(`/api/v1/cars/${carId}/statistics`)
      .query({ period: 'month' })
      .set(authHeader(userToken))
      .expect(200);
    expect(res.body.period).toBe('month');
  });

  it('GET /cars/:id/statistics/chart returns sorted chart data', async () => {
    const res = await request(app.getHttpServer())
      .get(`/api/v1/cars/${carId}/statistics/chart`)
      .query({ type: 'expenses' })
      .set(authHeader(userToken))
      .expect(200);
    expect(Array.isArray(res.body)).toBe(true);
    if (res.body.length > 1) {
      const dates = res.body.map((p: { date: string }) => new Date(p.date).getTime());
      for (let i = 1; i < dates.length; i++) {
        expect(dates[i]).toBeGreaterThanOrEqual(dates[i - 1]);
      }
    }
  });

  it('empty period returns zeros', async () => {
    const res = await request(app.getHttpServer())
      .get(`/api/v1/cars/${emptyCarId}/statistics`)
      .query({ period: 'month' })
      .set(authHeader(userToken))
      .expect(200);
    expect(res.body.refuelCount).toBe(0);
    expect(res.body.totalSpent).toBe(0);
  });
});
