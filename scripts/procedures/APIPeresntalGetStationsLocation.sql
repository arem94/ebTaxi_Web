Create proc [dbo].[APIPeresntalGetStationsLocation]
@user int=0,				
@lat float=0 ,				
@lon float=0
AS
BEGIN
	declare @stCode int 
	declare @stName varchar(50) 
	declare @BackStatus int 
	declare @ErrSharh varchar(50) 

	set @BackStatus=1

	
	select @stCode=dbo.Node_FindSt(@lat,@lon,1,null)
    if (ISNULL(@stCode,0)=0)
	begin
		set @BackStatus=0
        set @ErrSharh='در این محدوده ایستگاهی وجود ندارد'
    end
	else
    select  @stName=StName from Stations where stid=@stCode
		
	
	select isnull(@stCode,0) stCode,isnull(@stName,'') stName,@BackStatus BackStatus,isnull(@ErrSharh,'') ErrSharh for json path , WITHOUT_ARRAY_WRAPPER
end

