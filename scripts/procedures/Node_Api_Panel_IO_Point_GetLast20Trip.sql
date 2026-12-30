Create proc [dbo].[Node_Api_Panel_IO_Point_GetLast20Trip]
 @companyCode int
,@lineCode int
,@userCode int
,@stCode int
,@carClass int = null
,@fromTime datetime2(7) = null
,@toTime datetime2(7) = null
,@fromCode int = null
,@toCode int = null
AS
BEGIN
	select top 20 
	contid as tripCode,
	0 as stRegisterId,
	Contacts.taxicode as driverCode,
	dbo.Node_UniqDriverCodeToDriverCode(Contacts.taxicode) as drv3Code,
	MoshName as custName,
	MoshTel as mobile,
	Contacts.stCode as stCode, 
	sendDate as strOutDate,
	status ,
	case when status = 6 then 'لغو' else 'موفق' end statusStr,
	sendTime as strOutTime,
	dbo.Node_GetDriverName(Contacts.taxicode) as driverName,
	maghsad as dest,
	replace((case when isnull(sharh,'')<>'' then sharh else p3+ph+p2+' ایران '+Piran end),'پلاک خودرو :','') as plaque,
	KhodroCode as carCode,
	hoshCode as smartCode,
	floor(Mabdef/10) as price,
	concat(dbo.AddSeperator(floor(Mabdef/10)),' تومان' )as priceStr
	from Contacts 
	left outer join  Moshtarek on(moshid=moshcode)
	left outer join  Khodro on(Khodro.Id=KhodroCode)
	where
		(isnull(@companyCode,0) = 0 or Contacts.ServiceCompany=@companyCode)
		and (isnull(@stCode,0) = 0 or stCode = @stCode )
		and (@carClass is null or CarClass = @carClass)
		and DATEDIFF(MINUTE,dbo.Node_2DateTime(SendDate,sendTime),GETDATE())<15
	order by
	contid desc


end

