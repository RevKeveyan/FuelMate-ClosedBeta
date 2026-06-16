import { IsEnum, IsObject, IsOptional } from 'class-validator';
import { AnalyticsEventType } from '@prisma/client';

export class TrackEventDto {
  @IsEnum(AnalyticsEventType)
  type!: AnalyticsEventType;

  @IsOptional()
  @IsObject()
  payload?: Record<string, unknown>;
}
