import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.module';
import { AchievementsService } from '../achievements/achievements.service';
import {
  calculateConsumption,
  calculateCostPer100Km,
  calculateCostPerKm,
  calculateDistance,
} from './fuel-calculations';
import { CreateFuelEntryDto, UpdateFuelEntryDto } from './dto/fuel-entry.dto';

@Injectable()
export class FuelJournalService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly achievements: AchievementsService,
  ) {}

  list(userId: string, carId?: string) {
    return this.prisma.fuelEntry.findMany({
      where: { userId, carId },
      orderBy: { filledAt: 'desc' },
      include: { station: true, fuelType: true, car: true },
    });
  }

  async getById(userId: string, id: string) {
    const entry = await this.prisma.fuelEntry.findFirst({
      where: { id, userId },
      include: { station: true, fuelType: true, car: true },
    });
    if (!entry) throw new NotFoundException('Fuel entry not found');
    return entry;
  }

  async create(userId: string, dto: CreateFuelEntryDto) {
    const car = await this.prisma.car.findFirst({ where: { id: dto.carId, userId } });
    if (!car) throw new ForbiddenException('Car not found');

    const previous = await this.prisma.fuelEntry.findFirst({
      where: { userId, carId: dto.carId },
      orderBy: { filledAt: 'desc' },
    });

    let distanceSinceLast: number | null = null;
    let consumptionPer100: number | null = null;
    let costPerKm: number | null = null;
    let costPer100Km: number | null = null;

    try {
      distanceSinceLast = calculateDistance(dto.odometer, previous?.odometer ?? null);
      if (distanceSinceLast != null) {
        consumptionPer100 = calculateConsumption(dto.quantity, distanceSinceLast);
        costPerKm = calculateCostPerKm(dto.totalAmount, distanceSinceLast);
        if (costPerKm != null) costPer100Km = calculateCostPer100Km(costPerKm);
      }
    } catch {
      throw new BadRequestException('Odometer cannot be lower than previous entry');
    }

    const entry = await this.prisma.fuelEntry.create({
      data: {
        userId,
        carId: dto.carId,
        stationId: dto.stationId,
        fuelTypeId: dto.fuelTypeId,
        pricePerUnit: dto.pricePerUnit,
        quantity: dto.quantity,
        totalAmount: dto.totalAmount,
        odometer: dto.odometer,
        distanceSinceLast,
        consumptionPer100,
        costPerKm,
        costPer100Km,
        receiptPhotoUrl: dto.receiptPhotoUrl,
        comment: dto.comment,
        filledAt: new Date(dto.filledAt),
      },
      include: { station: true, fuelType: true, car: true },
    });

    await this.achievements.onFuelEntryCreated(userId);
    return entry;
  }

  async update(userId: string, id: string, dto: UpdateFuelEntryDto) {
    const existing = await this.getById(userId, id);
    const odometer = dto.odometer ?? existing.odometer;
    const quantity = dto.quantity ?? Number(existing.quantity);
    const totalAmount = dto.totalAmount ?? Number(existing.totalAmount);

    const previous = await this.prisma.fuelEntry.findFirst({
      where: {
        userId,
        carId: existing.carId,
        filledAt: { lt: dto.filledAt ? new Date(dto.filledAt) : existing.filledAt },
      },
      orderBy: { filledAt: 'desc' },
    });

    let distanceSinceLast: number | null = null;
    let consumptionPer100: number | null = null;
    let costPerKm: number | null = null;
    let costPer100Km: number | null = null;

    try {
      distanceSinceLast = calculateDistance(odometer, previous?.odometer ?? null);
      if (distanceSinceLast != null) {
        consumptionPer100 = calculateConsumption(quantity, distanceSinceLast);
        costPerKm = calculateCostPerKm(totalAmount, distanceSinceLast);
        if (costPerKm != null) costPer100Km = calculateCostPer100Km(costPerKm);
      }
    } catch {
      throw new BadRequestException('Invalid odometer value');
    }

    return this.prisma.fuelEntry.update({
      where: { id },
      data: {
        ...dto,
        filledAt: dto.filledAt ? new Date(dto.filledAt) : undefined,
        distanceSinceLast,
        consumptionPer100,
        costPerKm,
        costPer100Km,
      },
      include: { station: true, fuelType: true, car: true },
    });
  }

  async remove(userId: string, id: string) {
    await this.getById(userId, id);
    await this.prisma.fuelEntry.delete({ where: { id } });
    return { deleted: true };
  }
}
