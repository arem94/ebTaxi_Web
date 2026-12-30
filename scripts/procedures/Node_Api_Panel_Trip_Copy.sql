Create proc [dbo].[Node_Api_Panel_Trip_Copy]
@tripCode int
,@userId int
as
begin
    exec dbo.[Node_Api_Core_Trip_Copy] @tripCode,@userId,null,null

	--select 0 as status,'امکان رونوشت وجود ندارد' as msg
	select 1 as status,'فرم با موفقیت رونوشت گردید' as msg

end
