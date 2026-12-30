Create proc [dbo].[Node_Api_Panel_Station_ChangeTurn]
 @userCode int	
,@driverCode int	
,@turnNumber int
As
Begin
	declare @timep varchar(8)
	declare @timeCur varchar(8)
	declare @datep varchar(10)
	declare @regTimeCur datetime2(7)
	declare @regTimeP datetime2(7)

	declare @resulte int=0
	declare @stCode int 
	declare @currentStrID int
	declare @carCode int
	declare @smartCode int
	
	select top 1 
		@currentStrID = stRId,
		@timeCur=StrInTime,
		@regTimeCur=regTime,
		@stCode= StationCode,
		@smartCode = smartCode,
		@carCode = carCode
	from StRegister
	where StrOutDate is null 
		and TaxiCode=@driverCode
	order by regTime desc
	
	


	--جهت همگام سازی داده های stRegister و stRegisterTemp
	--در بعضی مواقع خروح در جدول ثانویه زده نمیشود
	-- (-_-)
	--علت یافت نشد
	update StRegisterTemp set StrOutDate = t2.StrOutDate,StrOutTime = t2.StrOutTime
	from StRegisterTemp t1
	left outer join stRegister t2 on t1.stRid = t2.StRId 
	where t1.StrOutDate is null
		and t2.StrOutDate is not null 


	select
		@timep=StrInTime,@datep=StrIndate,@regTimeP = regTime
	from (
		select 
			ROW_NUMBER() over (order by regTime) as rowNum,* 
		from  StRegister
		where StrOutDate is null
			and StationCode=@stCode ) a
	where rowNum = @turnNumber


	update StRegister set StrOutDate=dbo.GetServerDate()
		 ,StrOutTime=dbo.GetServerTime()
		 ,ExitType=4
		  where StRId = @currentStrID
	
	update StRegisterTemp set StrOutDate=dbo.GetServerDate()
		 ,StrOutTime=dbo.GetServerTime()
		 ,ExitType=4
		  where StRId = @currentStrID

	IF(@turnNumber>0)
	BEGIN
		  if isnull(@timep,'') <>'' 
		  begin	

			if @regTimeP < @regTimeCur 
			begin     
				set @regTimeP = dateadd(second,-1,@regTimeP)

				insert into StRegister(StationCode,TaxiCode,StrIndate,StrInTime,RecTime,reasonTurn,opChangeTurn,smartCode,carCode,regTime)
				values(@stCode
				 ,@driverCode
				 ,@datep
				 ,dbo.Node_2Time(@regTimeP)
	    		 ,dbo.GetServerTime()
				 ,7
				 ,@userCode
				 ,@smartCode
				 ,@carCode
				 ,@regTimeP)

  				set @resulte=1
			end
			else
			if @regTimeP > @regTimeCur
			begin     
				set @regTimeP = dateadd(second,1,@regTimeP)
					
				insert into StRegister(StationCode,TaxiCode,StrIndate,StrInTime,RecTime,reasonTurn,opChangeTurn,smartCode,carCode,regTime)
					values(@stCode
				    ,@driverCode
				    ,@datep
				    ,dbo.Node_2Time(@regTimeP)
		   			,dbo.GetServerTime()
					,7
					,@userCode
					,@smartCode
					,@carCode
					,@regTimeP
				  ) 
				set @resulte=1
			end
		  end
	    insert into tblSms (receiver,msgText) values ('09018047700',concat('اولویت ',@driverCode, ' به نفر ',@turnNumber,' ایستگاه ', @stCode,' تغییر یافت'))

		select 1 as [status],'جابجای با موفقیت انجام شد' as msg,dbo.Node_GetStRegList(@stCode) as newTurn
	END
	ELSE
	BEGIN
		select  1 as [status],
		'حذف با موفقیت انجام شد' as msg,
		dbo.Node_GetStRegList(@stCode) as newTurn,
		dbo.Node_DriverCode2CarMobile(@driverCode) as drvMobile,
		'نوبت شما توسط اپراتور از ایستگاه حذف شد' as smsMsg

	END
end