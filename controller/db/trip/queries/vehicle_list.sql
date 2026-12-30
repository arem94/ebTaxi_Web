	declare @companyCode int = 1
	declare @startStCode int = 3

	declare @lat numeric(18,6)
	declare @lng numeric(18,6)

	SELECT top 1
		@lat = JSON_VALUE(value, '$.lat'),
		@lng = JSON_VALUE(value, '$.lng') 
	FROM OPENJSON(@addresses)

	set @startStCode = dbo.Node_FindStPolygon(@lat,@lng,@companyCode)

	select classCode,className,classDesc,classImage,category from 
		(select
			classCode
			from tblTariff
			where (companyCode=(isnull(@companyCode,0)) or (isnull(@companyCode,0)=0))
			and ((@startStCode>=fromSt)and(@startStCode<=toSt) or @startStCode = 0)
			and (endTime > GETDATE() or endTime is null)
			and startTime < GETDATE()
			and (archiveTime is null or archiveTime > getDate())
			group by classCode) A
	left  outer join CarClass on classCode = classId