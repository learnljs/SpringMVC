<!DOCTYPE html>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>数据图表分析</title>
    <!-- 先尝试 CDN，失败则回退到本地 /js/chart.js -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script>
        if (typeof Chart === 'undefined') {
            document.write('<script src="${pageContext.request.contextPath}/js/chart.js"><\\/script>');
        }
    </script>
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
            font-family: 'Segoe UI', Roboto, 'Helvetica Neue', sans-serif;
            color: var(--text-primary);
        }

        body {
            background: var(--page-bg);
            padding: 24px;
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 12px;
        }

        .header {
            margin-bottom: 26px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
        }

        .header h1 {
            color: var(--accent);
            font-size: 2rem;
            font-weight: 700;
        }

        .nav-links {
            display: flex;
            gap: 12px;
        }

        .back-link, .detail-link {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 10px 16px;
            background-color: var(--card-bg);
            border-radius: 8px;
            border: 1px solid var(--accent);
            color: var(--accent);
            text-decoration: none;
            transition: all 0.2s ease;
            font-weight: 600;
            box-shadow: var(--shadow);
        }

        .back-link:hover, .detail-link:hover {
            background-color: var(--accent);
            color: #fff;
        }

        .chart-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(540px, 1fr));
            gap: 22px;
            margin-bottom: 24px;
        }

        .chart-container {
            background-color: var(--card-bg);
            border-radius: 14px;
            box-shadow: var(--shadow);
            padding: 18px;
            border: 1px solid var(--border);
        }

        .chart-container h3 {
            color: var(--accent);
            margin-bottom: 14px;
            font-size: 1.1rem;
            font-weight: 700;
        }

        .chart-box {
            height: 360px;
        }

        @media (max-width: 1200px) {
            .chart-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 768px) {
            .chart-box {
                height: 280px;
            }
        }
    </style>
</head>
<body>
<div class="container">
    <div class="header">
        <h1>用户数据分析图表</h1>
        <div class="nav-links">
            <!-- 返回首页按钮 -->
            <a href="${pageContext.request.contextPath}/index" class="back-link">← 返回首页</a>
            <!-- 查看详情按钮 -->
            <a href="${pageContext.request.contextPath}/detail?areaname=all&channelname=all" class="detail-link">查看用户详情 →</a>
        </div>
    </div>

    <!-- 图表网格（已移除设备类型筛选模块） -->
    <div class="chart-grid">
        <!-- 1. 柱状图（地区分布） -->
        <div class="chart-container">
            <h3>地区分布统计（柱状图）</h3>
            <div class="chart-box">
                <canvas id="barChart"></canvas>
            </div>
        </div>

        <!-- 2. 折线图（地区趋势） -->
        <div class="chart-container">
            <h3>地区趋势分析（折线图）</h3>
            <div class="chart-box">
                <canvas id="lineChart"></canvas>
            </div>
        </div>

        <!-- 3. 饼图（地区占比） -->
        <div class="chart-container">
            <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;">
                <h3>地区占比分布（饼图）</h3>
                <select id="pieDeviceSelect" style="border:1px solid var(--border);border-radius:8px;padding:6px 10px;">
                </select>
            </div>
            <div class="chart-box">
                <canvas id="pieChart"></canvas>
            </div>
        </div>

        <!-- 4. Top N统计 -->
        <div class="chart-container">
            <h3>地区用户数量Top N（横向柱状图）</h3>
            <div class="chart-box">
                <canvas id="topNChart"></canvas>
            </div>
        </div>
    </div>
</div>

