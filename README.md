# EventHive Event Management System

## Project Overview
An EventHive organizer wants to know which events have never received a booking and how much each popular event has earned. One booking can cover several tickets, and a cancellation releases seats. Your reports need to account for both rules.

Create a fresh PostgreSQL database using the requirements below. No backend or deployment is required.

By the end of this assignment, you should be able to model relationships in an entity relationship diagram (ERD), write four SQL reports, and explain how your design affects the results.

---

## Design Considerations

- The database has three tables: users, events and bookings.
- One user can book the same event more than once, and one event can be booked by many users.
- Roles and booking statuses use CHECK constraints instead of ENUM types, so the allowed values are easy to change later.
- A booking keeps its total price as it was on the day of booking. A later change to an event's ticket price does not change old bookings.
- The number of available seats of an event always stays between zero and the total number of seats.
- Passwords are stored as hashes by the application, never as plain text.
- Every table has `created_at` and `updated_at` timestamps. `created_at` fills in automatically, and `updated_at` is refreshed by a trigger on every update.
- Deleting an event also deletes its bookings (`ON DELETE CASCADE`), while a user who has events or bookings cannot be deleted.
- SQL keywords are written in UPPERCASE and every table has a short alias to keep the queries readable.

---

## Database Tables

### Users Table

Stores the people who use the platform.

Attributes:

- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (attendee or organizer, default attendee)
- created_at, updated_at

---

### Events Table

Stores the events that can be booked.

Attributes:

- id (Primary Key, auto-generated)
- title (required, not unique because two events can share a title)
- description (required)
- category (required, for example tech, music, sports)
- date (required, event start date and time)
- location (required)
- total_seats (required, cannot be negative)
- available_seats (required, between 0 and total_seats)
- price (required, ticket price, cannot be negative)
- organizer_id (Foreign Key to users.id, required)
- created_at, updated_at

---

### Bookings Table

Stores which user booked which event.

Attributes:

- id (Primary Key, auto-generated)
- event_id (Foreign Key to events.id, required, deleted together with the event)
- attendee_id (Foreign Key to users.id, required)
- tickets_booked (required, must be greater than zero)
- total_price (required, price paid at the time of booking, cannot be negative)
- status (confirmed or cancelled, default confirmed)
- created_at, updated_at

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| users → events | 1:N | N:1 | A user (organizer) can create zero or more events. Each event belongs to one organizer. |
| users → bookings | 1:N | N:1 | A user (attendee) can make zero or more bookings. Each booking belongs to one attendee. |
| events → bookings | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |

---

## ERD
[EventHive Event Management ERD](https://dbdiagram.io/d/EventHive-6b25e6c4a0e1079a3a9908d3)

---

## queries.sql Explanation

All four queries are written in the queries.sql file, in order, and each one is labelled with a comment.

---

### Query 1: INNER JOIN
Requirement:  
Show every booking with the attendee's name and the event's title, oldest booking first.

Explanation:  
The bookings table is joined to users through attendee_id and to events through event_id, both with INNER JOIN.  
Every booking has a valid attendee and a valid event because of the foreign keys, so no booking is lost.  
Confirmed and cancelled bookings both appear, and ORDER BY booking ID gives the required order.

---

### Query 2: NOT EXISTS
Requirement:  
Find events that have never been booked.

Explanation:  
For each event, the inner SELECT looks for any row in bookings that points to it.  
NOT EXISTS keeps the event only when that search finds nothing.  
An event whose only booking was already cancelled still has history, so it is not listed.

---

### Query 3: WHERE
Requirement:  
List tech events starting on or after 1 February 2027, 09:00 (UTC+6), that still have a free seat.

Explanation:  
Three conditions are joined with AND: the category is tech, the event date is on or after 1 February 2027, 09:00 (that exact time is included), and available_seats is above zero.  
A sold-out event is filtered out.  
The result is sorted by event date (earliest first), then by event ID (newest first).

---

### Query 4: GROUP BY and HAVING
Requirement:  
Find events with more than two confirmed bookings and show how many confirmed bookings each has, the tickets sold and the revenue earned from them.

Explanation:  
WHERE removes cancelled bookings before the grouping happens, because WHERE filters rows.  
GROUP BY event ID makes one group per event, which keeps two events with the same title separate.  
HAVING then removes groups with two or fewer confirmed bookings, because HAVING filters groups after COUNT and SUM are calculated.  
The result is sorted by revenue (highest first), then by event ID.

---

## Key Features
- Clean three-table design with proper keys and constraints
- Fee snapshot stored at borrowing time
- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM
- Queries tested in PostgreSQL against a small sample dataset (5 users, 7 events, 15 bookings)

---

## Viva Video
[Primary Key](https://drive.google.com/file/d/1FWRNxSgjEeelEi00aFCSpFFbgpWvu6Yv/view?usp=sharing) </br>
[Foreign Key](https://drive.google.com/file/d/173ljxQjJjN_pNc-jkGnpvDILsJ-DZ0my/view?usp=sharing) </br>
[Where vs Having](https://drive.google.com/file/d/1TVab3epM1_SRaWhMtPNeTYFHKAvmt0Qm/view?usp=sharing) </br>
[Joins](https://drive.google.com/file/d/1qsqW9EKhQaVFAmPorypqbwzmdrvxSQ8e/view?usp=sharing)

---

## Conclusion
EventHive shows how a simple event management system can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.
