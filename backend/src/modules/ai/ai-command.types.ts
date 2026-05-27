import {
  DiagnosticSeverity,
  DiagnosticStatus,
  DocumentType,
  ExpenseCategory,
} from '@prisma/client';

export type AiCommandType =
  | 'CREATE_EXPENSE'
  | 'CREATE_CALENDAR_EVENT'
  | 'CREATE_DOCUMENT'
  | 'CREATE_DIAGNOSTIC_RECORD';

export interface CreateExpenseAiCommandPayload {
  title: string;
  category: ExpenseCategory;
  amount: number;

  currency?: string;
  fuelType?: string;
  liters?: number;
  distanceKm?: number;
  odometer?: number;
  note?: string;

  parseError?: string;
}

export interface CreateCalendarEventAiCommandPayload {
  title: string;
  eventDate: string;
  description: string | null;
  type: string;
  colorHex: string;

  parseError?: string;
}

export interface CreateDocumentAiCommandPayload {
  type: DocumentType;
  title: string;
  expiresAt: string | null;
  description?: string | null;

  parseError?: string;
}

export interface CreateDiagnosticRecordAiCommandPayload {
  title: string;
  description: string;
  recommendation?: string | null;
  errorCode?: string | null;
  mileage?: number;
  severity: DiagnosticSeverity;
  status: DiagnosticStatus;
  date?: string | null;

  parseError?: string;
}

export interface CreateExpenseAiCommand {
  type: 'CREATE_EXPENSE';
  payload: CreateExpenseAiCommandPayload;
}

export interface CreateCalendarEventAiCommand {
  type: 'CREATE_CALENDAR_EVENT';
  payload: CreateCalendarEventAiCommandPayload;
}

export interface CreateDocumentAiCommand {
  type: 'CREATE_DOCUMENT';
  payload: CreateDocumentAiCommandPayload;
}

export interface CreateDiagnosticRecordAiCommand {
  type: 'CREATE_DIAGNOSTIC_RECORD';
  payload: CreateDiagnosticRecordAiCommandPayload;
}

export type AiCommand =
  | CreateExpenseAiCommand
  | CreateCalendarEventAiCommand
  | CreateDocumentAiCommand
  | CreateDiagnosticRecordAiCommand;

export interface AiRuleEngineResult {
  answer: string;
  command?: AiCommand;
}