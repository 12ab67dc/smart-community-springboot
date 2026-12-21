# Docker 部署说明

在本目录执行：

```powershell
docker compose up -d --build
```

首次启动会导入上一级目录的 `db.sql`，并创建两个持久化卷：

- `community_mysql_data`：MySQL 数据
- `community_uploads`：项目上传的图片和附件

访问地址：

- 前台：`http://localhost:8080/springboot224bf/front/front/index.html`
- 后台：`http://localhost:8080/springboot224bf/admin/admin/dist/index.html`

常用命令：

```powershell
docker compose ps
docker compose logs -f app
docker compose down
```

重新初始化为 `db.sql` 的演示数据（会删除容器数据库和上传文件）时，先确认没有需要保留的数据，再执行：

```powershell
docker compose down -v
docker compose up -d --build
```

默认数据库密码仅适用于本机演示；若部署到公网，先修改 `docker-compose.yml` 中的数据库密码，并在防火墙或反向代理后再开放访问。
