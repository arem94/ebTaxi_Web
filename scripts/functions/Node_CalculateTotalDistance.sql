Create FUNCTION [dbo].[Node_CalculateTotalDistance]( @encodedPolyline NVARCHAR(MAX) )
RETURNS int
AS
BEGIN
 DECLARE @index INT = 1
    DECLARE @lat INT = 0
    DECLARE @lng INT = 0
    DECLARE @shift INT
    DECLARE @result INT
    DECLARE @b INT
    DECLARE @dlat INT
    DECLARE @dlng INT
    DECLARE @latitude FLOAT
    DECLARE @longitude FLOAT

    DECLARE @R FLOAT = 6371.0  -- Radius of the Earth in kilometers
    DECLARE @distance FLOAT = 0.0

    DECLARE @lat1 FLOAT
    DECLARE @lon1 FLOAT
    DECLARE @lat2 FLOAT
    DECLARE @lon2 FLOAT

    -- Temporary table to store the decoded points
    DECLARE @Points TABLE (
        Lat FLOAT,
        Lng FLOAT
    )

    -- Decode the polyline
    WHILE @index <= LEN(@encodedPolyline)
    BEGIN
        -- Decode latitude
        SET @shift = 0
        SET @result = 0
        WHILE 1 = 1
        BEGIN
            SET @b = ASCII(SUBSTRING(@encodedPolyline, @index, 1)) - 63
            SET @index = @index + 1
			SET @result = @result | ((@b & 31) * POWER(2, @shift))
            SET @shift = @shift + 5
            IF @b < 32 BREAK
        END
        SET @dlat = IIF((@result & 1) != 0, ~(@result / POWER(2,1)), @result / POWER(2,1))
        SET @lat = @lat + @dlat

        -- Decode longitude
        SET @shift = 0
        SET @result = 0
        WHILE 1 = 1
        BEGIN
            SET @b = ASCII(SUBSTRING(@encodedPolyline, @index, 1)) - 63
            SET @index = @index + 1
            SET @result = @result | ((@b & 31)  * POWER(2, @shift))
            SET @shift = @shift + 5
            IF @b < 32 BREAK
        END
        SET @dlng = IIF((@result & 1) != 0, ~(@result / POWER(2,1)), @result / POWER(2,1))
        SET @lng = @lng + @dlng

        -- Convert to decimal degrees
        SET @latitude = @lat / 100000.0
        SET @longitude = @lng / 100000.0

        -- Insert the point into the temporary table
        INSERT INTO @Points (Lat, Lng) VALUES (@latitude, @longitude)
    END

    -- Calculate total distance using Haversine formula
    DECLARE point_cursor CURSOR FOR
        SELECT Lat, Lng FROM @Points
    OPEN point_cursor

    FETCH NEXT FROM point_cursor INTO @lat1, @lon1

    WHILE @@FETCH_STATUS = 0
    BEGIN
        FETCH NEXT FROM point_cursor INTO @lat2, @lon2
        IF @@FETCH_STATUS = 0
        BEGIN
            DECLARE @dLatf FLOAT = RADIANS(@lat2 - @lat1)
            DECLARE @dLon FLOAT = RADIANS(@lon2 - @lon1)

            DECLARE @a FLOAT = SIN(@dLatf / 2) * SIN(@dLatf / 2) +
                               COS(RADIANS(@lat1)) * COS(RADIANS(@lat2)) *
                               SIN(@dLon / 2) * SIN(@dLon / 2)
          --  DECLARE @c FLOAT = 2 * ATAN2(SQRT(@a), SQRT(1 - @a))

			DECLARE @c FLOAT

			-- Use ATAN2 equivalent calculation for c
			DECLARE @sqrt_a FLOAT = SQRT(@a)
			DECLARE @sqrt_1_minus_a FLOAT = SQRT(1 - @a)
        
			-- Handle division by zero case
			IF @sqrt_1_minus_a = 0
				SET @c = PI() -- c = π if sqrt(1 - a) is zero
			ELSE
				SET @c = 2 * ATAN(@sqrt_a / @sqrt_1_minus_a)


            SET @distance = @distance + (@R * @c)

            SET @lat1 = @lat2
            SET @lon1 = @lon2
        END
    END

    CLOSE point_cursor
    DEALLOCATE point_cursor

    -- Set the output distance
    return cast(@distance*1000 as int)
END

