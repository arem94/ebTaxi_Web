Create  proc [dbo].[Node_Api_Customer_Trip_Category]
	@userCode int,
	@phoneNumber varchar(11),
	@category int = -1
AS
BEGIN
	select 
	id,
	[name],
	[description],
	[image],
	forAnotherPersonOption,
	disposalOption,
	maxDestinationsCount
	from  tblCategories
	where isActive = 1
	and (ISNULL(@category,-1)=-1 or @category = id )
END
