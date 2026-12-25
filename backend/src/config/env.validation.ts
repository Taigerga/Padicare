export interface AppEnv {
  NODE_ENV: string;
  PORT: number;
  DATABASE_URL: string;
  JWT_ACCESS_SECRET: string;
  JWT_REFRESH_SECRET: string;
  JWT_ACCESS_TTL: string;
  JWT_REFRESH_TTL: string;
  STORAGE_DRIVER: string;
  STORAGE_LOCAL_PATH: string;
  AI_PROXY_ENABLED: boolean;
  NINE_ROUTER_BASE_URL: string;
  NINE_ROUTER_API_KEY: string;
  CORS_ORIGIN: string;
}

function optional(name: string, fallback = ''): string {
  const value = process.env[name];
  if (value === undefined || value.trim() === '') return fallback;
  return value.trim();
}

function toBool(value: string): boolean {
  return ['1', 'true', 'yes', 'on'].includes(value.toLowerCase());
}

function toInt(value: string, name: string): number {
  const n = Number(value);
  if (!Number.isInteger(n) || n <= 0) {
    throw new Error(`Invalid integer env: ${name}`);
  }
  return n;
}

export function validateEnv(): AppEnv {
  return {
    NODE_ENV: optional('NODE_ENV', 'development'),
    PORT: toInt(optional('PORT', '3000'), 'PORT'),
    DATABASE_URL: optional('DATABASE_URL', 'mysql://root:@localhost:3306/padicare'),
    JWT_ACCESS_SECRET: optional('JWT_ACCESS_SECRET', 'dev-access-secret-change-me'),
    JWT_REFRESH_SECRET: optional('JWT_REFRESH_SECRET', 'dev-refresh-secret-change-me'),
    JWT_ACCESS_TTL: optional('JWT_ACCESS_TTL', '15m'),
    JWT_REFRESH_TTL: optional('JWT_REFRESH_TTL', '7d'),
    STORAGE_DRIVER: optional('STORAGE_DRIVER', 'local'),
    STORAGE_LOCAL_PATH: optional('STORAGE_LOCAL_PATH', './uploads'),
    AI_PROXY_ENABLED: toBool(optional('AI_PROXY_ENABLED', 'false')),
    NINE_ROUTER_BASE_URL: optional('NINE_ROUTER_BASE_URL', ''),
    NINE_ROUTER_API_KEY: optional('NINE_ROUTER_API_KEY', ''),
    CORS_ORIGIN: optional('CORS_ORIGIN', 'http://localhost:3000'),
  };
}


