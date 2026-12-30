CREATE FUNCTION dbo.Node_LevenshteinPercent
(
    @s NVARCHAR(500),
    @t NVARCHAR(500)
)
RETURNS INT
AS
BEGIN
    DECLARE @sLen INT = LEN(@s);
    DECLARE @tLen INT = LEN(@t);

    IF @sLen = 0 AND @tLen = 0 RETURN 100;
    IF @sLen = 0 OR @tLen = 0 RETURN 0;

    DECLARE @v0 TABLE (i INT, cost INT);
    DECLARE @v1 TABLE (i INT, cost INT);
    DECLARE @i INT, @j INT, @cost INT;

    -- Initialize v0
    SET @i = 0;
    WHILE @i <= @tLen
    BEGIN
        INSERT INTO @v0 VALUES (@i, @i);
        SET @i = @i + 1;
    END

    SET @i = 1;
    WHILE @i <= @sLen
    BEGIN
        DELETE FROM @v1;
        INSERT INTO @v1 VALUES (0, @i);
        SET @j = 1;
        WHILE @j <= @tLen
        BEGIN
            SET @cost = CASE WHEN SUBSTRING(@s,@i,1) = SUBSTRING(@t,@j,1) THEN 0 ELSE 1 END;
            DECLARE @del INT = (SELECT cost FROM @v0 WHERE i=@j) + 1;
            DECLARE @ins INT = (SELECT cost FROM @v1 WHERE i=@j-1) + 1;
            DECLARE @sub INT = (SELECT cost FROM @v0 WHERE i=@j-1) + @cost;
            INSERT INTO @v1 VALUES (@j, (SELECT MIN(val) FROM (VALUES(@del),(@ins),(@sub)) AS x(val)));
            SET @j = @j + 1;
        END
        -- Swap v0 and v1
        DELETE FROM @v0;
        INSERT INTO @v0 SELECT * FROM @v1;
        SET @i = @i + 1;
    END

    DECLARE @lev INT = (SELECT cost FROM @v0 WHERE i=@tLen);
    RETURN CAST((1.0 - @lev*1.0 / CASE WHEN @sLen>@tLen THEN @sLen ELSE @tLen END) * 100 AS INT);
END
GO

