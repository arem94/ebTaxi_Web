Create proc [dbo].[selectFirstTaxi]
@SerId int , 
@StCode int ,
@Sex tinyint=0   -- 1- man  2 woman    0  not important   
AS
BEGIN
    declare @NextStation int 
    declare @nearTaxi int
	declare @iscall tinyint
	declare @mes varchar(1000)
    declare @Cartype int
    declare @enableAutoService tinyint
	declare @enableMultyQue tinyInt =0
	declare @que int =0
	declare @destst1 int
	declare @destst2 int
	select @destst1=isnull(St3,0),@destst2=isnull(stcode2,0) from contactstemp 
	
	select @enableMultyQue=isnull(EnableMultyQueInService,0) from Savabet
	
	select  @enableAutoService=dbo.IsEnableAutoService(@StCode)
	if isnull(@enableAutoService,0)=1
	begin
		select @iscall=case when isnull(userid,0)=0 then 0 else 1 end,@Cartype=Cartype,@que=isnull(qCode,0)   from contactsTemp where ContId=@SerId 
		set @nearTaxi=0
		declare @nextStr varchar(10)=''
   
		select @NextStation=isnull(secondStation,0) from Stations where StId=@StCode
		
		if @enableMultyQue=0
		  set @nearTaxi= dbo.[GetNearTaxiWithClassTraffic](@StCode,@destst1,@destst2,@Cartype,@sex)  
        else
          set @nearTaxi= dbo.GetNearTaxiWithClassQue( 0, 0,@StCode,@Cartype,@sex,@que)  
		
		if (ISNULL(@nearTaxi,0)=0) and (isnull(@NextStation,0)<>0)
		begin

			if @enableMultyQue=0
			  set @nearTaxi= dbo.GetNearTaxiWithClassTraffic(@NextStation,@destst1,@destst2,@Cartype,@sex)  
			else
			  set @nearTaxi= dbo.GetNearTaxiWithClassQue( 0, 0,@NextStation,@Cartype,@sex,@que)  
		end

		if (@nearTaxi<>0)
		begin
		   set @mes= dbo.getInfoPushService(@SerId)

			insert into AndroidMes(CarCode,Mobile,SendRecType,Message,SaveDate,SaveTime,IMEI,TaxiCode)
			values(@nearTaxi
			,'09'
			,3
			,@mes
			,dbo.FN_MiladiToShamsi(GETDATE())
			,convert(char(8),CONVERT(time,GETDATE()))
			,dbo.GetIMEITaxi(@nearTaxi)
			,@nearTaxi
			) 
			update contacts set WaitingAccept=1,PushTaxi1=@nearTaxi,ExpTime=dbo.NextSecond(convert(char(8),CONVERT(time,GETDATE())),dbo.GetAutoServiceDeadLineTime(1))
			,ExpTime2=dbo.NextSecond(convert(char(8),CONVERT(time,GETDATE())),dbo.GetAutoServiceDeadLineTime(1)+dbo.GetAutoServiceDeadLineTime(2))
			,ExpTimeAll=dbo.NextSecond(convert(char(8),CONVERT(time,GETDATE())),dbo.GetAutoServiceDeadLineTime(1)+dbo.GetAutoServiceDeadLineTime(2)+dbo.GetAutoServiceDeadLineTime(3))
      		where contid=@SerId
		 end   
    end
	declare @resulte varchar(500)

	

END


