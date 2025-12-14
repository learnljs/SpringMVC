<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
  <title>用户数据分析平台</title>
  <style>
    :root {
      --page-bg: #f5f7fb;
      --card-bg: #ffffff;
      --accent: #2b59c3;
      --accent-strong: #1f3f8b;
      --text-primary: #1f2937;
      --text-secondary: #4b5563;
      --border: #e5e7eb;
      --shadow: 0 12px 28px rgba(31, 41, 55, 0.12);
    }

    * {
      margin: 0;
      padding: 0;
      box-sizing: border-box;
      font-family: 'Segoe UI', Roboto, 'Helvetica Neue', sans-serif;
    }

    body {
      background: var(--page-bg);
      color: var(--text-primary);
      min-height: 100vh;
      padding: 40px 20px;
    }

    .container {
      max-width: 1200px;
      margin: 0 auto;
    }

    .header-card {
      background-color: var(--card-bg);
      border-radius: 16px;
      padding: 40px 30px;
      margin-bottom: 40px;
      text-align: center;
      box-shadow: var(--shadow);
      border: 1px solid var(--border);
    }

    .header-card h1 {
      color: var(--accent);
      font-size: 2.5rem;
      margin-bottom: 15px;
      font-weight: 700;
    }

    .header-card p {
      color: var(--text-secondary);
      font-size: 1.05rem;
      max-width: 800px;
      margin: 0 auto;
    }

    .card-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
      gap: 30px;
    }

    .feature-card {
      background-color: var(--card-bg);
      border-radius: 12px;
      padding: 30px;
      box-shadow: var(--shadow);
      border: 1px solid var(--border);
      transition: transform 0.2s ease, box-shadow 0.2s ease;
      display: flex;
      flex-direction: column;
      align-items: center;
      text-align: center;
    }

    .feature-card:hover {
      transform: translateY(-4px);
      box-shadow: 0 16px 32px rgba(31, 41, 55, 0.16);
    }

    .feature-card h2 {
      color: var(--accent-strong);
      margin-bottom: 15px;
      font-size: 1.5rem;
      font-weight: 700;
    }

    .feature-card p {
      margin-bottom: 25px;
      line-height: 1.6;
      max-width: 360px;
      color: var(--text-secondary);
    }

    .btn-container {
      /* 按钮容器，确保按钮在卡片底部且居中 */
      margin-top: auto; /* 自动顶开上方内容，使按钮靠下 */
    }

    .btn {
      display: inline-block;
      background-color: var(--accent);
      color: white;
      padding: 12px 22px;
      border-radius: 8px;
      text-decoration: none;
      font-weight: 600;
      transition: background-color 0.2s ease;
      border: none;
      cursor: pointer;
      font-size: 1rem;
    }

    .btn:hover {
      background-color: var(--accent-strong);
    }
  </style>
</head>
<body>
<div class="container">
  <div class="header-card">
    <h1>用户数据分析平台</h1>
    <p>全方位分析用户行为数据，通过可视化图表与详细数据报表，助力业务智能决策</p>
  </div>

  <div class="card-grid">
    <!-- 数据图表分析卡片 -->
    <div class="feature-card">
      <h2>数据图表分析</h2>
      <p>多维度可视化图表，直观展示用户渠道分布、请求趋势、登录统计等核心数据</p>
      <div class="btn-container">
        <a href="${pageContext.request.contextPath}/charts" class="btn">进入分析</a>
      </div>
    </div>

    <!-- 用户详情数据卡片 -->
    <div class="feature-card">
      <h2>用户详情数据</h2>
      <p>查看完整用户明细，支持地区、渠道筛选，获取IMEI、登录时间、在线时长等详细信息</p>
      <div class="btn-container">
        <a href="${pageContext.request.contextPath}/detail?areaname=all&channelname=all" class="btn">查看详情</a>
      </div>
    </div>
  </div>
</div>
</body>
</html>
