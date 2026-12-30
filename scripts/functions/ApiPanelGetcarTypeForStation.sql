Create FUNCTION [dbo].[ApiPanelGetcarTypeForStation](@taxiCode int)
RETURNS varchar(10)
AS
BEGIN
  declare @car varchar(10)=''

  declare @str1 varchar(300)=''
  declare @IsWoman tinyint
  declare @IsMobile tinyint

  declare @Jensiat tinyint

  if isnull(@taxiCode,0)>0
  begin
            select top 1  @Jensiat=Jensiat from khodro left outer join DrvCar on(Carcode=Id)
            left outer join CarKhat on(CarId=Id)
            left outer join Drivers on(ParNo=DrvCode)
            where Khat2=@taxiCode
            and KhatId=dbo.getBisimLine()
            and isnull(DrvCar.IsActive,1)=1 and DrvCar.Type=1 
            and ((CarKhat.ToDate is null)or(CarKhat.ToDate='1   /  /  '))

			if (isnull(@Jensiat,1)=2)
			  set @car='['+CAST(@taxiCode as varchar(8))+']'
            else
			  set @car=CAST(@taxiCode as varchar(8))
  end
  RETURN  @car

END


