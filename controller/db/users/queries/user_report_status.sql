SELECT		TOP 15 startTime,
					lockTime,
					isnull(lockStatusCode, 0) AS lockStatusCode,
					isnull(lockStatusDesc, 'فعال') AS lockStatusDesc,
					blockedBy,
					unblockedBy,
					isnull(blockingReason, 'فعال') AS blockingReason,
					t1.user04 AS blockedByName,
					t2.user04 AS unblockedByName
FROM		ManageTaxi.dbo.userStatus
			LEFT OUTER JOIN
			ManageTaxi.dbo.users AS t1
			ON blockedBy = t1.user01
			LEFT OUTER JOIN
			ManageTaxi.dbo.users AS t2
			ON unblockedBy = t2.user01
			LEFT OUTER JOIN
			ManageTaxi.dbo.UserBlockReason
			ON lockStatusCode = id
WHERE		userCode = @userCode
ORDER BY	id DESC;