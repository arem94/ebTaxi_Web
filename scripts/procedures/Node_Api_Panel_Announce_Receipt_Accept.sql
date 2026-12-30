create proc [dbo].[Node_Api_Panel_Announce_Receipt_Accept]
@userCode int,
@id int
as
begin
  declare @rateMoney numeric(18,3)
  select @rateMoney= (1/(dbo.GetCurrencyExchangeRate()) )
 
   INSERT INTO CreditDebit(FishNo,Mtype,CoCode,CarCode,SabtDate,sabttime,Mab,UserId,UserDate,VarizDate,Sharh,Khodcode,Plak)
   select peyGirCode
          ,2
		  ,1
		  ,CarCode
		  ,dbo.GetServerDate()
		  ,dbo.GetServerTime()
          ,floor(Amount*@rateMoney)
          ,@userCode
          ,dbo.GetServerDate()
          ,saveDate
          ,' بابت واريز اعلا م راننده شماره '+CAST(@id as varchar(15))+' ش ک '+KartNo
          ,Khodrocode
           ,''
          from FishElamVariz where Fid=@id

      update FishElamVariz set ReplyStatus=1 where Fid=@id

end


