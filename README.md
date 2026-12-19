# EventHive — Database Design


<br>

## Project Overview
EventHive is a PostgreSQL database project for a small event management .  
It stores events, bookings,user and organizer can create events, a user can book a event or many events. A organizer can see how many event are booked. A user can see how may events he booked.

The project shows relational design (primary keys, foreign keys, constraints) together with the four core SQL query types: joins, existence checks, filtering and grouping.

---

## Design Considerations
## Design Considerations

- The database has three tables: users, events and bookings.
- One organizer can organize many events, and each event belongs to one organizer.
- One user can make many bookings, and one event can receive many bookings.
- A user can book the same event more than once, and one booking can reserve multiple tickets.
- Roles and booking statuses use CHECK constraints instead of ENUM types, so the allowed values are easy to change later.
- Both attendees and organizers can book tickets, but organizers cannot book their own events.
- An event starts with all seats available, and available seats always stay between zero and the total capacity.
- A booking starts as confirmed and can later be cancelled. Cancelling a booking restores its reserved seats but keeps the record in the booking history.
- Cancelled bookings are excluded from ticket sales and revenue reports.
- A booking keeps its total price as it was at the time of booking. Later changes to an event's ticket price do not affect existing bookings.
- Ticket prices can be zero but cannot be negative, and monetary amounts are stored with two decimal places.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps that fill in automatically, and `updated_at` refreshes whenever a row changes.
- All required fields are defined as NOT NULL, with appropriate defaults, unique constraints and CHECK constraints to enforce the business rules.
- SQL keywords are written in UPPERCASE and every table has a short alias to keep the queries readable.


---
<br>

## Database Tables
### Users Table
Stores the people who use EventHive.

Attributes:
- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (attendee or organizer, default attendee)
- created_at, updated_at

---

### Events Table
Stores the events organized through EventHive.

Attributes:
- id (Primary Key, auto-generated)
- title (required, not unique because different events can share a title)
- description (required)
- category (required)
- date (date and time, required)
- location (required)
- total_seats (greater than 0)
- available_seats (starts equal to total_seats, between 0 and total_seats)
- price (0 or more, two decimal places)
- organizer_id (Foreign Key referencing Users, required)
- created_at, updated_at

---

### Bookings Table
Stores every ticket booking. It links users and events.

Attributes:
- id (Primary Key, auto-generated)
- event_id (Foreign Key referencing Events, required)
- attendee_id (Foreign Key referencing Users, required)
- tickets_booked (at least 1, required)
- total_price (0 or more, fixed at booking time, two decimal places)
- status (confirmed or cancelled, default confirmed)
- created_at, updated_at

---


## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User → Events | 1:N | N:1 | An organizer can run zero or more events. Each event belongs to one organizer. |
| User → Bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event → Bookings | 1:N | N:1 | An event can receive zero or more bookings. Each booking is for one event. |
| Users ↔ Events | M:N | M:N | A user can book many events, and an event can have many attendees. The bookings table sits in the middle and holds extra data such as tickets, status and total price. |


---

## ERD
[EventHive — Database Design ERD](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=modern&target=blank&highlight=0000ff&edit=_blank&layers=1&nav=1&title=EventHive.drawio&dark=auto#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)

---

## queries.sql Explanation

All four queries are written in the queries.sql file, in order, and each one is labelled with a comment.

---

### Query 1: INNER JOIN

**Requirement:**  
Show every booking with the attendee's name, event title, ticket quantity, original booking total, and booking status.

**Explanation:**  
The bookings table is joined to users through attendee_id and to events through event_id, both with INNER JOIN.  
The users table provides the attendee's name, while the events table provides the event title.  
Every booking has a valid attendee and event because of the foreign keys, so no booking is lost.  
Confirmed and cancelled bookings both appear, and ORDER BY booking ID ensures the required ascending order.

---

### Query 2: NOT EXISTS

**Requirement:**  
Find events that have never received a booking.

**Explanation:**  
For each event, the inner SELECT looks for any row in bookings that points to it.  
NOT EXISTS keeps the event only when that search finds nothing.  
An event whose bookings are all cancelled still has booking history, so it is not listed.  
The result is sorted by event ID in ascending order.

---

### Query 3: WHERE

**Requirement:**  
Find available tech events starting on or after 1 February 2027 at 09:00 in Dhaka.

**Explanation:**  
Three conditions are joined with AND: the category is tech, available_seats is above zero, and the event date is on or after the fixed cutoff of 2027-02-01 09:00:00+06.  
The fixed timestamp ensures the query produces consistent results regardless of when it is executed.  
Events with no available seats or an earlier start time are filtered out.  
The result is sorted by event date, then by event ID, both in ascending order.

---

### Query 4: GROUP BY and HAVING

**Requirement:**  
Find events with more than two confirmed bookings and show their booking count, tickets sold, and revenue earned.

**Explanation:**  
WHERE removes cancelled bookings before the grouping happens, because WHERE filters rows.  
GROUP BY event ID and title creates one group per event, keeping different events with the same title separate.  
COUNT calculates the number of confirmed bookings, while SUM calculates the total tickets sold and revenue earned.  
HAVING then removes events with two or fewer confirmed bookings, because HAVING filters groups after COUNT and SUM are calculated.  
The revenue is calculated from the stored total_price of each booking, preserving the original booking price even if the event's ticket price changes later.  
The result is sorted by revenue (highest first), then by event ID (smallest first).

---

## Key Features

- Clean three-table design with proper primary keys, foreign keys and constraints.
- Booking price snapshot stored at booking time.
- Support for multiple bookings by the same user for the same event.
- Cancelled bookings retained in booking history but excluded from ticket sales and revenue.
- Use of INNER JOIN, NOT EXISTS, WHERE, AND, ORDER BY, GROUP BY, HAVING, COUNT and SUM.
- Queries tested in PostgreSQL against the provided sample data and expected results.

---

## Viva Video

1. **Primary keys :** [What is a primary key? What properties must it have, and why do they matter when identifying a row?](https://youtu.be/aIBGggjNb5k)
2. **Foreign keys :** [What is a foreign key? How does it help maintain valid relationships between tables?](https://youtu.be/kX_N0tvMdDU)
3. **Filtering :** [How do `WHERE` and `HAVING` differ? Explain what each clause filters and when it applies in a grouped query.](https://youtu.be/ZkPWy5Mzdso)
4. **Joins :**[ How do `INNER JOIN` and `LEFT JOIN` differ? Explain what each returns when a row in the left table has no match in the right table.](https://youtu.be/T9oNyepW5XQ)


---

## Conclusion

EventHive demonstrates how an event booking system can be modelled using three related tables and queried using joins, existence checks, filters and aggregate functions. The four PostgreSQL queries provide booking history, identify events without booking history, find available upcoming tech events, and calculate ticket sales and revenue from confirmed bookings.