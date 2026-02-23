package com.example.guetapp.util;

import android.util.Log;

/**
 * 统一日志工具，默认使用 "GUET" 标签。
 * 使用 guetLog() 可只传内容，或传入子标签与内容。
 */
public final class LogUtil {

    private static final String DEFAULT_TAG = "GUET_LOG";

    private LogUtil() {}

    /**
     * 使用默认标签 GUET 打印调试日志。
     *
     * @param msg 打印内容
     */
    public static void guetLog(String msg) {
        Log.d(DEFAULT_TAG, msg);
    }

    /**
     * 使用默认标签 GUET，并带上子标签与内容。
     * 输出格式为 [子标签] 内容，便于在 logcat 中按 GUET 过滤后区分模块。
     *
     * @param tag 子标签（如类名、模块名）
     * @param msg 打印内容
     */
    public static void guetLog(String tag, String msg) {
        Log.d(DEFAULT_TAG, "[" + tag + "] " + msg);
    }

    /**
     * 带子标签的 Info 级别日志。
     */
    public static void guetLogI(String tag, String msg) {
        Log.i(DEFAULT_TAG, "[" + tag + "] " + msg);
    }

    /**
     * 仅内容的 Info 级别日志。
     */
    public static void guetLogI(String msg) {
        Log.i(DEFAULT_TAG, msg);
    }

    /**
     * 带子标签的 Warning 级别日志。
     */
    public static void guetLogW(String tag, String msg) {
        Log.w(DEFAULT_TAG, "[" + tag + "] " + msg);
    }

    public static void guetLogW(String msg) {
        Log.w(DEFAULT_TAG, msg);
    }

    /**
     * 带子标签的 Error 级别日志。
     */
    public static void guetLogE(String tag, String msg) {
        Log.e(DEFAULT_TAG, "[" + tag + "] " + msg);
    }

    /**
     * 带子标签的 Error 日志，并打印异常。
     */
    public static void guetLogE(String tag, String msg, Throwable tr) {
        Log.e(DEFAULT_TAG, "[" + tag + "] " + msg, tr);
    }

    public static void guetLogE(String msg) {
        Log.e(DEFAULT_TAG, msg);
    }

    public static void guetLogE(String msg, Throwable tr) {
        Log.e(DEFAULT_TAG, msg, tr);
    }
}
