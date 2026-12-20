-- EventHive Event Management · queries.sql
-- Database: PostgreSQL
-- Tables used: users, events, bookings

-- Query 1
-- Booking history: every booking with the attendee name, event title, how many tickets booked and price.
-- INNER JOIN across all three tables, oldest booking ID first.
  SELECT
    bookings.id as booking_id,
    name as attendee_name,
    events.id as event_id,
    events.title as event_title,
    tickets_booked,
    total_price,
    status
  FROM
    bookings
    JOIN users ON users.id = bookings.attendee_id
    JOIN events ON events.id = bookings.event_id
  ORDER BY
    bookings.id ASC;

-- Query 2
-- Events with no booking history.
-- NOT EXISTS keeps an event out of the result if even one booking points to it,
-- Whether that booking is still active or already cancelled/completed.
SELECT
  events.id as event_id,
  events.title,
  events.category
FROM
  events
WHERE
  NOT EXISTS (
    SELECT
      1
    FROM
      bookings
    WHERE
      bookings.event_id = events.id
  )
ORDER BY event_id ASC;

-- Query 3
-- Available tech events
-- Tech events starting on or after 1 Feb 2027, 09:00 (UTC+6), that still have a free seat.
-- Earliest event first; ties are broken by event ID (newest ID first).
 SELECT
    id as event_id,
    title,
    available_seats,
    price
  FROM
    events
  WHERE
    category = 'tech'
    AND available_seats > 0
    AND date >= '2027-02-01 09:00:00+06'
  ORDER BY
    date ASC,
    id DESC;

