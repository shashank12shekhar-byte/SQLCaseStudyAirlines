
--1. Find the busiest Airport by number of Flights take off
SELECT a.name, COUNT(*) AS TotalFlights
FROM Flights f
JOIN Airports a ON f.origin = a.airportid
GROUP BY a.name
ORDER BY TotalFlights DESC
LIMIT 1;

--2. Total no of tickets sold per Airline
SELECT a.name, COUNT(t.ticketid) AS No_of_tickets_sold
FROM tickets t
JOIN flights f ON t.flightid= f.flightid
JOIN airlines a ON f.airlineid = a.airlineid
GROUP BY a.name;

--3. List all flights operated by 'Indigo' with airport names(origin and deprture)
SELECT f.flightid, ap.name AS OriginAirport, ap1.name AS DestinationAirport, a.name AS FlightName
FROM flights f
JOIN airlines a ON a.airlineid = f.airlineid
JOIN airports ap ON ap.airportid = f.origin 
JOIN airports ap1 ON ap1.airportid = f.destination
WHERE a.name = 'IndiGo';

--4. For each airline Rank top airports by number of flights departing from there

SELECT
    a.name AS AirlineName,
    ap.name AS AirportName,
    COUNT(f.flightid) AS TotalDepartures,
    DENSE_RANK() OVER (
        PARTITION BY a.name
        ORDER BY COUNT(f.flightid) DESC
    ) AS AirportRank
FROM flights f
JOIN airports ap ON ap.airportid = f.origin
JOIN airlines a ON a.airlineid = f.airlineid
GROUP BY a.name, ap.name;

--5. For each flight, show time taken in hours and categorize it as short(<2hrs), Medium(2-5h), Long(>5h)

SELECT
    f.flightid,
    a.name AS AirlineName,
    ROUND(EXTRACT(EPOCH FROM (f.arrivaltime - f.departuretime)) / 3600, 2) AS HoursTaken,
    CASE
        WHEN EXTRACT(EPOCH FROM (f.arrivaltime - f.departuretime)) / 3600 < 2 THEN 'Short'
        WHEN EXTRACT(EPOCH FROM (f.arrivaltime - f.departuretime)) / 3600 <= 5 THEN 'Medium'
        ELSE 'Long'
    END AS TimeCategory
FROM flights f
JOIN airlines a ON f.airlineid = a.airlineid;

--6. Show each passenger's first and last flight dates and number of flights

WITH CTE_FlightNo AS(
	SELECT 
		passengerid, 
		MIN(f.departuretime) AS FirstFlight, 
		MAX(f.departuretime) AS LastFlight,
		COUNT(*) AS TotalFlights
	FROM tickets t
	JOIn flights f
	ON t.flightid = f.flightid
	GROUP BY passengerid
)
SELECT p.name, fn.FirstFlight, fn.LastFlight, fn.TotalFlights
FROM CTE_FlightNo fn
JOIN passengers p ON fn.passengerid = p.passengerid;

--7. Find flights with highest price tickets for each route

SELECT 
    f.origin,
    f.destination,
    MAX(t.price) AS max_price
FROM tickets t
JOIN flights f ON f.flightid = t.flightid
GROUP BY f.origin, f.destination;

--8. Find the highest spending passenger in each frequent flyer status group

WITH RankedSpending AS (
    SELECT
        p.name,
        p.frequentflyerstatus,
        SUM(t.price) AS total_spent,
        RANK() OVER (
            PARTITION BY p.frequentflyerstatus 
            ORDER BY SUM(t.price) DESC
        ) AS rnk
    FROM passengers p
    JOIN tickets t ON p.passengerid = t.passengerid
    GROUP BY p.passengerid, p.name, p.frequentflyerstatus
)
SELECT name, frequentflyerstatus, total_spent
FROM RankedSpending
WHERE rnk = 1;


--9.Find the total revenue and number of tickets sold for each airline and rank airlines based on total revenue.

SELECT 
    a.name AS airline_name,
    COUNT(t.ticketid) AS tickets_sold,
    ROUND(SUM(t.price)) AS total_revenue,
    RANK() OVER (ORDER BY SUM(t.price) DESC) AS revenue_rank
FROM tickets t
JOIN flights f ON t.flightid = f.flightid
JOIN airlines a ON f.airlineid = a.airlineid
GROUP BY a.name;

-- 10. Average ticket price per airline (highest first)
SELECT 
    a.name AS airline_name,
    ROUND(AVG(t.price), 2) AS avg_ticket_price
FROM tickets t
JOIN flights f ON t.flightid = f.flightid
JOIN airlines a ON f.airlineid = a.airlineid
GROUP BY a.name
ORDER BY avg_ticket_price DESC;
