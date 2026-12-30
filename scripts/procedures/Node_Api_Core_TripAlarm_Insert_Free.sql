Create   proc [dbo].[Node_Api_Core_TripAlarm_Insert_Free]
@tripCode int,
@stCode int ,
@tripType int,
@eshCode int
AS
BEGIN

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
	'F',
	getDate()
	,null
	,@tripCode
	,getDate()
	,@stCode
	,@eshCode
	,@tripType
	,dbo.Node_GetPushMessage(@tripCode,0,0,0,'F')


END

