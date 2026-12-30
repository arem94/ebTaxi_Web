Create proc [dbo].[Node_Api_Operator_Station_Position]
(@stCode int)
as
BEGIN
	SELECT lat,long as lng FROM [Stations] WHERE stId = @stCode
end     

