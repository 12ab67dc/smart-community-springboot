<template>
  <div class="dashboard">
    <div class="welcome-banner">
      <div>
        <h2 class="banner-title">欢迎使用 {{ $project.projectName }}</h2>
        <p class="banner-sub">实时掌握社区住户、报修工单、投诉建议与车位运营概况</p>
      </div>
      <div class="banner-role">当前角色：{{ roleName || '管理员' }}</div>
    </div>

    <div class="kpi-grid">
      <div v-for="card in kpiCards" :key="card.key" class="kpi-card" @click="goTo(card.route)">
        <div class="kpi-top">
          <span class="kpi-label">{{ card.label }}</span>
          <span class="kpi-tag" :style="{ background: card.soft, color: card.color }">{{ card.tag }}</span>
        </div>
        <div class="kpi-value">{{ card.value }}</div>
        <div class="kpi-hint">点击进入管理 →</div>
      </div>
    </div>

    <div class="charts-grid">
      <div class="chart-card">
        <div class="chart-title">社区业务模块数据概览</div>
        <div ref="barChart" class="chart-box"></div>
      </div>
      <div class="chart-card">
        <div class="chart-title">服务与工单占比分析</div>
        <div ref="pieChart" class="chart-box"></div>
      </div>
    </div>
  </div>
</template>

<script>
import echarts from "echarts";
import router from "@/router/router-static";

export default {
  data() {
    return {
      roleName: "",
      barInstance: null,
      pieInstance: null,
      kpiCards: [
        {
          key: "kehu",
          label: "社区住户数",
          value: "--",
          tag: "住户档案",
          color: "#0f766e",
          soft: "rgba(15, 118, 110, 0.12)",
          route: "/kehu",
        },
        {
          key: "baoxiu",
          label: "在线报修单",
          value: "--",
          tag: "物业维修",
          color: "#d97706",
          soft: "rgba(217, 119, 6, 0.12)",
          route: "/zaixianbaoxiu",
        },
        {
          key: "tousu",
          label: "投诉与建议",
          value: "--",
          tag: "居民反馈",
          color: "#2563eb",
          soft: "rgba(37, 99, 235, 0.12)",
          route: "/tousujianyi",
        },
        {
          key: "chewei",
          label: "车位资源数",
          value: "--",
          tag: "车位管理",
          color: "#7c3aed",
          soft: "rgba(124, 58, 237, 0.12)",
          route: "/cheweixinxi",
        },
      ],
    };
  },
  mounted() {
    this.roleName = this.$storage.get("role") || "";
    this.init();
    window.addEventListener("resize", this.handleResize);
  },
  beforeDestroy() {
    window.removeEventListener("resize", this.handleResize);
    if (this.barInstance) this.barInstance.dispose();
    if (this.pieInstance) this.pieInstance.dispose();
  },
  methods: {
    init() {
      if (this.$storage.get("Token")) {
        this.$http({
          url: `${this.$storage.get("sessionTable")}/session`,
          method: "get",
        }).then(({ data }) => {
          if (data && data.code != 0) {
            router.push({ name: "login" });
          } else {
            this.loadStats();
          }
        });
      } else {
        router.push({ name: "login" });
      }
    },
    goTo(path) {
      if (path) this.$router.push({ path });
    },
    async fetchTotal(endpoint) {
      try {
        const res = await this.$http({
          url: `${endpoint}/page`,
          method: "get",
          params: { page: 1, limit: 1 },
        });
        if (res.data && res.data.code === 0 && res.data.data) {
          return Number(res.data.data.total || 0);
        }
      } catch (e) {
        // ignore if current role lacks permission
      }
      return null;
    },
    async loadStats() {
      const [kehu, baoxiu, tousu, chewei] = await Promise.all([
        this.fetchTotal("kehu"),
        this.fetchTotal("zaixianbaoxiu"),
        this.fetchTotal("tousujianyi"),
        this.fetchTotal("cheweixinxi"),
      ]);

      const vals = [
        kehu !== null ? kehu : 0,
        baoxiu !== null ? baoxiu : 0,
        tousu !== null ? tousu : 0,
        chewei !== null ? chewei : 0,
      ];

      this.kpiCards[0].value = kehu !== null ? kehu : "--";
      this.kpiCards[1].value = baoxiu !== null ? baoxiu : "--";
      this.kpiCards[2].value = tousu !== null ? tousu : "--";
      this.kpiCards[3].value = chewei !== null ? chewei : "--";

      this.$nextTick(() => {
        this.renderCharts(vals);
      });
    },
    renderCharts(vals) {
      if (this.$refs.barChart) {
        this.barInstance = echarts.init(this.$refs.barChart);
        this.barInstance.setOption({
          tooltip: { trigger: "axis" },
          grid: { left: 40, right: 20, top: 24, bottom: 32 },
          xAxis: {
            type: "category",
            data: ["社区住户", "在线报修", "投诉建议", "车位信息"],
            axisLine: { lineStyle: { color: "#cbd5e1" } },
            axisLabel: { color: "#475569" },
          },
          yAxis: {
            type: "value",
            splitLine: { lineStyle: { color: "#f1f5f9" } },
            axisLabel: { color: "#64748b" },
          },
          series: [
            {
              name: "数量",
              type: "bar",
              barWidth: 36,
              itemStyle: {
                color: "#0f766e",
                barBorderRadius: [6, 6, 0, 0],
              },
              data: vals,
            },
          ],
        });
      }

      if (this.$refs.pieChart) {
        this.pieInstance = echarts.init(this.$refs.pieChart);
        this.pieInstance.setOption({
          tooltip: { trigger: "item", formatter: "{b}: {c} ({d}%)" },
          legend: { bottom: 0, textStyle: { color: "#475569" } },
          color: ["#0f766e", "#f59e0b", "#2563eb", "#7c3aed"],
          series: [
            {
              name: "业务分布",
              type: "pie",
              radius: ["45%", "70%"],
              center: ["50%", "44%"],
              label: { show: false },
              data: [
                { value: vals[0], name: "社区住户" },
                { value: vals[1], name: "在线报修" },
                { value: vals[2], name: "投诉建议" },
                { value: vals[3], name: "车位信息" },
              ],
            },
          ],
        });
      }
    },
    handleResize() {
      if (this.barInstance) this.barInstance.resize();
      if (this.pieInstance) this.pieInstance.resize();
    },
  },
};
</script>

