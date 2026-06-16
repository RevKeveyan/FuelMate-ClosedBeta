import { Body, Controller, Get, Param, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RoleName } from '@prisma/client';
import { Public } from '../common/decorators/roles.decorator';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser, AuthUserPayload } from '../common/decorators/current-user.decorator';
import { ReviewsService } from './reviews.service';
import { CreateReviewDto, ReportReviewDto } from './dto/review.dto';

@ApiTags('reviews')
@Controller()
export class ReviewsController {
  constructor(private readonly reviewsService: ReviewsService) {}

  @Public()
  @Get('stations/:id/reviews')
  findByStation(@Param('id') stationId: string) {
    return this.reviewsService.findByStation(stationId);
  }

  @ApiBearerAuth()
  @Roles(RoleName.USER, RoleName.MODERATOR, RoleName.ADMIN)
  @Post('stations/:id/reviews')
  create(
    @Param('id') stationId: string,
    @CurrentUser() user: AuthUserPayload,
    @Body() dto: CreateReviewDto,
  ) {
    return this.reviewsService.create(stationId, user.sub, dto);
  }

  @ApiBearerAuth()
  @Roles(RoleName.USER, RoleName.MODERATOR, RoleName.ADMIN)
  @Post('reviews/:id/report')
  report(
    @Param('id') reviewId: string,
    @CurrentUser() user: AuthUserPayload,
    @Body() dto: ReportReviewDto,
  ) {
    return this.reviewsService.report(reviewId, user.sub, dto);
  }
}
