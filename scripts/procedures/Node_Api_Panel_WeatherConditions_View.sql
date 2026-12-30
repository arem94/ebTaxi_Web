Create proc [dbo].[Node_Api_Panel_WeatherConditions_View]
 @companyCode int
,@userCode int
,@offset int
AS
BEGIN
	select 
	[wId],
	[fromStCode] ,
	[toStCode],
	[startTime],
	[archiveTime],
	[grade],
	 getDate(),
	[startedBy],
	[archivedBy],
	[desc]
	from tblWeatherConditions
	where (archiveTime > getDate() or archiveTime is null)
    order by [wId] desc OFFSET isnull(@Offset,0) ROWS FETCH NEXT 20 ROWS ONLY
end



