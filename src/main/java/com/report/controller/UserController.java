package com.report.controller;

import com.alibaba.fastjson.JSON;
import com.report.model.*;
import com.report.service.UserService;
import org.apache.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.Collections;

@Controller
@RequestMapping("/")
public class UserController {
    private static final Logger logger = Logger.getLogger(UserController.class);

    @Autowired
    private UserService userService;

    @RequestMapping(value = "login",produces = "text/html;charset=UTF-8")
    public @ResponseBody String login(){
        return "";
    }

    @RequestMapping("charts")
    public ModelAndView charts() {
        List<VAreaChannel> areaChannels = userService.getVAreaChannelAll();
        logger.info("[charts] v_area_channel rows: " + (areaChannels == null ? 0 : areaChannels.size()));

        // 汇总地区总量，保证中文地区名称在前端图表里正常显示
        Map<String, Integer> areaTotals = new LinkedHashMap<>();
        Set<String> areaLabels = new LinkedHashSet<>();
        Set<String> channelNames = new LinkedHashSet<>();
        // channel -> area -> num
        Map<String, Map<String, Integer>> channelAreaMap = new LinkedHashMap<>();
        for (VAreaChannel item : areaChannels) {
            if (item.getAreaname() == null) {
                continue;
            }
            areaLabels.add(item.getAreaname());
            if (item.getChannelname() != null) {
                channelNames.add(item.getChannelname());
                channelAreaMap
                        .computeIfAbsent(item.getChannelname(), k -> new LinkedHashMap<>())
                        .merge(item.getAreaname(), item.getNum(), Integer::sum);
            }
            areaTotals.merge(item.getAreaname(), item.getNum(), Integer::sum);
        }
        if (areaTotals.isEmpty()) {
            logger.warn("[charts] 无数据，回传空集合，前端将显示暂无数据提示");
        }

        List<Map<String, Object>> allAreaData = new ArrayList<>();
        for (Map.Entry<String, Integer> entry : areaTotals.entrySet()) {
            Map<String, Object> row = new HashMap<>();
            row.put("areaname", entry.getKey());
            row.put("num", entry.getValue());
            allAreaData.add(row);
        }

        List<Map<String, Object>> topNData = new ArrayList<>(allAreaData);
        topNData.sort((a, b) -> ((Integer) b.get("num")).compareTo((Integer) a.get("num")));
        if (topNData.size() > 10) {
            topNData = topNData.subList(0, 10);
        }

        // 多类别数据集（PC/手机/平板等）供前端多选
        List<Map<String, Object>> areaChannelDatasets = new ArrayList<>();
        for (String channel : channelNames) {
            Map<String, Integer> areaNumMap = channelAreaMap.getOrDefault(channel, new LinkedHashMap<>());
            List<Integer> dataPoints = new ArrayList<>();
            for (String area : areaLabels) {
                dataPoints.add(areaNumMap.getOrDefault(area, 0));
            }
            Map<String, Object> ds = new HashMap<>();
            ds.put("label", channel);
            ds.put("data", dataPoints);
            areaChannelDatasets.add(ds);
        }

        ModelAndView mad = new ModelAndView("charts");
        mad.addObject("allAreaData", JSON.toJSONString(allAreaData));
        mad.addObject("topNData", JSON.toJSONString(topNData));
        mad.addObject("areaLabels", JSON.toJSONString(areaLabels));
        mad.addObject("areaChannelDatasets", JSON.toJSONString(areaChannelDatasets));
        mad.addObject("channelNames", JSON.toJSONString(channelNames));
        return mad;
    }

