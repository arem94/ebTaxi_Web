Create FUNCTION [dbo].[Node_JaroWinkler]
(
    @s1 NVARCHAR(4000),
    @s2 NVARCHAR(4000)
)
RETURNS FLOAT
AS
BEGIN
    IF @s1 IS NULL OR @s2 IS NULL RETURN 0;
    IF @s1 = @s2 RETURN 1;

    DECLARE
        @len1 INT = LEN(@s1),
        @len2 INT = LEN(@s2),
        @matchDistance INT,
        @matches INT = 0,
        @transpositions FLOAT = 0,
        @prefix INT = 0,
        @i INT,
        @j INT;

    SET @matchDistance = (CASE WHEN @len1 > @len2 THEN @len1 ELSE @len2 END) / 2 - 1;
    IF @matchDistance < 0 SET @matchDistance = 0;

    DECLARE @s1Matches TABLE (i INT);
    DECLARE @s2Matches TABLE (i INT);

    SET @i = 1;
    WHILE @i <= @len1
    BEGIN
        SET @j = CASE WHEN @i - @matchDistance > 1 THEN @i - @matchDistance ELSE 1 END;
        WHILE @j <= CASE WHEN @i + @matchDistance < @len2 THEN @i + @matchDistance ELSE @len2 END
        BEGIN
            IF SUBSTRING(@s1, @i, 1) = SUBSTRING(@s2, @j, 1)
               AND NOT EXISTS (SELECT 1 FROM @s2Matches WHERE i = @j)
            BEGIN
                INSERT INTO @s1Matches VALUES (@i);
                INSERT INTO @s2Matches VALUES (@j);
                SET @matches += 1;
                BREAK;
            END
            SET @j += 1;
        END
        SET @i += 1;
    END

    IF @matches = 0 RETURN 0;

    DECLARE @s1Pos INT, @s2Pos INT;
    DECLARE c1 CURSOR FOR SELECT i FROM @s1Matches ORDER BY i;
    DECLARE c2 CURSOR FOR SELECT i FROM @s2Matches ORDER BY i;

    OPEN c1; OPEN c2;
    FETCH NEXT FROM c1 INTO @s1Pos;
    FETCH NEXT FROM c2 INTO @s2Pos;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF SUBSTRING(@s1, @s1Pos, 1) <> SUBSTRING(@s2, @s2Pos, 1)
            SET @transpositions += 0.5;
        FETCH NEXT FROM c1 INTO @s1Pos;
        FETCH NEXT FROM c2 INTO @s2Pos;
    END

    CLOSE c1; DEALLOCATE c1;
    CLOSE c2; DEALLOCATE c2;

    DECLARE @jaro FLOAT;
    SET @jaro = (
        (@matches * 1.0 / @len1) +
        (@matches * 1.0 / @len2) +
        ((@matches - @transpositions) / @matches)
    ) / 3;

    -- Prefix (max 4)
    SET @i = 1;
    WHILE @i <= 4 AND @i <= @len1 AND @i <= @len2
    BEGIN
        IF SUBSTRING(@s1, @i, 1) = SUBSTRING(@s2, @i, 1)
            SET @prefix += 1;
        ELSE BREAK;
        SET @i += 1;
    END

    RETURN @jaro + (@prefix * 0.1 * (1 - @jaro));
END
