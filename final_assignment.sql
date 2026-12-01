
USE ecomm;

SET SQL_SAFE_UPDATES = 0;

SET @avg_warehouse_to_home = (
    SELECT ROUND(AVG(WarehouseToHome))
    FROM customer_churn
);

UPDATE customer_churn
SET WarehouseToHome = @avg_warehouse_to_home
WHERE WarehouseToHome IS NULL;

SET @avg_hour_spend_on_app = (
    SELECT ROUND(AVG(HourSpendOnApp))
    FROM customer_churn
);

UPDATE customer_churn
SET HourSpendOnApp = @avg_hour_spend_on_app
WHERE HourSpendOnApp IS NULL;

SET @avg_order_hike = (
    SELECT ROUND(AVG(OrderAmountHikeFromlastYear))
    FROM customer_churn
);

UPDATE customer_churn
SET OrderAmountHikeFromlastYear = @avg_order_hike
WHERE OrderAmountHikeFromlastYear IS NULL;

SET @avg_day_since_last_order = (
    SELECT ROUND(AVG(DaySinceLastOrder))
    FROM customer_churn
);

UPDATE customer_churn
SET DaySinceLastOrder = @avg_day_since_last_order
WHERE DaySinceLastOrder IS NULL;

SET @mode_tenure = (
    SELECT Tenure
    FROM customer_churn
    WHERE Tenure IS NOT NULL
    GROUP BY Tenure
    ORDER BY COUNT(*) DESC
    LIMIT 1
);

UPDATE customer_churn
SET Tenure = @mode_tenure
WHERE Tenure IS NULL;

SET @mode_coupon_used = (
    SELECT CouponUsed
    FROM customer_churn
    WHERE CouponUsed IS NOT NULL
    GROUP BY CouponUsed
    ORDER BY COUNT(*) DESC
    LIMIT 1
);

UPDATE customer_churn
SET CouponUsed = @mode_coupon_used
WHERE CouponUsed IS NULL;

SET @mode_order_count = (
    SELECT OrderCount
    FROM customer_churn
    WHERE OrderCount IS NOT NULL
    GROUP BY OrderCount
    ORDER BY COUNT(*) DESC
    LIMIT 1
);

UPDATE customer_churn
SET OrderCount = @mode_order_count
WHERE OrderCount IS NULL;

DELETE FROM customer_churn
WHERE WarehouseToHome > 100;

UPDATE customer_churn
SET PreferredLoginDevice = 'Mobile Phone'
WHERE PreferredLoginDevice = 'Phone';

UPDATE customer_churn
SET PreferedOrderCat = 'Mobile Phone'
WHERE PreferedOrderCat = 'Mobile';

UPDATE customer_churn
SET PreferredPaymentMode = CASE
    WHEN PreferredPaymentMode = 'COD' THEN 'Cash on Delivery'
    WHEN PreferredPaymentMode = 'CC' THEN 'Credit Card'
    ELSE PreferredPaymentMode
END
WHERE PreferredPaymentMode IN ('COD', 'CC');

ALTER TABLE customer_churn
    RENAME COLUMN PreferedOrderCat TO PreferredOrderCat,
    RENAME COLUMN HourSpendOnApp TO HoursSpentOnApp;

ALTER TABLE customer_churn
    ADD COLUMN ComplaintReceived VARCHAR(3),
    ADD COLUMN ChurnStatus VARCHAR(10);

UPDATE customer_churn
SET
    ComplaintReceived = IF(Complain = 1, 'Yes', 'No'),
    ChurnStatus = IF(Churn = 1, 'Churned', 'Active');

ALTER TABLE customer_churn
    DROP COLUMN Churn,
    DROP COLUMN Complain;

SET SQL_SAFE_UPDATES = 1;

SELECT
    ChurnStatus,
    COUNT(*) AS CustomerCount
FROM customer_churn
GROUP BY ChurnStatus;

SELECT
    ROUND(AVG(Tenure), 2) AS AvgTenure,
    SUM(CashbackAmount) AS TotalCashbackAmount
FROM customer_churn
WHERE ChurnStatus = 'Churned';

