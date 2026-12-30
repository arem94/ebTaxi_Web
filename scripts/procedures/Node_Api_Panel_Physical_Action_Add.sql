Create proc [dbo].[Node_Api_Panel_Physical_Action_Add]
@stCode int,
@title varchar(100),
@desc varchar(500),
@actionUrl varchar(500),
@companyCode int,
@userCode int

as
begin
	insert into tblPhysicalActions (
		[title],
		[desc],
		[actionUrl],
		[stCode] 
	)
	values (@title,@desc,@actionUrl,@stCode)	
	select 'با موفقیت افزوده شد' as msg, 1 as status
end