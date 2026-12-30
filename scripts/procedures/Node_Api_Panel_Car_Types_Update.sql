Create proc [dbo].[Node_Api_Panel_Car_Types_Update]
 @userCode int
,@carTypeName varchar(50)
,@classCode int
,@passengerCapacity int
,@carTypeCode int = 0
,@degree int = 0
as
begin
	
	update [dbo].[CarType] set 
	passengerCapacity=@passengerCapacity,
	classCode=@classCode,
	Tname=@carTypeName,
	Degree = @degree
	where 
	TCode=@carTypeCode

    select 1 as status ,'با موفقیت ویرایش شد' as msg
end



