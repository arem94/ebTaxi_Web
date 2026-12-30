Create FUNCTION dbo.Node_Geometry2Points(@geom geometry)
RETURNS @result TABLE
(
    rowId INT,
    lat FLOAT,
    lng FLOAT
)
AS
BEGIN

    DECLARE @i INT = 1;
    DECLARE @count INT;

    SET @count = @geom.STNumPoints();

    WHILE @i <= @count
    BEGIN
        INSERT INTO @result
        (
            rowId,
            lng,
			lat
        )
        SELECT
            @i,
            @geom.STPointN(@i).STY,
            @geom.STPointN(@i).STX;

        SET @i = @i + 1;
    END

    RETURN;
END