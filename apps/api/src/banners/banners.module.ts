import { Module } from '@nestjs/common';
import { FavoritesModule } from '../favorites/favorites.module';
import { BannersController } from './banners.controller';
import { BannersService } from './banners.service';

@Module({
  imports: [FavoritesModule],
  controllers: [BannersController],
  providers: [BannersService],
  exports: [BannersService],
})
export class BannersModule {}
