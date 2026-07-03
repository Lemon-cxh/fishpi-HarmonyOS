import { StorageUtil } from '../util/StorageUtil';
import { HttpUtil } from '../util/HttpUtil';
import { ThemeUtil, ThemeMode } from '../util/ThemeUtil';

@Observed
export class SettingsViewModel {
  isDarkMode: boolean = false;
  themeMode: ThemeMode = ThemeMode.SYSTEM;
  isNotificationEnabled: boolean = true;
  userName: string = '';

  async init(): Promise<void> {
    this.userName = await StorageUtil.get(StorageUtil.KEY_USER_NAME);
    this.isDarkMode = ThemeUtil.isDarkMode();
    this.themeMode = ThemeUtil.getThemeMode();
    this.isNotificationEnabled = await StorageUtil.getBool(StorageUtil.KEY_NOTIFICATION_ENABLED, true);

    ThemeUtil.addThemeChangeListener((isDark: boolean) => {
      this.isDarkMode = isDark;
    });
  }

  async setThemeMode(mode: ThemeMode): Promise<void> {
    this.themeMode = mode;
    await ThemeUtil.setThemeMode(mode);
    this.isDarkMode = ThemeUtil.isDarkMode();
  }

  async toggleNotification(value: boolean): Promise<void> {
    this.isNotificationEnabled = value;
    await StorageUtil.setBool(StorageUtil.KEY_NOTIFICATION_ENABLED, value);
  }

  async clearCache(): Promise<void> {
    const apiKey = await StorageUtil.get(StorageUtil.KEY_API_KEY);
    const userName = await StorageUtil.get(StorageUtil.KEY_USER_NAME);

    await StorageUtil.clear();

    await StorageUtil.set(StorageUtil.KEY_API_KEY, apiKey);
    await StorageUtil.set(StorageUtil.KEY_USER_NAME, userName);
  }

  async logout(): Promise<void> {
    await StorageUtil.clear();
    HttpUtil.setApiKey('');
  }
}
