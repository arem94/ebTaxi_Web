Create proc [dbo].[Node_Api_Panel_IO_Point_Driver2St]
 @companyCode int
,@lineCode int
,@userCode int
,@stCode int
,@driverCode int
,@smartCode int=0
,@carCode int=0
AS
BEGIN
	declare @tripCodeSMS int = 0
	declare @BackStatus int
    declare @id int
	declare @carClass int
	select @carClass=CarClass from Khodro where id=@carCode
	declare @beforeEnterDate char(10)
	declare @beforeEnterTime char(8)
	declare @stRegisterId int

	update StRegister set StrOutDate = dbo.GetServerDate(),StrOutTime =dbo.GetServerTime() where companyCode is null

	set @BackStatus=1
	declare @message varchar(100) = 'شما با موفقیت ثبت ایستگاه شدید'


	if @carCode=0
		set @carCode = dbo.GetLastCarCodeFromDriverCodeActive(@driverCode)

	if (@smartCode=0 )
		set @smartCode = dbo.Node_DriverCode2SmartCode(@driverCode)


	if @BackStatus=1 
	begin
		declare @contId int = 0
		select @contid=TLId from LockTaxi where TLCode=@driverCode 
		and TLArc=0 and LType=1
		and((TLFromDate<dbo.FN_MiladiToShamsi(GETDATE()) )
		or((TLFromDate=dbo.FN_MiladiToShamsi(GETDATE()) )
		and(TLFromTime<convert(char(8),CONVERT(time,GETDATE())) )))
		and((TLToDate>dbo.FN_MiladiToShamsi(GETDATE()) )
		or((TLToDate=dbo.FN_MiladiToShamsi(GETDATE()) )
		and(TLToTime>convert(char(8),CONVERT(time,GETDATE())) )))
		if ISNULL(@contid,0)<>0 
		begin
			set @BackStatus=0    -- khadamat mamno
			set @message = 'کد شما از طرف مرکز قفل میباشد'
		end
	end;



	if @BackStatus=1 
	begin
		declare @_lineCode int 
		declare @isExist int = 0 

		select @_lineCode = lineCode from Stations where stId = @stCode
		select @isExist = count(*) from  CarKhat 
		where khat2 = @driverCode
		and khatId = @_lineCode
		if(@isExist<=0)
		begin
			set @BackStatus=0   -- sabt dra istgah
			set @message = 'این راننده متعلق به این خط نمیباشد'
		end
	end



	if @BackStatus=1 
	begin
	  select @id=StRId from StRegister
	  where StrOutDate is null and  TaxiCode=@driverCode and StationCode=@stCode  
	 -- and lineCode=@lineCode
	  if (ISNULL(@id,0)<>0 )
		begin
			set @BackStatus=0  -- sabt dra istgah
			set @message = 'شما قبلا در همین ایستگاه ثبت شده اید'
		end
	end


	if @BackStatus=1 
	begin
	  declare @MaxRegisterValid int

	  select @MaxRegisterValid=MaxRegister from Stations where StId=@StCode  
	  if (ISNULL(@MaxRegisterValid,0)<>0)
		begin 
		  declare @StRegCount int
		  select @StRegCount=count(StRId) from StRegister where StrOutDate is null and  StationCode=@stCode  

		  if (ISNULL(@MaxRegisterValid,0)<= ISNULL(@StRegCount,0)) 
	    begin
			set @BackStatus=0   --zarfiat takmil
			set @message = 'متاسفانه ظرفیت این ایستگاه تکمیل است'
		  end
	  end 
	end


	if @BackStatus=1 
	begin   
		declare @nowTime datetime2(7)  = getDate()
		insert into StRegister 
			(TaxiCode,
			StationCode,
			StrIndate,
			StrInTime,
			companycode,
			lineCode,
			carCode,
			smartCode,
			regTime)
		values 
			(@driverCode,
			 @stCode,
			 dbo.Node_2ShamsiDate(@nowTime),
			 dbo.Node_2Time(@nowTime),
			 @companyCode,
			 @lineCode,
			 @carCode,
			 @smartCode,
		  	 @nowTime)
	end
	
	select @backStatus as [status],@message as [message]

end
