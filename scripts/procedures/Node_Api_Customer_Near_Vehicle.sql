
create proc [dbo].[Node_Api_Customer_Near_Vehicle]
 @lat float
,@lng float
AS
BEGIN
	select distinct 
		isnull(cast( LatFloat as numeric(18,5)),0)lat,
		isnull(cast (LonFloat  as numeric(18,5)),0)lng,
		isnull(cast (bearing  as numeric(18,1)),0)bearing
		from Lastlatlon  
		where LatFloat<>0 
		and dbo.Distance(LatFloat,LonFloat,@lat,@lng)<1000
		and  dbo.APIDriverStatus(taxicod) in 
		(
		  select items from dbo.Split( dbo.getCustomerShowCarStatus(),',')
		)    
	 						
  return  
END


