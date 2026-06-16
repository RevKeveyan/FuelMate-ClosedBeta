import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { RoleName } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.module';
import { AuditService } from '../common/services/audit.service';
import { CreateFuelTypeDto, UpdateFuelTypeDto } from './dto/fuel-type.dto';

@Injectable()
export class FuelTypesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditService,
  ) {}

  findAll() {
    return this.prisma.fuelType.findMany({
      where: { isActive: true },
      orderBy: { sortOrder: 'asc' },
    });
  }

  async create(dto: CreateFuelTypeDto, actorId: string) {
    const existing = await this.prisma.fuelType.findUnique({ where: { code: dto.code } });
    if (existing) throw new ConflictException('Fuel type code already exists');

    const fuelType = await this.prisma.fuelType.create({ data: dto });
    await this.audit.log({
      actorId,
      action: 'fuel_type.created',
      entityType: 'fuel_type',
      entityId: fuelType.id,
    });
    return fuelType;
  }

  async update(id: string, dto: UpdateFuelTypeDto, actorId: string) {
    await this.getOrThrow(id);
    const fuelType = await this.prisma.fuelType.update({ where: { id }, data: dto });
    await this.audit.log({
      actorId,
      action: 'fuel_type.updated',
      entityType: 'fuel_type',
      entityId: id,
    });
    return fuelType;
  }

  async remove(id: string, actorId: string) {
    await this.getOrThrow(id);
    const fuelType = await this.prisma.fuelType.update({
      where: { id },
      data: { isActive: false },
    });
    await this.audit.log({
      actorId,
      action: 'fuel_type.deactivated',
      entityType: 'fuel_type',
      entityId: id,
    });
    return fuelType;
  }

  async getOrThrow(id: string) {
    const fuelType = await this.prisma.fuelType.findUnique({ where: { id } });
    if (!fuelType) throw new NotFoundException('Fuel type not found');
    return fuelType;
  }

  async getByCode(code: string) {
    const fuelType = await this.prisma.fuelType.findUnique({ where: { code } });
    if (!fuelType) throw new NotFoundException('Fuel type not found');
    return fuelType;
  }
}
