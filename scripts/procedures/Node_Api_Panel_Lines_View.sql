Create proc [dbo].[Node_Api_Panel_Lines_View]
@userCode int,
@userCompanyCode int,
@lineName varchar(100) = null,
@lineCode int = null,
@lineType int = null,
@activeDriverLogin tinyint = 0,
@closeTripEnable tinyint = 0,
@shareTripEnable tinyint = 0,
@workInStationEnable tinyint = 0,
@telServiceEnable tinyint = 0
as
begin
  SELECT [KhCode] as lineCode
      ,[KhName] as lineName
      ,[Year1] as year_1
      ,[Year2] as year_2
      ,[Mab] as subscription_1
      ,[Mab2] as subscription_2
      ,[komaki1] as sa_1 
      ,[komaki2] as sa_2
      ,[otherId]
	  ,isnull(activeLogin,0) as activeDriverLogin
	  ,isnull(closeTripEnable,0) as closeTripEnable
	  ,isnull(telServiceEnable ,0) as telServiceEnable
	  ,isnull(shareTripEnable,0) as shareTripEnable
	  ,isnull(workInStationEnable,0) as workInStationEnable
	  ,lineType
	  ,preCodeDriver
	  ,companyCode
	  ,extraFare
  FROM [Khat]
  where (isnull(@workInStationEnable,0) = 0 or workInStationEnable=@workInStationEnable)
    and (isnull(@shareTripEnable,0) = 0 or shareTripEnable=@shareTripEnable)
    and (isnull(@telServiceEnable,0) = 0 or telServiceEnable=@telServiceEnable)
	and (isnull(@closeTripEnable,0) = 0 or closeTripEnable=@closeTripEnable)
	and (isnull(@activeDriverLogin,0) = 0 or activeLogin=@activeDriverLogin)
	and (isnull(@lineCode,0) = 0 or [KhCode]=@lineCode)
	and (isnull(@lineName,'') = '' or [KhName] like '%'+@lineName+'%')
	and (isnull(@lineType,0) = 0 or lineType=@lineType)
	and dbo.Node_IsMemberOfCompany(@userCode,companyCode)=1



	 
end