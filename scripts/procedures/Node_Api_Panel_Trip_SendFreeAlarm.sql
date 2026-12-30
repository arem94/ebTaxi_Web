Create proc [dbo].[Node_Api_Panel_Trip_SendFreeAlarm]
@tripCode int
as
begin
	declare @stCode int ,
		@tripType int,
		@eshCode int	
	select @stCode=stCode,@tripType=SerType,@eshCode=EshCode from Contacts where contid= @tripCode
	exec dbo.Node_Api_Core_TripAlarm_Insert_Free
		@tripCode ,
		@stCode  ,
		@tripType ,
		@eshCode 
	select 1 as status,'فرم با موفقيت آزاد گرديد' as msg


end
