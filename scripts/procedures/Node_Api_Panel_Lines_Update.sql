Create proc [dbo].[Node_Api_Panel_Lines_Update]
@userCode int,
@lineName varchar(100),
@lineCode int,
@year_1 int,
@subscription_1 numeric(18,0),
@sa_1 numeric(18,0), --Subscription Alternate
@year_2 int,
@subscription_2 numeric(18,0),
@sa_2 numeric(18,0), --Subscription Alternate
@lineType int,
@activeDriverLogin tinyint,
@closeTripEnable tinyint,
@shareTripEnable tinyint,
@workInStationEnable tinyint,
@telServiceEnable tinyint,
@preCodeDriver int,
@companyCode int,
@extraFare int = null
as
begin
	declare @lineCount int = 0
	select @lineCount = count(*) from  Khat where KhCode = @lineCode
	if(@lineCount>0)
	begin
		 update Khat set KhName=@lineName
                  ,Mab=@subscription_1
                  ,Mab2=@subscription_2
				  ,Year1=@year_1
				  ,Year2=@year_2
				  ,komaki1=@sa_1
				  ,komaki2=@sa_2
				  ,activeLogin =@activeDriverLogin
				  ,closeTripEnable=@closeTripEnable
				  ,telServiceEnable=@telServiceEnable
				  ,shareTripEnable=@shareTripEnable
				  ,workInStationEnable=@workInStationEnable
				  ,lineType=@lineType
				  ,preCodeDriver=@preCodeDriver
				  ,companyCode= @companyCode
				  ,extraFare= @extraFare
				  where KhCode=@lineCode

		select 'با موفقیت ویرایش شد' as msg ,1 as status
	end
	else
	begin
		INSERT INTO [dbo].[Khat]
			   ([KhCode]
			   ,[KhName]
			   ,[Mab]
			   ,[Year1]
			   ,[Year2]
			   ,[Mab2]
			   ,[komaki1]
			   ,[komaki2]
			   ,lineType
			   ,activeLogin 
			   ,closeTripEnable
			   ,shareTripEnable
			   ,workInStationEnable
			   ,telServiceEnable
			   ,preCodeDriver
			   ,companyCode
			   ,extraFare
			   )
		 VALUES
			   (@lineCode
			   ,@lineName
			   ,@subscription_1
			   ,@year_1
			   ,@year_2
			   ,@subscription_2
			   ,@sa_1
			   ,@sa_2
			   ,@lineType
			   ,@activeDriverLogin 
			   ,@closeTripEnable
			   ,@shareTripEnable
			   ,@workInStationEnable
			   ,@telServiceEnable
			   ,@preCodeDriver
			   ,@companyCode
			   ,@extraFare
			   )
		select 'با موفقیت افزوده شد' as msg ,1 as status
	end
end