    @RequestMapping("detail")
    public ModelAndView detail(@RequestParam(value = "areaname", defaultValue = "all") String areaname,
                               @RequestParam(value = "channelname", defaultValue = "all") String channelname) {
        String rawArea = areaname;
        String rawChannel = channelname;
        // 处理中文 GET 参数在 Tomcat 默认 ISO-8859-1 下被乱码的问题
        areaname = reEncodeUtf8(areaname);
        channelname = reEncodeUtf8(channelname);
        logger.info(String.format("[detail] areaname raw='%s' decoded='%s', channel raw='%s' decoded='%s'",
                rawArea, areaname, rawChannel, channelname));

        ModelAndView mad = new ModelAndView("detail");
        List<VUserDetail> details = userService.getDetail(areaname,channelname);
        int size = details == null ? 0 : details.size();
        logger.info(String.format("[detail] query result size=%d (decoded)", size));

        // 如果按解码值查询无结果，尝试用原始值再查一次，兼容奇怪的编码场景
        if (size == 0 && (!rawArea.equals(areaname) || !rawChannel.equals(channelname))) {
            List<VUserDetail> fallback = userService.getDetail(rawArea, rawChannel);
            int fallbackSize = fallback == null ? 0 : fallback.size();
            logger.info(String.format("[detail] fallback query with raw params size=%d", fallbackSize));
            if (fallbackSize > 0) {
                details = fallback;
                size = fallbackSize;
            }
        }

        // 兜底：如果依然无数据，则取全量结果在内存里用“解码+去空格+忽略大小写”做一次过滤，兼容数据库字符集或排序规则导致的匹配失败
        if (size == 0 && (!"all".equalsIgnoreCase(areaname) || !"all".equalsIgnoreCase(channelname))) {
            List<VUserDetail> allDetails = userService.getDetail("all", "all");
            details = filterInMemory(allDetails, areaname, channelname, rawArea, rawChannel);
            size = details.size();
            logger.info(String.format("[detail] in-memory fallback size=%d (after normalize)", size));
        }

        mad.addObject("userDetailList", details);

        // 下拉框：地区和渠道列表，保证中文选项不丢失
        List<VAreaChannel> areaChannelAll = userService.getVAreaChannelAll();
        List<VAreaChannel> areaList = new ArrayList<>();
        Set<String> areaNames = new LinkedHashSet<>();
        for (VAreaChannel item : areaChannelAll) {
            if (item.getAreaname() != null && areaNames.add(item.getAreaname())) {
                VAreaChannel area = new VAreaChannel();
                area.setAreaname(item.getAreaname());
                areaList.add(area);
            }
        }
        mad.addObject("areaList", areaList);
        mad.addObject("channelList", userService.getVChannelno());
        return mad;
    }

    /**
     * 将可能按 ISO-8859-1 解码的字符串重新转为 UTF-8，避免中文筛选参数匹配失败。
     */
    private String reEncodeUtf8(String value) {
        if (value == null) {
            return null;
        }
        String utf8 = new String(value.getBytes(StandardCharsets.ISO_8859_1), StandardCharsets.UTF_8);
        boolean originalHasCjk = containsCjk(value);
        boolean decodedHasCjk = containsCjk(utf8);
        boolean looksMojibake = containsMojibake(value);
        if (!originalHasCjk && decodedHasCjk) {
            return utf8;
        }
        if (looksMojibake && !value.equals(utf8)) {
            return utf8;
        }
        return value;
    }

    private boolean containsCjk(String value) {
        return value != null && value.codePoints()
                .anyMatch(cp -> Character.UnicodeScript.of(cp) == Character.UnicodeScript.HAN);
    }

    private boolean containsMojibake(String value) {
        if (value == null) {
            return false;
        }
        // 常见乱码字符片段：Ã æ å ç é 等，以及 � 替换符
        return value.chars().anyMatch(ch ->
                ch == 0xFFFD || // �
                        "Ãæåçéèêëàáâäíîïìóôöòúûüùñ".indexOf(ch) >= 0 ||
                        (ch >= 0xC0 && ch <= 0xFF));
    }

    /**
     * 在内存中用宽松匹配过滤（去空格、忽略大小写、尝试 UTF-8 解码），用于数据库编码异常时的兜底。
     */
    private List<VUserDetail> filterInMemory(List<VUserDetail> all, String areaDecoded, String channelDecoded, String rawArea, String rawChannel) {
        List<VUserDetail> result = new ArrayList<>();
        boolean needArea = areaDecoded != null && !"all".equalsIgnoreCase(areaDecoded);
        boolean needChannel = channelDecoded != null && !"all".equalsIgnoreCase(channelDecoded);
        List<VUserDetail> source = all == null ? Collections.emptyList() : all;
        for (VUserDetail item : source) {
            boolean areaOk = true;
            boolean channelOk = true;

            if (needArea) {
                String candidate = normalize(item.getAreaname());
                areaOk = equalsLoose(candidate, areaDecoded, rawArea);
            }
            if (needChannel) {
                String candidate = normalize(item.getChannelname());
                channelOk = equalsLoose(candidate, channelDecoded, rawChannel);
            }
            if (areaOk && channelOk) {
                result.add(item);
            }
        }
        return result;
    }

    private String normalize(String s) {
        if (s == null) return null;
        String trimmed = s.trim();
        String decoded = reEncodeUtf8(trimmed);
        return decoded.trim().toLowerCase();
    }

    private boolean equalsLoose(String candidate, String decoded, String raw) {
        if (candidate == null) return false;
        String targetDecoded = normalize(decoded);
        String targetRaw = normalize(raw);
        boolean matchDecoded = targetDecoded != null && (candidate.equals(targetDecoded) || candidate.contains(targetDecoded));
        boolean matchRaw = targetRaw != null && (candidate.equals(targetRaw) || candidate.contains(targetRaw));
        return matchDecoded || matchRaw;
    }

    @RequestMapping("index")
    public String index() {
        return "index";
    }

    public static void main(String args[]) {
        System.out.println("Hello World!");
        UserController User = new UserController();
        User.charts();
    }
}
