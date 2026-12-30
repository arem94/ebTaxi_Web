Create trigger [dbo].[trg_Stregister] 
ON [dbo].[StRegister] 
FOR INSERT
as
insert into StRegisterTemp
 (
            [StRId]
           ,[TaxiCode]
           ,[StationCode]
           ,[StrIndate]
           ,[StrInTime]
           ,[StrOutDate]
           ,[StrOutTime]
           ,[Rezerved]
           ,[ExitType]
		   ,companyCode
		   ,smartCode
		   ,carCode
		   ,lineCode
		   ,reasonTurn
		   ,opChangeTurn
		   ,reqTime
		   ,regTime
) 
select 
            [StRId]
           ,[TaxiCode]
           ,[StationCode]
           ,[StrIndate]
           ,[StrInTime]
           ,[StrOutDate]
           ,[StrOutTime]
           ,[Rezerved]
           ,[ExitType]
		   ,companyCode
		   ,smartCode
		   ,carCode
		   ,lineCode
		   ,reasonTurn
		   ,opChangeTurn
		   ,reqTime
		   ,regTime
from inserted

declare @count int
--declare @date2 char(10)
select  @count=count(StRId) from StRegisterTemp 

if( @count>1000 ) 
begin
--  set @date2=dbo.FN_MiladiToShamsi(dateadd(dd,-2,getdate()))
--  delete from StRegisterTemp where StrIndate<=@date2
  delete from StRegisterTemp where StrOutDate is not null
end
