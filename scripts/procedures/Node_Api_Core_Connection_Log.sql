
Create proc [dbo].[Node_Api_Core_Connection_Log]
@code int,
@socketId varchar(100),
@chanel varchar(50),
@status int
AS
BEGIN
	declare @count int
	select @count = count(*) from tblSockets where code = @code
	if(@count>0)
	begin
		 UPDATE [dbo].[tblSockets]
		 SET
			  [socketId] = @socketId
			  ,[status] =@status
			  ,[chanel] = @chanel
			  ,[saveDate] = getDate()
		 WHERE code = @code
		  and (socketId = @socketId or @status = 1)
	end
	else
	begin

			INSERT INTO [dbo].[tblSockets]
				   ([code]
				   ,[socketId]
				   ,[status]
				   ,[chanel]
				   ,[saveDate])
			 VALUES
				   (@code
				   ,@socketId
				   ,@status
				   ,@chanel
				   ,GETDATE())
	end
    INSERT INTO [dbo].[tblSocketLogs]
           ([code]
           ,[socketId]
           ,[status]
           ,[chanel]
           ,[saveDate])
     VALUES
           (@code
           ,@socketId
           ,@status
           ,@chanel
           ,GETDATE())
			
END

