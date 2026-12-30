

CREATE INDEX IX_UsersCallerIdLogs ON UsersCallerIdLogs (userId asc);

go


CREATE INDEX IX_UsersCallerIdLogs_SaveDate ON UsersCallerIdLogs (SaveDate desc);

go


Alter table UsersCallerId add queueNum varchar(30) null
go
Alter table UsersCallerIdLogs add queueNum varchar(30) null

GO
alter table UsersCallerId add [type] varchar(30) null