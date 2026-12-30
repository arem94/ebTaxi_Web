CREATE   procedure [dbo].[getMobileDriver]
    (@taxiCode int)
as
Declare @Result varchar(11)
select top 1
    @Result=MobCar
from Khodro
    left outer join CarKhat on(CarId=id)
    inner join drvcar on (DrvCar.Carcode=CarKhat.CarId)
where  CarKhat.Khat2=@taxiCode and ((CarKhat.ToDate is null)or(CarKhat.ToDate='1   /  /  '))
    and DrvCar.Type=1 and DrvCar.IsActive=1
select isnull(@Result,'') result