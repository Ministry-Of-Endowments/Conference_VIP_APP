# Conference program: what the mobile app needs from the backend

- **Date:** 25 December 2026
- **Matches:** the guest calendar in the Mini-SRS (calendar, added staff and welcome message, v1.0)
- **Backend read:** `origin/dev` at `d717586`
- **Status:** the app is connected to the program endpoints. They are deployed on the test server (port 8081), but the app has not been run against them with a guest account yet.

## Endpoints: new or changed?

**No new endpoint is required for the program, the guest's schedule or Home.** One is optional: adding many guests at once (5.4). The guest's operational status (section 7) needs either a new endpoint or a field on an existing one. These existing endpoints change:

| Endpoint | What changes | Section |
|---|---|---|
| `GET /api/program/events` | Guests no longer receive people who only attend, nor private appointments that are not theirs. Later: venue location and English texts | 3, 5, 6 |
| `GET /api/program/events/{id}` | Same | 3, 5, 6 |
| `GET /api/program/visits`, `GET /api/workshops` | Same as `GET /api/program/events` | 3, 5, 6 |
| `POST /api/program/events` | Accepts `isPrivate` | 5 |
| `GET /api/seating/me` | New fields `programEventId` and `venueId` | 4 |
| `PUT /api/program/events/{id}` | Accepts `isPrivate`. Moves the reminder, and notifies on unpublishing and `DepartureAt` | 2.1, 2.3, 2.4, 5 |
| `DELETE /api/program/events/{id}` | Same request and response. Notifies the guests | 2.3 |
| `POST /api/program/events/{id}/participations` | Same request and response. Notifies the guest | 2.3 |
| `DELETE /api/program/participations/{id}` | Same request and response. Notifies the guest | 2.3 |
| `POST` and `PUT /api/venues` | Later: accept the new optional fields | 6 |
| `POST` and `PUT /api/program/days`, `POST` and `PUT /api/program/events` | Later: accept the English texts | 6 |

`GET /api/program/me/participations` does not change.

## Summary

