Create proc [dbo].[Node_Api_Driver_Trip_Accept_Notify]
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
	declare @smsText varchar(500) = '' 
	declare @smsPrice varchar(500) = '' 
	declare @defPrice numeric(18,0)=0

	declare @smsType int
	declare @surveyLink varchar(500)
	declare @encryptId varchar(12)
	declare @perDiscount int
	declare @maxDiscount numeric(18,0)
	declare @discountText varchar(500)=''

	select 
	@driverCode = taxicode,
	@customerName = ISNULL(MoshName,'') ,
	@customerMobile = ISNULL(MoshZone,''),
	@encryptId = encryptId,
	@defPrice=FLOOR(isnull(mabdef,0)/10)
	,@perDiscount=isnull(PerDiscount,0)
	,@maxDiscount=MaxDiscount
	from Contacts 
	left outer join Moshtarek on(moshid=moshcode)
	where ContId=@tripCode 
	--if (@defPrice<>0)
	--begin
	--  set @smsPrice='كرايه'+cast(@defPrice as varchar(15))+'تومان'
	--end  

	select @smsType = smsCustService,@smsText = smsCustExtra,@surveyLink =surveyLink    from Savabet

	if(ltrim(rtrim(@surveyLink)) <> '')
		set @surveyLink =@surveyLink + @encryptId


	declare @carCode int 
	set @carCode = dbo.Node_DriverCode2CarCode(@driverCode)
	
	declare @smartCode int 
	set @smartCode = dbo.Node_DriverCode2SmartCode(@driverCode)

	select 
	@carType= isnull(Tname,''),
	@P3=P3,
	@ph=ph,
	@p2=p2,
	@Piran=Piran
	from Khodro
	left outer join CarType on(TCode=CType)
	where Id = @carCode

	select 
	@driverName=Name+' '+family,
	@driverMobile=dbo.GetDriverPhoneForCustomer(mobile)
	from  drivers where parNo = @smartCode

	declare @fullPriceStr varchar(500) = concat('کرایه سفر با مبدا و مقصد اعلامی ' ,isnull(dbo.AddSeperator(concat(@defPrice,'')),''),' تومان')
	if(@defPrice=0)
	begin
		set @fullPriceStr = ''
	end
	set @carType = replace(@carType,' ','-')
	set @smsText = replace(@smsText,'[1]',isnull(@carType,''))    
	set @smsText = replace(@smsText,'[cartype]',isnull(@carType,''))    
	set @smsText = replace(@smsText,'[2]',isnull(@p3+@ph+@P2,''))   
	set @smsText = replace(@smsText,'[plak]',isnull(@p3+@ph+@P2,''))     
	set @smsText = replace(@smsText,'[3]',isnull(@driverMobile,''))   
	set @smsText = replace(@smsText,'[4]',isnull(@driverName,''))     
	set @smsText = replace(@smsText,'[5]',isnull(@customerName,''))    
	set @smsText = replace(@smsText,'[6]',isnull(@surveyLink,''))
	set @smsText = replace(@smsText,'[7]',isnull(dbo.AddSeperator(concat(@defPrice,'')),''))
	set @smsText = replace(@smsText,'[8]',isnull(@driverCode,''))
	set @smsText = replace(@smsText,'[9]',@fullPriceStr)

	set @smsText = replace(@smsText,'[taxicode]',isnull(@driverCode,''))
	if (@perDiscount<>0)
	begin
	  set @discountText=' '+'مشترک گرامی مبلغ'+' '+cast((floor(@maxDiscount/10)) as varchar(15))+' ' +'تومان تخفیف در این سفر به شما تعلق گرفته'
          +' '+'در صورت عدم کسر مبلغ توسط راننده تماس با'	+' '+'133'
	end 
	if @discountText<>''
	  set @smsText=@smsText+@discountText 

	select 
	@smsType as smsType,
	@carType as carType,
	@driverCode as driverCode,
	@p2+@ph+@P3 as plaque,
	@driverMobile as driverMobile,
	dbo.Node_NormalizePhone( @customerMobile) as customerMobile,

--	@smsText+' *****' smsText,
	@smsText as smsText,
	@surveyLink as surveyLink,
	isnull(dbo.AddSeperator(concat(@defPrice,'')),'') as priceStr,
    0 as callPassengerNotify 


end