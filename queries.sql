-- EventHive — Database Design · queries.sql
-- Database: PostgreSQL
-- Tables used: users, events, bookings

-- Query 1
-- Booking history: every booking with the attendee's name and the event's title.
-- INNER JOIN across all three tables, including cancelled bookings, ordered by booking ID from lowest to highest.

SELECT
    b.id AS booking_id,
    u.name AS attendee_name,
    b.event_id AS event_id,
    e.title AS event_title,
    b.tickets_booked AS tickets_booked,
    b.total_price AS total_price,
    b.status AS status
FROM
    bookings AS b
    INNER JOIN users AS u ON u.id = b.attendee_id
    INNER JOIN events AS e ON e.id = b.event_id
ORDER BY b.id ASC;

-- Query 2
-- Events that have never received a booking (no row at all in bookings).
-- NOT EXISTS excludes an event if even one booking points to it,
-- whether that booking is confirmed or cancelled.

SELECT e.id AS event_id, e.title AS title, e.category AS category
FROM events AS e
WHERE
    NOT EXISTS (
        SELECT 1
        FROM bookings AS b
        WHERE
            b.event_id = e.id
    )
ORDER BY e.id ASC;

-- Query 3
-- Tech events starting on or after 1 February 2027 at 09:00 in Dhaka
-- that still have at least one available seat.
-- WHERE and AND filter by category, seat availability, and the fixed cutoff.
-- Events are ordered by start time first, then by event ID.

SELECT
    e.id AS event_id,
    e.title AS title,
    e.available_seats AS available_seats,
    e.price AS price
FROM events AS e
WHERE
    e.category = 'tech'
    AND e.date >= '2027-02-01 09:00:00+06'
    AND e.available_seats > 0
ORDER BY e.date ASC, e.id ASC;

-- Query 4
-- Events with more than two confirmed bookings, showing ticket sales
-- and revenue earned from confirmed bookings.
-- WHERE removes cancelled bookings BEFORE grouping,
-- HAVING then keeps only events with more than two confirmed bookings.
-- GROUP BY event ID keeps events with the same title separate.
-- COUNT and SUM calculate confirmed bookings, tickets sold, and revenue.
-- Highest revenue first; ties are broken by event ID in ascending order.

SELECT
    e.id AS event_id,
    e.title AS title,
    COUNT(b.id) AS confirmed_bookings,
    SUM(b.tickets_booked) AS tickets_sold,
    SUM(b.total_price) AS revenue
FROM events AS e
    INNER JOIN bookings AS b ON b.event_id = e.id
WHERE
    b.status = 'confirmed'
GROUP BY
    e.id,
    e.title
HAVING
    COUNT(b.id) > 2
ORDER BY revenue DESC, e.id ASC;