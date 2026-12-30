Create  proc [dbo].[Node_Api_Operator_Station_Details]
(@stCode int)
as
BEGIN
	SELECT stCode,khiaban streetDesc,fard odd,zoj even FROM [StationSharh] WHERE StCode = @stCode
end     

