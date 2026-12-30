Create proc [dbo].[Node_Api_Panel_Car_Line_Auto]
@lineCode int,
@suggestCode int =0
as
begin
	
	declare @driverCode int
	select top 1 @driverCode = codeInLine from (
	SELECT  codeInLine as codeInLine
	FROM    (
				SELECT  1 AS codeInLine
	        ) q1
	WHERE   NOT EXISTS
        (
			SELECT  1
			FROM    CarKhat
			WHERE   khat2 = 1
        )
	UNION ALL
	SELECT codeInLine + 1 as codeInLine
	FROM    CarKhat t
	WHERE   NOT EXISTS
        (
        SELECT  1
        FROM    CarKhat ti
        WHERE   ti.codeInLine = t.codeInLine + 1
        )

	) q
	where codeInLine>=isnull(@suggestCode,0)
	ORDER BY
	codeInLine

	return @driverCode
end


