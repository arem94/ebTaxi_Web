Create proc [dbo].[Node_Api_Panel_News_Edit]
@userCode int,
@id int,
@title varchar(70),
@content varchar(3000),
@picUrl varchar(500),
@webLinkUrl varchar(500),
@startDate datetime2(7),
@endDate datetime2(7),
@forDrivers tinyint,
@forOperators tinyint,
@forCustomers tinyint,
@priority tinyint,
@startCode int,
@endCode int
as
begin
  update [Bulletin] set [name]=@title
           ,[description]=@content
           ,[picUrl]=@picUrl
           ,[webLinkUrl]=@webLinkUrl
           ,[startDate]=dbo.Node_2ShamsiDate(@startDate)
           ,[startTime]=dbo.Node_2Time(@startDate)
           ,[endDate]=dbo.Node_2ShamsiDate(@endDate)
           ,[endTime]=dbo.Node_2Time(@endDate)
           ,[forDrivers]=@forDrivers
           ,[forOperators]=@forOperators
           ,[forCustomers]=@forCustomers
           ,[prioroty]=@priority
           ,[editUser]=@userCode
           ,[editDate]=dbo.GetServerDate()
           ,[startCode]=@startCode
           ,[endCode]=@endCode
		   where id=@id
   
	select 1 as status ,'با موفقیت ویرایش شد' as msg
end