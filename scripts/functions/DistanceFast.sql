Create FUNCTION [dbo].[DistanceFast](
    @lat1 FLOAT,
    @lon1 FLOAT,
    @lat2 FLOAT,
    @lon2 FLOAT
)
RETURNS FLOAT
WITH SCHEMABINDING
AS
BEGIN
    -- تبدیل درجه به رادیان
    DECLARE @R FLOAT = 6371000.0; -- شعاع زمین بر حسب متر
    DECLARE @dLat FLOAT = RADIANS(@lat2 - @lat1);
    DECLARE @dLon FLOAT = RADIANS(@lon2 - @lon1);
    
    DECLARE @a FLOAT = 
        SIN(@dLat/2) * SIN(@dLat/2) +
        COS(RADIANS(@lat1)) * COS(RADIANS(@lat2)) * 
        SIN(@dLon/2) * SIN(@dLon/2);
    
    DECLARE @c FLOAT = 2 * ATN2(SQRT(@a), SQRT(1-@a));
    
    RETURN @R * @c;
END