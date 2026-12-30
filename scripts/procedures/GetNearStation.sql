Create  proc [dbo].[GetNearStation]

@Lat float ,
@Lon float,
@UserCode int,
@BackStatus int OUTPUT
AS
BEGIN
  declare @Temp int

  set @BackStatus=0
  declare @Lati float = 0
  declare @Lngi float = 0
  select @Lati = lat , @Lngi = lon from Lastlatlon where taxicod = @UserCode
  if @BackStatus=0 
  begin
      select @Temp=dbo.Node_FindSt(@Lati,@Lngi,0,null)
	 if (ISNULL(@Temp,0)=0)
        set @BackStatus=-2

	set @backStatus = @Temp	 
  end

End

