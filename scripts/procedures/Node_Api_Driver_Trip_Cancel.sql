Create proc [dbo].[Node_Api_Driver_Trip_Cancel](
    @tripCode int,
    @cancelType int,
    @driverCode int,
	@smartCode int,
	@carCode int
)
as
begin
	SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;
		declare @currentCancelTypeDrv int = 0
		declare @tripStatus int 
		select @tripStatus = [status] from  Contacts where contid = @tripCode
		if(@tripStatus<>6)
		begin
			declare @customerMobile varchar(15)=''
				
			if isnull(@tripCode,0)<>0 
			begin
			  select @customerMobile=mobile ,@currentCancelTypeDrv = cancelTypeDrv
			  from Contacts
			  where ContId=@tripCode
			end



			declare @duretionTime int = 0 
			select  @duretionTime =  DATEDIFF(MINUTE,dbo.Node_2DateTime(sendDate,sendTime),getDate()) from Contacts where contid = @tripCode
		
			declare @back2turn tinyint
			declare @opAccept tinyint
			declare @wrongSt tinyint
			declare @editTrip tinyint

			declare @tripFinishedAfterCancel tinyint
			declare @resetTripInRow tinyint
			declare @limitCount int = 0
			declare @lockDuration int = 0
			select @back2turn = back2turn
			,@opAccept = OperatorAcept
			,@wrongSt =isnull(wrongSt,0)
			,@editTrip =isnull(editTrip,0) 
			
			,@tripFinishedAfterCancel=isnull(ServiceFinish,0)
			,@resetTripInRow = isnull(resetTripInRow,0)
			,@limitCount = limitCount
			,@lockDuration = isnull(lockDuration,0)
			from  CancelType where id = @cancelType
			
			if(@limitCount=0)
			begin
				update tblActiveDriver set score = score -1 where driverCode = @driverCode and smartCode = @smartCode
			end
			
			if(@resetTripInRow = 1)
			begin
				update tblActiveDriver set successTripInRowCount = 0 where driverCode = @driverCode and smartCode = @smartCode
			end

			if(@opAccept = 1)
			begin
					if(@duretionTime>=0)
					begin
						declare @count int 
						select @count = count(*) from  tblSupportRequest where tripCode = @tripCode and driverCode= @driverCode and finishedTime is null
					
						if(@count=0)
						begin
							insert into dbo.tblSupportRequest (reqTime,driverCode,carCode,smartCode,tripCode) values (getDate(),@driverCode,@carCode,@smartCode,@tripCode)
					
							update Contacts set
							cancelTypeDrv = @cancelType
							where contid=@tripCode
					
							select 1 as status,'درخواست پیگیری سفر شما با موفقیت ثبت گردید و پس از بررسی نتیجه از طریق تماس یا نرم افزار به شما اعلام میگردد'as msg

						end
						else
						begin
							select 0 as status,'درخواست پیگیری سفر شما لحظاتی پیش در سامانه ثبت گردیده است تا حصول نتیجه منتظر بمانید'as msg

						end
					end
					else
					begin
						select 0 as status,concat('همکار گرامی از زمان اعزام شما باید ',3,' دقیقه گذشته باشد لطفا تمام پیگیری های لازم مانند حضور در محل و تماس با مهمان و ... را انجام دهید. در صورت اطمینان از عدم حضور مهمان شما میتوانید تا ',(3-@duretionTime),' دقیقه دیگر درخواست پیگیری سفر توسط مرکز را بزنید.' ) as msg
					end
			end
			else if (@wrongSt = 1)
			begin
				exec [dbo].[Node_Api_Driver_Trip_Wrong_St]
					@tripCode,
					@driverCode,
					@smartCode,
					@carCode,
					NUll
					
				select 1 as status
			end
			else if (@editTrip = 1)
			begin
				
				if(@currentCancelTypeDrv <> @cancelType)
				begin
					update Contacts set mabDef = 0,cancelTypeDrv = @cancelType  where contid = @tripCode
					select 1 as status,'همکار گرامی در خواست شما ثبت گردید ما در اسرع وقت جهت بررسی سفر با مسافر تماس خواهیم گرفت' as msg
					insert into tblSms (receiver,msgText) values (@customerMobile,'مشترک گرامی طبق درخواست تاکسیران قیمت سفر شما نیاز به بازبینی دارد')

					--insert into tblPush (receiver,msgText,sendTime,ttl,chanel) values (@driverCode, '{"type":0,"msg":"همکار گرامی در خواست شما ثبت گردید ما در اسرع وقت جهت بررسی سفر با مسافر تماس خواهیم گرفت"}',getDate(),500,'driver')
					-- alter table contacts add 
	--				Alter table cancelType add editTrip tinyint null

				end
				else
				begin
					select 0 as status,'درخواست شما قبلا ثبت گردیده است' as msg
				end

			end
			else
			begin
					update Contacts set
					status=6 
					,dest='کنسل توسط راننده '
					,Finished=1
					,Finishdate=dbo.FN_MiladiToShamsi(GETDATE())
					,FinishTime=convert(char(8),CONVERT(time,GETDATE()))
					,cancelType = @cancelType
					,cancelTypeDrv = @cancelType
					where contid=@tripCode

					if @tripFinishedAfterCancel = 0
						exec dbo.[Node_Api_Core_Trip_Copy] @tripCode,0,null,null

					exec [dbo].[Node_Api_Core_TripAlarm_Cancel] @tripCode = @tripCode		
					
					select 1 as status,'درخواست لغو شما با موفقیت ثبت گردید'as msg


			end

			if(@back2turn=1)
			begin

				declare @strId int = 0

				select @strId = strId from  StRegister where tripCode = @tripCode and taxiCode = @driverCode
				if isnull(@strId,0)<>0
				begin
					INSERT INTO StRegister(TaxiCode,StationCode,StrIndate,StrInTime,companyCode,lineCode,smartCode,carCode,reasonTurn,opChangeTurn,regTime)
					select  @driverCode,StationCode,StrIndate,StrInTime,companyCode,lineCode,smartCode,carCode,9,null,regTime
					from StRegister where StRId=isnull(@strId,0)
				end


			end

			if(@lockDuration>0)
			begin
				declare @carLine int 
				declare @fromTime datetime2(7) = getDate()
				declare @toTime datetime2(7) = dateAdd(MINUTE,@lockDuration,getDate())
			
				select @carLine = dbo.Node_DriverCode2LineCode(@driverCode)

				INSERT INTO [dbo].[LockTaxi]
					   ([TLCode]
					   ,[TLFromDate]
					   ,[TLFromTime]
					   ,[TLToDate]
					   ,[TLToTime]
					   ,[TLSharh]
					   ,[TLArc]
					   ,[ArcDate]
					   ,[ArcTime]
					   ,[LUser]
					   ,[OpenUser]
					   ,[LType]
					   ,[Tkhat]
					   ,[TPer]
					   ,[WebUpdate]
					   ,[OpenSharh]
					   ,[CompanyId]
					   ,[carCode]
					   ,[smartCode])
				 VALUES
					   (@driverCode
					   ,dbo.Node_2ShamsiDate(@fromTime)
					   ,dbo.Node_2Time(@fromTime)
					   ,dbo.Node_2ShamsiDate(@toTime)
					   ,dbo.Node_2Time(@toTime)
					   ,'قفل به دلیل خرابی خودرو'
					   ,0
					   ,Null
					   ,Null
					   ,1
					   ,null
					   ,1
					   ,@carLine
					   ,null
					   ,1
					   ,null
					   ,null
					   ,@carCode
					   ,@smartCode)
			end
		end
		else
		begin
			select 0 as status,'درخواست لغو شما با موفقیت ثبت گردید'as msg
		end
		COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE 
            @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE(),
            @ErrorSeverity INT = ERROR_SEVERITY(),
            @ErrorState INT = ERROR_STATE();
		insert into  ebLogs.dbo.crashReport (saveDate,saveTime,type,eventName,error,appVersion) values (dbo.GetServerDate(),dbo.GetServerTime(),'SQL','Node_Api_Driver_Trip_Cancel',@ErrorMessage,@ErrorState)
		select 0 as status,'درخواست شما با اختلال همراه شده لطفا مجدد اقدام نمایید'as msg
    END CATCH
end