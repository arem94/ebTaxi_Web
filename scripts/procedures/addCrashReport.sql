create procedure [dbo].[addCrashReport](@usercode int,@type char(10),@eventName varchar(300),@error varchar(1000))
as
begin
  insert into [EbLogs].[dbo].[crashReport](	[usercode],
									[saveDate] ,
									[saveTime] ,
									[type] ,
									[eventName] ,
									[error])
                             values(@usercode,
							        dbo.FN_MiladiToShamsi(GETDATE()),
									CONVERT(time,GETDATE()),
							        @type,
									@eventName,
									@error
							         )

end


