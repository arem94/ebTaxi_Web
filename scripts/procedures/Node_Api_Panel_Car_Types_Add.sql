Create proc [dbo].[Node_Api_Panel_Car_Types_Add]
 @userCode int
,@carTypeName varchar(50)
,@classCode int
,@passengerCapacity int
,@carTypeCode int = 0
,@degree int = 0
as
begin
	if(isnull(@carTypeCode,0) = 0)
		select @carTypeCode=max(TCode)+1 from [dbo].[CarType] 
	insert into [dbo].[CarType] (TCode,[Tname],[classCode],[passengerCapacity],degree) values (@carTypeCode,@carTypeName,@classCode,@passengerCapacity,@degree)
    select 1 as status ,'با موفقیت افزوده شد' as msg
end
