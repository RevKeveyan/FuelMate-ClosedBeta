import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { PriceStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.module';
import { AchievementsService } from '../achievements/achievements.service';
import { SubmitPriceDto } from './dto/price.dto';
import { PriceTrustService, PricesRepository } from './price-trust.service';

const CONFIRMATIONS_FOR_VERIFIED = 3;

@Injectable()
export class PricesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly trustService: PriceTrustService,
    private readonly repository: PricesRepository,
    private readonly achievements: AchievementsService,
  ) {}

  async submit(stationId: string, userId: string, dto: SubmitPriceDto) {
    const station = await this.prisma.station.findUnique({ where: { id: stationId } });
    if (!station) throw new NotFoundException('Station not found');

    const fuelType = await this.prisma.fuelType.findUnique({ where: { id: dto.fuelTypeId } });
    if (!fuelType?.isActive) throw new BadRequestException('Invalid fuel type');

    const trust = await this.prisma.userTrustScore.findUnique({ where: { userId } });
    const trustScore = trust?.score ?? 50;
    const previousPrice = await this.repository.getPreviousPrice(stationId, dto.fuelTypeId);
    const areaAverage = await this.repository.getAreaAverage(stationId, dto.fuelTypeId);
    const recentRejections = await this.repository.getRecentRejections(userId);

    const latestPublished = await this.prisma.priceReport.findFirst({
      where: {
        stationId,
        fuelTypeId: dto.fuelTypeId,
        status: { in: [PriceStatus.PUBLISHED, PriceStatus.CONFIRMED] },
      },
      orderBy: { reportedAt: 'desc' },
    });

    if (latestPublished && !dto.correctOutdated && this.trustService.isFresh(latestPublished.reportedAt)) {
      const retryAfter = this.trustService.freshUntil(latestPublished.reportedAt);
      throw new ConflictException({
        message: 'price_recently_updated',
        retryAfter: retryAfter.toISOString(),
      });
    }

    let decision = this.trustService.evaluate({
      price: dto.price,
      previousPrice,
      areaAverage,
      trustScore,
      hasPhoto: Boolean(dto.photoUrl),
      recentRejections,
    });

    if (dto.correctOutdated) {
      decision = { status: PriceStatus.PENDING_REVIEW, reason: 'user_reported_outdated' };
    }

    const report = await this.prisma.priceReport.create({
      data: {
        stationId,
        fuelTypeId: dto.fuelTypeId,
        userId,
        price: dto.price,
        unit: dto.unit ?? 'AMD/liter',
        status: decision.status,
        photoUrl: dto.photoUrl,
        comment: dto.comment,
      },
      include: { fuelType: true, user: { select: { id: true, displayName: true } } },
    });

    if (decision.status === PriceStatus.PENDING_REVIEW) {
      await this.prisma.priceModerationCase.create({
        data: { priceReportId: report.id },
      });
    }

    await this.achievements.onPriceUpdated(userId);
    return { ...report, decisionReason: decision.reason };
  }

  async confirm(priceReportId: string, userId: string) {
    const report = await this.prisma.priceReport.findUnique({
      where: { id: priceReportId },
      include: { confirmations: true },
    });
    if (!report) throw new NotFoundException('Price report not found');
    if (report.userId === userId) {
      throw new ForbiddenException('Cannot confirm own price');
    }
    if (!['PUBLISHED', 'PENDING_REVIEW'].includes(report.status)) {
      throw new BadRequestException('Price cannot be confirmed');
    }

    try {
      await this.prisma.priceConfirmation.create({
        data: { priceReportId, userId },
      });
    } catch {
      throw new ConflictException('Already confirmed');
    }

    const count = report.confirmations.length + 1;
    if (count >= CONFIRMATIONS_FOR_VERIFIED && report.status !== PriceStatus.CONFIRMED) {
      await this.prisma.priceReport.update({
        where: { id: priceReportId },
        data: { status: PriceStatus.CONFIRMED, verifiedAt: new Date() },
      });
      await this.updateTrustScore(report.userId, 2);
    }

    return { confirmationsCount: count, status: count >= CONFIRMATIONS_FOR_VERIFIED ? 'CONFIRMED' : report.status };
  }

  async getCurrentForStation(stationId: string) {
    const reports = await this.prisma.priceReport.findMany({
      where: {
        stationId,
        status: { in: [PriceStatus.PUBLISHED, PriceStatus.CONFIRMED] },
      },
      orderBy: { reportedAt: 'desc' },
      include: { fuelType: true, confirmations: true },
    });

    const map = new Map<string, typeof reports[0]>();
    for (const r of reports) {
      if (!map.has(r.fuelTypeId)) map.set(r.fuelTypeId, r);
    }

    return Array.from(map.values()).map((r) => ({
      ...r,
      price: Number(r.price),
      isStale: this.trustService.isExpired(r.reportedAt),
    }));
  }

  async getHistory(stationId?: string, fuelTypeId?: string) {
    return this.prisma.priceReport.findMany({
      where: {
        stationId,
        fuelTypeId,
        status: { not: PriceStatus.REJECTED },
      },
      orderBy: { reportedAt: 'desc' },
      take: 100,
      include: { fuelType: true, station: true },
    });
  }

  async expireStalePrices() {
    const cutoff = new Date(Date.now() - this.trustService.getFreshnessHours() * 60 * 60 * 1000);
    const stale = await this.prisma.priceReport.findMany({
      where: {
        status: { in: [PriceStatus.PUBLISHED, PriceStatus.CONFIRMED] },
        reportedAt: { lt: cutoff },
      },
    });

    for (const report of stale) {
      await this.prisma.priceReport.update({
        where: { id: report.id },
        data: { status: PriceStatus.EXPIRED },
      });
    }

    return { expiredCount: stale.length };
  }

  private async updateTrustScore(userId: string, delta: number) {
    const current = await this.prisma.userTrustScore.findUnique({ where: { userId } });
    const score = Math.min(100, Math.max(0, (current?.score ?? 50) + delta));
    await this.prisma.userTrustScore.upsert({
      where: { userId },
      update: { score },
      create: { userId, score },
    });
  }
}
