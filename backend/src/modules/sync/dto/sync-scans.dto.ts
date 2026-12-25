import { Type } from 'class-transformer';
import { ArrayMaxSize, IsArray, ValidateNested } from 'class-validator';
import { CreateScanDto } from '../../scans/dto/create-scan.dto.js';

export class SyncScansDto {
  @IsArray()
  @ArrayMaxSize(200)
  @ValidateNested({ each: true })
  @Type(() => CreateScanDto)
  items!: CreateScanDto[];
}
