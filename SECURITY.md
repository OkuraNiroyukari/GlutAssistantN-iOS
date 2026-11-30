# Security Policy

## 不要提交的内容

- 真实学号、密码、Cookie
- `.env`、`key.properties`、`.jks` / `.keystore`
- Apple 签名证书、Provisioning Profile
- Sentry Auth Token、GitHub Token

仓库的 `.gitignore` 已默认排除上述文件。如果不小心提交过，请立即修改教务密码，并使用 `git filter-repo` 或 BFG 清理历史。

## 报告问题

如果发现安全问题，请不要公开提交 Issue；可以通过项目官网 <https://nano71.com/gan> 联系作者。
