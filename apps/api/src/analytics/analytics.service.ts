import { Injectable } from '@nestjs/common';
import { AnalyticsEventType } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.module';

@Injectable()
export class AnalyticsService {
  constructor(private readonly prisma: PrismaService) {}

  track(userId: string | undefined, type: AnalyticsEventType, payload?: object) {
    return this.prisma.analyticsEvent.create({
      data: {
        userId,
        type,
        payload: payload as object | undefined,
      },
    });
  }

  async getDashboard() {
    const [
      stationOpened,
      routeClicked,
      priceUpdated,
      bannerClicked,
      fuelEntryCreated,
    ] = await Promise.all([
      this.prisma.analyticsEvent.count({ where: { type: 'STATION_OPENED' } }),
      this.prisma.analyticsEvent.count({ where: { type: 'ROUTE_CLICKED' } }),
      this.prisma.analyticsEvent.count({ where: { type: 'PRICE_UPDATED' } }),
      this.prisma.analyticsEvent.count({ where: { type: 'BANNER_CLICKED' } }),
      this.prisma.analyticsEvent.count({ where: { type: 'FUEL_ENTRY_CREATED' } }),
    ]);

    return {
      stationOpened,
      routeClicked,
      priceUpdated,
      bannerClicked,
      fuelEntryCreated,
    };
  }
}
