-- Team 89 - Milestone 3 helpers
-- Run after the given database script (MS3_Database_Solution.sql) and seed_data.sql.

-- Change this line if your database has another name.
USE LocalDeliveryMarketplace_Team_00;
GO

-- h_ProductCategories: the product categories a customer can browse by
-- (categories of available products in Active businesses). Used by the "Browse by category" list
-- that feeds Nearby_Businesses_By_Category (4.8.c).
CREATE OR ALTER VIEW h_ProductCategories
AS
SELECT DISTINCT p.category
FROM Product p
JOIN Business b ON b.business_id = p.business_id
WHERE p.is_available = 1 AND b.status = 'Active';
GO
