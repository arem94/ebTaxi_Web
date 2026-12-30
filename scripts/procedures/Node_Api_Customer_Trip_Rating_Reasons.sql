Create procedure [dbo].[Node_Api_Customer_Trip_Rating_Reasons] (@uuid UniqueIdentifier)
as
begin
  	  select 
	  rId
	  ,rName
	  ,rType
	  FROM RatingItems where isnull(isArchive,0) = 0
	
end
