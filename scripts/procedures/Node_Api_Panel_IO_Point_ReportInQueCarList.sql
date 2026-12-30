Create proc [dbo].[Node_Api_Panel_IO_Point_ReportInQueCarList]
 @companyCode int
,@lineCode int
,@userCode int
,@stCode int
,@fromTime datetime2(7) = null
,@toTime datetime2(7) = null
,@fromCode int = null
,@toCode int = null
,@offset int
AS
BEGIN
	select 

	KhName as lineName,
	stName, 
	(case when isnull(sharh,'')<>'' then sharh else p3+ph+p2+' ایران '+Piran  end) as plaque,
	Contacts.taxicode as driverCode,
	isnull(Name,'')+' '+isnull(Family,'') as driverName,
	--Type  
	[dbo].[Node_GetOwnerTypeStr](hoshcode,KhodroCode) as driverType,
	count(contId) as tripCount
	from StRegister  
	left outer join Stations on(StId=StationCode)
	left outer join  Khat on(KhCode=Stations.lineCode)
	left outer join  Contacts on(ContId=tripCode)
	left outer join  Khodro on(Khodro.Id=KhodroCode)
	left outer join drivers on(ParNo=hoshcode)
	left outer join drvcar on(drvcar.DrvCode=hoshcode)
	where
	 StRId is not null
	 and(@stCode=0 or @stCode=StationCode)
	--  and(@lineCode=0)or(Khat.KhCode=@lineCode)
	--  and Khat.lineType=3
	--  and contacts.status=1
	--  and drvcar.Todate is null
	--  and drvcar.IsActive=1
	 and (isnull(@fromCode ,0)=0 or Contacts.taxicode>=@fromCode)
	 and (isnull(@toCode ,0)=0 or Contacts.taxicode<=@toCode)
	 and dbo.Node_2DateTime(ContDate,ContTime)>=@fromTime
	 and dbo.Node_2DateTime(ContDate,ContTime)<=@toTime
	-- and  StRegister.lineCode=@lineCode
	 --and ExitType=1

	 group by
	 	 KhName,	StName
		 , (case when isnull(sharh,'')<>'' then sharh else p3+ph+p2+' ایران '+Piran  end),
		 Contacts.taxicode ,KhodroCode,hoshcode,	isnull(Name,'')+' '+isnull(Family,'')
    order by StName desc OFFSET isnull(@Offset,0) ROWS FETCH NEXT 20 ROWS ONLY

	
end


