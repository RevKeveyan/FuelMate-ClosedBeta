import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.module';
import { CreateReviewDto, ReportReviewDto } from './dto/review.dto';

@Injectable()
export class ReviewsService {
  constructor(private readonly prisma: PrismaService) {}

  async create(stationId: string, userId: string, dto: CreateReviewDto) {
    const station = await this.prisma.station.findUnique({ where: { id: stationId } });
    if (!station) throw new NotFoundException('Station not found');

    const recentCount = await this.prisma.review.count({
      where: {
        stationId,
        userId,
        createdAt: { gte: new Date(Date.now() - 24 * 60 * 60 * 1000) },
      },
    });
    if (recentCount >= 3) {
      throw new BadRequestException('Too many reviews for this station today');
    }

    return this.prisma.review.create({
      data: { stationId, userId, ...dto },
      include: { user: { select: { id: true, displayName: true, avatarUrl: true } } },
    });
  }

  findByStation(stationId: string) {
    return this.prisma.review.findMany({
      where: { stationId, isHidden: false },
      orderBy: { createdAt: 'desc' },
      include: { user: { select: { id: true, displayName: true, avatarUrl: true } } },
    });
  }

  async report(reviewId: string, userId: string, dto: ReportReviewDto) {
    const review = await this.prisma.review.findUnique({ where: { id: reviewId } });
    if (!review) throw new NotFoundException('Review not found');

    return this.prisma.complaint.create({
      data: { reviewId, userId, reason: dto.reason },
    });
  }
}
