import { Type } from 'class-transformer';
import { IsInt, IsOptional, IsString, Max, Min } from 'class-validator';

export class CreateReviewDto {
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(5)
  quality!: number;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(5)
  service!: number;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(5)
  speed!: number;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(5)
  cleanliness!: number;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(5)
  price!: number;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(5)
  overall!: number;

  @IsOptional()
  @IsString()
  text?: string;
}

export class ReportReviewDto {
  @IsString()
  reason!: string;
}
