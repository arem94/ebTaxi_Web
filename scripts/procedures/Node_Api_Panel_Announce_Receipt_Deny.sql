create proc [dbo].[Node_Api_Panel_Announce_Receipt_Deny]
@userCode int,
@id int
as
begin
      update FishElamVariz set ReplyStatus=2 where Fid=@id
end




