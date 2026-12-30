Create  procedure [dbo].[Node_Api_Customer_Trip_Edit](
@tripCode int,
@tempTripCode int)
as
BEGIN

	declare @stopTime int
	declare @backToOrigin int
	declare @moreLoad int
	declare @morePeople int
	declare @price int
	declare @extraFare numeric(18,0)

	select @price=price, @stopTime= stopTime,@backToOrigin = isBackToOrigin,@moreLoad = isMoreLoad,@morePeople = isMorePeople, @extraFare=extraFare from tblTripRequestTemp where id = @tempTripCode
	update Contacts 
	set stoptime=@stopTime,Mabdef=@price,extraLoad = @moreLoad,extraPassenger = @morePeople ,backToOrigin= @backToOrigin, extraFare = @extraFare where contid=@tripCode

end




