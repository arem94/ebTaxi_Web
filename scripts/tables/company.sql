	Alter table Company add [managerName] [varchar](50) NULL
	go
    Alter table Company add [managerFamily] [varchar](50) NULL
	go
    Alter table Company add [managerMobile] [varchar](11) NULL
	go
    Alter table Company add [address] [varchar](500) NULL
	go
    Alter table Company add [zipCode] [varchar](20) NULL
	go
    Alter table Company add [telNo] [varchar](11) NULL
	go
    Alter table Company add [faxNo] [nchar](10) NULL
	go
    Alter table Company add [email] [varchar](500) NULL
	go
    Alter table Company add [registerNo] [varchar](50) NULL
	go
    Alter table Company add [economyNo] [varchar](50) NULL
	go
    Alter table Company add [nationalCode] [varchar](20) NULL
	go
    Alter table Company add [isLegalPerson] [bit] NULL
    
	go
    Alter table Company add [isActive] [bit] NULL
	go
    Alter table Company add [saveTime] [dateTime2](7) NULL
	go
	Alter table Company add [archiveTime] [dateTime2](7) NULL