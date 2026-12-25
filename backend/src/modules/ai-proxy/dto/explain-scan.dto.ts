import {
  IsArray,
  IsBoolean,
  IsNumber,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
} from 'class-validator';

class TopPredictionDto {
  @IsString()
  label!: string;

  @IsNumber()
  @Min(0)
  @Max(1.000001)
  confidence!: number;
}

export class ExplainScanDto {
  @IsString()
  top1Label!: string;

  @IsNumber()
  @Min(0)
  @Max(1.000001)
  confidence!: number;

  @IsString()
  status!: string;

  @IsOptional()
  @IsArray()
  top3?: TopPredictionDto[];

  @IsOptional()
  @IsString()
  modelVersion?: string;

  @IsOptional()
  @IsString()
  @MaxLength(500)
  notes?: string;

  @IsOptional()
  @IsBoolean()
  consent?: boolean;
}
