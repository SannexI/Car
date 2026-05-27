import { prisma } from '../../prisma';

import {
  PushDeviceDto,
  RegisterPushDeviceDto,
} from './dto/notification.dto';
import {
  pushDeviceSelect,
  toPushDeviceDto,
} from './mapper/notification.mapper';
import {
  getFcmToken,
  validateRegisterPushDeviceDto,
} from './validator/notification.validators';

type SafePushPayload = {
  userId: string;
  title?: string | null;
  body?: string | null;
  target?: string | null;
  targetId?: string | null;
};

type FirebaseSendResponse = {
  success: boolean;
  error?: {
    code?: string;
    message?: string;
  };
};

type FirebaseBatchResponse = {
  responses: FirebaseSendResponse[];
};

type FirebaseMessagingLike = {
  sendEachForMulticast?: (message: {
    tokens: string[];
    notification: {
      title: string;
      body: string;
    };
    data?: Record<string, string>;
  }) => Promise<FirebaseBatchResponse>;
  sendMulticast?: (message: {
    tokens: string[];
    notification: {
      title: string;
      body: string;
    };
    data?: Record<string, string>;
  }) => Promise<FirebaseBatchResponse>;
};

type FirebaseAdminLike = {
  apps: unknown[];
  initializeApp: (options?: unknown) => unknown;
  credential: {
    cert: (serviceAccount: unknown) => unknown;
    applicationDefault: () => unknown;
  };
  messaging: () => FirebaseMessagingLike;
};

let firebaseChecked = false;
let firebaseMessaging: FirebaseMessagingLike | null = null;

class PushNotificationsService {
  async registerDevice(
    userId: string,
    dto: RegisterPushDeviceDto,
  ): Promise<PushDeviceDto> {
    const validatedDto = validateRegisterPushDeviceDto(dto);
    const now = new Date();

    const device = await prisma.pushDevice.upsert({
      where: {
        fcmToken: validatedDto.fcmToken,
      },
      update: {
        userId,
        platform: validatedDto.platform,
        deviceName: validatedDto.deviceName,
        isActive: true,
        lastUsedAt: now,
      },
      create: {
        userId,
        platform: validatedDto.platform,
        fcmToken: validatedDto.fcmToken,
        deviceName: validatedDto.deviceName,
        isActive: true,
        lastUsedAt: now,
      },
      select: pushDeviceSelect,
    });

    return toPushDeviceDto(device);
  }

  async getUserDevices(userId: string): Promise<PushDeviceDto[]> {
    const devices = await prisma.pushDevice.findMany({
      where: {
        userId,
      },
      select: pushDeviceSelect,
      orderBy: {
        lastUsedAt: 'desc',
      },
    });

    return devices.map(toPushDeviceDto);
  }

  async deactivateDevice(userId: string, fcmToken: string): Promise<void> {
    const normalizedToken = getFcmToken(fcmToken);

    await prisma.pushDevice.updateMany({
      where: {
        userId,
        fcmToken: normalizedToken,
      },
      data: {
        isActive: false,
      },
    });
  }

  async deactivateAllUserDevices(userId: string): Promise<void> {
    await prisma.pushDevice.updateMany({
      where: {
        userId,
      },
      data: {
        isActive: false,
      },
    });
  }

  async sendSafePushToUser(payload: SafePushPayload): Promise<void> {
    const devices = await prisma.pushDevice.findMany({
      where: {
        userId: payload.userId,
        isActive: true,
      },
      select: {
        id: true,
        fcmToken: true,
      },
    });

    if (devices.length === 0) {
      return;
    }

    const title = normalizePushTitle(payload.title);
    const body = normalizePushBody(payload.body);
    const messaging = getFirebaseMessaging();

    if (!messaging) {
      console.log('[push:stub]', {
        userId: payload.userId,
        devices: devices.length,
        title,
        body,
        target: payload.target,
        targetId: payload.targetId,
      });
      return;
    }

    const data = buildPushData(payload);
    const tokenChunks = chunkArray(
      devices.map((device) => device.fcmToken),
      500,
    );

    for (const tokens of tokenChunks) {
      const response = await sendMulticast(messaging, {
        tokens,
        notification: {
          title,
          body,
        },
        data,
      });

      await deactivateInvalidTokens(tokens, response);
    }
  }
}

async function sendMulticast(
  messaging: FirebaseMessagingLike,
  message: {
    tokens: string[];
    notification: {
      title: string;
      body: string;
    };
    data?: Record<string, string>;
  },
): Promise<FirebaseBatchResponse> {
  if (messaging.sendEachForMulticast) {
    return messaging.sendEachForMulticast(message);
  }

  if (messaging.sendMulticast) {
    return messaging.sendMulticast(message);
  }

  throw new Error('Firebase multicast method is not available');
}

async function deactivateInvalidTokens(
  tokens: string[],
  response: FirebaseBatchResponse,
): Promise<void> {
  const invalidTokens = response.responses
    .map((item, index) => ({
      token: tokens[index],
      response: item,
    }))
    .filter((item) => isInvalidTokenError(item.response.error?.code))
    .map((item) => item.token)
    .filter(Boolean);

  if (invalidTokens.length === 0) {
    return;
  }

  await prisma.pushDevice.updateMany({
    where: {
      fcmToken: {
        in: invalidTokens,
      },
    },
    data: {
      isActive: false,
    },
  });
}

function isInvalidTokenError(code: string | undefined): boolean {
  return (
    code === 'messaging/invalid-registration-token' ||
    code === 'messaging/registration-token-not-registered' ||
    code === 'messaging/invalid-argument'
  );
}

function getFirebaseMessaging(): FirebaseMessagingLike | null {
  if (firebaseChecked) {
    return firebaseMessaging;
  }

  firebaseChecked = true;

  try {
    // firebase-admin можно установить позже. Если пакета или env нет — backend работает через stub.
    // eslint-disable-next-line @typescript-eslint/no-var-requires, global-require
    const admin = require('firebase-admin') as FirebaseAdminLike;

    if (admin.apps.length === 0) {
      const serviceAccountJson = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;

      if (serviceAccountJson) {
        admin.initializeApp({
          credential: admin.credential.cert(JSON.parse(serviceAccountJson)),
        });
      } else if (process.env.GOOGLE_APPLICATION_CREDENTIALS) {
        admin.initializeApp({
          credential: admin.credential.applicationDefault(),
        });
      } else {
        console.log('[push:firebase] Firebase env is not configured, using stub');
        return null;
      }
    }

    firebaseMessaging = admin.messaging();
    return firebaseMessaging;
  } catch (error) {
    console.log('[push:firebase] Firebase Admin SDK is not available, using stub');
    return null;
  }
}

function normalizePushTitle(value: string | null | undefined): string {
  const fallback = 'Новое уведомление';
  const normalized = value?.trim() || fallback;

  return normalized.length > 60 ? normalized.slice(0, 60) : normalized;
}

function normalizePushBody(value: string | null | undefined): string {
  const fallback = 'Откройте приложение, чтобы посмотреть подробности';
  const normalized = value?.trim() || fallback;

  return normalized.length > 120 ? normalized.slice(0, 120) : normalized;
}

function buildPushData(payload: SafePushPayload): Record<string, string> {
  return {
    target: payload.target ?? 'notifications',
    targetId: payload.targetId ?? '',
  };
}

function chunkArray<T>(items: T[], chunkSize: number): T[][] {
  const chunks: T[][] = [];

  for (let index = 0; index < items.length; index += chunkSize) {
    chunks.push(items.slice(index, index + chunkSize));
  }

  return chunks;
}

export const pushNotificationsService = new PushNotificationsService();
