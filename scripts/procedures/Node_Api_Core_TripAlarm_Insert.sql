Create proc [dbo].[Node_Api_Core_TripAlarm_Insert]
@tripCode int,
@stCode int ,
@tripType int,
@eshCode int
AS
BEGIN
	declare @politics varchar(150) = null
	
	declare @autoFreeTripEnable tinyint = 0
	select @autoFreeTripEnable = FreeService from  Savabet
	
	select top 1 @politics = politics,
	@autoFreeTripEnable = (case when @autoFreeTripEnable = 1 then enableAutoFreeService else 0 end)
	from Stations 
	where StId = @stCode
	and isnull(politics,'')<>''

	--select  @politics = 'F' from ContactsTemp where contid = @tripCode and PcName = 'Mobile'

	if(@autoFreeTripEnable=0)
	begin
		set @politics = trim('-' from replace(@politics,'F2',''))
		set @politics = trim('-' from replace(@politics,'F1',''))
		set @politics = trim('-' from replace(@politics,'F',''))
	end

	declare @priod int
	select @priod = isnull(AutoServiceiDeadlineTimeT1,30) from savabet

	INSERT INTO [dbo].[tblTripAlarm]
           ([policy]
           ,[processTime]
           ,[sendTo]
           ,[tripCode]
		   ,[saveTime]
		   ,[stCode]
		   ,[eshCode]
		   ,[tripType]
		   ,pushMessage)
	Select	
	[value],
	dateadd(second,(ROW_NUMBER() OVER (ORDER BY (SELECT 1))-1)*@priod ,getDate())
	,null
	,@tripCode
	,getDate()
	,@stCode
	,@eshCode
	,@tripType
	,case when [value] in ('1','2','3','4','5','6','7','8') then null else dbo.Node_GetPushMessage(@tripCode,0,0,0,[value]) end
	from string_split(@politics,'-')
	where len(ltrim(rtrim([value]))) > 0 



END



