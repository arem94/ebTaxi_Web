Create   PROCEDURE [dbo].[setBankeDoneReq](@resNum int,@status int)
as
begin
declare @amount int
declare @owner int
declare @userId int
declare @refNum varchar(500)
declare @bankReqId int

	SELECT @bankReqId=bankReqId
	FROM bankReq
	WHERE bankReqId = @resNum  and state='OK' and done=1

	if ISNULL(@bankReqId,0)=0 
	begin

		SELECT @amount=amount,@owner=owner,@refNum=refNum,@userId=userId
		FROM bankReq
		WHERE bankReqId = @resNum  


		UPDATE bankReq
		SET
		done = @status,
		finishDate = DBO.FN_MiladiToShamsi(GETDATE()),
		finishTime = convert (time,getdate())
		WHERE bankReqId = @resNum

		IF (@status=1)
		BEGIN	
			-- here must charge user 
			IF (@owner=0)
			begin
			  --charge customer
			  exec insertCustomerFinance @userId,0,@amount,1,0,@resNum,0
			end
			ELSE
			IF (@owner=1)
			begin
			--chare driver
			  exec insertDriverFinance @userId,0,@amount,1,0, @resNum,0
			end
			ELSE
			IF (@owner=2)
			begin
			--chare driver by panel
			  exec insertPanelFinance @userId,0,@amount,1,0, @resNum,0
			end
		END 
     end
end


