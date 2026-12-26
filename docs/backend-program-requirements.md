# Conference program and calendar: what the mobile app needs from the backend

- **Date:** 26 December 2026
- **Matches:** the guest calendar in the Mini-SRS (calendar, added staff and welcome message, v1.0)
- **Backend read:** `origin/dev` at `4cb28e3`, which adds the calendar
- **Status:** the app reads the new calendar. It was tested against sample answers only: the test server (port 8081) does not have `/api/calendar/me` yet.

## Done in the calendar batch, thank you

| Request | How the app uses it |
|---|---|
| Private appointments | Read from `GET /api/calendar/me`, instead of the `isPrivate` field we had suggested |
| Appointments outside the conference days | Same |
| The guest's seat | Read from the event's `details` in the calendar. `programEventId` on `/api/seating/me` is no longer needed |
| Operational status for the guest | Read from `context.operationalStatus` |
| No reminders for cancelled or unpublished events | Nothing to do in the app |

Flights, the hotel, cars and the program still come from their own endpoints, which carry more detail than the calendar.

## Summary

| # | Task | Priority |
|---|---|---|
| 1 | [Deploy the calendar to the test server and enter data](#1-test-server-and-data) | Now: we cannot test without it |
| 2 | [Fix the reminder time and missing notifications](#2-reminders-and-notifications) | Before launch |
| 3 | [Stop sending every participant's name to every guest](#3-privacy) | Before launch |
| 4 | [Return several calendar days in one call](#4-several-days-in-one-call) | Improvement |
| 5 | [Venue location, English texts, new event types](#5-optional-fields) | Later |

## 1. Test server and data

1. Deploy the build with the calendar to port 8081, with the migration `AddCalendarGeneralAppointments`.
2. Conference days, venues and events, with `isPublished = true`.
3. Guest participations, with the role and the paper title. A guest's calendar shows **every published event**, and marks the ones they have a participation in. Only a participation sends a reminder.
4. A published seating map linked to the opening event, with a seat for each guest.
5. A test guest account that has a participation, a seat, an operational status and one general appointment.

## 2. Reminders and notifications

2.1 to 2.3 are in `ConferenceProgramService`.

### 2.1 Reminders keep the old time

`SaveEventAsync` changes `StartsAt` but not `RemindAt` on the participations. An event moved from 9:00 to 14:00 still sends its reminder at 8:00.

**Fix:** move `RemindAt` by the same amount. If the new reminder time is still ahead, clear `ReminderSentAt`.

### 2.2 Some changes notify nobody

Only a new start, end or venue sends a notification today. Please also notify the guests concerned when:

- an event is deleted or unpublished
- a guest is added to an event
- a guest is removed from an event
- `DepartureAt` changes

Send `entityName = "ProgramEvent"` and `entityId = <event id>` in both the inbox entry and the push data. The app opens that event, or tells the guest it is no longer available.

### 2.3 Drafts notify guests

Moving an event that is not published yet sends a notification to its guests.

**Fix:** send nothing while `IsPublished` is `false`.

### 2.4 General appointments notify nobody

A guest is not told when staff add, change or delete an appointment of theirs, and there is no reminder before it. Please send a notification for each, and a reminder as for participations.

Send `entityName = "CalendarAppointment"` and `entityId = <appointment id>`. Tell us if you choose other names: the app does not open appointments from a notification yet, and we will add it once these are sent.

## 3. Privacy

`GET /api/program/events`, `GET /api/program/events/{id}`, `GET /api/program/visits` and `GET /api/workshops` return the `guestName` and `guestId` of every participant to any signed-in guest. The app hides people who only attend, but the data still reaches the phone.

**Fix:** for guest roles, return only `Chair`, `Speaker` and `Researcher`, plus the guest's own participation. Staff keep the full list.

## 4. Several days in one call

`GET /api/calendar/me` answers one day at a time. The app shows a whole month, so it calls once for each day in `participationDays`, up to 32 calls for each refresh.

**Suggestion:** accept `from` and `to`, and return the events of all those days. The current `date` parameter can stay as it is.

## 5. Optional fields

Make every new field nullable, so the current app keeps working.

| Where | Fields | Why |
|---|---|---|
| `Venue`, and returned on the event | `address`, `latitude`, `longitude` | A map button on the event |
| `ProgramEvent` | `titleEn`, `descriptionEn` | The English app shows Arabic text today |
| `Venue` | `nameEn` | Same |
| `ConferenceDay` | `titleEn` | Same |
| Event types | `Meal`, `Break`, `Honoring` | The Mini-SRS puts meals on the guest's calendar. Until the type exists, the app shows the type's Arabic name as sent |

## 6. Fields the app reads

Please do not rename or remove these.

| Endpoint | Fields |
|---|---|
| `GET /api/calendar/me` | `selectedDate`, `participationDays`, `context.operationalStatus` (`statusCode`, `statusName`, `statusNameEn`), `events[]` (`category`, `sourceRecordId`, `title`, `description`, `start`, `end`, `location`, `details.programEventId`, `details.seatRow`, `details.seatNumber`) |
| `GET /api/program/events` | `id`, `title`, `startsAt`, `endsAt`, `departureAt`, `isPublished`, `dayTitle`, `eventTypeCode`, `eventTypeName`, `venueName`, `chairName`, `description`, `participations[]` (`id`, `role`, `guestName`, `paperTitle`) |
| `GET /api/program/me/participations` | `id`, `programEventId`, `role`, `paperTitle` |

- `startsAt`, `endsAt` and `departureAt` must stay in **UTC**; the app converts them to Cairo time. The calendar's `start` and `end` must keep their offset.
- The app places an event on the Cairo day it **starts**, not on `dayDate`, so keep the two the same.
- An event with no `id` or `startsAt` is not shown.

## 7. Checklist

- [ ] `GET /api/calendar/me` answers on the test server.
- [ ] A general appointment shows for its own guests only.
- [ ] The test guest sees their participation with the right role, their seat inside the opening event, and their status.
- [ ] Moving an event moves its reminder, and the guest gets one notification.
- [ ] Deleting or unpublishing an event notifies its guests.
- [ ] Adding or removing a guest notifies that guest.
- [ ] Adding, changing or deleting a general appointment notifies its guests.
- [ ] Editing a draft notifies nobody.
- [ ] A guest's token never receives the name of another guest who only attends.
