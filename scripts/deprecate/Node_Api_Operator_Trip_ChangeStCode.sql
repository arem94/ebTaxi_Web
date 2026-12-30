Create proc [dbo].[Node_Api_Operator_Trip_ChangeStCode]
@opCode int,
@tripCode int,
@stCode int,
@newAddr varchar(200)=''
AS
BEGIN
	declare @moshCode int
    declare @lastSt int
    declare @taxicode int
	declare @mes varchar(50)
	declare @sertpe int
	declare @res int
	declare @changeStOp int
	declare @Eshcode int
	declare @StCorrect int = 0
	declare @tripStatus int
	DECLARE @newMoshCode INTEGER = null
	declare @d1StCode int = 0
	declare @callTime char(8)
	set @res=0
	set @mes='خطا در تغییر ایستگاه'
   
	select  
	@tripStatus = [status],
	@lastSt = stcode,
	@taxicode=isnull(taxicode,0),
	@sertpe=SerType ,
	@moshCode=MoshCode,
	@Eshcode = EshCode,
	@StCorrect = isnull(isStCorrect,0),
	@changeStOp = isnull(changeStOp,0),
	@d1StCode = stCode2,
	@callTime = contTime
	from Contacts 
	left outer join Moshtarek on moshId = MoshCode
	where ContId=@tripCode   



	if(@tripStatus=6)
	begin
		update tblWrongStReport set checked = getDate() where tripCode = @tripCode
		select @tripCode = contId from Contacts where copyTripCode = @tripCode
	end

	if @sertpe=3 
	  set @sertpe=1
	else
	if @sertpe=2 
	  set @sertpe=2
	else
	  set @sertpe=0
    
	declare @lastAddress varchar(300)
	declare @lastSt2 int 
	declare @moshtel varchar(11) 


	declare @isArc int
	select @isArc = IsArc from Moshtarek where MoshId = @moshCode

	if((@StCorrect=0 or (@StCorrect>0 and @changeStOp = 0)) and @isArc = 0)
	begin
		if (@lastSt<>@stCode)
		begin
	
			set @res=1
			set @mes='تغییر ایستگاه با موفقیت انجام شد'
			
			DECLARE @OPERATORAUTOCALCCAHRGE INT
			DECLARE @VALIDOPANSWERFORPAYMENT INT
	  
			SELECT 
			@OPERATORAUTOCALCCAHRGE=OPERATORAUTOCALCCAHRGE,
			@VALIDOPANSWERFORPAYMENT=VALIDOPANSWERFORPAYMENT FROM SAVABET
			IF( ISNULL(@OPERATORAUTOCALCCAHRGE,0)=1) AND(@VALIDOPANSWERFORPAYMENT=0)
			BEGIN
				EXEC OPERATORSETCREDITDEBITSERVICE @OPCODE,@OPCODE,3,@TRIPCODE,0,0,'',1
			END


			
			declare @newCalcDistance int = 0
			select @newCalcDistance = dbo.Distance(ost.Lat,ost.Long,dst.Lat,dst.Long) from  (select  @stCode as ostCode,@d1StCode as dst1Code) as t1
			left outer join Stations ost on ost.StId = ostCode
			left outer join Stations dst on dst.StId = dst1Code
 


 			
			declare @distanceFromLast2NewSt int = 0
			select @distanceFromLast2NewSt = dbo.Distance(ost.Lat,ost.Long,dst.Lat,dst.Long) from  (select  @stCode as ostCode,@lastSt as lastSt) as t1
			left outer join Stations ost on ost.StId = ostCode
			left outer join Stations dst on dst.StId = lastSt
 

			declare @internalDistance int = 0
			select @internalDistance = internalDistance from Savabet
    


			--اگر خودرویی داشته باشد
			if(isnull(@taxicode,0)<>0)
			begin
				
				
				--اگر راننده ای در ایستگاه جدید نباشد
				declare @isExistDriverInSt int = 0
				select @isExistDriverInSt = count(*) from  StRegisterTemp 
				where stationCode = @stCode
				and StrOutTime is null 
				and (StrInTime < @callTime or @callTime is null)

				declare @isDriverRequestWrongST int = 0 
				select @isDriverRequestWrongST = case when driverCode = @taxiCode then 1 else 0 end from tblWrongStReport where tripCode = @tripCode

				--چک میشود در صورت وجود راننده در ایستگاه اصلاح شده سفر لغو میشود وگرنه فقط ادرس و ایستگاه اصلاح میگردد
				if(@isExistDriverInSt>0 or @distanceFromLast2NewSt > @internalDistance or @isDriverRequestWrongST = 1)
				begin
					--سفر داده شده به راننده به دلیل اشتباه بودن ایستگاه از راننده لغو میشود
					update Contacts set
						status=6 
						,dest='سفر داده شده به راننده به دلیل اشتباه بودن ایستگاه از راننده لغو میشود'
						,Finished=1
						,Finishdate=dbo.FN_MiladiToShamsi(GETDATE())
						,FinishTime=convert(char(8),CONVERT(time,GETDATE()))
						,cancelType = 3
						,cancelTypeDrv = null
						,cancellerOpCode = @opCode
						where contid=@tripCode
					declare @driverMobile varchar(11)

					select @driverMobile = dbo.Node_DriverCode2CarMobile(taxiCode) from ContactsTemp where contId = @tripCode

					insert into tblSms (receiver,msgText) values (@driverMobile, 'همکار گرامی ایستگاه سفر اشتباه بود بنابراین سفر برای شما لغو و در ایستگاه درست مجدد ارسال گردید. در صورت سوار نمودن مهمان تعرفه باید به همکار اعزام شده پرداخت نمایید')

					exec [dbo].[Node_Api_Core_TripAlarm_Cancel] @tripCode = @tripCode		

					--راننده به اولویت خودش بازمیگردد
					declare @strId int = 0

					select @strId = strId from  StRegister where tripCode = @tripCode and taxiCode = @taxicode
					if isnull(@strId,0)<>0
					begin
						INSERT INTO StRegister(TaxiCode,StationCode,StrIndate,StrInTime,companyCode,lineCode,smartCode,carCode,reasonTurn,opChangeTurn,regTime)
						select  @taxicode,StationCode,StrIndate,StrInTime,companyCode,lineCode,smartCode,carCode,5,@opCode,regTime
						from StRegister where StRId=isnull(@strId,0)
					end
				

					--چک میشود که آدرس جدید وارد شده است یا خیر
					if isnull(@moshCode,0)<>0 
					begin
				
						--ادرس های قبلی به دلیل اشتباه بودن ادرس طبق گفته اپراتور بایگانی میشود
						select @lastAddress = MoshAddr,@lastSt2 = lastSt ,@moshtel=moshTel from Moshtarek where moshId= @moshCode
						update Moshtarek set isArc = 2 where @moshtel=moshTel and @lastSt2 = lastSt and MoshAddr like '%'+@lastAddress+'%'

						--برای ذخیره لاگ تغییرات یک رکورد جدید در مشترک اضافه میشود
						insert into Moshtarek (moshtel,moshName,moshAddr,moshZang,moshZone,userId,userDate,isArc,LastSt,CarType,SharhSabet,isStCorrect)
						select moshtel,moshName,MoshAddr,moshZang,moshZone,1,dbo.GetServerDate(),0,@stCode,CarType,SharhSabet,1 from Moshtarek where moshId = @moshCode
						
						
						SELECT @newMoshCode = @@IDENTITY

						if rtrim(ltrim(isnull(@newAddr,'')))<>''
						begin
							update Moshtarek set MoshAddr=@newAddr where moshid=@newMoshCode 
						end
					end

					--سفر با اطلاعات جدید کپی میشود
					DECLARE	@newTripCode int
					exec @newTripCode = dbo.[Node_Api_Core_Trip_Copy] @tripCode,1,@stCode,@newMoshCode

					update Contacts set
						changeStOp = @opCode,
						changeStTime =getDate(),
						changeAddrOp = case when @newMoshCode = @moshCode then changeAddrOp else @opCode end 
					where contId  = @newTripCode
				end	
				else
				begin
					--چک میشود که آدرس جدید وارد شده است یا خیر
					if isnull(@moshCode,0)<>0 
					begin
						--ادرس های قبلی به دلیل اشتباه بودن ادرس طبق گفته اپراتور بایگانی میشود
						select @lastAddress = MoshAddr,@lastSt2 = lastSt ,@moshtel=moshTel from Moshtarek where moshId= @moshCode
						update Moshtarek set isArc = 2 where @moshtel=moshTel and @lastSt2 = lastSt and MoshAddr like '%'+@lastAddress+'%'
						update Contacts set stCode = @stCode ,
						changeStOp = @opCode,
						changeStTime =getDate(),
						calcDistance = @newCalcDistance
						where contid = @tripCode 
					end
				end

			end
			else
			begin
				if rtrim(ltrim(isnull(@newAddr,'')))<>''
				begin
					if isnull(@moshCode,0)<>0 
					begin
					  select @lastAddress = MoshAddr,@lastSt2 = lastSt ,@moshtel=moshTel from Moshtarek where moshId= @moshCode
					  update Moshtarek set isArc = 2 where @moshtel=moshTel and @lastSt2 = lastSt and MoshAddr like '%'+@lastAddress+'%' and moshId<> @moshCode
					  update Moshtarek set MoshAddr=@newAddr,LastSt=@stCode,isStCorrect = isnull(isStCorrect,0)+1 where moshid=@moshCode 
					end
					update Contacts set StCode = @stCode,changeStOp=@opCode ,changeAddrOp =@opCode ,calcDistance = @newCalcDistance
					where ContId=@tripCode
				end 
				else
				begin
					if isnull(@moshCode,0)<>0 
					begin
						select @lastAddress = MoshAddr,@lastSt2 = lastSt ,@moshtel=moshTel from Moshtarek where moshId= @moshCode
						update  Moshtarek set isArc = 2 where @moshtel=moshTel and @lastSt2 = lastSt and MoshAddr like '%'+@lastAddress+'%' and moshId<> @moshCode
						update Moshtarek set LastSt=@stCode,isStCorrect = isnull(isStCorrect,0)+1 where moshid=@moshCode 
					end
					update Contacts set StCode =@stCode
					 ,calcDistance = @newCalcDistance
					,changeStOp=@opCode 
					,changeStTime =getDate()
					where ContId=@tripCode
				end

				exec dbo.Node_Api_Core_TripAlarm_Insert 
					@tripCode = @tripCode,
					@stCode = @stCode,
					@tripType = @sertpe ,
					@eshCode = @Eshcode
			end


			

		end
		else
		begin
			if rtrim(ltrim(isnull(@newAddr,'')))<>''
			begin
				if isnull(@moshCode,0)<>0 
				begin
				  update Moshtarek set
				  MoshAddr=@newAddr
				  where moshid=@moshCode 

				  set @mes='فرم با موفقیت به روز گردید'
				  set @res=1
				end
			end 
		end
	end
	else
	begin
		set @res=0
		set @mes='تغییر ایستگاه توسط فرد دیگری انجام شده است'
	end

	update tblWrongStReport set checked = getDate() where tripCode = @tripCode
	select @res as [status],@mes as msg
end