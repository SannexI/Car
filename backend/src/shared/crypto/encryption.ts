import crypto from 'crypto';

import { AppError } from '../errors/app-error';

const TEXT_PREFIX = 'enc:v1:';
const FILE_MAGIC = Buffer.from('DOCENC:v1:');

function getEncryptionKey(): Buffer {
  const rawKey = process.env.ENCRYPTION_KEY;

  if (!rawKey || rawKey.trim().length === 0) {
    throw new AppError(500, 'ENCRYPTION_KEY is not configured');
  }

  const normalizedKey = rawKey.trim();

  if (/^[a-f0-9]{64}$/i.test(normalizedKey)) {
    return Buffer.from(normalizedKey, 'hex');
  }

  return crypto.createHash('sha256').update(normalizedKey).digest();
}

export function encryptText(value: string): string {
  if (value.startsWith(TEXT_PREFIX)) {
    return value;
  }

  const key = getEncryptionKey();
  const iv = crypto.randomBytes(12);

  const cipher = crypto.createCipheriv('aes-256-gcm', key, iv);

  const encrypted = Buffer.concat([
    cipher.update(value, 'utf8'),
    cipher.final(),
  ]);

  const authTag = cipher.getAuthTag();

  return [
    TEXT_PREFIX.slice(0, -1),
    iv.toString('base64'),
    authTag.toString('base64'),
    encrypted.toString('base64'),
  ].join(':');
}

export function decryptText(value: string): string {
  if (!value.startsWith(TEXT_PREFIX)) {
    return value;
  }

  const parts = value.split(':');

  if (parts.length !== 5) {
    throw new AppError(500, 'Invalid encrypted text format');
  }

  const iv = Buffer.from(parts[2], 'base64');
  const authTag = Buffer.from(parts[3], 'base64');
  const encrypted = Buffer.from(parts[4], 'base64');

  const key = getEncryptionKey();

  const decipher = crypto.createDecipheriv('aes-256-gcm', key, iv);
  decipher.setAuthTag(authTag);

  const decrypted = Buffer.concat([
    decipher.update(encrypted),
    decipher.final(),
  ]);

  return decrypted.toString('utf8');
}

export function encryptNullableText(
  value: string | null | undefined,
): string | null {
  if (value === undefined || value === null) {
    return null;
  }

  const trimmed = value.trim();

  if (trimmed.length === 0) {
    return null;
  }

  return encryptText(trimmed);
}

export function decryptNullableText(
  value: string | null | undefined,
): string | null {
  if (value === undefined || value === null) {
    return null;
  }

  return decryptText(value);
}

export function encryptBuffer(buffer: Buffer): Buffer {
  const key = getEncryptionKey();
  const iv = crypto.randomBytes(12);

  const cipher = crypto.createCipheriv('aes-256-gcm', key, iv);

  const encrypted = Buffer.concat([
    cipher.update(buffer),
    cipher.final(),
  ]);

  const authTag = cipher.getAuthTag();

  return Buffer.concat([
    FILE_MAGIC,
    iv,
    authTag,
    encrypted,
  ]);
}

export function decryptBuffer(buffer: Buffer): Buffer {
  if (!isEncryptedBuffer(buffer)) {
    return buffer;
  }

  const offsetAfterMagic = FILE_MAGIC.length;
  const iv = buffer.subarray(offsetAfterMagic, offsetAfterMagic + 12);
  const authTag = buffer.subarray(offsetAfterMagic + 12, offsetAfterMagic + 28);
  const encrypted = buffer.subarray(offsetAfterMagic + 28);

  const key = getEncryptionKey();

  const decipher = crypto.createDecipheriv('aes-256-gcm', key, iv);
  decipher.setAuthTag(authTag);

  return Buffer.concat([
    decipher.update(encrypted),
    decipher.final(),
  ]);
}

export function isEncryptedBuffer(buffer: Buffer): boolean {
  if (buffer.length < FILE_MAGIC.length + 12 + 16) {
    return false;
  }

  return buffer.subarray(0, FILE_MAGIC.length).equals(FILE_MAGIC);
}