<script>
    // 从后端获取数据（直接使用全量数据，无需筛选）
    // 兜底：后端未传值时用空数组，避免 JS 语法错误
    const allData = <c:out value="${empty allAreaData ? '[]' : allAreaData}" escapeXml="false"/>; // 全量地区数据
    const topNData = <c:out value="${empty topNData ? '[]' : topNData}" escapeXml="false"/>; // Top N数据
    const areaLabels = <c:out value="${empty areaLabels ? '[]' : areaLabels}" escapeXml="false"/>;
    const areaChannelDatasets = <c:out value="${empty areaChannelDatasets ? '[]' : areaChannelDatasets}" escapeXml="false"/>;
    const channelNames = <c:out value="${empty channelNames ? '[]' : channelNames}" escapeXml="false"/>;

    const chartReady = typeof Chart !== 'undefined';
    const hasData = Array.isArray(allData) && allData.length > 0;

    // 简单诊断日志
    console.log('Chart loaded:', chartReady ? Chart.version : 'missing');
    console.log('allData size:', Array.isArray(allData) ? allData.length : 'not array');
    console.log('topNData size:', Array.isArray(topNData) ? topNData.length : 'not array');

    if (!chartReady || !hasData) {
        console.warn('charts page: chartReady=', chartReady, 'hasData=', hasData);
        document.querySelectorAll('.chart-box').forEach(box => {
            box.innerHTML = '<div style="color:#2b59c3;text-align:center;padding:60px;">未获取到数据或图表库未加载</div>';
        });
    }

    // 图表主题配置
    Chart.defaults.color = '#1f2937';
    Chart.defaults.borderColor = '#e5e7eb';
    Chart.defaults.font.family = "'Segoe UI', sans-serif";

    // 亮色数组
    const palette = ['#5b8def', '#f6a04d', '#7ed6ff', '#6ad69b', '#f48fb1', '#a78bfa', '#9ad5ff'];
    const brightColors = ['#4facfe', '#7f5af0', '#ff2d55', '#ffd60a', '#34c759', '#ff9500', '#5856d6'];

    let selectedChannels = new Set(channelNames);
    function getChannelColor(label, idx) {
        return palette[idx % palette.length];
    }

    // 饼图 tooltip：兼容 Chart.js v4（ctx.raw/parsed）和 v2（tooltipItem, data），避免新语法导致语法错误
    function getPieTooltipLabel(ctx, data) {
        // v3/v4: 单个 context 对象
        if (ctx && typeof ctx === 'object' && ctx.hasOwnProperty('raw')) {
            var ds = (ctx.chart && ctx.chart.data && ctx.chart.data.datasets)
                ? ctx.chart.data.datasets[ctx.datasetIndex]
                : null;
            var rawVal = (ds && ds.data && ds.data.length > ctx.dataIndex)
                ? ds.data[ctx.dataIndex]
                : null;
            var val = rawVal != null
                ? rawVal
                : (ctx.raw != null ? ctx.raw
                    : (ctx.parsed != null ? ctx.parsed
                        : (ctx.formattedValue != null ? ctx.formattedValue : 0)));
            var label = ctx.label || '';
            return label + '：' + val;
        }
        // v2: label(tooltipItem, data)
        if (ctx && data) {
            var v2Label = (data.labels && data.labels[ctx.index]) || '';
            var v2ds = Array.isArray(data.datasets) ? data.datasets[ctx.datasetIndex] : null;
            var v2Val = v2ds && Array.isArray(v2ds.data) ? v2ds.data[ctx.index] : 0;
            return v2Label + '：' + v2Val;
        }
        return '';
    }

    function computeFilteredAreaTotals() {
        const totals = new Array(areaLabels.length).fill(0);
        areaChannelDatasets.forEach((ds, idx) => {
            if (!selectedChannels.has(ds.label)) return;
            ds.data.forEach((val, i) => totals[i] += val);
        });
        return totals.map((num, i) => ({ areaname: areaLabels[i], num }));
    }

    function computeDeviceTotals() {
        const deviceTotals = [];
        channelNames.forEach((name, idx) => {
            const ds = areaChannelDatasets.find(d => d.label === name);
            const sum = ds ? ds.data.reduce((a, b) => a + b, 0) : 0;
            deviceTotals.push({ label: name, num: sum, color: getChannelColor(name, idx) });
        });
        return deviceTotals;
    }

    function renderDeviceFilters() {
        const wrap = document.getElementById('deviceFilters');
        if (!wrap) return;
        wrap.innerHTML = '';
        channelNames.forEach(name => {
            const id = `chk-${name}`;
            const label = document.createElement('label');
            label.style.display = 'inline-flex';
            label.style.alignItems = 'center';
            label.style.gap = '6px';
            label.style.color = 'var(--text-secondary)';
            label.innerHTML = `<input type="checkbox" id="${id}" value="${name}" checked style="transform:scale(1.1);" /> ${name}`;
            wrap.appendChild(label);
            label.querySelector('input').addEventListener('change', (e) => {
                if (e.target.checked) {
                    selectedChannels.add(name);
                } else {
                    selectedChannels.delete(name);
                }
                updateCharts();
            });
        });
    }

    // 1. 柱状图初始化（使用选中设备的数据）
    let barChart;
    function initBarChart() {
        const ctx = document.getElementById('barChart').getContext('2d');
        const labels = areaLabels;
        const datasets = areaChannelDatasets
            .filter(ds => selectedChannels.has(ds.label))
            .map((ds, idx) => {
                const color = getChannelColor(ds.label, idx);
                return {
                    label: ds.label,
                    data: ds.data,
                    backgroundColor: color + '80',
                    borderColor: color,
                    borderWidth: 1.6,
                    borderRadius: 4
                };
            });

        if (barChart) barChart.destroy();

        barChart = new Chart(ctx, {
            type: 'bar',
            data: {
                labels: labels,
                datasets: datasets
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    x: {
                        title: { display: true, text: '地区' },
                        grid: { color: 'rgba(31, 41, 55, 0.08)' },
                        ticks: { color: '#1f2937' }
                    },
                    y: {
                        title: { display: true, text: '用户数量' },
                        beginAtZero: true,
                        grid: { color: 'rgba(31, 41, 55, 0.08)' },
                        ticks: { color: '#1f2937' }
                    }
                }
            }
        });
    }

    // 2. 折线图初始化（使用选中设备的数据）
    let lineChart;
    function initLineChart() {
        const ctx = document.getElementById('lineChart').getContext('2d');
        const labels = areaLabels;
        const palette = ['#5c7ce6', '#ff8c00', '#2db7f5', '#52c41a', '#eb2f96'];
        const datasets = areaChannelDatasets
            .filter(ds => selectedChannels.has(ds.label))
            .map((ds, idx) => {
                const color = getChannelColor(ds.label, idx);
                return {
                    label: ds.label,
                    data: ds.data,
                    borderColor: color,
                    backgroundColor: color + '26',
                    tension: 0.3,
                    fill: true,
                    pointBackgroundColor: color,
                    pointBorderColor: '#ffffff',
                    pointRadius: 5
                };
            });

        if (lineChart) lineChart.destroy();

        lineChart = new Chart(ctx, {
            type: 'line',
            data: {
                labels: labels,
                datasets: datasets
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    x: {
                        title: { display: true, text: '地区' },
                        grid: { color: 'rgba(31, 41, 55, 0.08)' },
                        ticks: { color: '#1f2937' }
                    },
                    y: {
                        title: { display: true, text: '用户数量' },
                        beginAtZero: true,
                        grid: { color: 'rgba(31, 41, 55, 0.08)' },
                        ticks: { color: '#1f2937' }
                    }
                }
            }
        });
    }

    // 3. 饼图初始化（使用全量数据）
    let pieChart;
    function initPieChart() {
        const ctx = document.getElementById('pieChart').getContext('2d');
        const selected = document.getElementById('pieDeviceSelect')?.value || channelNames[0] || '';
        const ds = areaChannelDatasets.find(d => d.label === selected) || { data: [] };
        const labels = areaLabels;
        const values = (ds.data || []).map(v => Number(v) || 0);

        if (pieChart) pieChart.destroy();

        pieChart = new Chart(ctx, {
            type: 'pie',
            data: {
                labels: labels,
                datasets: [{
                    data: values,
                    backgroundColor: labels.map((_, idx) => palette[idx % palette.length] + 'cc'),
                    borderColor: '#1e293b',
                    borderWidth: 1.2
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { position: 'right', labels: { color: '#1f2937', padding: 15 } },
                    tooltip: {
                        backgroundColor: 'rgba(17,17,17,0.92)',
                        titleColor: '#ffffff',
                        bodyColor: '#ffffff',
                        borderColor: '#000000',
                        callbacks: {
                            title: function(ctx) {
                                return ctx[0].label || '';
                            },
                            label: getPieTooltipLabel
                        }
                    }
                }
            }
        });
    }

    // 4. Top N图表初始化
    let topNChart;
    function initTopNChart() {
        const ctx = document.getElementById('topNChart').getContext('2d');
        // 按地区汇总求出排序
        const totalsByArea = computeFilteredAreaTotals();
        const sortedAreas = [...totalsByArea].sort((a, b) => b.num - a.num);
        const labels = sortedAreas.map(item => item.areaname);

        // 为每个设备生成一个数据集，保持地区顺序一致
        const datasets = areaChannelDatasets.map((ds, idx) => {
            const color = getChannelColor(ds.label, idx);
            const data = labels.map(area => {
                const areaIdx = areaLabels.indexOf(area);
                return ds.data[areaIdx] || 0;
            });
            return {
                label: ds.label,
                data: data,
                backgroundColor: color + '66',
                borderColor: color,
                borderWidth: 1.2,
                borderRadius: 4
            };
        });

        if (topNChart) topNChart.destroy();

        topNChart = new Chart(ctx, {
            type: 'bar',
            data: {
                labels: labels,
                datasets: datasets
            },
            options: {
                indexAxis: 'y',
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { position: 'top' },
                },
                scales: {
                    x: {
                        title: { display: true, text: '用户数量' },
                        grid: { color: 'rgba(31, 41, 55, 0.08)' },
                        ticks: { color: '#1f2937' }
                    },
                    y: {
                        title: { display: true, text: '地区' },
                        grid: { color: 'rgba(31, 41, 55, 0.08)' },
                        ticks: { color: '#1f2937' }
                    }
                }
            }
        });
    }

    // 页面加载初始化所有图表（无需筛选逻辑）
    window.onload = function() {
        if (chartReady && hasData) {
            // 饼图设备下拉
            const pieSelect = document.getElementById('pieDeviceSelect');
            if (pieSelect) {
                channelNames.forEach(name => {
                    const opt = document.createElement('option');
                    opt.value = name;
                    opt.textContent = name;
                    pieSelect.appendChild(opt);
                });
                pieSelect.addEventListener('change', initPieChart);
            }
            initBarChart();
            initLineChart();
            initPieChart();
            initTopNChart();
        }
    };
</script>
</body>
</html>
