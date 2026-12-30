Create proc [dbo].[Node_Api_Voip_OpInfo]
@sipCode varchar(11),
@opCode int = 0
AS
BEGIN
		select user05 as mobile,user01 as opCode , userSip,passSip , user04 as opName 
		from  ManageTaxi.dbo.Users 
		where User01 = @opCode
		or (isnull(@opCode,0)=0 and userSip = @sipCode )
		or( isnull(@sipCode,'') = '' and isnull(@opCode ,0) =0)
end     

