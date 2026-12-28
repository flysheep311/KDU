# KDU — KingbaseES Data Unloader（金仓专用二次开发）

基于开源 PDU（PostgreSQL Data Unloader，Apache-2.0，上游提交
`dd2de51dc7a27b74a8b8c576fa494ac30cce1208`）二次开发，**只适配人大金仓
KingbaseES，不再支持原生 PostgreSQL**。上游说明见 `README.upstream.md`，
许可证与第三方声明见 `LICENSE` / `NOTICE`。

## 适配内容

- **金仓目录识别**：启动时校验 `SYS_VERSION`、`sys_wal/`、
  `global/sys_control`、`base/`、`global/`，原生 PG 目录
  （`PG_VERSION`/`pg_wal`/`pg_control`）直接拒绝。
- **双版本档位**（编译期选择，与 `SYS_VERSION` 严格匹配）：
  - `make KES=v8`：KingbaseES V8，`SYS_VERSION=12`。补齐 PG12 时代的
    系统目录布局（sys_database/sys_class/sys_attribute 前缀列）、
    TOAST 压缩头（vl_len+rawsize、仅 PGLZ）与外部 TOAST 指针解码。
  - `make KES=v9`（默认）：KingbaseES V9，`SYS_VERSION=14`。
  - 档位与数据目录不匹配时报错并提示应使用的 `make KES=...`。
- **金仓命名**：WAL 目录 `sys_wal`、表空间 `sys_tblspc`、
  `sys_filenode.map`、系统目录 `sys_database/sys_namespace/sys_class/
  sys_attribute/sys_type`、元数据文件 `sys_*.txt`、TOAST 前缀
  `sys_toast_`（兼容 `pg_toast_`）、系统模式过滤含
  `sys_catalog/sys_toast/sys_temp`。
- **配置**：`kdu.ini`，键名 `KINGBASE_DATA`、`ARCHIVE_DEST`、
  `KINGBASE_DATA_EXCLUDE`；环境变量 `KINGBASE_DATA`。
- **类型别名**：`number→numeric`、`binary_double→float8`、
  `binary_float→float4`、`nvarchar2/nchar→varchar`、`nclob→clob`、
  `raw→blob`、`long→clob`（上游已有 `varchar2/clob/blob/oradate`）。
- **构建**：无 liblz4 开发头文件时使用 `compat/lz4.h` 最小声明并链接
  系统 `liblz4.so.1`；有开发包时自动用 `-llz4`。

## 构建与使用

```bash
make KES=v9        # KingbaseES V9（SYS_VERSION=14）
# 或
make KES=v8        # KingbaseES V8（SYS_VERSION=12）
```

编辑 `kdu.ini`：

```ini
KINGBASE_DATA=/opt/Kingbase/ES/V9/data
ARCHIVE_DEST=/opt/Kingbase/ES/V9/archive
```

运行 `./kdu` 后命令与上游一致：`b;` 初始化元数据、`use <db>;`、
`set <schema>;`、`\l;` `\dn;` `\dt;`、`unload tab <table>;`、
`unload sch/ddl/copy;`、`scan <table>;`、`restore del/upd <TxID>;`。
工具对源数据目录只读；不要在数据目录内运行。

## 测试

```bash
bash tests/test_safe_input_boundaries.sh
bash tests/test_safe_metadata_scan.sh
bash tests/test_quoted_if_upper.sh
bash tests/test_kingbase_detect.sh ./kdu 14   # V9 档位；V8 用 12
```

`test_kingbase_detect.sh` 用合成目录验证：金仓目录被接受、原生 PG
目录被拒绝、版本档位不匹配被拒绝。

## 已知限制（重要）

- **未经真实金仓数据目录验证**：本机无 KingbaseES 实例与样本目录，
  V8/V9 档位依据 `SYS_VERSION` 公开记录（V8R6 为 12）与上游
  PG14 布局推导。金仓私有目录附加列、WAL 私有记录、Oracle/MySQL
  兼容模式的私有类型、加密 WAL/透明加密、16K/32K 数据块
  （当前仍按 8K 页面解析）都可能需要按真实样本再校准。
  上生产恢复前，务必先用脱敏样本目录做 unload/scan/restore 全流程回归。
- 若你的 V9 数据目录 `SYS_VERSION` 不是 14，请提供该文件内容与
  `sys_controldata` 输出，以便调整档位映射，不要改名冒充。
- dropscan 等上游标注 Pro/Enterprise 的功能保持上游现状，未做金仓专项验证。
