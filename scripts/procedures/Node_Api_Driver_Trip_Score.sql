Create proc [dbo].[Node_Api_Driver_Trip_Score]
 @driverCode Bigint
,@smartCode Bigint
,@carCode Bigint
,@tripCode int
,@score int
AS
BEGIN
	update Contacts set ScoreReasonID = @score  where contid = @tripCode 
	select 1 as status,'' as msg
end

