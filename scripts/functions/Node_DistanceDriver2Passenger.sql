Create FUNCTION [dbo].[Node_DistanceDriver2Passenger]( @driverCode int , @latPassenger numeric(18,6) ,@lngPassenger numeric(18,6))
RETURNS int
begin 

   declare @carlat float
   declare @carlon float
   declare @distance int 
  
   select @carlat=cast(Lat as Float),@carlon=cast(Lon as Float) from Lastlatlon where taxicod=@driverCode


   set @distance=100000

   set @latPassenger=isnull(@latPassenger,0)
   set @lngPassenger=isnull(@lngPassenger,0)
   set @carlat=isnull(@carlat,0)
   set @carlon=isnull(@carlon,0)

   if ((@latPassenger<>0) and (@lngPassenger<>0) and (@carlat<>0) and (@carlon<>0) )
   begin
      
	  set @distance=dbo.Distance(@latPassenger,@lngPassenger,@carlat,@carlon)
	  set @distance=isnull(@distance,100000)
   end 

  return @distance
end
