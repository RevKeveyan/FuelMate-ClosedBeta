import { ConflictException, Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.module';

@Injectable()
export class FavoritesService {
  constructor(private readonly prisma: PrismaService) {}

  async add(userId: string, stationId: string) {
    try {
      return await this.prisma.favorite.create({ data: { userId, stationId } });
    } catch {
      throw new ConflictException('Already in favorites');
    }
  }

  async remove(userId: string, stationId: string) {
    await this.prisma.favorite.delete({
      where: { userId_stationId: { userId, stationId } },
    });
    return { removed: true };
  }

  list(userId: string) {
    return this.prisma.favorite.findMany({
      where: { userId },
      include: { station: { include: { brand: true } } },
      orderBy: { createdAt: 'desc' },
    });
  }
}
