import { INestApplication } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import request from 'supertest';
import { createTestApp } from '../helpers/app.factory';
import { authHeader, loginAs } from '../helpers/auth.helper';
import { disconnectSeedHelper, getFuelTypeId, getSeededStationId } from '../helpers/seed.helper';

const prisma = new PrismaClient();

describe('Stage 15: Closed Beta (e2e)', () => {
  let app: INestApplication;
  let stationId: string;
  let fuelTypeId: string;
  let userToken: string;
  let newUserToken: string;
  let moderatorToken: string;
  let carId: string;
  let priceId: string;

  beforeAll(async () => {
    app = await createTestApp();
    stationId = await getSeededStationId('Yerevan Center Fuel 2');
    fuelTypeId = await getFuelTypeId();
    userToken = (await loginAs(app, 'user')).accessToken;
    newUserToken = (await loginAs(app, 'new_user')).accessToken;
    moderatorToken = (await loginAs(app, 'moderator')).accessToken;
  });

  afterAll(async () => {
    if (carId) {
      await prisma.car.delete({ where: { id: carId } }).catch(() => undefined);
    }
    await app.close();
    await prisma.$disconnect();
    await disconnectSeedHelper();
  });

  it('scenario 1: registration and login', async () => {
    const email = `stage15-${Date.now()}@test.com`;
    const register = await request(app.getHttpServer())
      .post('/api/v1/auth/register')
      .send({ email, password: 'User123456', displayName: 'Beta User' })
      .expect(201);
    expect(register.body.accessToken).toBeDefined();

    const login = await request(app.getHttpServer())
      .post('/api/v1/auth/login')
      .send({ email, password: 'User123456' })
      .expect(201);
    expect(login.body.accessToken).toBeDefined();
  });

  it('scenario 2: nearby stations list', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/stations')
      .query({ lat: 40.1772, lng: 44.5035, radius: 10000, fuelType: 'AI-95' })
      .expect(200);
    expect(Array.isArray(res.body)).toBe(true);
    expect(res.body.length).toBeGreaterThan(0);
  });

  it('scenario 3: station card with prices and reviews', async () => {
    const station = await request(app.getHttpServer())
      .get(`/api/v1/stations/${stationId}`)
      .expect(200);
    expect(station.body.id).toBe(stationId);

    const prices = await request(app.getHttpServer())
      .get(`/api/v1/stations/${stationId}/prices/current`)
      .set(authHeader(userToken))
      .expect(200);
    expect(Array.isArray(prices.body)).toBe(true);

    const reviews = await request(app.getHttpServer())
      .get(`/api/v1/stations/${stationId}/reviews`)
      .expect(200);
    expect(Array.isArray(reviews.body)).toBe(true);
  });

  it('scenario 4: price update and confirmation', async () => {
    const submitted = await request(app.getHttpServer())
      .post(`/api/v1/stations/${stationId}/prices`)
      .set(authHeader(userToken))
      .send({ fuelTypeId, price: 901 })
      .expect(201);
    priceId = submitted.body.id;
    expect(submitted.body.status).toBe('PENDING_REVIEW');

    const confirmed = await request(app.getHttpServer())
      .post(`/api/v1/prices/${priceId}/confirm`)
      .set(authHeader(newUserToken))
      .expect(201);
    expect(confirmed.body.confirmationsCount).toBeGreaterThanOrEqual(1);
  });

  it('scenario 5: review submission', async () => {
    const res = await request(app.getHttpServer())
      .post(`/api/v1/stations/${stationId}/reviews`)
      .set(authHeader(userToken))
      .send({
        quality: 5,
        service: 4,
        cleanliness: 4,
        speed: 4,
        price: 4,
        overall: 4,
        text: `Stage 15 beta review ${Date.now()}`,
      })
      .expect(201);
    expect(res.body.overall).toBe(4);
  });

  it('scenario 6: add car and fuel journal entry', async () => {
    const year = new Date().getFullYear();
    const car = await request(app.getHttpServer())
      .post('/api/v1/cars')
      .set(authHeader(userToken))
      .send({
        make: 'Beta',
        model: 'Stage15',
        year: 2021,
        fuelTypeId,
        tankVolume: 55,
        averageConsumption: 8,
      })
      .expect(201);
    carId = car.body.id;

    const entry = await request(app.getHttpServer())
      .post('/api/v1/fuel-entries')
      .set(authHeader(userToken))
      .send({
        carId,
        fuelTypeId,
        pricePerUnit: 500,
        quantity: 40,
        totalAmount: 20000,
        odometer: 60000,
        filledAt: `${year}-01-10T10:00:00.000Z`,
      })
      .expect(201);
    expect(entry.body.id).toBeDefined();
  });

  it('scenario 7: statistics calculations', async () => {
    const stats = await request(app.getHttpServer())
      .get(`/api/v1/cars/${carId}/statistics`)
      .query({ period: 'year' })
      .set(authHeader(userToken))
      .expect(200);
    expect(stats.body.refuelCount).toBeGreaterThanOrEqual(1);
    expect(stats.body.totalSpent).toBeGreaterThan(0);
  });

  it('scenario 8: FCM token registration (mock)', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/devices/fcm-token')
      .set(authHeader(userToken))
      .send({ fcmToken: 'stage15-beta-mock-token', platform: 'android' })
      .expect(201);
    expect(res.body.fcmToken).toBe('stage15-beta-mock-token');
  });

  it('scenario 9: admin moderation approves pending price', async () => {
    const southStationId = await getSeededStationId('Yerevan South Fuel');
    const badToken = (await loginAs(app, 'bad_user')).accessToken;
    const submitted = await request(app.getHttpServer())
      .post(`/api/v1/stations/${southStationId}/prices`)
      .set(authHeader(badToken))
      .send({ fuelTypeId, price: 802 })
      .expect(201);
    expect(submitted.body.status).toBe('PENDING_REVIEW');

    const res = await request(app.getHttpServer())
      .post(`/api/v1/moderation/prices/${submitted.body.id}/approve`)
      .set(authHeader(moderatorToken))
      .expect(201);
    expect(res.body.status).toBe('CONFIRMED');
  });
});
