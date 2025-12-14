<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>用户详情数据</title>
    <style>
        :root {
            --page-bg: #f5f7fb;
            --card-bg: #ffffff;
            --accent: #2b59c3;
            --accent-soft: #5c7ce6;
            --text-primary: #1f2937;
            --text-secondary: #4b5563;
            --border: #e5e7eb;
            --shadow: 0 12px 28px rgba(31, 41, 55, 0.12);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Roboto, sans-serif;
        }

        body {
            background: var(--page-bg);
            color: var(--text-primary);
            padding: 20px;
            min-height: 100vh;
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 20px;
        }

        .header {
            margin-bottom: 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
        }

        .header h1 {
            color: var(--accent);
            font-size: 2rem;
            padding: 10px 0;
            font-weight: 700;
        }

        .nav-links {
            display: flex;
            gap: 15px;
        }

        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 10px 18px;
            background-color: var(--card-bg);
            border-radius: 8px;
            border: 1px solid var(--accent);
            color: var(--accent);
            text-decoration: none;
            transition: all 0.2s ease;
            font-weight: 600;
            box-shadow: var(--shadow);
        }

        .back-link:hover {
            background-color: var(--accent);
            color: #fff;
        }

        .filter-container {
            background-color: var(--card-bg);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 20px;
            border: 1px solid var(--border);
            box-shadow: var(--shadow);
            overflow: hidden;
        }

        .filter-group {
            display: flex;
            align-items: center;
            gap: 15px;
            flex-wrap: wrap;
        }

        select {
            background-color: var(--card-bg);
            color: var(--text-primary);
            border: 1px solid var(--border);
            border-radius: 8px;
            padding: 10px 15px;
            min-width: 180px;
            box-shadow: inset 0 1px 2px rgba(0,0,0,0.04);
        }

        .query-btn {
            background-color: var(--accent);
            color: white;
            border: none;
            border-radius: 8px;
            padding: 10px 20px;
            cursor: pointer;
            font-weight: 600;
            transition: background-color 0.2s ease;
        }

        .query-btn:hover {
            background-color: var(--accent-soft);
        }

        .data-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            background-color: var(--card-bg);
            border-radius: 12px;
            border: 1px solid var(--border);
            box-shadow: var(--shadow);
            overflow: hidden;
        }

        .data-table th {
            background-color: var(--accent);
            color: white;
            padding: 12px 15px;
            text-align: left;
            font-weight: 600;
            border-bottom: 1px solid var(--accent);
        }

        .data-table th:first-child { border-radius: 11px 0 0 0; }
        .data-table th:last-child { border-radius: 0 11px 0 0; }

        .data-table td {
            padding: 12px 15px;
            border-bottom: 1px solid #eef2f7;
            color: var(--text-secondary);
        }

        .data-table tr:last-child td { border-bottom: none; }
        .data-table tr:last-child td:first-child { border-radius: 0 0 0 11px; }
        .data-table tr:last-child td:last-child { border-radius: 0 0 11px 0; }

        .data-table tr:hover td {
            color: var(--text-primary);
            background-color: #f0f4ff;
        }

        @media (max-width: 768px) {
            .filter-group {
                flex-direction: column;
                align-items: flex-start;
            }
            .data-table {
                font-size: 0.9rem;
            }
            .data-table th, .data-table td {
                padding: 8px 10px;
            }
        }
    </style>
</head>
<body>
<div class="container">
    <div class="header">
        <h1>用户详情数据</h1>
        <div class="nav-links">
            <a href="${pageContext.request.contextPath}/charts" class="back-link">← 返回图表分析</a>
            <a href="${pageContext.request.contextPath}/index" class="back-link">← 返回首页</a>
        </div>
    </div>

    <!-- 筛选器 -->
    <div class="filter-container">
        <form id="filterForm" class="filter-group" action="${pageContext.request.contextPath}/detail" method="get">
            <select id="areaSelect" name="areaname">
                <option value="all">所有地区</option>
                <c:forEach items="${areaList}" var="area">
                    <option value="${area.areaname}" <c:if test="${param.areaname == area.areaname}">selected</c:if>>${area.areaname}</option>
                </c:forEach>
            </select>

            <select id="channelSelect" name="channelname">
                <option value="all">所有渠道</option>
                <c:forEach items="${channelList}" var="channel">
                    <option value="${channel.channelname}" <c:if test="${param.channelname == channel.channelname}">selected</c:if>>${channel.channelname}</option>
                </c:forEach>
            </select>

            <button class="query-btn" type="submit">查询数据</button>
        </form>
    </div>

    <!-- 数据表格 -->
    <table class="data-table">
        <thead>
        <tr>
            <th>IMEI</th>
            <th>请求IP</th>
            <th>请求类型</th>
            <th>首次登录时间</th>
            <th>登录次数</th>
            <th>在线时间</th>
        </tr>
        </thead>
        <tbody>
        <c:forEach items="${userDetailList}" var="user">
            <tr>
                <td>${user.imei}</td>
                <td>${user.requestip}</td>
                <td>${user.requesttypename}</td>
                <td>${user.first_login_time}</td>
                <td>${user.log_times}</td>
                <td>${user.online_time}</td>
            </tr>
        </c:forEach>
        <c:if test="${empty userDetailList}">
            <tr>
                <td colspan="6" style="text-align: center; padding: 20px;">暂无数据</td>
            </tr>
        </c:if>
        </tbody>
    </table>
</div>

<script>
    // 保持键盘回车也能提交筛选
    document.getElementById('filterForm').addEventListener('keydown', function(e) {
        if (e.key === 'Enter') {
            e.preventDefault();
            this.submit();
        }
    });
</script>
</body>
</html>
