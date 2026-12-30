Create proc [dbo].[Node_Api_Panel_Stations_View]
@userCode int,
@companyCode int,
@lineCode int,
@stCode int,
@stName varchar(50)
as
begin
  SELECT  [stId] as stCode
      ,[stName]
      ,[White] as whiteTo
      ,[yellow] as yellowTo
      ,[Traffical] as traffical
      ,isnull([Lat],0) as lat
      ,isnull([Long],0) as lng
      ,[Dist] as radius 
      ,[MaxRegister]  as capacity
      ,[secondStation] as stAlt
      ,[enableForCancelCall] as cancelCall
      ,[enableForCancelAuto]  as autoCancel
      ,[enableAutoExit] as autoExit
      ,[outsideCity] as outOfCity
      ,[enableAutoService]
      ,[enableAutoFreeService]
      ,[enableAutoFreeService] as autoFreeService
      ,[pushSecond]
      ,[pushthird]
      ,[oddEven]
      ,[displayForDriver]
      ,[trafficalStartTime]
      ,[trafficalEndTime]
      ,[oddEvenStartTime]
      ,[oddEvenEndTime]
	  ,companyCode as companyCode
	  ,lineCode
	  ,politics  
	  ,tripFactorDesc
  FROM [Stations]
  where (isnull(@stCode,0)=0 or StId =@stCode)
  and (isnull(@stName,'')='' or [stName] like '%'+@stName+'%')
  and (dbo.Node_IsMemberOfCompany(@userCode,companyCode)=1)


  
  return 1
end