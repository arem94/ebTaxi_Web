Create proc [dbo].[Node_Api_Panel_IO_Point_Print]
@tripCode int ,
@userCode int
AS
BEGIN
	select top 1 
	taxicode as drvCode,
	dbo.Node_UniqDriverCodeToDriverCode(taxicode) as drv3Code,
	Drivers.[Name]+' '+Drivers.Family as drvName,
	Khodro.MobGPS as drvMobile,
	CarType.tCode as carType,
	sharh as plaqueStr,
	concat(Contacts.contDate,Contacts.contTime) as tripTimeStr,

	CarType.Tname as carTypeStr,
	Contacts.maghsad as destAddress,
	Stations.StName as originAddress,
	isnull(sharh,'') as [desc],
	'شماره تماس رسیدگی به شکایات و در خواست ها : 137 و 33448150' as priceDesc,
	'مسافر گرامی فاکتورسفر صادر شده متعلق به شما بوده و پرداخت هر گونه وجه مازاد بر آن صرفا در صورت تغییر مقصد سفر به درخواست شما مجاز خواهد بود مسافر عزیز، رعایت حجاب احترام به حرمت های الهی است. فاکتور سفر بر اساس ظرفیت مجاز خودرو می باشد .' as moreDesc,
	floor(Mabdef/10) as price,
	case when isnull(Mabdef,0) = 0 then '' else concat(dbo.AddSeperator(floor(Mabdef/10)),' تومان') end as priceStr,
	routePathStr as [routeStr]
	from  Contacts
	left outer join Drivers on Contacts.hoshCode = Drivers.ParNo
	left outer join Stations on Stations.StId = Contacts.stCode
	left outer join Khodro on Contacts.khodroCode = Khodro.id
	left outer join CarType on Khodro.cType = CarType.TCode
	where contId = @tripCode
end


