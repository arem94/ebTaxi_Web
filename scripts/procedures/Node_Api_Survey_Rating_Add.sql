Create PROCEDURE [dbo].[Node_Api_Survey_Rating_Add] 
@refNum varchar(10)
,@rate int
,@ratingItems varchar(30)
,@feedbackText varchar(200)
AS
BEGIN   

  update Contacts set DriverScore=@Rate,RatingItems=@RatingItems,feedbackText=@feedbackText where encryptId=@refNum

END