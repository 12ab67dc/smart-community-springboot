<template>
  <div class="login-page">
    <div class="login-brand">
      <div class="brand-badge">SMART COMMUNITY</div>
      <h1 class="brand-title">智慧社区管理平台</h1>
      <p class="brand-subtitle">
        集居民服务、物业报修、车位租售、投诉建议与社区公告于一体的数字化管理后台。
      </p>
      <div class="brand-features">
        <div class="feature-item">
          <span class="dot"></span>
          <span>工单全流程跟踪与统计分析</span>
        </div>
        <div class="feature-item">
          <span class="dot"></span>
          <span>社区信息与便民服务统一发布</span>
        </div>
        <div class="feature-item">
          <span class="dot"></span>
          <span>多角色权限隔离与安全会话管理</span>
        </div>
      </div>
    </div>

    <div class="login-panel">
      <el-form class="login-card" label-position="top">
        <div class="card-header">
          <h2 class="card-title">欢迎登录</h2>
          <p class="card-desc">请输入账号信息并选择登录角色</p>
        </div>

        <el-form-item label="用户名">
          <el-input
            v-model="rulesForm.username"
            placeholder="请输入用户名"
            prefix-icon="el-icon-user"
            @keyup.enter.native="login()"
          />
        </el-form-item>

        <el-form-item label="密码">
          <el-input
            v-model="rulesForm.password"
            type="password"
            placeholder="请输入密码"
            prefix-icon="el-icon-lock"
            show-password
            @keyup.enter.native="login()"
          />
        </el-form-item>

        <el-form-item label="登录角色" class="role-group">
          <el-radio-group v-model="rulesForm.role">
            <el-radio
              v-for="item in menus"
              v-if="item.hasBackLogin == '是'"
              :key="item.roleName"
              :label="item.roleName"
            >
              {{ item.roleName }}
            </el-radio>
          </el-radio-group>
        </el-form-item>

        <el-button type="primary" class="login-btn" @click="login()">
          立即登录
        </el-button>
      </el-form>
    </div>
  </div>
</template>

<script>
import menu from "@/utils/menu";

export default {
  data() {
    return {
      rulesForm: {
        username: "",
        password: "",
        role: "",
        code: "",
      },
      menus: [],
      tableName: "",
    };
  },
  mounted() {
    const menus = menu.list();
    this.menus = menus;
    const firstBackRole = menus.find((m) => m.hasBackLogin == "是");
    if (firstBackRole && !this.rulesForm.role) {
      this.rulesForm.role = firstBackRole.roleName;
    }
  },
  methods: {
    register(tableName) {
      this.$storage.set("loginTable", tableName);
      this.$router.push({ path: "/register" });
    },
    login() {
      if (!this.rulesForm.username) {
        this.$message.error("请输入用户名");
        return;
      }
      if (!this.rulesForm.password) {
        this.$message.error("请输入密码");
        return;
      }
      if (!this.rulesForm.role) {
        this.$message.error("请选择角色");
        return;
      }
      for (let i = 0; i < this.menus.length; i++) {
        if (this.menus[i].roleName == this.rulesForm.role) {
          this.tableName = this.menus[i].tableName;
        }
      }
      this.$http({
        url: `${this.tableName}/login?username=${this.rulesForm.username}&password=${this.rulesForm.password}`,
        method: "post",
      }).then(({ data }) => {
        if (data && data.code === 0) {
          this.$storage.set("Token", data.token);
          this.$storage.set("role", this.rulesForm.role);
          this.$storage.set("sessionTable", this.tableName);
          this.$storage.set("adminName", this.rulesForm.username);
          this.$router.replace({ path: "/index/" });
        } else {
          this.$message.error(data.msg);
        }
      });
    },
  },
};
</script>

<style lang="scss" scoped>
.login-page {
  min-height: 100vh;
  display: flex;
  background: #f8fafc;
}

.login-brand {
  flex: 1.1;
  background: linear-gradient(135deg, #0f172a 0%, #0f766e 100%);
  color: #ffffff;
  padding: 64px 56px;
  display: flex;
  flex-direction: column;
  justify-content: center;
}

.brand-badge {
  display: inline-block;
  align-self: flex-start;
  padding: 5px 12px;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.14);
  font-size: 12px;
  font-weight: 600;
  letter-spacing: 0.08em;
  margin-bottom: 20px;
}

.brand-title {
  margin: 0 0 16px;
  font-size: 36px;
  font-weight: 700;
  letter-spacing: -0.02em;
}

.brand-subtitle {
  margin: 0 0 36px;
  max-width: 460px;
  font-size: 15px;
  line-height: 1.7;
  color: rgba(255, 255, 255, 0.82);
}

.brand-features {
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.feature-item {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 14px;
  color: rgba(255, 255, 255, 0.9);
}

.dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: #34d399;
}

.login-panel {
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 32px;
}

.login-card {
  width: 100%;
  max-width: 400px;
  background: #ffffff;
  border: 1px solid #e2e8f0;
  border-radius: 16px;
  padding: 36px 32px;
  box-shadow: 0 10px 30px rgba(15, 23, 42, 0.06);
}

.card-header {
  margin-bottom: 24px;
}

.card-title {
  margin: 0 0 6px;
  font-size: 24px;
  font-weight: 700;
  color: #0f172a;
}

.card-desc {
  margin: 0;
  font-size: 13px;
  color: #64748b;
}

.login-card /deep/ .el-input__inner {
  height: 44px;
  line-height: 44px;
  border-radius: 8px;
  border-color: #cbd5e1;
}

.login-card /deep/ .el-input__inner:focus {
  border-color: #0f766e;
}

.role-group /deep/ .el-radio {
  margin-right: 16px;
}

.login-btn {
  width: 100%;
  height: 44px;
  margin-top: 8px;
  border-radius: 8px;
  font-size: 15px;
  font-weight: 600;
  background-color: #0f766e;
  border-color: #0f766e;
}

.login-btn:hover,
.login-btn:focus {
  background-color: #0d9488;
  border-color: #0d9488;
}

@media (max-width: 860px) {
  .login-brand {
    display: none;
  }
}
</style>