| # | Task | Priority |
|---|---|---|
| 1 | [Enter the program data and a test guest](#1-data-to-enter) | Now: the app shows nothing without it |
| 2 | [Fix the reminders and missing notifications](#2-bugs-in-conferenceprogramservice) | Before launch |
| 3 | [Stop sending every participant's name to every guest](#3-privacy) | Before launch |
| 4 | [Add `programEventId` to the guest's seat](#4-seat) | Before launch, to show the seat |
| 5 | [Private appointments for one guest](#5-private-appointments) | Before launch |
| 6 | [Venue location, English texts, new event types](#6-optional-fields) | Later |
| 7 | [Operational status for the guest](#7-operational-status) | Needed by the Mini-SRS; the app does not show it yet |

## 1. Data to enter

1. Conference days, venues and events, with `isPublished = true`.
2. Guest participations, with the role and the paper title. A guest's calendar shows **every published event**, and marks the ones they have a participation in. An event everyone attends does not need a participation for each guest, but only a participation sends a reminder.
3. A seating map linked to its `programEventId`, published, with a seat for each guest.
4. A test guest account that has a participation and a seat.

## 2. Bugs in `ConferenceProgramService`

### 2.1 Reminders keep the old time

`SaveEventAsync` changes `StartsAt` but not `RemindAt` on the participations. An event moved from 9:00 to 14:00 still sends its reminder at 8:00.

**Fix:** move `RemindAt` by the same amount. If the new reminder time is still ahead, clear `ReminderSentAt`.

### 2.2 Reminders go out for cancelled events

`SendDueRemindersAsync` does not check the event's `IsDeleted` or `IsPublished`.

**Fix:** skip those events.

### 2.3 Some changes notify nobody

Only a new start, end or venue sends a notification today. Please also notify the guests concerned when:

- an event is deleted or unpublished
- a guest is added to an event
- a guest is removed from an event
- `DepartureAt` changes

Send `entityName = "ProgramEvent"` and `entityId = <event id>` in both the inbox entry and the push data. The app opens that event, or tells the guest it is no longer available.

### 2.4 Drafts notify guests

Moving an event that is not published yet sends a notification to its guests.

**Fix:** send nothing while `IsPublished` is `false`.

## 3. Privacy

`GET /api/program/events`, `GET /api/program/events/{id}`, `GET /api/program/visits` and `GET /api/workshops` return the `guestName` and `guestId` of every participant to any signed-in guest. The app hides people who only attend, but the data still reaches the phone.

**Fix:** for guest roles, return only `Chair`, `Speaker` and `Researcher`, plus the guest's own participation. Staff keep the full list.

## 4. Seat

`GET /api/seating/me` does not say which event a seat is for. Add `programEventId` and `venueId` to `MySeatDto`; `SeatingMap` already has both.

```json
{
  "seatingMapId": 4,
  "mapName": "الافتتاح",
  "programEventId": 12,
  "venueId": 1,
  "venueName": "القاعة الرئيسية",
  "rowLabel": "3",
  "seatNumber": "12"
}
```

The app already reads these fields and shows the row and seat inside the event's details. Until `programEventId` arrives it shows no seat.

## 5. Private appointments

Staff need to put an appointment on one guest's schedule, or on a few guests', without the other guests seeing it: a meeting with an official, a press interview, a private dinner.

That is not possible today: every published event is sent to all guests.

### 5.1 Private events

Add `isPrivate` (boolean, default `false`) to `ProgramEvent`, `SaveProgramEventDto` and `ProgramEventDto`.

When it is `true`:

- Only guests with a participation in the event receive it, from all four endpoints that list or return events. For any other guest, `GET /api/program/events/{id}` answers 404.
- `Administrator`, `SuperAdmin` and `OperationsRoom` see it as usual. `Coordinator` should not, unless you decide otherwise.
- Reminders and notifications work as for any other event.

Staff then use the same steps as for the program: create the event, then add the guest.

```json
POST /api/program/events
{
  "conferenceDayId": null,
  "programEventTypeId": 9,
  "venueId": 1,
  "title": "لقاء مع رئيس اللجنة المنظمة",
  "startsAt": "2027-01-25T18:00:00",
  "endsAt": "2027-01-25T18:30:00",
  "isPublished": true,
  "isPrivate": true
}
```

### 5.2 Days outside the conference

`ConferenceDayId` is required today, so an appointment on 25 January would need a conference day of its own. Please allow `null` for private events.

### 5.3 New event type

Add the type `Meeting` («لقاء»). The id 9 above is only an example.

### 5.4 Adding many guests at once (optional)

`POST /api/program/events/{id}/participations` takes one guest at a time. For events that everyone attends, such as the opening, a bulk endpoint would help the dashboard:

```json
POST /api/program/events/{id}/participations/bulk
{ "guestIds": [101, 102, 103], "role": "Participant" }
```

Guests who are already in the event should be skipped, not fail the whole request.

## 6. Optional fields

Make every new field nullable, so the current app keeps working.

| Where | Fields | Why |
|---|---|---|
| `Venue`, and returned on the event | `address`, `latitude`, `longitude` | A map button on the event |
| `ProgramEvent` | `titleEn`, `descriptionEn` | The English app shows Arabic text today |
| `Venue` | `nameEn` | Same |
| `ConferenceDay` | `titleEn` | Same |
| Event types | `Meal`, `Break`, `Honoring` | The Mini-SRS puts meals on the guest's calendar. Until the type exists, the app shows the type's Arabic name as sent |

## 7. Operational status

The Mini-SRS shows the guest's operational status (for example "arrived at the airport") as information beside their calendar, not as an appointment. The endpoints that return it today are for staff only. Please let the signed-in guest read their own, for example:

```json
GET /api/guest-travel/me
{
  "operationalStatusCode": "ArrivedAtAirport",
  "operationalStatusName": "وصل المطار",
  "operationalStatusAt": "2027-01-25T03:20:00Z"
}
```

The names above are a suggestion. Tell us the final ones and we will add it to the app.

## 8. Fields the app reads

Please do not rename or remove these.

| Endpoint | Fields |
|---|---|
| `GET /api/program/events` | `id`, `title`, `startsAt`, `endsAt`, `departureAt`, `isPublished`, `isPrivate` (new), `dayTitle`, `eventTypeCode`, `eventTypeName`, `venueName`, `chairName`, `description`, `participations[]` (`id`, `role`, `guestName`, `paperTitle`) |
| `GET /api/program/me/participations` | `id`, `programEventId`, `role`, `paperTitle` |
| `GET /api/seating/me` | `programEventId` (new), `rowLabel`, `seatNumber` |

- `startsAt`, `endsAt` and `departureAt` must stay in **UTC**; the app converts them to Cairo time.
- The app places an event on the Cairo day it **starts**, not on `dayDate`, so keep the two the same.
- An event with no `id` or `startsAt` is not shown.

## 9. Checklist

- [ ] The test guest sees their participation, with the right role.
- [ ] Moving an event moves its reminder, and the guest gets one notification.
- [ ] Deleting or unpublishing an event notifies its guests, and no reminder follows.
- [ ] Adding or removing a guest notifies that guest.
- [ ] Editing a draft notifies nobody.
- [ ] A guest's token never receives the name of another guest who only attends.
- [ ] `GET /api/seating/me` returns `programEventId`.
- [ ] A private event reaches only its own guests; another guest gets 404 for it.
- [ ] A private event can be created on a day outside the conference.
