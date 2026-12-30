Create proc [dbo].[Node_Api_Panel_News_Add]
@userCode int,
@companyCode int,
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
  INSERT INTO [dbo].[Bulletin]
           ([name]
           ,[description]
           ,[picUrl]
           ,[webLinkUrl]
           ,[startDate]
           ,[startTime]
           ,[endDate]
           ,[endTime]
           ,[forDrivers]
           ,[forOperators]
           ,[forCustomers]
           ,[prioroty]
           ,[insertUser]
           ,[insertDate]
 --          ,[editUser]
   --        ,[editDate]
           ,[startCode]
           ,[endCode])
     VALUES
           (@title
           ,@content
           ,@picUrl
           ,@webLinkUrl
           ,dbo.Node_2ShamsiDate(@startDate)
           ,dbo.Node_2Time(@startDate)
           ,dbo.Node_2ShamsiDate(@endDate)
           ,dbo.Node_2Time(@endDate)
           ,@forDrivers
           ,@forOperators
           ,@forCustomers
           ,@priority
           ,@userCode
           ,dbo.GetServerDate()
           ,@startCode
           ,@endCode
		   )

	if(@forDrivers=1)
		insert tblPush (receiver,msgText,sendTime,ttl,chanel)
		select driverCode,(select 0 as type , @content as msg for json path,without_array_wrapper),
		getDate(),15,'driver' from  tblActiveDriver where isActive = 1
		and driverCode > @startCode and driverCode < @endCode




	select 1 as status ,'با موفقیت وارد شد' as msg
end


