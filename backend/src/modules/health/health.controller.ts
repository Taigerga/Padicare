import { Controller, Get } from '@nestjs/common';
import { PrismaService } from '../../infrastructure/prisma/prisma.service.js';

@Controller('health')
export class HealthController {
  constructor(private readonly prisma: PrismaService) {}

  @Get()
  async check() {
    // DB check is lightweight; if DB not ready, endpoint still returns service info.
    let db = 'unknown';
    try {
      await this.prisma.$queryRawUnsafe('SELECT 1');
      db = 'up';
    } catch {
      db = 'down';
    }
    return {
      success: true,
      data: {
        service: 'padicare-backend',
        status: 'ok',
        db,
        timestamp: new Date().toISOString(),
      },
    };
  }
}
