import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { createTestApp } from '../helpers/app.factory';
import { authHeader, loginAs } from '../helpers/auth.helper';
import { disconnectSeedHelper, getFuelTypeId } from '../helpers/seed.helper';

describe('Stage 08: Cars (e2e)', () => {
  let app: INestApplication;
  let userToken: string;
  let otherToken: string;
  let carId: string;
  let fuelTypeId: string;

  beforeAll(async () => {
    app = await createTestApp();
    const userAuth = await loginAs(app, 'user');
    const otherAuth = await loginAs(app, 'new_user');
    userToken = userAuth.accessToken;
    otherToken = otherAuth.accessToken;
    fuelTypeId = await getFuelTypeId();
  });

  afterAll(async () => {
    if (carId) {
      await request(app.getHttpServer())
        .delete(`/api/v1/cars/${carId}`)
        .set(authHeader(userToken));
    }
    await app.close();
    await disconnectSeedHelper();
  });

  it('POST /cars creates car', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/cars')
      .set(authHeader(userToken))
      .send({
        make: 'BMW',
        model: 'X5',
        year: 2020,
        fuelTypeId,
        tankVolume: 70,
        averageConsumption: 10,
      })
      .expect(201);
    carId = res.body.id;
    expect(res.body.make).toBe('BMW');
  });

  it('GET /cars lists user cars', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/cars')
      .set(authHeader(userToken))
      .expect(200);
    expect(res.body.some((c: { id: string }) => c.id === carId)).toBe(true);
  });

  it('PATCH /cars/:id updates car', async () => {
    const res = await request(app.getHttpServer())
      .patch(`/api/v1/cars/${carId}`)
      .set(authHeader(userToken))
      .send({ plateNumber: '12AB345' })
      .expect(200);
    expect(res.body.plateNumber).toBe('12AB345');
  });

  it('POST /cars/:id/set-active sets active car', async () => {
    const res = await request(app.getHttpServer())
      .post(`/api/v1/cars/${carId}/set-active`)
      .set(authHeader(userToken))
      .expect(201);
    expect(res.body.isActive).toBe(true);
  });

  it('other user cannot update car', async () => {
    await request(app.getHttpServer())
      .patch(`/api/v1/cars/${carId}`)
      .set(authHeader(otherToken))
      .send({ plateNumber: 'HACK' })
      .expect(404);
  });
});