SELECT
    ROUND(
        100.0 * SUM(
            CASE
                WHEN ComplaintReceived = 'Yes' THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS ChurnedComplaintPercentage
FROM customer_churn
WHERE ChurnStatus = 'Churned';

SELECT
    CityTier,
    COUNT(*) AS ChurnedCustomerCount
FROM customer_churn
WHERE ChurnStatus = 'Churned'
AND PreferredOrderCat = 'Laptop & Accessory'
GROUP BY CityTier
ORDER BY ChurnedCustomerCount DESC
LIMIT 1;

SELECT
    PreferredPaymentMode,
    COUNT(*) AS CustomerCount
FROM customer_churn
WHERE ChurnStatus = 'Active'
GROUP BY PreferredPaymentMode
ORDER BY CustomerCount DESC
LIMIT 1;

SELECT
    SUM(OrderAmountHikeFromlastYear) AS TotalOrderAmountHike
FROM customer_churn
WHERE MaritalStatus = 'Single'
AND PreferredOrderCat = 'Mobile Phone';

SELECT
    ROUND(AVG(NumberOfDeviceRegistered), 2) AS AvgDevicesRegistered
FROM customer_churn
WHERE PreferredPaymentMode = 'UPI';

SELECT
    CityTier,
    COUNT(*) AS CustomerCount
FROM customer_churn
GROUP BY CityTier
ORDER BY CustomerCount DESC
LIMIT 1;

SELECT
    Gender,
    SUM(CouponUsed) AS TotalCouponsUsed
FROM customer_churn
GROUP BY Gender
ORDER BY TotalCouponsUsed DESC
LIMIT 1;

SELECT
    PreferredOrderCat,
    COUNT(*) AS CustomerCount,
    MAX(HoursSpentOnApp) AS MaxHoursSpentOnApp
FROM customer_churn
GROUP BY PreferredOrderCat;

SELECT
    SUM(OrderCount) AS TotalOrderCount
FROM customer_churn
WHERE PreferredPaymentMode = 'Credit Card'
AND SatisfactionScore = (
    SELECT MAX(SatisfactionScore)
    FROM customer_churn
);

SELECT
    ROUND(AVG(SatisfactionScore), 2) AS AvgSatisfactionScore
FROM customer_churn
WHERE ComplaintReceived = 'Yes';

SELECT
    PreferredOrderCat,
    COUNT(*) AS CustomerCount
FROM customer_churn
WHERE CouponUsed > 5
GROUP BY PreferredOrderCat
ORDER BY CustomerCount DESC;

SELECT
    PreferredOrderCat,
    ROUND(AVG(CashbackAmount), 2) AS AvgCashbackAmount
FROM customer_churn
GROUP BY PreferredOrderCat
ORDER BY AvgCashbackAmount DESC
LIMIT 3;

SELECT
    PreferredPaymentMode,
    ROUND(AVG(Tenure)) AS AvgTenureMonths,
    SUM(OrderCount) AS TotalOrders
FROM customer_churn
GROUP BY PreferredPaymentMode
HAVING ROUND(AVG(Tenure)) = 10
AND SUM(OrderCount) > 500;

SELECT
    CASE
        WHEN WarehouseToHome <= 5 THEN 'Very Close Distance'
        WHEN WarehouseToHome <= 10 THEN 'Close Distance'
        WHEN WarehouseToHome <= 15 THEN 'Moderate Distance'
        ELSE 'Far Distance'
    END AS DistanceCategory,
    ChurnStatus,
    COUNT(*) AS CustomerCount
FROM customer_churn
GROUP BY DistanceCategory, ChurnStatus
ORDER BY
    FIELD(
        DistanceCategory,
        'Very Close Distance',
        'Close Distance',
        'Moderate Distance',
        'Far Distance'
    ),
    ChurnStatus;

SELECT *
FROM customer_churn
WHERE MaritalStatus = 'Married'
AND CityTier = 1
AND OrderCount > (
    SELECT AVG(OrderCount)
    FROM customer_churn
);

DROP TABLE IF EXISTS customer_returns;

CREATE TABLE customer_returns (
    ReturnID INT PRIMARY KEY,
    CustomerID INT,
    ReturnDate DATE,
    RefundAmount INT
);

INSERT INTO customer_returns
(ReturnID, CustomerID, ReturnDate, RefundAmount)
VALUES
(1001, 50022, '2023-01-01', 2130),
(1002, 50316, '2023-01-23', 2000),
(1003, 51099, '2023-02-14', 2290),
(1004, 52321, '2023-03-08', 2510),
(1005, 52928, '2023-03-20', 3000),
(1006, 53749, '2023-04-17', 1740),
(1007, 54206, '2023-04-21', 3250),
(1008, 54838, '2023-04-30', 1990);

SELECT
    r.ReturnID,
    r.ReturnDate,
    r.RefundAmount,
    c.*
FROM customer_returns r
INNER JOIN customer_churn c
    ON r.CustomerID = c.CustomerID
WHERE c.ChurnStatus = 'Churned'
AND c.ComplaintReceived = 'Yes';
