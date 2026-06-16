import { IsOptional, IsString } from 'class-validator';

export class RejectPriceDto {
  @IsString()
  reason!: string;
}