<style lang="scss" scoped>
.dashboard {
  padding: 20px;
  background: #f8fafc;
  min-height: calc(100vh - 100px);
}

.welcome-banner {
  background: linear-gradient(135deg, #0f172a 0%, #0f766e 100%);
  color: #ffffff;
  border-radius: 14px;
  padding: 24px 28px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 12px;
  margin-bottom: 20px;
}

.banner-title {
  margin: 0 0 6px;
  font-size: 22px;
  font-weight: 700;
}

.banner-sub {
  margin: 0;
  font-size: 13px;
  color: rgba(255, 255, 255, 0.8);
}

.banner-role {
  padding: 6px 14px;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.16);
  font-size: 13px;
  font-weight: 600;
}

.kpi-grid {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 16px;
  margin-bottom: 20px;
}

@media (max-width: 960px) {
  .kpi-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}

.kpi-card {
  background: #ffffff;
  border: 1px solid #e2e8f0;
  border-radius: 12px;
  padding: 18px 20px;
  cursor: pointer;
  transition: transform 0.18s ease, box-shadow 0.18s ease;
}

.kpi-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 20px rgba(15, 23, 42, 0.06);
}

.kpi-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 10px;
}

.kpi-label {
  font-size: 13px;
  color: #64748b;
  font-weight: 500;
}

.kpi-tag {
  padding: 2px 8px;
  border-radius: 999px;
  font-size: 11px;
  font-weight: 600;
}

.kpi-value {
  font-size: 28px;
  font-weight: 700;
  color: #0f172a;
  font-variant-numeric: tabular-nums;
  margin-bottom: 6px;
}

.kpi-hint {
  font-size: 12px;
  color: #0f766e;
}

.charts-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 16px;
}

@media (max-width: 960px) {
  .charts-grid {
    grid-template-columns: 1fr;
  }
}

.chart-card {
  background: #ffffff;
  border: 1px solid #e2e8f0;
  border-radius: 12px;
  padding: 18px 20px;
}

.chart-title {
  font-size: 15px;
  font-weight: 600;
  color: #0f172a;
  margin-bottom: 12px;
}

.chart-box {
  width: 100%;
  height: 300px;
}
</style>
