Create  proc [dbo].[Node_Api_Core_St2St_GetDistance]
(@fromStCode int,@toStCode int)
as
BEGIN
	
	declare @fromLat decimal(18,6)
	declare @fromLng decimal(18,6)
	declare @toLat decimal(18,6)
	declare @toLng decimal(18,6)

	select @fromLat=lat,@fromLng=long from Stations where stId= @fromStCode
	select @toLat=lat,@toLng=long from Stations where stId= @toStCode

	
	declare @normalDistance int
	declare @normalDuration int
	declare @trafficallDistance int
	declare @trafficallDuration int
	declare @estimateDuration int
	declare @estimateDistance int
    select top 1 @normalDistance = normalDistance
				,@normalDuration = normalDurationTime
				,@trafficallDistance = trafficallDistance
				,@trafficallDuration = trafficallDurationTime
				,@estimateDuration = normalDurationTime
				,@estimateDistance = trafficallDurationTime
			
	from StationsDistance
	where fromStation=@fromStCode and toStation=@toStCode
	order by id desc


	select  
		 isnull(@normalDistance,0) as distance
		,isnull(@normalDuration,0) as duration
		,isnull(@trafficallDistance,0) as trafficallDistance
		,isnull(@trafficallDuration,0) as trafficallDuration
		,isnull(@estimateDuration,0) as estimateDuration
		,isnull(@estimateDistance,0) as estimateDistance
		,@fromLat as fromLat
		,@fromLng as fromLng 
		,@toLat as toLat
		,@toLng as toLng
		,@toStCode as toStCode
		,@fromStCode as fromStCode

end     

