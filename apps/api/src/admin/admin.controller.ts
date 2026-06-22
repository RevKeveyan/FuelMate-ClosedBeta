import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RoleName } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { PrismaService } from '../prisma/prisma.module';

@ApiTags('admin')
@ApiBearerAuth()
@Roles(RoleName.ADMIN)
@Controller('admin')
export class AdminController {
  constructor(private readonly prisma: PrismaService) {}

  @Get('dashboard')
  async dashboard() {
    const [users, stations, pendingPrices, reviews, fuelEntries] = await Promise.all([
      this.prisma.user.count(),
      this.prisma.station.count(),
      this.prisma.priceReport.count({ where: { status: 'PENDING_REVIEW' } }),
      this.prisma.review.count(),
      this.prisma.fuelEntry.count(),
    ]);

    return { users, stations, pendingPrices, reviews, fuelEntries };
  }

  @Get('users')
  listUsers() {
    return this.prisma.user.findMany({
      include: { roles: { include: { role: true } }, trustScore: true },
      orderBy: { createdAt: 'desc' },
      take: 100,
    });
  }

  @Get('reviews')
  listReviews(@Query('take') take = '50') {
    return this.prisma.review.findMany({
      include: {
        user: { select: { id: true, email: true, displayName: true } },
        station: { select: { id: true, name: true } },
      },
      orderBy: { createdAt: 'desc' },
      take: Math.min(parseInt(take, 10) || 50, 100),
    });
  }

  @Get('fuel-entries')
  listFuelEntries(@Query('take') take = '50') {
    return this.prisma.fuelEntry.findMany({
      include: {
        user: { select: { id: true, email: true, displayName: true } },
        car: { select: { id: true, make: true, model: true } },
        station: { select: { id: true, name: true } },
      },
      orderBy: { filledAt: 'desc' },
      take: Math.min(parseInt(take, 10) || 50, 100),
    });
  }

  @Get('notifications/logs')
  listNotificationLogs(@Query('take') take = '50') {
    return this.prisma.notificationLog.findMany({
      include: { user: { select: { id: true, email: true, displayName: true } } },
      orderBy: { sentAt: 'desc' },
      take: Math.min(parseInt(take, 10) || 50, 100),
    });
  }

  @Get('achievements')
  listAchievements() {
    return this.prisma.achievement.findMany({
      include: {
        users: {
          take: 5,
          orderBy: { unlockedAt: 'desc' },
          include: { user: { select: { id: true, email: true, displayName: true } } },
        },
      },
      orderBy: { code: 'asc' },
    });
  }

  @Get('prices')
  listPrices(@Query('status') status?: string) {
    return this.prisma.priceReport.findMany({
      where: status ? { status: status as never } : undefined,
      include: {
        station: { select: { id: true, name: true } },
        fuelType: true,
        user: { select: { id: true, email: true, displayName: true } },
      },
      orderBy: { reportedAt: 'desc' },
      take: 100,
    });
  }

  @Get('banners/analytics')
  async bannerAnalytics() {
    const [clicks, byType] = await Promise.all([
      this.prisma.analyticsEvent.count({ where: { type: 'BANNER_CLICKED' } }),
      this.prisma.analyticsEvent.groupBy({
        by: ['type'],
        _count: true,
        where: { type: 'BANNER_CLICKED' },
      }),
    ]);
    return { totalClicks: clicks, byType };
  }
}
