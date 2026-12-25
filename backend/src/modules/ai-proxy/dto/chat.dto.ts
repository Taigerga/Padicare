import { Type } from 'class-transformer';
import {
  IsArray,
  IsBoolean,
  IsNumber,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
  ValidateNested,
} from 'class-validator';

class TopPredictionDto {
  @IsString()
  @MaxLength(120)
  label!: string;

  @IsNumber()
  @Min(0)
  @Max(1.000001)
  confidence!: number;
}

export class ScanContextDto {
  @IsOptional()
  @IsString()
  @MaxLength(120)
  top1Label?: string;

  @IsOptional()
  @IsNumber()
  @Min(0)
  @Max(1.000001)
  confidence?: number;

  @IsOptional()
  @IsString()
  @MaxLength(60)
  status?: string;

  @IsOptional()
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => TopPredictionDto)
  top3?: TopPredictionDto[];

  @IsOptional()
  @IsString()
  @MaxLength(80)
  modelVersion?: string;
}

export class ChatDto {
  @IsString()
  @MaxLength(2000)
  message!: string;

  @IsOptional()
  @IsString()
  @MaxLength(100)
  conversationId?: string;

  @IsOptional()
  @ValidateNested()
  @Type(() => ScanContextDto)
  scanContext?: ScanContextDto;

  @IsOptional()
  @IsBoolean()
  consent?: boolean;
}
