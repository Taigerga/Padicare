import { Body, Controller, Post, UseGuards } from '@nestjs/common';
import { JwtAccessGuard } from '../../common/guards/jwt-access.guard.js';
import { CurrentUser } from '../../common/decorators/current-user.decorator.js';
import type { AuthUser } from '../../common/decorators/current-user.decorator.js';
import { ScansService } from '../scans/scans.service.js';
import { SyncScansDto } from './dto/sync-scans.dto.js';

@Controller('sync')
@UseGuards(JwtAccessGuard)
export class SyncController {
  constructor(private readonly scansService: ScansService) {}

  @Post('scans')
  async syncScans(@CurrentUser() user: AuthUser, @Body() dto: SyncScansDto) {
    const results = [] as Array<{ clientScanId: string; id: string; status: string }>;
    for (const item of dto.items) {
      const saved = await this.scansService.create(user.userId, item);
      results.push({ clientScanId: saved.clientScanId, id: saved.id, status: 'synced' });
    }
    return { success: true, data: { synced: results.length, items: results } };
  }
}
