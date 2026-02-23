package com.example.guetapp.util;

import android.content.Context;
import android.widget.Toast;

import java.util.regex.Pattern;

public class AccountCheckUtil {
    private Context mContext;

    // 构造方法（若在Activity中实现，可省略此构造，直接用this作为Context）
    public AccountCheckUtil(Context context) {
        this.mContext = context;
    }

    // 账号正则：3-32位，仅包含数字、字母、指定特殊符号
    private static final Pattern USERNAME_PATTERN = Pattern.compile(
            "^[0-9a-zA-Z!@#$%^&*()_+\\-=\\[\\]{}|;:'\",./<>?]{3,32}$"
    );
    // 密码基础正则：8-72位，仅包含数字、字母、指定特殊符号
    private static final Pattern PASSWORD_BASE_PATTERN = Pattern.compile(
            "^[0-9a-zA-Z!@#$%^&*()_+\\-=\\[\\]{}|;:'\",./<>?]{8,72}$"
    );
    // 包含字母的正则
    private static final Pattern HAS_LETTER_PATTERN = Pattern.compile("[a-zA-Z]");
    // 包含数字的正则
    private static final Pattern HAS_NUMBER_PATTERN = Pattern.compile("[0-9]");

    /**
     * 校验账号和密码合法性，不合法时弹出Toast提示
     * @param username 待校验的账号
     * @param password 待校验的密码
     * @return 合法返回true，不合法返回false
     */
    public boolean isValidAccountAndPassword(String username, String password) {
        // -------------------------- 账号校验 --------------------------
        // 1. 账号空值校验
        if (username == null || username.trim().isEmpty()) {
            showToast("账号不能为空");
            return false;
        }
        String trimUsername = username.trim();
        // 2. 账号长度校验（3-32位）
        if (trimUsername.length() < 3 || trimUsername.length() > 32) {
            showToast("账号长度必须为3-32位");
            return false;
        }
        // 3. 账号字符规则校验
        if (!USERNAME_PATTERN.matcher(trimUsername).matches()) {
            showToast("账号仅支持数字、字母、特殊符号(!@#$%^&*()_+-=[]{}|;:'\",./<>?)");
            return false;
        }

        // -------------------------- 密码校验 --------------------------
        // 1. 密码空值校验
        if (password == null || password.trim().isEmpty()) {
            showToast("密码不能为空");
            return false;
        }
        String trimPassword = password.trim();
        // 2. 密码长度校验（8-72位）
        if (trimPassword.length() < 8 || trimPassword.length() > 72) {
            showToast("密码长度必须为8-72位");
            return false;
        }
        // 3. 密码字符规则校验
        if (!PASSWORD_BASE_PATTERN.matcher(trimPassword).matches()) {
            showToast("密码仅支持数字、字母、特殊符号(!@#$%^&*()_+-=[]{}|;:'\",./<>?)");
            return false;
        }
        // 4. 密码必须同时包含字母和数字
        boolean hasLetter = HAS_LETTER_PATTERN.matcher(trimPassword).find();
        boolean hasNumber = HAS_NUMBER_PATTERN.matcher(trimPassword).find();
        if (!hasLetter || !hasNumber) {
            showToast("密码必须同时包含字母和数字");
            return false;
        }

        // 所有校验通过
        return true;
    }

    /**
     * 封装Toast显示方法，避免重复代码
     * @param msg 要显示的提示文本
     */
    private void showToast(String msg) {
        Toast.makeText(mContext, msg, Toast.LENGTH_SHORT).show();
    }

    // -------------------------- 调用示例（在Activity中） --------------------------
    /*
    // 在Activity的点击事件等场景中调用
    private void checkAccount() {
        String username = "user123!";
        String password = "pass1234!";
        boolean isValid = isValidAccountAndPassword(username, password);
        if (isValid) {
            // 校验通过，执行后续逻辑（如登录/注册）
            Toast.makeText(this, "账号密码格式合法", Toast.LENGTH_SHORT).show();
        }
        // 不合法时，方法内部已弹出Toast提示，无需额外处理
    }
    */
}
