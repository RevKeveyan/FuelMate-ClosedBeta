import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.module';
import { CreateCarDto, UpdateCarDto } from './dto/car.dto';

@Injectable()
export class CarsService {
  constructor(private readonly prisma: PrismaService) {}

  list(userId: string) {
    return this.prisma.car.findMany({
      where: { userId },
      include: { fuelType: true },
      orderBy: { createdAt: 'desc' },
    });
  }

  async create(userId: string, dto: CreateCarDto) {
    const activeCount = await this.prisma.car.count({ where: { userId, isActive: true } });
    return this.prisma.car.create({
      data: {
        userId,
        ...dto,
        isActive: activeCount === 0,
      },
      include: { fuelType: true },
    });
  }

  async update(userId: string, carId: string, dto: UpdateCarDto) {
    await this.ensureOwner(userId, carId);
    return this.prisma.car.update({
      where: { id: carId },
      data: dto,
      include: { fuelType: true },
    });
  }

  async remove(userId: string, carId: string) {
    await this.ensureOwner(userId, carId);
    await this.prisma.car.delete({ where: { id: carId } });
    return { deleted: true };
  }

  async setActive(userId: string, carId: string) {
    await this.ensureOwner(userId, carId);
    await this.prisma.car.updateMany({
      where: { userId },
      data: { isActive: false },
    });
    return this.prisma.car.update({
      where: { id: carId },
      data: { isActive: true },
      include: { fuelType: true },
    });
  }

  private async ensureOwner(userId: string, carId: string) {
    const car = await this.prisma.car.findFirst({ where: { id: carId, userId } });
    if (!car) throw new NotFoundException('Car not found');
    return car;
  }
}
