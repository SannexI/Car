import {
    DiagnosticSeverity,
    DiagnosticStatus,
} from '@prisma/client';
  
export interface CreateDiagnosticRecordDto {
    vehicleId?: string | null;
  
    title: string;
    description: string;
    recommendation?: string | null;
    errorCode?: string | null;
  
    mileage: number;
    severity: DiagnosticSeverity;
    status?: DiagnosticStatus;
    date?: string | null;
}
  
export interface UpdateDiagnosticRecordDto {
    vehicleId?: string | null;
  
    title?: string;
    description?: string;
    recommendation?: string | null;
    errorCode?: string | null;
  
    mileage?: number;
    severity?: DiagnosticSeverity;
    status?: DiagnosticStatus;
    date?: string | null;
}
  
export interface DiagnosticAttachmentDto {
    id: string;
    title: string;
    fileName: string;
    fileUrl: string;
    mimeType: string | null;
    sizeBytes: number | null;
    createdAt: string;
}
  
export interface DiagnosticRecordDto {
    id: string;
    vehicleId: string | null;
  
    title: string;
    description: string;
    recommendation: string | null;
    errorCode: string | null;
  
    mileage: number;
    severity: DiagnosticSeverity;
    status: DiagnosticStatus;
    date: string;
  
    attachments: DiagnosticAttachmentDto[];
  
    createdAt: string;
    updatedAt: string;
}
  
export interface DeleteDiagnosticRecordResponseDto {
    success: boolean;
}
  
export interface DeleteDiagnosticAttachmentResponseDto {
    success: boolean;
}
  
export interface DiagnosticQueryDto {
    vehicleId?: string;
    severity?: DiagnosticSeverity;
    status?: DiagnosticStatus;
    dateFrom?: Date;
    dateTo?: Date;
}