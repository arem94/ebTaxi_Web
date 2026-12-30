Create proc [dbo].[Node_Api_Panel_Physical_Action_Delete]
@actionCode int,
@companyCode int,
@userCode int

as
begin
	delete  from  [dbo].[tblPhysicalActions] where id = @actionCode
	select 'با موفقیت حذف شد' as msg, 1 as status

end