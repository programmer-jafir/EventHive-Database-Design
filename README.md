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

1. **Primary keys :** [What is a primary key? What properties must it have, and why do they matter when identifying a row?]()
2. **Foreign keys :** [What is a foreign key? How does it help maintain valid relationships between tables?]()
3. **Filtering :** [How do `WHERE` and `HAVING` differ? Explain what each clause filters and when it applies in a grouped query.]()
4. **Joins :**[ How do `INNER JOIN` and `LEFT JOIN` differ? Explain what each returns when a row in the left table has no match in the right table.]()


---

## Conclusion

EventHive demonstrates how an event booking system can be modelled using three related tables and queried using joins, existence checks, filters and aggregate functions. The four PostgreSQL queries provide booking history, identify events without booking history, find available upcoming tech events, and calculate ticket sales and revenue from confirmed bookings.