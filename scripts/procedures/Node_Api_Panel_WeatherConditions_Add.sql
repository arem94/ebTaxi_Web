Create proc [dbo].[Node_Api_Panel_WeatherConditions_Add]
@fromStCode int,
@toStCode int,
@startTime dateTime2(7),
@archiveTime dateTime2(7),
@grade smallInt,
@userCode int,
@companyCode int,
@desc varchar(100)
AS
BEGIN
	insert into tblWeatherConditions (
		[fromStCode] ,
		[toStCode],
		[startTime],
		[archiveTime],
		[grade],
		[startedBy],
		[archivedBy],
		[companyCode],
		[desc]
	) values (
		@fromStCode,
		@toStCode,
		@startTime,
		@archiveTime,
		@grade,
		@userCode,
		@userCode,
		@companyCode,
		@desc
	)
	
	select 1 as status ,'با موفقیت افزوده شد' as msg
end


