import { Injectable, NotFoundException } from '@nestjs/common';
import { PriceStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.module';
import { AuditService } from '../common/services/audit.service';
import { RejectPriceDto } from './dto/moderation.dto';

@Injectable()
export class ModerationService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditService,
  ) {}

  listPendingPrices() {
    return this.prisma.priceReport.findMany({
      where: { status: PriceStatus.PENDING_REVIEW },
      orderBy: { reportedAt: 'asc' },
      include: {
        station: true,
        fuelType: true,
        user: { select: { id: true, displayName: true, email: true } },
        moderationCases: true,
      },
    });
  }

  async approve(priceReportId: string, actorId: string) {
    const report = await this.getPendingReport(priceReportId);
    const updated = await this.prisma.priceReport.update({
      where: { id: report.id },
      data: { status: PriceStatus.CONFIRMED, verifiedAt: new Date() },
    });

    await this.prisma.priceModerationCase.updateMany({
      where: { priceReportId, status: 'open' },
      data: { status: 'approved', resolvedById: actorId, resolvedAt: new Date() },
    });

    await this.adjustTrust(report.userId, 5);
    await this.audit.log({
      actorId,
      action: 'price.approved',
      entityType: 'price_report',
      entityId: priceReportId,
    });

    return updated;
  }

  async reject(priceReportId: string, actorId: string, dto: RejectPriceDto) {
    const report = await this.getPendingReport(priceReportId);
    const updated = await this.prisma.priceReport.update({
      where: { id: report.id },
      data: { status: PriceStatus.REJECTED, rejectedReason: dto.reason },
    });

    await this.prisma.priceModerationCase.updateMany({
      where: { priceReportId, status: 'open' },
      data: { status: 'rejected', resolvedById: actorId, resolvedAt: new Date() },
    });

    await this.adjustTrust(report.userId, -10);
    await this.audit.log({
      actorId,
      action: 'price.rejected',
      entityType: 'price_report',
      entityId: priceReportId,
      metadata: { reason: dto.reason },
    });

    return updated;
  }

  private async getPendingReport(priceReportId: string) {
    const report = await this.prisma.priceReport.findUnique({
      where: { id: priceReportId },
    });
    if (!report || report.status !== PriceStatus.PENDING_REVIEW) {
      throw new NotFoundException('Pending price report not found');
    }
    return report;
  }

  private async adjustTrust(userId: string, delta: number) {
    const current = await this.prisma.userTrustScore.findUnique({ where: { userId } });
    const score = Math.min(100, Math.max(0, (current?.score ?? 50) + delta));
    await this.prisma.userTrustScore.upsert({
      where: { userId },
      update: { score },
      create: { userId, score },
    });
  }
}
