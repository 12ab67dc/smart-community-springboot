# 基于 Web 的智慧社区设计与实现（毕业设计）

本项目为基于 **Spring Boot + MyBatis-Plus + Shiro + MySQL + Vue** 的智慧社区管理系统，包含居民前台门户与物业/管理员后台管理系统。

## 目录结构

```text
.
├── springboot224bf/                             # Spring Boot 后端与前后端静态资源源码
│   ├── src/main/java/com/                       # Controller / Service / Dao / Entity / Config
│   ├── src/main/resources/application.yml       # 数据源与服务配置
│   ├── src/main/resources/admin/                # 后台管理前端（Vue）
│   ├── src/main/resources/front/                # 居民前台页面
│   ├── Dockerfile & docker-compose.yml          # Docker 容器化部署配置
│   └── pom.xml                                  # Maven 依赖配置
├── db.sql                                       # MySQL 初始化建表与测试数据脚本
├── 开题报告springboot076基于web的智慧社区.doc      # 毕业设计开题报告
├── 论文.doc                                     # 毕业论文正文
└── 说明文档.txt                                  # 运行说明
```

## 技术栈

- **后端**：Java 8、Spring Boot 2.2.2、MyBatis-Plus、Apache Shiro、MySQL 8 / 5.7
- **前端**：Vue（后台管理）、HTML / CSS / JavaScript（居民前台）
- **部署**：Maven、Docker / Docker Compose

## 快速启动

### 1. 初始化数据库
在 MySQL 中创建数据库 `springboot224bf`，并导入根目录下的 `db.sql`：

```sql
CREATE DATABASE IF NOT EXISTS springboot224bf DEFAULT CHARACTER SET utf8mb4;
```

### 2. 配置数据库连接
编辑 `springboot224bf/src/main/resources/application.yml`（默认支持通过环境变量 `DB_PASSWORD` 覆盖密码，本地默认 `123456`）：

```yaml
spring:
  datasource:
    url: jdbc:mysql://127.0.0.1:3306/springboot224bf?useUnicode=true&characterEncoding=utf-8&useJDBCCompliantTimezoneShift=true&useLegacyDatetimeCode=false&serverTimezone=GMT%2B8
    username: root
    password: ${DB_PASSWORD:123456}
```

### 3. 启动后端服务
在 `springboot224bf` 目录下运行：

```bash
./mvnw spring-boot:run
```

或使用 IDE（IntelliJ IDEA / Eclipse）直接运行主启动类。

### 4. 访问地址与默认账号
- **后台管理地址**：`http://localhost:8080/springboot224bf/admin/dist/index.html`
  - 默认管理员账号：`abo` / 密码：`abo`
- **居民前台地址**：`http://localhost:8080/springboot224bf/front/index.html`
