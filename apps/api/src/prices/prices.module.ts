import { Module } from '@nestjs/common';
import { AchievementsModule } from '../achievements/achievements.module';
import { PricesController } from './prices.controller';
import { PricesService } from './prices.service';
import { PriceTrustService, PricesRepository } from './price-trust.service';

@Module({
  imports: [AchievementsModule],
  controllers: [PricesController],
  providers: [PricesService, PriceTrustService, PricesRepository],
  exports: [PricesService, PriceTrustService],
})
export class PricesModule {}
