import { Prisma } from "@prisma/client";

import { CalendarEventDto } from "../dto/calendar.dto";

export const calendarEventSelect = Prisma.validator<Prisma.CalendarEventSelect>()({
    id: true,
    vehicleId: true,

    title: true,
    description: true,
    type: true,
    colorHex: true,

    eventDate: true,

    createdAt: true,
    updatedAt: true,
});

export type CalendarEventPayload = Prisma.CalendarEventGetPayload<{
    select: typeof calendarEventSelect;  
}>;

export function toCalendarEventDto(
    event: CalendarEventPayload, 
) : CalendarEventDto {
    return {
        id: event.id,
        vehicleId: event.vehicleId,

        title: event.title,
        description: event.description,
        type: event.type,
        colorHex: event.colorHex,
    
        eventDate: event.eventDate.toISOString(),
    
        createdAt: event.createdAt.toISOString(),
        updatedAt: event.createdAt.toISOString(), //стандартизация вида

    };
}