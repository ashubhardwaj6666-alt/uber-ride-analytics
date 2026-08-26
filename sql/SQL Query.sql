#Completion & cancellation rate by vehicle type
SELECT * FROM
(SELECT `Vehicle Type`,
    ROUND(100 * SUM(`Booking Status` = 'Success') / COUNT(*), 2) AS `Completion rate(%)`,
    ROUND(100 * SUM(`Booking Status` = 'Cancelled by Customer') / COUNT(*), 2) AS `Cancelled by customer(%)`,
    ROUND(100 * SUM(`Booking Status` = 'Cancelled by Driver') / COUNT(*), 2) AS `Cancelled by driver(%)`,
    ROUND(100 * SUM(`Booking Status` = 'No Driver Found') / COUNT(*), 2) AS `No driver found(%)`,
    ROUND(100 * SUM(`Booking Status` = 'Incomplete') / COUNT(*), 2) AS `Incomplete(%)`
FROM rides
GROUP BY `Vehicle Type`) AS a
ORDER BY `Completion rate(%)` ASC;


#Top cancellation-prone pickup locations
select * from
(select `Pickup Location`,round(sum(`booking status`!='success')/count(*)*100,2) as `non-completion rate(%)` from rides
group by `Pickup Location`) as a
order by `non-completion rate(%)` desc; 


#VTAT comparison: cancelled vs. completed rides
SELECT `Booking Status`, ROUND(AVG(`Avg VTAT`), 2) AS avg_wait_minutes
FROM rides
GROUP BY `Booking Status`;


#Bookings and cancellations by hour of day
SELECT
HOUR(`Time`) AS hour_of_day,
COUNT(*) AS total_bookings,
ROUND(100 * SUM(`Booking Status` = 'Success') / COUNT(*), 2) AS completion_rate_pct
FROM rides
GROUP BY hour_of_day
ORDER BY hour_of_day;


#Bookings and cancellations by day of week
SELECT
dayname(`date`) AS Days,
COUNT(*) AS total_bookings,
ROUND(100 * SUM(`Booking Status` = 'Success') / COUNT(*), 2) AS completion_rate_pct
FROM rides
GROUP BY Days
ORDER BY completion_rate_pct desc;


#Repeat vs. one-time customer behavior
SELECT
    CASE WHEN cc.total_bookings > 1 THEN 'Repeat' ELSE 'One-time' END AS customer_type,
    COUNT(DISTINCT r.`Customer ID`) AS num_customers,
    COUNT(*) AS total_rides,
    ROUND(100 * SUM(r.`Booking Status` = 'Success') / COUNT(*), 2) AS completion_rate_pct,
    ROUND(100 * SUM(r.`Booking Status` LIKE 'Cancelled%') / COUNT(*), 2) AS cancellation_rate_pct
FROM rides as r
JOIN (
    SELECT `Customer ID`, COUNT(*) AS total_bookings
    FROM rides
    GROUP BY `Customer ID`
) AS cc ON r.`Customer ID` = cc.`Customer ID`
GROUP BY customer_type;


#Cancellation reason breakdown
SELECT `Reason for cancelling by Customer`, COUNT(*) AS occurrences
FROM rides
WHERE `Reason for cancelling by Customer` IS NOT NULL
GROUP BY `Reason for cancelling by Customer`
ORDER BY occurrences DESC;


#vehicle types generate the most revenue per completed ride
select`Vehicle Type`,sum(`booking status` = 'success') as Total_Bookings,sum(`booking value`) as Total_Revenue
from rides
group by `vehicle type`
order by Total_Revenue desc;


#Booking lost estimate
select `vehicle type` , count(`booking id`) as total_booking_lost from rides
where `booking status` not like 'success'
group by `vehicle type`
order by total_booking_lost desc;


#Incomplete ride reason breakdown
SELECT `Incomplete Rides Reason`, COUNT(*) AS occurrences
FROM rides
WHERE `Incomplete Rides Reason` IS NOT NULL
GROUP BY `Incomplete Rides Reason`
ORDER BY occurrences DESC;


#avg fare/km by vehicle type
SELECT `Vehicle Type`, ROUND(AVG(`Booking Value`), 2) AS avg_fare,
ROUND(AVG(`Ride Distance`), 2) AS avg_distance_km,ROUND(AVG(`Booking Value` / `Ride Distance`), 2) AS avg_fare_per_km
FROM rides
WHERE `Booking Status` = 'Success'
GROUP BY `Vehicle Type`
ORDER BY avg_fare_per_km DESC;


#Average driver & customer ratings by vehicle type
SELECT `Vehicle Type`,ROUND(AVG(`Driver Ratings`), 2) AS avg_driver_rating,
ROUND(AVG(`Customer Rating`), 2) AS avg_customer_rating
FROM rides
WHERE `Booking Status` = 'Success'
GROUP BY `Vehicle Type`
ORDER BY avg_driver_rating DESC;


#Top 10 customers by total spend
select `Customer ID`,count(`booking id`) as no_of_rides, sum(`booking value`) as total_spend from rides
where `booking status` = 'success'
group by `Customer ID`
order by total_spend desc
limit 10;


#Top 10 locations to prioritize for driver deployment
select `Pickup Location`,round(sum(`booking status` != 'success')/count(*)*100, 2) as non_completion_rate_pct,
rank() over (order by sum(`booking status` != 'success')/count(*) desc) as risk_rank
from rides
group by `Pickup Location`
order by risk_rank
limit 10;


