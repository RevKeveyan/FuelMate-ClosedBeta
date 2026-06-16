import { PartialType } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsBoolean, IsInt, IsNumber, IsOptional, IsString, IsUUID, Min } from 'class-validator';

export class CreateCarDto {
  @IsString()
  make!: string;

  @IsString()
  model!: string;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  year?: number;

  @IsOptional()
  @IsUUID()
  fuelTypeId?: string;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  tankVolume?: number;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  averageConsumption?: number;

  @IsOptional()
  @IsString()
  plateNumber?: string;

  @IsOptional()
  @IsString()
  photoUrl?: string;
}

export class UpdateCarDto extends PartialType(CreateCarDto) {
  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}
