Create proc [dbo].[Node_Api_Panel_Car_Types_Delete]
@userCode int
,@carTypeCode int = 0
as
begin
	delete from dbo.CarType where TCode = @carTypeCode
    select 1 as status ,'با موفقیت حذف گردید' as msg
end

