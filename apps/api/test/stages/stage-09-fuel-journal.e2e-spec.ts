import { INestApplication } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import request from 'supertest';
import { createTestApp } from '../helpers/app.factory';
import { authHeader, loginAs } from '../helpers/auth.helper';
import { disconnectSeedHelper, getFuelTypeId } from '../helpers/seed.helper';

const prisma = new PrismaClient();

describe('Stage 09: Fuel Journal (e2e)', () => {
  let app: INestApplication;
  let userToken: string;
  let carId: string;
  let fuelTypeId: string;
  let entryId: string;

  beforeAll(async () => {
    app = await createTestApp();
    const auth = await loginAs(app, 'user');
    userToken = auth.accessToken;
    fuelTypeId = await getFuelTypeId();

    const car = await prisma.car.create({
      data: {
        userId: (await prisma.user.findUnique({ where: { email: 'user@test.com' } }))!.id,
        make: 'JournalTest',
        model: 'Stage09',
        year: 2019,
        fuelTypeId,
        isActive: false,
      },
    });
    carId = car.id;

    await prisma.fuelEntry.create({
      data: {
        userId: car.userId,
        carId: car.id,
        fuelTypeId,
        pricePerUnit: 500,
        quantity: 40,
        totalAmount: 20000,
        odometer: 50000,
        filledAt: new Date('2024-06-01'),
      },
    });
  });

  afterAll(async () => {
    if (entryId) {
      await prisma.fuelEntry.delete({ where: { id: entryId } }).catch(() => undefined);
    }
    await prisma.car.delete({ where: { id: carId } }).catch(() => undefined);
    await app.close();
    await prisma.$disconnect();
    await disconnectSeedHelper();
  });

  it('POST /fuel-entries calculates distance and consumption', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/fuel-entries')
      .set(authHeader(userToken))
      .send({
        carId,
        fuelTypeId,
        pricePerUnit: 500,
        quantity: 38,
        totalAmount: 19000,
        odometer: 50420,
        filledAt: '2024-06-15T10:00:00.000Z',
      })
      .expect(201);
    entryId = res.body.id;
    expect(res.body.distanceSinceLast).toBe(420);
    expect(Number(res.body.consumptionPer100)).toBeCloseTo(9.05, 1);
    expect(Number(res.body.costPerKm)).toBeCloseTo(45.24, 1);
  });

  it('POST /fuel-entries rejects negative odometer delta', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/fuel-entries')
      .set(authHeader(userToken))
      .send({
        carId,
        fuelTypeId,
        pricePerUnit: 500,
        quantity: 30,
        totalAmount: 15000,
        odometer: 50000,
        filledAt: '2024-06-20T10:00:00.000Z',
      })
      .expect(400);
  });

  it('GET /fuel-entries lists entries for car', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/fuel-entries')
      .query({ carId })
      .set(authHeader(userToken))
      .expect(200);
    expect(res.body.length).toBeGreaterThanOrEqual(2);
  });
});
