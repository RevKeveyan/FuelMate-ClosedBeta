import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.module';

@Injectable()
export class ActivityService {
  constructor(private readonly prisma: PrismaService) {}

  async getActivityCenter(userId: string) {
    const [
      trustScore,
      achievements,
      confirmedPrices,
      rejectedPrices,
      popularReviews,
      recentNotifications,
      priceUpdatesCount,
      fuelEntriesCount,
    ] = await Promise.all([
      this.prisma.userTrustScore.findUnique({ where: { userId } }),
      this.prisma.userAchievement.findMany({
        where: { userId },
        include: { achievement: true },
        orderBy: { unlockedAt: 'desc' },
        take: 5,
      }),
      this.prisma.priceReport.count({
        where: { userId, status: 'CONFIRMED' },
      }),
      this.prisma.priceReport.findMany({
        where: { userId, status: 'REJECTED' },
        orderBy: { reportedAt: 'desc' },
        take: 5,
      }),
      this.prisma.review.findMany({
        where: { userId },
        orderBy: { views: 'desc' },
        take: 5,
      }),
      this.prisma.notificationLog.findMany({
        where: { userId },
        orderBy: { sentAt: 'desc' },
        take: 10,
      }),
      this.prisma.priceReport.count({ where: { userId } }),
      this.prisma.fuelEntry.count({ where: { userId } }),
    ]);

    const weekAgo = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);
    const weeklyActivity = await this.prisma.priceReport.count({
      where: { userId, reportedAt: { gte: weekAgo } },
    });

    return {
      trustScore: trustScore?.score ?? 50,
      achievements,
      confirmedPricesCount: confirmedPrices,
      rejectedPrices,
      popularReviews,
      notifications: recentNotifications,
      stats: {
        priceUpdates: priceUpdatesCount,
        fuelEntries: fuelEntriesCount,
        weeklyActivity,
      },
      savings: { amount: 0, currency: 'AMD' },
    };
  }
}
