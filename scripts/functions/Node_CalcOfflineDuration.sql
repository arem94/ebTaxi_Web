Create FUNCTION [dbo].[Node_CalcOfflineDuration]  (@stCode int,@lat numeric(18,6),@lng numeric(18,6))
RETURNS int AS  
BEGIN 

	declare @duration int = 0
	select @duration = avg(duration1) from tblTripRequestTemp where d1Lat = @lat and d1Lng = @lng and ostCode = @stCode

	if(@duration = 0)
		select @duration =  avg(duration1) from tblTripRequestTemp where dbo.Distance( d1Lat,d1Lng , @lat ,@lng) <1000 and ostCode = @stCode

	return @duration
END