import { Body, Controller, Get, Param, Post, UseGuards } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { JwtAccessGuard } from '../../common/guards/jwt-access.guard.js';
import { CurrentUser } from '../../common/decorators/current-user.decorator.js';
import type { AuthUser } from '../../common/decorators/current-user.decorator.js';
import { AiProxyService } from './ai-proxy.service.js';
import { AiInterpretDto } from './dto/ai-interpret.dto.js';
import { ExplainScanDto } from './dto/explain-scan.dto.js';
import { ChatDto } from './dto/chat.dto.js';

@Controller('ai')
export class AiProxyController {
  constructor(private readonly service: AiProxyService) {}

  @Get('status')
  status() {
    return { success: true, data: { enabled: this.service.isEnabled() } };
  }

  @Throttle({ default: { ttl: 60000, limit: 10 } })
  @UseGuards(JwtAccessGuard)
  @Post('interpret')
  async interpret(@Body() dto: AiInterpretDto) {
    const data = await this.service.interpret(dto);
    return { success: true, data };
  }

  @Throttle({ default: { ttl: 60000, limit: 10 } })
  @UseGuards(JwtAccessGuard)
  @Post('explain-scan')
  async explainScan(@Body() dto: ExplainScanDto) {
    const data = await this.service.explainScan(dto);
    return { success: true, data };
  }

  @Throttle({ default: { ttl: 60000, limit: 20 } })
  @UseGuards(JwtAccessGuard)
  @Post('chat')
  async chat(@CurrentUser() user: AuthUser, @Body() dto: ChatDto) {
    const data = await this.service.chatWithHistory(user.userId, dto);
    return { success: true, data };
  }

  @UseGuards(JwtAccessGuard)
  @Get('conversations')
  async conversations(@CurrentUser() user: AuthUser) {
    const data = await this.service.listConversations(user.userId);
    return { success: true, data };
  }

  @UseGuards(JwtAccessGuard)
  @Get('conversations/:id/messages')
  async messages(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    const data = await this.service.getConversationMessages(user.userId, id);
    return { success: true, data };
  }
}
