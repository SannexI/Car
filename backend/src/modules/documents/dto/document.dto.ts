import { DocumentType } from '@prisma/client';

export interface CreateDocumentDto {
  vehicleId?: string | null;

  type: DocumentType;
  title: string;

  series?: string | null;
  number?: string | null;
  issuedBy?: string | null;
  issuedAt?: string | null;

  description?: string | null;
  expiresAt?: string | null;
  fileUrl?: string | null;
}

export interface UpdateDocumentDto {
  vehicleId?: string | null;

  type?: DocumentType;
  title?: string;

  series?: string | null;
  number?: string | null;
  issuedBy?: string | null;
  issuedAt?: string | null;

  description?: string | null;
  expiresAt?: string | null;
  fileUrl?: string | null;
}

export interface DocumentDto {
  id: string;
  vehicleId: string | null;

  type: DocumentType;
  title: string;

  series: string | null;
  number: string | null;
  issuedBy: string | null;
  issuedAt: string | null;

  description: string | null;
  expiresAt: string | null;
  fileUrl: string | null;

  createdAt: string;
  updatedAt: string;
}

export interface DeleteDocumentResponseDto {
  success: boolean;
}

export interface DocumentQueryDto {
  vehicleId?: string;
  type?: DocumentType;
  expiresFrom?: Date;
  expiresTo?: Date;
}