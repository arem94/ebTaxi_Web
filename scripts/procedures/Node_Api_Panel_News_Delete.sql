Create proc [dbo].[Node_Api_Panel_News_Delete]
@userCode int,
@id int
as
begin
	delete from [Bulletin] 
		   where id=@id
   
	select 1 as status ,'با موفقیت حذف شد' as msg
end