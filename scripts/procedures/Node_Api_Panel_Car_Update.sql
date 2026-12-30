Create proc [dbo].[Node_Api_Panel_Car_Update]
@carCode int,
@p2 int,
@ph char(1),
@p3 int,
@pIran int,
@chassisNum varchar(30),
@vinNum varchar(30),
@engineNum varchar(30),
@buildYear smallInt,
@color varchar(25),
@classCode int,
@carType int,
@oilType tinyint,
@insuranceNum varchar(20),
@insuranceDate datetime2(7),
@technicalDate datetime2(7),
@lineCode int,
@driverCode int,
@fromDate datetime2(7),
@toDate datetime2(7),
@description varchar(150),
@queVoip int,
@sipNum int,
@dailyCommission numeric(18, 0),
@callPercent tinyint,
@appPercent tinyint,
@callPrice numeric(18, 0),
@appPrice numeric(18, 0),
@trackingPayment varchar(15),
@owners owner readOnly,
@carPhone varchar(11),
@deviceId varchar(16),
@companyCode int,
@operatorLisenceDate as char(10),
@operatorLisenceNum int
as
begin

	set @p3 = case when @p3 = 0 then null else @p3 end
	set @p2 = case when @p2 = 0 then null else @p2 end
	set @pIran = case when @pIran = 0 then null else @pIran end

	if(isNull(@carCode,'')='')
	begin
		 INSERT INTO [dbo].[Khodro]
           (
		    CarClass,[CType] 
		   ,[P3] ,[Ph] ,[P2]  ,[Piran] 
		   ,[Color] ,[Sokht] 
		   ,[model] ,[shasi] 
		   ,[Badane] ,[KartNo] 
		   ,[BimeNo]  ,[BimeDate] 
		   ,[MFaniDate] ,[MobGPS] 
		   ,[MobCar]
		   ,[imei]
		   ,CompanyCode
		   ,ParNo1
		   ,ParDate
		   )
		VALUES
           (
			@classCode
		    ,@carType
		    ,@p3 ,@ph,@p2,@pIran
		    ,@color ,@oilType
		    ,@buildYear ,@chassisNum
		    ,@engineNum ,@vinNum
		    ,@insuranceNum,dbo.Node_2ShamsiDate(@insuranceDate)
		    ,dbo.Node_2ShamsiDate(@technicalDate) ,@carPhone
			,@carPhone
			,@deviceId
			,@companyCode
			,@operatorLisenceNum
			,@operatorLisenceDate
		   )
		SELECT @carCode =  SCOPE_IDENTITY()

	end
	else
	begin
		UPDATE [dbo].[Khodro]
	   SET CarClass = @classCode
		  ,[CType] = @carType
		  ,[P3] = @p3
		  ,[Ph] = @ph
		  ,[P2] = @p2
		  ,[Color] = @color
		  ,[Sokht] = @oilType
		  ,[model] = @buildYear
		  ,[shasi] =@chassisNum
		  ,[Badane] = @engineNum
		  ,[KartNo] = @vinNum
		  ,[BimeNo] = @insuranceNum
		  ,[BimeDate] = dbo.Node_2ShamsiDate(@insuranceDate)
		  ,[MFaniDate] = dbo.Node_2ShamsiDate(@technicalDate)
		  ,[Piran] =@pIran
		  ,[MobGPS] =@carPhone
		  ,[MobCar] = @carPhone
		  ,[IMEI] =@deviceId
		  ,CompanyCode = @companyCode
		  ,ParNo1 = @operatorLisenceNum
		  ,ParDate = @operatorLisenceDate

	 WHERE id = @carCode 

	end

	declare @activeLineCount int = 0
	select @activeLineCount=count(*) from [dbo].[CarKhat]
	where CarId = @carCode
	and isnull(ToDate,'')=''

	if(isnull(@toDate,'')='' and @activeLineCount>0)
	begin
		UPDATE [dbo].[CarKhat]
		   SET 
			  [Sharh] = @description
			  ,[Shenase] = @trackingPayment
			  ,[PriceDayDriver] = @dailyCommission
			  ,[PercentCallDriver] = @callPercent
			  ,[PercentIntDriver] = @appPercent
			  ,[PriceCallDriver] = @callPrice
			  ,[PriceIntDriver] = @appPrice
			  ,[QueCodeVoip] = @queVoip
			  ,[sipCode] = @sipNum
		 WHERE CarId = @carCode
		 and isnull(ToDate,'')=''
	end
	else
	begin
		UPDATE [dbo].[CarKhat]
		   SET 
			  [ToDate] = dbo.Node_2ShamsiDate(@toDate)
		 WHERE CarId = @carCode
		 and isnull(ToDate,'')=''
		 declare @preCodeDriver int
		 select @preCodeDriver = preCodeDriver from Khat where khCode = @lineCode

		 if(isnull(@fromDate,'')<>'')
			INSERT INTO [dbo].[CarKhat]
			   ([CarId]
			   ,[KhatId]	
			   ,[Khat2]
			   ,[FromDate]
			   ,[Sharh]
			   ,[Shenase]
			   ,[PriceDayDriver]
			   ,[PercentCallDriver]
			   ,[PercentIntDriver]
			   ,[PriceCallDriver]
			   ,[PriceIntDriver]
			   ,[QueCodeVoip]
			   ,[sipCode]
			   ,[codeInLine])
			VALUES
			   (@carCode
			   ,@lineCode
			   ,concat(@preCodeDriver,@driverCode)
			   ,dbo.Node_2ShamsiDate(@fromDate)
			   ,@description
			   ,@trackingPayment
			   ,@dailyCommission
			   ,@callPercent
			   ,@appPercent
			   ,@callPrice
			   ,@appPrice
			   ,@queVoip
			   ,@sipNum
			   ,@driverCode)
	end



	INSERT INTO [dbo].[DrvCar]
           ([DrvCode]
           ,[Carcode]
           ,[FromDate]
           ,[Type]
           ,[IsActive]
           )
    select
           smartCode
           ,@carCode
           ,dbo.Node_2ShamsiDate(fromDate)
           ,type
           ,1
	from @owners 
	where isnull(drvCarCode,'')=''


	update [dbo].[DrvCar] 
	set [dbo].[DrvCar].Todate = dbo.Node_2ShamsiDate(owners.toDate),[dbo].[DrvCar].IsActive = 0 
	from [dbo].[DrvCar] left outer join @owners as owners
	on [dbo].[DrvCar].drvCarAutoId = owners.drvCarCode
	where isnull( owners.drvCarCode,'')<>'' and isnull(owners.toDate,'')<>''
	
	

end