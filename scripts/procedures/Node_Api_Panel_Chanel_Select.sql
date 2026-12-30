Create proc [dbo].[Node_Api_Panel_Chanel_Select]
as
begin
	SELECT  [chId]
      ,[chName]
      ,[fromSt]
      ,[toSt]
      ,[fromSt2]
      ,[toSt2]
  FROM [Chanels]
end
