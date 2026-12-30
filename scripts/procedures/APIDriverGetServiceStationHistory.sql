create  proc [dbo].[APIDriverGetServiceStationHistory]
	@stationCode INT
AS
BEGIN
	SELECT TOP 10
		isnull(sendtime,'')+'['+moshaddr+']' as sendTime,
		isnull(taxicode,0) taxiCode,
		isnull(moshaddr,'') origin,
		isnull(sendDate,'') sendDate
	from contacts
		left outer join Moshtarek on(moshid=moshcode)
		left outer join Savabet on(Savabet.Savabetid=1)
	where StCode=@stationCode
		and status=1
		and @stationCode<199
		and taxicode is not null
		and isnull(ViewLast10StService,0)=1
	ORDER BY senddate desc,sendtime  Desc
	for json path

		select JSON_QUERY('[]')

	END
