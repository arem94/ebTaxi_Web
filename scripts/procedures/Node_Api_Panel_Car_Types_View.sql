Create proc [dbo].[Node_Api_Panel_Car_Types_View]
@userCode int
as
begin

    SELECT [TCode] as carTypeCode
      ,[Tname] as carTypeName
      ,[otherId] as carCategoryCode
      ,[classCode]
      ,isnull([passengerCapacity],0) [passengerCapacity]
      ,isnull([degree],0) as degree
    FROM [CarType]

end