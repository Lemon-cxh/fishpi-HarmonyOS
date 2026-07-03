import { Configuration, ConfigurationConstant, common } from '@kit.AbilityKit';
import { StorageUtil } from './StorageUtil';

/**
 * 主题模式枚举
 */
export enum ThemeMode {
  LIGHT = 'light',
  DARK = 'dark',
  SYSTEM = 'system'
}

/**
 * 主题管理工具类
 * 处理深色/浅色模式切换，监听系统主题变化
 * 颜色通过 $r('app.color.*') 资源引用，系统自动根据 dark/ 目录适配
 */
export class ThemeUtil {
  private static currentMode: ThemeMode = ThemeMode.SYSTEM;
  private static isDark: boolean = false;
  private static listeners: Array<(isDark: boolean) => void> = [];
  private static context: common.UIAbilityContext | null = null;

  /**
   * 初始化主题
   * 从本地存储加载用户设置
   */
  static async init(context: common.UIAbilityContext): Promise<void> {
    ThemeUtil.context = context;
    const savedMode = await StorageUtil.get('theme_mode', ThemeMode.SYSTEM);
    ThemeUtil.currentMode = savedMode as ThemeMode;

    const config = context.config;
    ThemeUtil.isDark = config.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK;

    ThemeUtil.updateTheme();
  }

  /**
   * 系统配置变化回调
   * 由EntryAbility的onConfigurationUpdate调用
   */
  static onSystemConfigurationUpdate(isDark: boolean): void {
    if (ThemeUtil.currentMode === ThemeMode.SYSTEM) {
      if (ThemeUtil.isDark !== isDark) {
        ThemeUtil.isDark = isDark;
        ThemeUtil.notifyListeners();
      }
    }
  }

  /**
   * 设置主题模式
   */
  static async setThemeMode(mode: ThemeMode): Promise<void> {
    ThemeUtil.currentMode = mode;
    await StorageUtil.set('theme_mode', mode);
    ThemeUtil.updateTheme();
  }

  /**
   * 获取当前主题模式
   */
  static getThemeMode(): ThemeMode {
    return ThemeUtil.currentMode;
  }

  /**
   * 更新主题状态
   */
  private static updateTheme(): void {
    switch (ThemeUtil.currentMode) {
      case ThemeMode.LIGHT:
        ThemeUtil.isDark = false;
        ThemeUtil.applyColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT);
        break;
      case ThemeMode.DARK:
        ThemeUtil.isDark = true;
        ThemeUtil.applyColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_DARK);
        break;
      case ThemeMode.SYSTEM:
        ThemeUtil.applyColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
        break;
    }
    ThemeUtil.notifyListeners();
  }

  /**
   * 强制设置应用色彩模式
   * 调用此方法后，$r() 资源引用会自动选择 base/ 或 dark/ 目录
   */
  private static applyColorMode(colorMode: number): void {
    if (ThemeUtil.context) {
      ThemeUtil.context.getApplicationContext().setColorMode(colorMode);
    }
  }

  /**
   * 是否为深色模式
   * 用于非UI场景判断（如ImmersiveUtil状态栏颜色）
   */
  static isDarkMode(): boolean {
    return ThemeUtil.isDark;
  }

  /**
   * 添加主题变化监听器
   */
  static addThemeChangeListener(listener: (isDark: boolean) => void): void {
    ThemeUtil.listeners.push(listener);
  }

  /**
   * 移除主题变化监听器
   */
  static removeThemeChangeListener(listener: (isDark: boolean) => void): void {
    const index = ThemeUtil.listeners.indexOf(listener);
    if (index > -1) {
      ThemeUtil.listeners.splice(index, 1);
    }
  }

  /**
   * 通知所有监听器
   */
  private static notifyListeners(): void {
    ThemeUtil.listeners.forEach(listener => {
      listener(ThemeUtil.isDark);
    });
  }

  /**
   * 切换深色/浅色模式
   */
  static async toggleDarkMode(): Promise<void> {
    const newMode = ThemeUtil.isDark ? ThemeMode.LIGHT : ThemeMode.DARK;
    await ThemeUtil.setThemeMode(newMode);
  }
}
