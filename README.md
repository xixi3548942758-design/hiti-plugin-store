# HiTi 插件市场仓库

HiTi 设置 → HiTi插件 → 插件市场 读取的索引仓库。客户端只依赖两样东西：

- 仓库根目录的 [`index.json`](./index.json)（插件清单，客户端经 raw / jsDelivr 拉取）
- 清单里每条 `download` 指向的 zip 包（GitHub Release 附件）

## index.json 格式

```json
{
  "schema": 1,
  "name": "HiTi 插件市场",
  "updated": "2026-12-17",
  "plugins": [
    {
      "id": "hello_store",
      "title": "插件市场示例",
      "version": "1.0.0",
      "description": "一句话介绍",
      "author": "作者",
      "download": "https://github.com/<user>/hiti-plugin-store/releases/download/<tag>/<id>.zip",
      "sha256": "zip 包的 sha256（小写十六进制）",
      "size": 1234,
      "tags": ["示例"]
    }
  ]
}
```

| 字段 | 必填 | 说明 |
| --- | --- | --- |
| `id` | 是 | 插件标识，同时是安装后的 `addons/<id>/` 文件夹名，只允许字母 / 数字 / 下划线 / 连字符 |
| `title` | 否 | 显示名，缺省用 `id` |
| `version` | 是 | 版本号，如 `1.0.0` |
| `description` | 否 | 简介 |
| `author` | 否 | 作者 |
| `download` | 是 | zip 包下载地址（必须是 https） |
| `sha256` | 是 | zip 包的 sha256，客户端下载后强制校验 |
| `size` | 否 | zip 字节数，仅展示 |
| `tags` | 否 | 分类标签 |

## 插件包约定

zip 里放**插件文件夹的内容**（根目录直接是 `plugin.json`，或者只包一层 `<id>/`），至少包含：

- `plugin.json`：`name` 与清单里的 `id` 一致，`version` 与清单一致
- 纯界面插件（只有 `plugin.json` + `panels` 页面）不需要 dll；带能力的插件按 `addons/<插件>/<分类>/<单元>.dll` 放

## 发布一个插件

```powershell
# 1) 插件源目录放到 plugins/<id>/（含 plugin.json）
# 2) 打包：生成 dist/<id>.zip 并打印 index.json 条目（含 sha256 / size）
pwsh tools/pack.ps1 -Id <id> -Version 1.0.0
# 3) 在 GitHub 建 Release，tag 用 <id>-v<version>，把 dist/<id>.zip 作为附件上传
# 4) 把 pack 脚本打印的条目录进 index.json，提交推送
```

## 目录结构

```
index.json                 插件清单（客户端读取）
plugins/<id>/              插件源目录
tools/pack.ps1             打包 + 计算 sha256 + 输出 index.json 条目
dist/                      本地打包产物（已 gitignore，不进仓库）
```