Create proc [dbo].[Node_Api_Panel_Financial_Driver_Delete]
@userCode int, -- taxicode
@mId int
as
begin
    delete from [dbo].[CreditDebit]    WHERE MId=@mId
    select 'با موفقیت حذف شد' as msg ,1 as status
end