import { createHash, randomBytes, scryptSync, timingSafeEqual } from 'node:crypto';

export function id(prefix: string): string {
  return `${prefix}_${randomBytes(9).toString('hex')}`;
}

export function nowIso(): string {
  return new Date().toISOString();
}

export function sha256(value: string): string {
  return createHash('sha256').update(value).digest('hex');
}

export function hashPassword(password: string): string {
  const salt = randomBytes(16).toString('hex');
  const hash = scryptSync(password, salt, 64).toString('hex');
  return `${salt}:${hash}`;
}

export function verifyPassword(password: string, stored: string): boolean {
  const [salt, hash] = stored.split(':');
  if (!salt || !hash) return false;
  const candidate = scryptSync(password, salt, 64);
  const expected = Buffer.from(hash, 'hex');
  return candidate.length === expected.length && timingSafeEqual(candidate, expected);
}

export function isEmail(value: unknown): value is string {
  return typeof value === 'string' && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value.trim());
}

export function cleanText(value: unknown, max: number): string {
  return typeof value === 'string' ? value.trim().slice(0, max) : '';
}

/** Canonical form used for deduplication: drops tracking params and fragments. */
export function canonicalUrl(raw: string): string {
  try {
    const url = new URL(raw.trim());
    url.hash = '';
    const drop = [...url.searchParams.keys()].filter((k) =>
      /^(utm_|fbclid|gclid|mc_|ref$|source$)/i.test(k),
    );
    for (const key of drop) url.searchParams.delete(key);
    url.hostname = url.hostname.toLowerCase();
    if (url.pathname.length > 1 && url.pathname.endsWith('/')) {
      url.pathname = url.pathname.slice(0, -1);
    }
    return url.toString();
  } catch {
    return raw.trim();
  }
}

export function normalizeTitle(title: string): string {
  return title
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, ' ')
    .trim();
}

export function articleHash(url: string, title: string): string {
  return sha256(`${canonicalUrl(url)}|${normalizeTitle(title)}`);
}

export function titleHash(title: string): string {
  return sha256(normalizeTitle(title));
}

const PRIVATE_HOST =
  /^(localhost|127\.|10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.|0\.|169\.254\.|\[?::1\]?)/i;

export function isPrivateHost(hostname: string): boolean {
  return PRIVATE_HOST.test(hostname) || hostname.endsWith('.local') || hostname.endsWith('.internal');
}

/** Validates a user-supplied image data URL (avatar / source logo). */
export function validImageDataUrl(value: unknown): string | null {
  if (typeof value !== 'string' || value === '') return null;
  if (value.length > 700_000) return null;
  return /^data:image\/(png|jpeg|webp);base64,[A-Za-z0-9+/=]+$/.test(value) ? value : null;
}

export function escapeHtml(value: string): string {
  return value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}
