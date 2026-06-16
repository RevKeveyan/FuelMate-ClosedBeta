import { Module } from '@nestjs/common';
import { AchievementsModule } from '../achievements/achievements.module';
import { FuelJournalController } from './fuel-journal.controller';
import { FuelJournalService } from './fuel-journal.service';

@Module({
  imports: [AchievementsModule],
  controllers: [FuelJournalController],
  providers: [FuelJournalService],
  exports: [FuelJournalService],
})
export class FuelJournalModule {}
