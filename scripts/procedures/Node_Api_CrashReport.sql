Create procedure [dbo].[Node_Api_CrashReport](
 @stackTrace  varchar(max),
 @message varchar(max),
 @userCode int,
 @appVersion int,
 @packageName nvarchar(500),
 @osVersion int ,
 @brand varchar(50),
 @product varchar(50)

)
as
begin
insert into [ebLogs].[dbo].[crashReport](	[usercode],
									[saveDate] ,
									[saveTime] ,
									[type] ,
									[eventName],
									[error],
						
									[appVersion],
									[osVersion],
									[brand],
									[product],
									[packageName]

							)
                             values(@userCode,
							        dbo.FN_MiladiToShamsi(GETDATE()),
									CONVERT(time,GETDATE()),
							        'android',
									@message,
									@stackTrace,
									@appVersion,
									@osVersion,
									@brand,
									@product,
									@packageName
							         )
End



