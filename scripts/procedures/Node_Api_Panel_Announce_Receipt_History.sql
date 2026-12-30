create  proc [dbo].[Node_Api_Panel_Announce_Receipt_History]
@userCode int,
@driverCode int,
@carCode int,
@varizDate char(10)
as
begin
 select top 5 FishNo
 ,CarCode as driverCode
 ,Mab as amountinRial 
 ,varizDate
 ,sharh
  from CreditDebit where Mtype=2 and CarCode=@driverCode
        and Khodcode=@carCode
        and Khodcode=@carCode
		and varizDate=@varizDate
        order by SabtDate desc

end


