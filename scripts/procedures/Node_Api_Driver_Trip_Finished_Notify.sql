Create proc [dbo].[Node_Api_Driver_Trip_Finished_Notify] 
 @tripCode int = 0
AS
BEGIN
	declare @p2 varchar(2)
	declare @p3 varchar(3)
	declare @ph varchar(1)
	declare @pIran varchar(2)
	declare @driverMobile varchar(11)
	declare @driverName varchar(100)
	declare @driverCode int
	declare @customerMobile varchar(11)
	declare @customerName varchar(50)
	declare @carType varchar(50)
	declare @smsText varchar(500) = 'کرايه [7] تومان اعلام گرديد در صورت مغايرت با مرکز تماس بگيريد' 
	declare @smsPrice varchar(500) = '' 
	declare @defPrice numeric(18,0)=0

	set @smsText = concat('سفر شما در ساعت ','[finishTime]' ,' پایان یافت. مبلغ کرایه ','[priceStr]',' در صورت مغایرت در ساعت پایان ، تماس با 1830' )

	declare @smsType int
	declare @surveyLink varchar(500)
	declare @encryptId varchar(12)
	declare @finishTime varchar(11)
	declare @isPresence int

	select 
	@driverCode = taxicode,
	@customerName = ISNULL(MoshName,'') ,
	@customerMobile = ISNULL(MoshZone,''),
	@encryptId = encryptId,
	@defPrice=FLOOR(isnull(MabSer,0)/10),
	@finishTime = FinishTime,
	@isPresence = presence
	from Contacts 
	left outer join Moshtarek on(moshid=moshcode)
	where ContId=@tripCode 
	
	select @smsType = smsCostSevice    from Savabet

	declare @accessibilities varchar(100) 
	select @accessibilities = STRING_AGG(accessibilityCode,',') from  tblAccessibilityTrip where tripCode = @tripCode
	select @smsType = 1 from tblAccessibilities where id in (select value from string_split(@accessibilities,',')) and price = -1 

	if(@isPresence=1)
	begin
		set @smsType = 1
	end

	if(ltrim(rtrim(@surveyLink)) <> '')
		set @surveyLink =@surveyLink + @encryptId

	select top 1 
	@carType= isnull(Tname,'') + '-' + isnull(Color,''),
	@P3=P3,
	@ph=ph,
	@p2=p2,
	@Piran=Piran,
	@driverName=Name+' '+family,
	@driverMobile=MobCar
	from khodro 
	left outer join CarType on(TCode=CType)
	left outer join CarKhat on(CarId=Id)
	left outer join DrvCar on(Carcode=Id)
	left outer join Drivers on(ParNo=DrvCode)
	where  
	isnull(DrvCar.IsActive,1)=1 
	and ((CarKhat.ToDate is null)or(CarKhat.ToDate='1   /  /  ')) 
	and Khat2=@driverCode

	declare @priceStr varchar(100) = concat(isnull(dbo.AddSeperator(concat(@defPrice,'')),''),' تومان')

	set @smsText = replace(@smsText,'[1]',isnull(@carType,''))    
	set @smsText = replace(@smsText,'[cartype]',isnull(@carType,''))    
	set @smsText = replace(@smsText,'[2]',isnull(@p2+@ph+@P3,''))   
	set @smsText = replace(@smsText,'[plak]',isnull(@p2+@ph+@P3,''))     
	set @smsText = replace(@smsText,'[3]',isnull(@driverMobile,''))   
	set @smsText = replace(@smsText,'[4]',isnull(@driverName,''))     
	set @smsText = replace(@smsText,'[5]',isnull(@customerName,''))    
	set @smsText = replace(@smsText,'[6]',isnull(@surveyLink,''))
	set @smsText = replace(@smsText,'[7]',isnull(dbo.AddSeperator(concat(@defPrice,'')),''))
	set @smsText = replace(@smsText,'[8]',isnull(@driverCode,''))
	set @smsText = replace(@smsText,'[taxicode]',isnull(@driverCode,''))
	set @smsText = replace(@smsText,'[priceStr]',@priceStr)
	set @smsText = replace(@smsText,'[finishTime]',@finishTime)

	select 
		@smsType as smsType,
		@carType as carType,
		@driverCode as driverCode,
		@p2+@ph+@P3 as plaque,
		@driverMobile as driverMobile,
		@customerMobile as customerMobile,
		@customerName as customerName,
		isnull(dbo.AddSeperator(concat(@defPrice,'')),'') as price,

--		@smsText+' *****' smsText,
		@smsText as smsText,
		@surveyLink as surveyLink

end

