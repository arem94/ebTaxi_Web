Create proc [dbo].[Node_Api_Operator_Support_Result]
  @opCode int=0,
  @resultStatus int=0,
  @reqCode int
As
begin
   declare @driverCode int
   declare @carCode int
   declare @smartcode int
   declare @tripCode int
   declare @callResultId int
   declare @supportDuration int
   declare @customerMobile varchar(15)=''
   declare @tripStation int
   declare @tripStatus int = 0
	declare @driverVoipId varchar(100)

	select @driverCode=driverCode,@carCode=carCode,@smartcode=smartcode,@tripCode=isnull(tripCode,0) ,@callResultId=isnull(callResultId,0) ,
	@supportDuration = datediff(minute, acceptTime,getDate())
	from tblSupportRequest where  reqID = @reqCode

	declare @isFinished int = 0
	declare @acceptTime datetime2(7) = null
	declare @driverPhone varchar(11) = null
	declare @customerPhone varchar(11) = null

	select @isFinished = 1
	from  tblSupportRequest t1
	where t1.reqId = @reqCode and t1.finishedTime is not null

	select @acceptTime = reqTime,@driverPhone = t4.mobile
	,@customerPhone = isnull(t3.mobile,t2.caller)
	from  tblSupportRequest t1
	left outer join tblCallResult t2 on t1.callResultId = t2.id
	left outer join ContactsTemp t3 on t1.tripCode = t3.contid
	left outer join drivers t4 on t1.smartCode = t4.ParNo
	where t1.reqId = @reqCode



	declare @callDuration int
	declare @callCount int
	declare @tripCount int
	declare @dateStr char(10) = dbo.Node_2ShamsiDate(@acceptTime)
	declare @timeStr char(8) = dbo.Node_2Time(@acceptTime)

	set @customerPhone = dbo.Node_NormalizePhone(@customerPhone)
	set @driverPhone = dbo.Node_NormalizePhone(@driverPhone)
	
	select @tripCount = count(*) from  ContactsTemp where contDate >= @dateStr and @timeStr >= @timeStr and mobile = @customerPhone

	select @callDuration= sum(duration),@callCount = count(*) from  tblVoipOutCallDetails
	where @acceptTime < endDate
	and @isFinished = 0
	and opCode = @opCode
	and
	(
		dst = @driverPhone
		or 
		dst = @customerPhone
	) 

	if(@callCount > 1 or @callDuration > 10 or @tripCount > 0)
	begin
	
		update tblSupportRequest 
		set resultStatus = @resultStatus,
		finishedTime = getDate(),
		callCount = @callCount,
		callDuration = @callDuration
		where reqID = @reqCode

		declare @cancelTypeDrv int = 0
		if isnull(@tripCode,0)<>0 
		begin
		  select @customerMobile=moshzone,@tripStation=StCode ,@tripStatus = status,@cancelTypeDrv  = cancelTypeDrv 
		  from Contacts left outer join Moshtarek on(MoshId=MoshCode) where ContId=@tripCode
		end

		if(@isFinished=0)
		begin
			if(@tripStatus<>6)
			begin

				update tblActiveDriver set allowStRegAfter = null where driverCode = @driverCode

				declare @operatorAutoCalcCahrge int
				select @operatorAutoCalcCahrge=operatorAutoCalcCahrge from Savabet
				if( isnull(@operatorAutoCalcCahrge,0)=1 and @supportDuration < 6) 
				begin
				
					if ISNULL(@tripCode,0)<>0 or @callResultId <> 0
					  exec OperatorSetCreditDEbitService @opCode,@opCode,6,@tripCode,0,0,'',1
					--else
					--begin
					--if isnull(trim(@driverVoipId),'')<>''
						--exec OperatorSetCreditDEbitService @opCode,@opCode,9,@tripCode,0,0,'',0
				   -- end
				end

				if @resultStatus = 1
				begin
					--مهمان پاسخ گو نبود

					if isnull(@tripCode,0)<>0 
					begin
					   update Contacts set 
						 status=6 
						,dest=concat(' كنسل توسط اپراتور',@opCode)
						,Finished=1
						,Finishdate=dbo.FN_MiladiToShamsi(GETDATE()) 
						,FinishTime=convert(char(8),CONVERT(time,GETDATE())) 
						,cancelTypeOp = @resultStatus
					   where contid=@tripCode
					end
					if len(isnull(@customerMobile,''))>9
					begin
						insert into tblSms (receiver,msgText)
						values(@customerMobile,'سرویس به دلیل عدم پاسخ گویی شما کنسل شد')
					end  
					exec [dbo].[Node_Api_Core_TripAlarm_Cancel] @tripCode = @tripCode

					exec [dbo].[Node_Api_Core_Driver_Return2FirstTurn] @driverCode,@tripCode,10,@opCode
		
					select 1 as status,'' as msg
				end
				else if @resultStatus = 2
				begin
					--مهمان کنسل کرد
					if isnull(@tripCode,0)<>0 
					begin
					   update Contacts set
					   status=6 
					   ,dest=CONCAT( ' كنسل توسط اپراتور',@opCode)
					   ,Finished=1
					   ,Finishdate=dbo.FN_MiladiToShamsi(GETDATE()) 
					   ,FinishTime=convert(char(8),CONVERT(time,GETDATE())) 
					   ,cancelTypeOp = @resultStatus
					   where contid=@tripCode
					end

					exec [dbo].[Node_Api_Core_TripAlarm_Cancel] @tripCode = @tripCode

					exec [dbo].[Node_Api_Core_Driver_Return2FirstTurn] @driverCode,@tripCode,10,@opCode

	  				select 1 as status,'' as msg
				end
				else if @resultStatus = 3
				begin
					--ادامه سفر
					exec [dbo].[Node_Api_Core_Driver_Message_Send]
						@receiver =@driverCode,
						@msgText= '{"type":0,"msg":"مهمان منتظر شماست سرویس را انجام دهید"}',
						@ttl =400

					select 1 as status,'' as msg,dbo.Node_DriverCode2CarMobile(@driverCode) as drvMobile
					--پیام به راننده و مشتری برای پیگیری سفر
				end
				else if @resultStatus = 4
				begin
					--نمیتواند انجام دهد و برگشت به صف 
					update Contacts set
							status=6 
							,dest='کنسل توسط اپراتور نمیتواند انجام دهد و برگشت به صف '
							,Finished=1
							,Finishdate=dbo.FN_MiladiToShamsi(GETDATE())
							,FinishTime=convert(char(8),CONVERT(time,GETDATE()))
							,cancelTypeOp = @resultStatus
							where contid=@tripCode

					exec dbo.[Node_Api_Core_Trip_Copy] @tripCode,0,null,null

					exec [dbo].[Node_Api_Core_TripAlarm_Cancel] @tripCode = @tripCode		
				
					select 1 as status,'درخواست لغو شما با موفقیت ثبت گردید'as msg

					declare @strId int = 0

					select @strId = strId from  StRegister where tripCode = @tripCode and taxiCode = @driverCode
					if isnull(@strId,0)<>0
					begin
						INSERT INTO StRegister(TaxiCode,StationCode,StrIndate,StrInTime,companyCode,lineCode,smartCode,carCode,reasonTurn,opChangeTurn,regTime)
						select  @driverCode,StationCode,StrIndate,StrInTime,companyCode,lineCode,smartCode,carCode,5,null,regTime
						from StRegister where StRId=isnull(@strId,0)
					end
				end
				else if @resultStatus = 5
				begin
					--نمیتواند انجام دهد و خروج از صف
					update Contacts set
							status=6 
							,dest='کنسل توسط اپراتور نمیتواند انجام دهد و خروج از صف '
							,Finished=1
							,Finishdate=dbo.FN_MiladiToShamsi(GETDATE())
							,FinishTime=convert(char(8),CONVERT(time,GETDATE()))
							,cancelTypeOp = @resultStatus
							where contid=@tripCode

					exec dbo.[Node_Api_Core_Trip_Copy] @tripCode,0,null,null

					exec [dbo].[Node_Api_Core_TripAlarm_Cancel] @tripCode = @tripCode		
				
					select 1 as status,'درخواست لغو شما با موفقیت ثبت گردید'as msg
	
				end
				else
				begin
					select 1 as status,'' as msg
				end

			end
			else
			begin
				 select 0 as status,'این سفر قبلا لغو گردیده است' as msg
			end
		end
		else
		begin
			select 0 as status,'این پشتیبانی قبلا پایان خورده است' as msg
		end
	end
	else
	begin
		select 0 as status,'شما این پشتیبانی را به صورت صحیح انجام نداده اید' as msg
	end
end