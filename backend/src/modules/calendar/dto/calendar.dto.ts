export interface CreateCalendarEventDto {
    vehicleId?: string | null;

    title: string;
    description: string | null;
    type?: string;
    colorHex: string;

    eventDate: string;
}

export interface UpdateCalendarEventDto {
    vehicleId?: string | null;

    title: string;
    description: string | null;
    type?: string;
    colorHex: string | null;

    eventDate: string;

}

export interface CalendarEventDto {
    id: string;
    vehicleId?: string | null, 

    title: string;
    description: string | null;
    type?: string;
    colorHex: string | null;

    eventDate: string;

    createdAt: string;
    updatedAt: string;
}

export interface CalendarMetaDto {
    minMonth: string;
    maxMonth: string;
    userCreatedAt: string;
}

export interface CalendarQueryDto {
    vehicleId?: string;
    type?: string;
    month?: string;
    dateFrom?: Date;
    dateTo?: Date;
}