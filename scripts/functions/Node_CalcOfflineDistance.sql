Create FUNCTION [dbo].[Node_CalcOfflineDistance]  (@stCode int,@lat numeric(18,6),@lng numeric(18,6))
RETURNS int AS  
BEGIN 

	declare @distance int = 0
	select @distance = avg(distance1) from tblTripRequestTemp where d1Lat = @lat and d1Lng = @lng and ostCode = @stCode

	if(@distance = 0)
		select @distance =  avg(distance1) from tblTripRequestTemp where dbo.Distance( d1Lat,d1Lng , @lat ,@lng) <1000 and ostCode = @stCode

	return @distance
END