Create proc [dbo].[Node_Api_Panel_Trip_Driver_Check]
@tripCode int
,@driverCode varchar(10)
,@redirect int = 0
as
begin
	set @driverCode = replace(@driverCode,'_','')
	declare @driverCodeInt int
	set @driverCodeInt = CAST(@driverCode AS INT);
    declare @serviceQue int=0
	declare @driverQue int=0
	declare @Error int=0
	declare @TLId int
	declare @TLSharh varchar(200)
	declare @LType int
	declare @tcode int
	declare @eshcode int
	declare @tempCode int
	declare @BisimLine int
	declare @limitServiceCharge int
    declare @errorCount int = 0
	declare @warningCount int = 0
	select  @BisimLine=bisimline,@limitServiceCharge=limitServiceCharge from savabet
	
    select top 1 @serviceQue=qCode,@driverQue=dbo.GetCarQue(@driverCodeInt),@eshcode=EshCode from contacts where contid=@tripCode
	
	select dbo.Node_GetDriverName(@driverCodeInt) as drvName,
		dbo.Node_GetDriverPlaqueStr(@driverCodeInt) as plaque,
		dbo.Node_GetDriverCarTypeStr(@driverCodeInt) as carType

	set @Error=0
	if ((isnull(@serviceQue,0)<>0) and (isnull(@driverQue,0)<>0) and(isnull(@driverQue,0)<>(isnull(@serviceQue,0)) ) )
	begin
	  	select 'خودرو مربوط به این صف سرویس نمی باشد' as msg ,1  requireFix 
		set @errorCount = @errorCount +1
    end
		   
	set @Error=0
    select @TLSharh=isnull(TLSharh,''),@TLId=TLId,@LType=LType from LockTaxi where TLCode=@driverCodeInt
    and TLArc=0 
    and((TLFromDate<dbo.GetServerDate())
    or((TLFromDate=dbo.GetServerDate())
    and(TLFromTime<dbo.GetServerTime())))
    and((TLToDate>dbo.GetServerDate())
    or((TLToDate=dbo.GetServerDate())
    and(TLToTime>dbo.GetServerTime())))
	if (isnull(@TLId,0)<>0)  
	begin
	  	select 'این کد قفل شده است به دلیل'+' '+isnull(@TLSharh,'') as msg ,isnull(@LType,0)  requireFix 
		set @errorCount = @errorCount +1
    end


	set @Error=0
	if(@redirect = 0)
	begin
	     select top 1 @tcode=taxicode from contactsTemp where contid =@tripCode
		 if ((isnull(@tcode,0)<>0) )
		 begin
		   	select 'سرویس قبلا توسط کد'+' '+cast(@tcode as varchar(10))+' '+'گرفته شده است' as msg ,1  requireFix 
			set @errorCount = @errorCount +1
         end
		   
	end	


	set @Error=0
 	if(@redirect = 0)
	begin
	     select top 1 @tcode=ContId from contactsTemp where contid =@tripCode 
		 and status=0 and status<>10 and status<>13
		 if ((isnull(@tcode,0)=0) )
		 begin
		   	select 'سرویس موجود نمی باشد' as msg ,1  requireFix 
			set @errorCount = @errorCount +1
         end
		   
	end	


	set @Error=0
 	if(isnull(@eshcode,0)<>0)
	begin
	     set @tempCode=0
	     select top 1 @tempCode=EshCode from EshLockCar where EshCode =@eshcode
		 and  CarCode=@driverCodeInt
		 if ((isnull(@tempCode,0)<>0) )
		 begin
			select 'اين کد براي سرويس دهي به اين مشترک قفل مي باشد' as msg ,1  requireFix 
			set @errorCount = @errorCount +1
         end
	end	


	set @Error=0
 	if(isnull(@BisimLine,0)<>0 )
	begin
	   set @tempCode=0
       select @tempCode=DrvCode from khodro left outer join DrvCar on(Carcode=Id)
       left outer join CarKhat on(CarId=Id)
       where Khat2=@driverCodeInt
       and ((CarKhat.ToDate is null)or(CarKhat.ToDate='1   /  /  ')) and DrvCar.Type=1 and DrvCar.IsActive=1

	   if ((isnull(@tempCode,0)=0) )
	   begin
			select 'كد تاكسي نامعتبر' as msg ,1  requireFix 
			set @errorCount = @errorCount +1
       end
	end	
	



	set @Error=0
 	if(isnull(@limitServiceCharge,0)=1 and isnull(@tempCode,0)<>0)
	begin
	   declare @driverCredit numeric(18,0)
	   declare @limitCredit numeric(18,0)

	   select @driverCredit=dbo.GetDriverCreditPrice(@driverCodeInt,dbo.GetLastKhodId(@driverCodeInt))*(-10),@limitCredit=dbo.GetLimitServiceChargePrice()

	   if ((isnull(@limitCredit,0)-isnull(@driverCredit,0) )>0)
	   begin
			select 'مانده حساب راننده کمتر از حداقل شارژ می باشد' as msg ,0  requireFix 
			set @warningCount = @warningCount +1
		 -- set @Error=1
       end
	end	



	set @Error=0
	set @tempCode=0
    select @tempCode=TaxiCode from Losts where TaxiCode=@driverCodeInt
	if ((isnull(@tempCode,0)<>0) )
	begin
	 	select 'تماس با شبكه جهت اشياء گمشده' as msg ,0  requireFix 
		set @warningCount = @warningCount +1
    end


	set @Error=0
	set @tempCode=0
    select @tempCode=TaxiCode  from contacts where taxicode=@driverCodeInt
	and status=1 and SendDate=dbo.GetServerDate()
	and abs(dbo.DiffMin(dbo.GetServerTime(),SendTime))<dbo.GetTimeStopSendService()

	if ((isnull(@tempCode,0)<>0) )
	begin
	 	select concat('تاكسي كمتر از ',dbo.GetTimeStopSendService(),' دقيقه قبل فرم گرفته است') as msg ,0  requireFix 
		set @warningCount = @warningCount +1
    end


	return @errorCount
end