import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.module';

@Injectable()
export class AchievementsService {
  constructor(private readonly prisma: PrismaService) {}

  async onPriceUpdated(userId: string) {
    const count = await this.prisma.priceReport.count({ where: { userId } });
    if (count === 1) await this.unlock(userId, 'first_price_update');
    if (count === 10) await this.unlock(userId, 'price_updates_10');
    if (count === 50) await this.unlock(userId, 'price_updates_50');
    if (count === 100) await this.unlock(userId, 'price_updates_100');
  }

  async onFuelEntryCreated(userId: string) {
    const count = await this.prisma.fuelEntry.count({ where: { userId } });
    if (count === 1) await this.unlock(userId, 'first_fuel_entry');
    if (count === 10) await this.unlock(userId, 'fuel_entries_10');
  }

  listForUser(userId: string) {
    return this.prisma.userAchievement.findMany({
      where: { userId },
      include: { achievement: true },
      orderBy: { unlockedAt: 'desc' },
    });
  }

  private async unlock(userId: string, code: string) {
    const achievement = await this.prisma.achievement.findUnique({ where: { code } });
    if (!achievement) return;

    await this.prisma.userAchievement.upsert({
      where: { userId_achievementId: { userId, achievementId: achievement.id } },
      update: {},
      create: { userId, achievementId: achievement.id },
    });
  }
}
