import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.module';

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  async getProfile(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      include: {
        roles: { include: { role: true } },
        trustScore: true,
        bannerSettings: true,
        notificationSettings: true,
        _count: {
          select: {
            priceReports: true,
            reviews: true,
            achievements: true,
            fuelEntries: true,
          },
        },
      },
    });
    if (!user) throw new NotFoundException('User not found');

    return {
      id: user.id,
      email: user.email,
      displayName: user.displayName,
      avatarUrl: user.avatarUrl,
      roles: user.roles.map((r) => r.role.name),
      trustScore: user.trustScore?.score ?? 50,
      bannerSettings: user.bannerSettings,
      notificationSettings: user.notificationSettings,
      stats: user._count,
      createdAt: user.createdAt,
    };
  }
}
