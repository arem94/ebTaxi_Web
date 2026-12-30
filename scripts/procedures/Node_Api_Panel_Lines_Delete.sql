Create  proc [dbo].[Node_Api_Panel_Lines_Delete]
@userCode int,
@lineCode int
as
begin
	
	delete from [dbo].[Khat]
          where khCode = @lineCode

	select 'با موفقیت حذف شد' as msg ,1 as status
end