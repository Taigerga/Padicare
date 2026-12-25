import { BadRequestException } from '@nestjs/common';
import { describe, expect, it, vi, beforeEach, afterEach } from 'vitest';
import { AiProxyService } from './ai-proxy.service.js';

function makePrisma() {
  const conversation = { id: 'conv-1', userId: 'u1', title: 'Halo', updatedAt: new Date() };
  return {
    aiConversation: {
      findFirst: vi.fn().mockResolvedValue(null),
      create: vi.fn().mockResolvedValue(conversation),
      findMany: vi.fn().mockResolvedValue([]),
      update: vi.fn().mockResolvedValue(conversation),
    },
    aiMessage: {
      create: vi.fn().mockImplementation(({ data }: any) => ({
        id: 'msg-1',
        role: data.role,
        content: data.content,
        createdAt: new Date('2026-12-25T00:00:00Z'),
      })),
      findMany: vi.fn().mockResolvedValue([{ role: 'user', content: 'Halo' }]),
    },
  } as any;
}

describe('AiProxyService', () => {
  const originalEnv = { ...process.env };

  beforeEach(() => {
    process.env.AI_PROXY_ENABLED = 'false';
    process.env.NINE_ROUTER_BASE_URL = 'http://localhost:20128';
    process.env.NINE_ROUTER_API_KEY = 'test-key';
    process.env.NINE_ROUTER_MODEL = 'kerja1';
  });

  afterEach(() => {
    process.env = { ...originalEnv };
    vi.restoreAllMocks();
  });

  it('status disabled returns false', () => {
    const svc = new AiProxyService(makePrisma());
    expect(svc.isEnabled()).toBe(false);
  });

  it('explainScan requires consent', async () => {
    const svc = new AiProxyService(makePrisma());
    await expect(
      svc.explainScan({
        top1Label: 'Sehat',
        confidence: 0.9,
        status: 'DITERIMA',
        consent: false,
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
  });

  it('chat requires consent', async () => {
    const svc = new AiProxyService(makePrisma());
    await expect(
      svc.chatWithHistory('u1', { message: 'Halo', consent: false }),
    ).rejects.toBeInstanceOf(BadRequestException);
  });

  it('chat rejects empty message', async () => {
    const svc = new AiProxyService(makePrisma());
    await expect(
      svc.chatWithHistory('u1', { message: '   ', consent: true }),
    ).rejects.toBeInstanceOf(BadRequestException);
  });

  it('chat calls 9Router and persists messages when enabled', async () => {
    process.env.AI_PROXY_ENABLED = 'true';
    const prisma = makePrisma();
    const fetchMock = vi.fn().mockResolvedValue({
      ok: true,
      json: async () => ({
        choices: [{ message: { content: 'Jawaban AI' } }],
      }),
      text: async () => '',
    });
    vi.stubGlobal('fetch', fetchMock as any);

    const svc = new AiProxyService(prisma);
    const res = await svc.chatWithHistory('u1', {
      message: 'Apa itu blas?',
      consent: true,
    });

    expect(res.conversationId).toBe('conv-1');
    expect(res.message.content).toBe('Jawaban AI');
    expect(prisma.aiMessage.create).toHaveBeenCalledTimes(2);
    expect(fetchMock).toHaveBeenCalledTimes(1);
    const body = JSON.parse((fetchMock.mock.calls[0] as any)[1].body);
    expect(body.model).toBe('kerja1');
    expect(body.messages[0].role).toBe('system');
  });
});
