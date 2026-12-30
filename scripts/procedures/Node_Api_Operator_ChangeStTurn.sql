Create proc [dbo].[Node_Api_Operator_ChangeStTurn]
 @opCode int	
,@stCode int	
,@taxiCode int	
,@insteadTaxiCode int 	
As
Begin
	declare @timep varchar(8)
	declare @timeCur varchar(8)
	declare @datep varchar(10)
	declare @toTurn datetime2(7) 

	declare @resulte int=0
 
	--اخرین زمان ثبت ایستگاه راننده ای که به اولویت اماده
	select top 1 @timeCur=StrInTime from StRegister
	where StrOutDate is null and StationCode=@stCode and TaxiCode=@taxiCode


	update StRegister set StrOutDate=dbo.GetServerDate()
        ,StrOutTime=dbo.GetServerTime()
        ,ExitType=4
         where StrOutDate is null and StationCode=@stCode and  TaxiCode=@taxiCode

	update StRegisterTemp set StrOutDate=dbo.GetServerDate()
        ,StrOutTime=dbo.GetServerTime()
        ,ExitType=4
         where StrOutDate is null and StationCode=@stCode and  TaxiCode=@taxiCode
 
	--اخرین زمان راننده ای که قراره راننده به بالای او برود 
	select top 1 @timep=StrInTime,@datep=StrIndate,@toTurn = regTime from StRegister
	where StrOutDate is null and StationCode=@stCode and TaxiCode=@insteadTaxiCode

	  
	if isnull(@timep,'') <>'' 
	begin
		declare @t2 varchar(8)
		if @timep< @timeCur
		begin   
			--جابجایی به بالا
			set @toTurn = DateAdd(second,-1,@toTurn)
			set @t2 = dbo.Node_2Time(@toTurn)
			insert into StRegister(StationCode,TaxiCode,StrIndate,StrInTime,RecTime,reasonTurn,opChangeTurn,regTime)
				values(@stCode
			    ,@taxiCode
			    ,@datep
			    ,@t2
		  		,dbo.GetServerTime()
				,6
				,@opCode
				,@toTurn) 
			set @resulte=1
		end
		else if @timep> @timeCur
		begin  
			--جابجایی به پایین
			set @toTurn = DateAdd(second,1,@toTurn)
			set @t2 = dbo.Node_2Time(@toTurn)

			insert into StRegister(StationCode,TaxiCode,StrIndate,StrInTime,RecTime,reasonTurn,opChangeTurn,regTime)
				values(@stCode
			    ,@taxiCode
			    ,@datep
			    ,@t2
		  		,dbo.GetServerTime()
				,6
				,@opCode
				,@toTurn) 
			set @resulte=1
		end
	end
	select @resulte as result,'جابجای با موفقیت انجام شد' as msg
end