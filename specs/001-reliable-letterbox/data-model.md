# 数据模型

| 对象.字段 | 语义与约束 |
|---|---|
| Letter.id | 创建时生成唯一标识，用于关联本地提醒。 |
| Letter.createdAt | 写入时刻，可在已开封详情显示。 |
| Letter.unlockAt | 新信的未来开封时刻，按分钟保存；旧信时间保持原值。 |
| Letter.title | 新信保存去掉首尾空白后的非空标题。 |
| Letter.textContent | 可为空，无录音时须包含至少一个非空白字符。 |
| Letter.audioPath | 空字符串代表无附件；新录音存文件名，旧本机路径按最后一级文件名定位。 |
| Letter.isOpened | 首次进入正文时显式保存；到期后已读信件可直接进入详情。 |
| Reminder.identifier | 与 Letter.id 对应，信件成功删除后取消。 |

封存、可开封和已读区段由开封时间与已读状态推导。
