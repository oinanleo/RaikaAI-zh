# RaikaAI-zh

[kouzen-neo/raikaai](https://github.com/kouzen-neo/raikaai) 的中文版。每天自动检查上游有没有新版本，有就以中文重新编译一个 APK 发到 Releases。

- 上游源码只做中文化，功能一个字没动。
- 每天 UTC 03:20 跑一次（北京时间 11:20），也可以手动点 Actions → Run workflow。
- 出包 tag 形如 `v0.5.5-zh-xxxxxxxx`（后 8 位是词典指纹），同一套源码只出一次。
- **签名和官方版不一样**：装之前要先卸掉官方的 RaikaAI；以后每个中文包都能直接覆盖升级。

## 文件

| 文件 | 说明 |
|---|---|
| `i18n/dict.tsv` | 硬编码文案的英文 → 中文对照表（791 条） |
| `i18n/strings.xml` | 中文的 `res/values/strings.xml`（112 条） |
| `i18n/apply.pl` | 对上游源码打中文补丁的脚本（可重复跑） |
| `.github/workflows/zh-build.yml` | 拉上游 → 打补丁 → 编译 → 发 Release |

## 本地产出

```
perl i18n/apply.pl <上游源码根目录>
```
