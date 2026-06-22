import { Module } from '@nestjs/common';
import { NotificationsController } from './notifications.controller';
import { NotificationsService } from './notifications.service';
import { NotificationsQueueService } from './notifications-queue.service';
import { NotificationsDeliveryService } from './notifications-delivery.service';

@Module({
  controllers: [NotificationsController],
  providers: [
    NotificationsService,
    NotificationsQueueService,
    NotificationsDeliveryService,
  ],
  exports: [NotificationsService, NotificationsQueueService],
})
export class NotificationsModule {}
