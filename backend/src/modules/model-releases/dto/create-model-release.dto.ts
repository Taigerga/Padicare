import { IsBoolean, IsInt, IsOptional, IsString, Min } from 'class-validator';

export class CreateModelReleaseDto {
  @IsString()
  version!: string;

  @IsString()
  ptePath!: string;

  @IsString()
  sha256!: string;

  @IsInt()
  @Min(1)
  sizeBytes!: number;

  @IsString()
  backend!: string;

  @IsString()
  inputShapeJson!: string;

  @IsOptional()
  @IsString()
  metadataJson?: string;

  @IsOptional()
  @IsBoolean()
  isActive?: boolean;

  @IsOptional()
  @IsString()
  releaseNotes?: string;

  @IsOptional()
  @IsString()
  minAppVersion?: string;
}
