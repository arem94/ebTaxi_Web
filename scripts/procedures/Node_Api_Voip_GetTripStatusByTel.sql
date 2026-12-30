Create proc [dbo].[Node_Api_Voip_GetTripStatusByTel]
@tel varchar(11)
AS
BEGIN
	
	declare @_PhoneNumber varchar(11) = dbo.Node_NormalizePhone(@tel)
	declare @noneZeroNumber varchar(11) = dbo.RemoveFirstZero(@_PhoneNumber)
	declare @lineCode int = 0
	declare @lastTripCode int = 0
	declare @cstCallNumber varchar(11)
	declare @cstMobile varchar(11)
	declare @drvMobile varchar(11)
	declare @isCustomer bit = 0
	declare @isDriver bit = 0
	declare @isCustomerLock bit = 0
	declare @isAllowProcess int = 1
	declare @desc varchar(200) = null
	declare @driverCode int = 0
	declare @tripStatus int
	declare @cstActiveTripCount int = 0
	declare @cstTripCount int = 0
	declare @tripStCode int = 0
	declare @driverName varchar(50) = ''
	declare @plaqueStr varchar(50) = ''
	declare @passengerStar int = 0
	declare @normTripStatus int = 0
	declare @cancelEnable bit = 1
	declare @driverStatus int = 0
	declare @voipId varchar(100) =null
    select top 1 @lastTripCode = contId 
	,@cstCallNumber = dbo.Node_NormalizePhone(MoshTel)  
	,@cstMobile = dbo.Node_NormalizePhone(moshZone)
	,@drvMobile = dbo.Node_NormalizePhone(Drivers.Mobile)
	,@tripStatus = [status]
	,@driverCode = taxiCode
	,@tripStCode = stCode
	,@voipId = voipId
	from ContactsTemp 
	left outer join Moshtarek on moshId  = moshCode
	left outer join drivers on hoshCode = parNo 
	where dbo.Node_NormalizePhone(moshZone) = @_PhoneNumber
	or dbo.Node_NormalizePhone(MoshTel) = @_PhoneNumber
	or dbo.Node_NormalizePhone(Drivers.Mobile) = @_PhoneNumber
	order by contid desc


	if(@_PhoneNumber = @cstCallNumber or @_PhoneNumber = @cstMobile)
	begin
		set @isCustomer = 1
	end
	declare @_d int =  dbo.Node_DriverMobile2DriverCode(@tel)
	if(@driverCode = 0)
		set @driverCode = @_d

	if(@_d > 0)
	begin
		set @isDriver = 1
	end

	if (@isCustomer = 1)
	begin

		--دریافت تعداد سفر های فعال مشترک
		select @cstActiveTripCount = count(*) from ContactsTemp left outer join Moshtarek on moshCode = moshId
		where (dbo.Node_NormalizePhone(moshZone) = @_PhoneNumber
		or dbo.Node_NormalizePhone(MoshTel) = @_PhoneNumber)
		and (status = 1 or status = 0)
		and isnull(Finished,0) = 0

		declare @cstMobileNoneZero varchar(11) = dbo.RemoveFirstZero(@cstMobile)
		select top 1 @cstTripCount = tripCount from tblPassengerTripCount where callerId = @_PhoneNumber or callerId = @noneZeroNumber
		or callerId = @cstMobile or callerId = @cstMobileNoneZero

		set @passengerStar = [dbo].[Node_GetPassengerStar](@cstTripCount)

		if(isnull(@drvMobile,'') = '')
		begin
			set @drvMobile = dbo.Node_DriverCode2CarMobile(@driverCode)
		end
	end

	if(@isDriver = 1)
	begin
		select @cstActiveTripCount = count(*) from ContactsTemp 
		where taxiCode = @driverCode 
		and (status = 1 or status = 0)
		and isnull(Finished,0) = 0
	end
	if(isnull(@driverCode ,0) = 0 and @isCustomer = 0 and @isDriver = 1)
	begin
		set @driverCode = dbo.Node_DriverMobile2DriverCode(@_PhoneNumber)
		set @driverStatus = dbo.Node_GetDriverStatus(@driverCode)
	end


	set @driverName = dbo.Node_GetDriverName(@driverCode)
	set @plaqueStr = dbo.Node_GetDriverPlaqueStr(@driverCode)
	set @normTripStatus = [dbo].[GetTripStatus](@lastTripCode)
	set @cancelEnable = case 
		when @normTripStatus = 2 
		or @normTripStatus = 3 
		or @normTripStatus = -1 
		or @normTripStatus = -2 
		then 0 else 1 end


	
	declare @notAcceptCount int = 0
	select @notAcceptCount = count(*) from ContactsTemp where taxicode is null and status <> 6


	if(@notAcceptCount>200)
	begin
		declare @withOutZero varchar(11) = dbo.removeFirstZero(@tel)
		declare @internalDistance int = 0 
		select @internalDistance = isnull(internalDistance,0) from Savabet

		select @isAllowProcess = 0, @desc = 'شلوغی شبکه' 
		from  tblCustomer 
		where avgDistance < @internalDistance 
		and totalTripCount > 1
		and  callTel = @_PhoneNumber
	

		declare @before20min datetime2(0) = DateAdd(Minute,-20,getDate())

		select  @isAllowProcess = 1, @desc = NULL from ContactsTemp
		left outer join Moshtarek on moshId = moshCode
		WHERE (dbo.Node_2DateTime(CONTdATE,CONTTIME)  > @before20min
		or isnull(Finished,0) = 0)
		and status <> 6
		and moshTel = @withOutZero

		--set @isAllowProcess = 0 
		--set @desc = 'شلوغی شبکه'
	end


	if(@notAcceptCount>250)
	begin
		declare @isDriver1 int = 0
		select @isDriver1 = count(*) from Drivers where mobile = @_PhoneNumber or mobile = @tel
	
	if(@isDriver1=0)
	begin

		set @isAllowProcess = 0 
		set @desc = 'شلوغی شبکه'
		end
	end

	if(@isAllowProcess = 0 )
	begin
		update tblCustomer set rejectCount = isnull(rejectCount,0)+1 where  callTel = @_PhoneNumber
	end




	select @isCustomerLock = case when count(MLId) > 0 then 1 else 0 end
	from MoshLock
	where dbo.Node_NormalizePhone(MoshTel)=@_PhoneNumber and isnull(IsArc,0)=0

	
	select @isCustomer as isCustomer,
	@isCustomerLock as isCustomerLock,
	@isAllowProcess as isAllowProcess,
	@desc as [desc],
	@isDriver as isDriver,
	@cstActiveTripCount as cstActiveTripCount,
	@cstTripCount as tripCount,
	@lastTripCode as tripCode,
	@tripStCode as tripStCode,
    @normTripStatus as lastTripStatus,
	dbo.GetTripStatusStr(@lastTripCode) as  lastTripStatusStr,
	@driverCode as driverCode,
	@driverName as driverName,
	@plaqueStr as plaqueStr,
	@passengerStar as passengerStar,
	@cancelEnable as cancelEnable,
	@drvMobile as drvMobile,
	@cstMobile as cstMobile,
	@driverStatus as driverStatus,
	@voipId as voipId,

	case 
	when @isCustomerLock = 1 then 7
	when @isCustomer = 0 and @isDriver = 0 then 0 
	when @cstActiveTripCount > 0 and @isDriver = 1 then 1 
	when @cstActiveTripCount = 0 and @isDriver = 1 then 2
	when @cstActiveTripCount = 0 and @isCustomer = 1 then 3
	when @normTripStatus = 0 and @cstActiveTripCount > 0 and @isCustomer = 1 then 4
	when @driverCode <> 0 and @cstActiveTripCount > 0 and @isCustomer = 1 then 5
	when @normTripStatus = -1 and @isCustomer = 1 then 6 end as serviceStatus ,
	@tripStCode station, 
	@plaqueStr as pelak,
	@lastTripCode as serviceCode,
	@cstActiveTripCount as serviceCount

END
