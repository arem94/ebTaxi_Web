Create proc [dbo].[Node_Api_Panel_News_View]
@userCode int,
@companyCode int,
@offset int = 0
as
begin
   SELECT [id]
      ,[name] as title
      ,[description] as content
      ,[picUrl] 
      ,[webLinkUrl]
      ,dbo.Node_2DateTime([startDate],[startTime]) as startDate
      ,dbo.Node_2DateTime([endDate],[endTime]) as endDate
	  ,case when dbo.Node_2DateTime([endDate],[endTime]) < getDate() then 1 else 0 end as isExpire
      ,[forDrivers]
      ,[forOperators]
      ,[forCustomers]
      ,[prioroty] as [priority]
      ,[insertUser]
      ,[insertDate]
      ,[editUser]
      ,[editDate]
      ,[startCode]
      ,[endCode]
  FROM [dbo].[Bulletin]
  order by id desc OFFSET isnull(@Offset,0) ROWS FETCH NEXT 20 ROWS ONLY

end


