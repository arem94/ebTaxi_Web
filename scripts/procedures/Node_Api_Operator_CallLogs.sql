Create proc [dbo].[Node_Api_Operator_CallLogs]
@opCode int			
As
Begin
  	declare @cityCode varchar(3)

	select @cityCode=ltrim(rtrim(PerCodeCity)) from savabet

	declare @opVoiceUrl varchar(500) =null
	declare @enableListenCall tinyint = 0

	select @enableListenCall = enableListenCall from ManageTaxi.dbo.Users where user01 = @opCode

	if @enableListenCall= 1
	begin
		select @opVoiceUrl= opVoiceUrl from Savabet
	end


   
  SELECT  top 10
      (case when len(telNo)=8 then isnull(@cityCode,'')+telNo else '0'+telNo end ) as   telNo
      ,case when isnull(voipId,'') ='' then '' else concat( @opVoiceUrl,voipId) end as voipUrl
      ,[saveDate]
      ,[saveTime]
      ,[voipId]
	  ,userId as opCode
	  ,a.user04 as opName
  FROM [dbo].[UsersCallerIdLogs]
  left outer join ManageTaxi.dbo.Users as a on userId= user01

	 
  where userId =@opCode 
    	 and [saveDate] = dbo.GetServerDate()
	 
	order by  id desc
	
    
end




