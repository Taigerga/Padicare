import {
  BadGatewayException,
  BadRequestException,
  Injectable,
  Logger,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';
import { PrismaService } from '../../infrastructure/prisma/prisma.service.js';

type ChatRole = 'system' | 'user' | 'assistant';

interface ChatInput {
  message: string;
  conversationId?: string;
  scanContext?: {
    top1Label?: string;
    confidence?: number;
    status?: string;
    top3?: Array<{ label: string; confidence: number }>;
    modelVersion?: string;
  };
  consent?: boolean;
}

@Injectable()
export class AiProxyService {
  private readonly logger = new Logger(AiProxyService.name);

  constructor(private readonly prisma: PrismaService) {}

  isEnabled() {
    return (process.env.AI_PROXY_ENABLED ?? 'false').toLowerCase() === 'true';
  }

  private getConfig() {
    const baseUrl = process.env.NINE_ROUTER_BASE_URL;
    const apiKey = process.env.NINE_ROUTER_API_KEY;
    if (!baseUrl || !apiKey) {
      throw new ServiceUnavailableException(
        'Konfigurasi 9Router belum lengkap (NINE_ROUTER_BASE_URL / NINE_ROUTER_API_KEY).',
      );
    }
    return {
      baseUrl: baseUrl.replace(/\/$/, ''),
      apiKey,
      model: process.env.NINE_ROUTER_MODEL ?? 'gpt-4o-mini',
    };
  }

  private async chat(
    messages: Array<{ role: 'system' | 'user' | 'assistant'; content: string }>,
  ) {
    if (!this.isEnabled()) {
      throw new ServiceUnavailableException(
        'Fitur AI online belum aktif. Set AI_PROXY_ENABLED=true dan konfigurasi 9Router.',
      );
    }
    const { baseUrl, apiKey, model } = this.getConfig();
    const controller = new AbortController();
    const timeout = setTimeout(
      () => controller.abort(),
      Number(process.env.AI_REQUEST_TIMEOUT ?? 30000),
    );
    try {
      const res = await fetch(`${baseUrl}/v1/chat/completions`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${apiKey}`,
        },
        body: JSON.stringify({ model, messages, temperature: 0.2 }),
        signal: controller.signal,
      });
      if (!res.ok) {
        const text = await res.text();
        throw new BadGatewayException(
          `9Router error: ${res.status} ${text.slice(0, 300)}`,
        );
      }
      const data: any = await res.json();
      const content = data?.choices?.[0]?.message?.content ?? '';
      return { provider: '9router', model, content, raw: data };
    } catch (e: any) {
      if (e?.name === 'AbortError')
        throw new BadGatewayException('Permintaan AI timeout.');
      if (
        e instanceof BadGatewayException ||
        e instanceof ServiceUnavailableException
      )
        throw e;
      throw new BadGatewayException(
        `Gagal menghubungi 9Router: ${e?.message ?? e}`,
      );
    } finally {
      clearTimeout(timeout);
    }
  }

  async interpret(input: { prompt: string; context?: Record<string, unknown> }) {
    return this.chat([
      {
        role: 'system',
        content:
          'Anda asisten pertanian padi. Jawab singkat, aman, praktis, dan sarankan verifikasi ke penyuluh bila perlu. Jangan mengarang diagnosis pasti.',
      },
      { role: 'user', content: input.prompt },
    ]);
  }

  async explainScan(input: {
    top1Label: string;
    confidence: number;
    status: string;
    top3?: Array<{ label: string; confidence: number }>;
    modelVersion?: string;
    notes?: string;
    consent?: boolean;
  }) {
    if (!input.consent) {
      throw new BadRequestException(
        'Persetujuan AI diperlukan sebelum mengirim data scan ke layanan AI online.',
      );
    }
    const top3 = (input.top3 ?? [])
      .map((x, i) => `${i + 1}. ${x.label} (${(x.confidence * 100).toFixed(1)}%)`)
      .join('\n');
    const prompt = [
      `Hasil model PadiCare (bukan diagnosis pasti):`,
      `- Label utama: ${input.top1Label}`,
      `- Confidence: ${(input.confidence * 100).toFixed(2)}%`,
      `- Status: ${input.status}`,
      input.modelVersion ? `- Versi model: ${input.modelVersion}` : '',
      top3 ? `- Top-3:\n${top3}` : '',
      input.notes ? `- Catatan: ${input.notes}` : '',
      '',
      'Tolong jelaskan dalam Bahasa Indonesia:',
      '1) arti hasil ini secara sederhana',
      '2) kemungkinan gejala/ciri yang perlu dicek di lapangan',
      '3) tindakan awal yang aman',
      '4) kapan perlu konsultasi penyuluh/ahli',
      '5) disclaimer singkat bahwa ini bantuan awal berbasis model',
    ]
      .filter(Boolean)
      .join('\n');

    this.logger.log(`AI explain-scan requested label=${input.top1Label} status=${input.status}`);
    const result = await this.chat([
      {
        role: 'system',
        content:
          'Anda asisten pertanian padi. Gunakan bahasa Indonesia yang jelas dan aman. Jangan mengubah label hasil model. Jangan memberikan instruksi pestisida berbahaya secara spesifik; sarankan mengikuti anjuran dinas pertanian/penyuluh setempat. Selalu sertakan disclaimer bahwa ini bukan diagnosis pasti.',
      },
      { role: 'user', content: prompt },
    ]);
    return {
      ...result,
      input: {
        top1Label: input.top1Label,
        confidence: input.confidence,
        status: input.status,
        top3: input.top3 ?? [],
        modelVersion: input.modelVersion ?? null,
      },
    };
  }

  private buildChatSystemPrompt(scanContext?: ChatInput['scanContext']) {
    const lines = [
      'Anda adalah asisten pertanian padi PadiCare.',
      'Jawab dalam Bahasa Indonesia yang jelas, aman, dan praktis.',
      'Fokus pada pertanian padi, hama/penyakit daun padi, gejala, pencegahan, dan tindakan awal yang aman.',
      'Jangan mengarang diagnosis pasti. Jangan memberikan dosis pestisida berbahaya atau instruksi berbahaya.',
      'Jika pertanyaan di luar konteks pertanian padi, arahkan kembali dengan sopan.',
      'Sarankan verifikasi ke penyuluh/dinas pertanian setempat untuk keputusan penting.',
    ];
    if (scanContext?.top1Label) {
      lines.push('');
      lines.push('Konteks hasil scan (bukan diagnosis pasti, jangan diubah):');
      lines.push(`- Label utama: ${scanContext.top1Label}`);
      if (typeof scanContext.confidence === 'number') {
        lines.push(`- Confidence: ${(scanContext.confidence * 100).toFixed(2)}%`);
      }
      if (scanContext.status) lines.push(`- Status: ${scanContext.status}`);
      if (scanContext.modelVersion) lines.push(`- Versi model: ${scanContext.modelVersion}`);
      if (scanContext.top3?.length) {
        lines.push('- Top-3:');
        for (const [i, t] of scanContext.top3.entries()) {
          lines.push(`  ${i + 1}. ${t.label} (${(t.confidence * 100).toFixed(1)}%)`);
        }
      }
    }
    return lines.join('\n');
  }

  async chatWithHistory(userId: string, input: ChatInput) {
    const message = (input.message ?? '').trim();
    if (!message) throw new BadRequestException('Pesan tidak boleh kosong.');
    if (message.length > 2000) {
      throw new BadRequestException('Pesan terlalu panjang (maks 2000 karakter).');
    }
    if (!input.consent) {
      throw new BadRequestException(
        'Persetujuan AI diperlukan sebelum mengirim pesan/konteks ke layanan AI online.',
      );
    }

    let conversation = input.conversationId
      ? await this.prisma.aiConversation.findFirst({
          where: { id: input.conversationId, userId },
        })
      : null;
    if (input.conversationId && !conversation) {
      throw new NotFoundException('Percakapan tidak ditemukan.');
    }
    if (!conversation) {
      conversation = await this.prisma.aiConversation.create({
        data: {
          userId,
          title: message.slice(0, 60),
        },
      });
    }

    await this.prisma.aiMessage.create({
      data: {
        conversationId: conversation.id,
        role: 'user',
        content: message,
        metaJson: input.scanContext ? JSON.stringify({ scanContext: input.scanContext }) : null,
      },
    });

    const history = await this.prisma.aiMessage.findMany({
      where: { conversationId: conversation.id },
      orderBy: { createdAt: 'asc' },
      take: 20,
    });
    const messages: Array<{ role: ChatRole; content: string }> = [
      { role: 'system', content: this.buildChatSystemPrompt(input.scanContext) },
      ...history
        .filter((m) => m.role === 'user' || m.role === 'assistant')
        .map((m) => ({ role: m.role as 'user' | 'assistant', content: m.content })),
    ];

    this.logger.log(`AI chat requested user=${userId} conversation=${conversation.id} msgLen=${message.length}`);
    const result = await this.chat(messages);

    const assistant = await this.prisma.aiMessage.create({
      data: {
        conversationId: conversation.id,
        role: 'assistant',
        content: result.content || '(Tidak ada jawaban)',
        metaJson: JSON.stringify({ provider: result.provider, model: result.model }),
      },
    });

    await this.prisma.aiConversation.update({
      where: { id: conversation.id },
      data: { updatedAt: new Date() },
    });

    return {
      conversationId: conversation.id,
      message: {
        id: assistant.id,
        role: assistant.role,
        content: assistant.content,
        createdAt: assistant.createdAt,
      },
      provider: result.provider,
      model: result.model,
    };
  }

  async listConversations(userId: string) {
    const items = await this.prisma.aiConversation.findMany({
      where: { userId },
      orderBy: { updatedAt: 'desc' },
      take: 30,
      include: { messages: { orderBy: { createdAt: 'desc' }, take: 1 } },
    });
    return items.map((c) => ({
      id: c.id,
      title: c.title,
      updatedAt: c.updatedAt,
      lastMessage: c.messages[0]?.content?.slice(0, 120) ?? null,
    }));
  }

  async getConversationMessages(userId: string, conversationId: string) {
    const conv = await this.prisma.aiConversation.findFirst({
      where: { id: conversationId, userId },
    });
    if (!conv) throw new NotFoundException('Percakapan tidak ditemukan.');
    const messages = await this.prisma.aiMessage.findMany({
      where: { conversationId },
      orderBy: { createdAt: 'asc' },
      take: 200,
    });
    return {
      conversation: { id: conv.id, title: conv.title, updatedAt: conv.updatedAt },
      messages: messages.map((m) => ({
        id: m.id,
        role: m.role,
        content: m.content,
        createdAt: m.createdAt,
      })),
    };
  }
}
