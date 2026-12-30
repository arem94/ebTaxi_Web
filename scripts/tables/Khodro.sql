

alter table Khodro add trafficalValid tinyint null
go



alter table Khodro add oddEvenValid tinyint null
go




CREATE INDEX IX_khodro_companycode ON khodro (companyCode asc);

go


ALTER TABLE [dbo].[khodro] ADD  CONSTRAINT [DF_khodro_companyCode]  DEFAULT ((1)) FOR [companyCode]
GO



update Khodro set companycode=1 where companycode is null

go