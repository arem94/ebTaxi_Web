Create function [dbo].[getLocationSt](@lat float,@lng float,@companyCode int=1)
returns int
as
begin
	declare @nSt int
	select top 1 @nSt = stId from Stations where  companyCode=@companyCode and dbo.Node_isLocationInSt(stId,@lat,@lng,2) = 1 and @lat > 3
	order by dbo.Distance(@lat,@lng,lat,Long)
	return @nSt
end