create procedure [dbo].[GetDriverCodeFromMobile]
@mobile varchar(11)
as

begin
 declare @Result int

  select top 1 @Result=khat2
  from Khodro 
  left outer join CarKhat on(CarId=id)
  where  Khodro.MobGPS=@mobile and  ((CarKhat.ToDate is null)or(CarKhat.ToDate='1   /  /  '))
  select isnull(@Result,-1)  as resulte

end

