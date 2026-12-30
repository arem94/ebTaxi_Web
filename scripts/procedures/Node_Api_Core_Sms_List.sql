Create  proc [dbo].[Node_Api_Core_Sms_List]
as
begin
	declare @lastId int 
	select @lastId = max(id) from tblSms 

	select * from tblSms where id <= @lastId
	

	insert into tblSmsLogs 
	(receiver,msgText,sendDate) 
	select receiver,msgText,getDate() from  tblSms
	where id <= @lastId

	delete from tblSms	where id <= @lastId
	
end