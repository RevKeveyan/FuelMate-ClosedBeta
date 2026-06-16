import { IsBoolean, IsOptional, IsString } from 'class-validator';

export class FcmTokenDto {
  @IsString()
  fcmToken!: string;

  @IsOptional()
  @IsString()
  platform?: string;
}

export class NotificationSettingsDto {
  @IsOptional() @IsBoolean() priceChanged?: boolean;
  @IsOptional() @IsBoolean() cheapAlternative?: boolean;
  @IsOptional() @IsBoolean() favoritePriceDrop?: boolean;
  @IsOptional() @IsBoolean() priceStale?: boolean;
  @IsOptional() @IsBoolean() reviewPopular?: boolean;
  @IsOptional() @IsBoolean() priceConfirmed?: boolean;
  @IsOptional() @IsBoolean() priceRejected?: boolean;
  @IsOptional() @IsBoolean() achievement?: boolean;
  @IsOptional() @IsBoolean() nearbyDeal?: boolean;
  @IsOptional() @IsBoolean() fuelJournalReminder?: boolean;
  @IsOptional() @IsBoolean() consumptionAlert?: boolean;
  @IsOptional() @IsBoolean() savingsOpportunity?: boolean;
}

export class TestNotificationDto {
  @IsString()
  userId!: string;

  @IsString()
  title!: string;

  @IsString()
  body!: string;
}
