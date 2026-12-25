import { Type } from 'class-transformer';
import { IsBoolean, IsDateString, IsIn, IsInt, IsNumber, IsOptional, IsString, Min } from 'class-validator';

export class CreateScanDto {
  @IsString()
  clientScanId!: string;

  @IsOptional()
  @IsString()
  imagePath?: string;

  @IsIn(['camera', 'gallery', 'camera_live'])
  source!: 'camera' | 'gallery' | 'camera_live';

  @IsInt()
  @Min(0)
  top1Index!: number;

  @IsString()
  top1Id!: string;

  @IsString()
  top1NameId!: string;

  @IsString()
  top1NameEn!: string;

  @IsNumber()
  confidence!: number;

  @IsNumber()
  energy!: number;

  @IsString()
  status!: string;

  @IsString()
  top3Json!: string;

  @IsString()
  modelVersion!: string;

  @IsString()
  backend!: string;

  @IsNumber()
  inferenceMs!: number;

  @IsNumber()
  preprocessMs!: number;

  @IsNumber()
  totalMs!: number;

  @Type(() => Number)
  @IsInt()
  sourceWidth!: number;

  @Type(() => Number)
  @IsInt()
  sourceHeight!: number;

  @IsOptional()
  @IsBoolean()
  consentUpload?: boolean;

  @IsDateString()
  scannedAt!: string;
}
