Create proc [dbo].[Node_Api_Operator_LastCallerId]
@opCode int
AS
BEGIN

	SELECT top 1  telNo, voipId 
	FROM [userscallerid]
	WHERE [userId] = @opCode
END