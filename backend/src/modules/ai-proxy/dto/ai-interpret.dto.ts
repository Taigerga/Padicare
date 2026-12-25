import { IsObject, IsOptional, IsString } from 'class-validator';

export class AiInterpretDto {
  @IsString()
  prompt!: string;

  @IsOptional()
  @IsObject()
  context?: Record<string, unknown>;
}
