Create procedure [dbo].[Node_Api_Customer_Trip_Rating_V2] (
@uuid uniqueidentifier,
@rate int,
@reasons Reason READONLY,
@feedback varchar(500))
as
begin	
	 declare @reasonsStr varchar(100) = null
	 select @reasonsStr = concat((@reasonsStr+',' ),rCode) from @reasons
	 update Contacts set DriverScore=@rate,RatingItems=@reasonsStr,feedbackText=@feedback where uuid=@uuid
end
