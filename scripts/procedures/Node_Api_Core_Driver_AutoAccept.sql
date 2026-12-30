Create proc [dbo].[Node_Api_Core_Driver_AutoAccept]
AS
BEGIN

		WITH CTE AS (
			SELECT *,
				ROW_NUMBER() OVER (PARTITION BY driverCode ORDER BY (SELECT NULL)) AS rn
			FROM [tblAutoAcceptTrip]
		)

		DELETE FROM CTE WHERE rn > 1;

		SELECT driverCode, tripCode FROM [tblAutoAcceptTrip]
END




