import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.module';

type Period = 'month' | 'year';

@Injectable()
export class StatisticsService {
  constructor(private readonly prisma: PrismaService) {}

  async getCarStatistics(carId: string, userId: string, period: Period) {
    const car = await this.prisma.car.findFirst({ where: { id: carId, userId } });
    if (!car) throw new NotFoundException('Car not found');

    const { start, end } = this.getPeriodRange(period);
    const entries = await this.prisma.fuelEntry.findMany({
      where: { carId, userId, filledAt: { gte: start, lte: end } },
      orderBy: { filledAt: 'asc' },
    });

    const totalSpent = entries.reduce((sum, e) => sum + Number(e.totalAmount), 0);
    const refuelCount = entries.length;
    const totalDistance = entries.reduce((sum, e) => sum + (e.distanceSinceLast ?? 0), 0);
    const consumptions = entries
      .map((e) => e.consumptionPer100)
      .filter((v): v is number => v != null);
    const avgConsumption =
      consumptions.length > 0
        ? consumptions.reduce((a, b) => a + b, 0) / consumptions.length
        : 0;

    const costPerKmValues = entries
      .map((e) => e.costPerKm)
      .filter((v): v is number => v != null);
    const avgCostPerKm =
      costPerKmValues.length > 0
        ? costPerKmValues.reduce((a, b) => a + b, 0) / costPerKmValues.length
        : 0;

    const avgFuelPrice =
      entries.length > 0
        ? entries.reduce((sum, e) => sum + Number(e.pricePerUnit), 0) / entries.length
        : 0;

    return {
      period,
      totalSpent,
      refuelCount,
      totalDistance,
      avgConsumption,
      avgCostPerKm,
      avgCostPer100Km: avgCostPerKm * 100,
      avgFuelPrice,
      savings: 0,
    };
  }

  async getChartData(carId: string, userId: string, type: string) {
    const car = await this.prisma.car.findFirst({ where: { id: carId, userId } });
    if (!car) throw new NotFoundException('Car not found');

    const entries = await this.prisma.fuelEntry.findMany({
      where: { carId, userId },
      orderBy: { filledAt: 'asc' },
    });

    switch (type) {
      case 'expenses':
        return entries.map((e) => ({
          date: e.filledAt,
          value: Number(e.totalAmount),
        }));
      case 'consumption':
        return entries
          .filter((e) => e.consumptionPer100 != null)
          .map((e) => ({ date: e.filledAt, value: e.consumptionPer100 }));
      case 'distance':
        return entries
          .filter((e) => e.distanceSinceLast != null)
          .map((e) => ({ date: e.filledAt, value: e.distanceSinceLast }));
      case 'cost_per_km':
        return entries
          .filter((e) => e.costPerKm != null)
          .map((e) => ({ date: e.filledAt, value: e.costPerKm }));
      default:
        return [];
    }
  }

  private getPeriodRange(period: Period) {
    const now = new Date();
    if (period === 'year') {
      return {
        start: new Date(now.getFullYear(), 0, 1),
        end: now,
      };
    }
    return {
      start: new Date(now.getFullYear(), now.getMonth(), 1),
      end: now,
    };
  }
}
