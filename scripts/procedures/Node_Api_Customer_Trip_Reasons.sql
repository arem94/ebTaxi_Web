Create procedure [dbo].[Node_Api_Customer_Trip_Reasons] 
as
begin
        select trId as trCode,trStr from tblTripReasons
end