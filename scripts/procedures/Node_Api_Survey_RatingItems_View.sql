Create  PROCEDURE [dbo].[Node_Api_Survey_RatingItems_View](@refNum varchar(10))	
AS
BEGIN



  	  select 
	  rId
	  ,rName
	  ,rType
	  ,dbo.GetRatingItemStatus(rId,@refNum) as isActive
	  FROM RatingItems where isnull(isArchive,0) = 0

   

END




