import { Type } from 'class-transformer';
import {
  IsDateString,
  IsInt,
  IsNumber,
  IsOptional,
  IsString,
  IsUUID,
  Min,
} from 'class-validator';

export class CreateFuelEntryDto {
  @IsUUID()
  carId!: string;

  @IsOptional()
  @IsUUID()
  stationId?: string;

  @IsUUID()
  fuelTypeId!: string;

  @Type(() => Number)
  @IsNumber()
  @Min(0.01)
  pricePerUnit!: number;

  @Type(() => Number)
  @IsNumber()
  @Min(0.01)
  quantity!: number;

  @Type(() => Number)
  @IsNumber()
  @Min(0)
  totalAmount!: number;

  @Type(() => Number)
  @IsInt()
  @Min(0)
  odometer!: number;

  @IsDateString()
  filledAt!: string;

  @IsOptional()
  @IsString()
  receiptPhotoUrl?: string;

  @IsOptional()
  @IsString()
  comment?: string;
}

export class UpdateFuelEntryDto {
  @IsOptional()
  @IsUUID()
  stationId?: string;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  pricePerUnit?: number;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  quantity?: number;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  totalAmount?: number;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  odometer?: number;

  @IsOptional()
  @IsDateString()
  filledAt?: string;

  @IsOptional()
  @IsString()
  comment?: string;
}
