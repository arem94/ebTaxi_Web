create   FUNCTION [dbo].[GetDistancFromTravelRoute](@serviceCode int)
RETURNS int
AS
BEGIN
   declare @distanceRoute int
   select  @distanceRoute=distance from travelRoute where serviceId =@serviceCode
   return isnull(@distanceRoute,0)
END

