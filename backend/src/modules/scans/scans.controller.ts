import { Body, Controller, Delete, Get, Param, Post, Query, UseGuards } from '@nestjs/common';
import { JwtAccessGuard } from '../../common/guards/jwt-access.guard.js';
import { CurrentUser } from '../../common/decorators/current-user.decorator.js';
import type { AuthUser } from '../../common/decorators/current-user.decorator.js';
import { ScansService } from './scans.service.js';
import { CreateScanDto } from './dto/create-scan.dto.js';
import { ListScansDto } from './dto/list-scans.dto.js';

@Controller('scans')
@UseGuards(JwtAccessGuard)
export class ScansController {
  constructor(private readonly scansService: ScansService) {}

  @Post()
  async create(@CurrentUser() user: AuthUser, @Body() dto: CreateScanDto) {
    const data = await this.scansService.create(user.userId, dto);
    return { success: true, data };
  }

  @Get()
  async list(@CurrentUser() user: AuthUser, @Query() query: ListScansDto) {
    const result = await this.scansService.list(user.userId, query);
    return { success: true, ...result };
  }

  @Get(':id')
  async findOne(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    const data = await this.scansService.findOne(user.userId, id);
    return { success: true, data };
  }

  @Delete(':id')
  async remove(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    const data = await this.scansService.remove(user.userId, id);
    return { success: true, data };
  }
}
