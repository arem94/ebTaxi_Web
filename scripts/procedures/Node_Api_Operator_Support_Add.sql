Create proc [dbo].[Node_Api_Operator_Support_Add] 
@driverCode int,
@opCode int,
@addToList int = 1
as
begin	
	declare @carCode int
	declare @smartCode int

	select @carCode= dbo.Node_DriverCode2CarCode(@driverCode)
	select @smartCode= dbo.Node_DriverCode2SmartCode(@driverCode)
	declare @voipId varchar(100)

	select  @voipId = voipId from  UsersCallerId where userId = @opCode
	
	if(@addToList=1)
	begin

		insert into dbo.tblSupportRequest (reqTime,driverCode,carCode,smartCode,opCode,acceptTime) values (getDate(),@driverCode,@carCode,@smartCode,@opCode,getDate())

		declare @lastTripRequestTempId int
		set  @lastTripRequestTempId = SCOPE_IDENTITY() 

		select 
		@lastTripRequestTempId as reqId,
		getDate() as reqTime,
		null as tripCode,
		@smartCode as smartCode,
		@driverCode as driverCode,
		@carCode as carCode,
		'پشتیبانی راننده' as title
		from  tblSupportRequest
		where reqId = @lastTripRequestTempId
	end
	else
	begin
		select 
		0 as reqId,
		getDate() as reqTime,
		null as tripCode,
		@smartCode as smartCode,
		@driverCode as driverCode,
		@carCode as carCode,
		'پشتیبانی راننده' as title
	end

end
