/**
 * 设计令牌 (Design Tokens)
 * 基于 HarmonyOS Design 规范定义的全局样式常量
 */

/**
 * 间距令牌
 */
export interface SpacingType {
  XXS: number;
  XS: number;
  SM: number;
  SMD: number;
  MD: number;
  LG: number;
  LG_PLUS: number;
  XL: number;
  XXL: number;
  XXXL: number;
}

export const Spacing: SpacingType = {
  /** 2vp */
  XXS: 2,
  /** 4vp */
  XS: 4,
  /** 8vp */
  SM: 8,
  /** 10vp */
  SMD: 10,
  /** 12vp */
  MD: 12,
  /** 16vp */
  LG: 16,
  /** 20vp */
  LG_PLUS: 20,
  /** 24vp */
  XL: 24,
  /** 32vp */
  XXL: 32,
  /** 48vp */
  XXXL: 48
};

/**
 * 圆角令牌
 */
export interface BorderRadiusType {
  XS: number;
  SM: number;
  MD: number;
  LG: number;
  XL: number;
  XXL: number;
  CAPSULE: number;
  FULL: number;
}

export const BorderRadius: BorderRadiusType = {
  /** 2vp - 微小角 (徽标等) */
  XS: 2,
  /** 4vp - 标签、小按钮 */
  SM: 4,
  /** 8vp - 卡片、输入框 */
  MD: 8,
  /** 12vp - 弹窗、底部面板 */
  LG: 12,
  /** 16vp - 大卡片 */
  XL: 16,
  /** 20vp - 超大圆角 */
  XXL: 20,
  /** 24vp - 胶囊按钮 */
  CAPSULE: 24,
  /** 999vp - 全圆角 (头像等) */
  FULL: 999
};

/**
 * 字体大小令牌
 */
export interface FontSizeType {
  XS: number;
  SM: number;
  SMD: number;
  MD: number;
  MLG: number;
  LG: number;
  LG_PLUS: number;
  XL: number;
  XXL: number;
  XXXL: number;
  EMOJI: number;
}

export const FontSize: FontSizeType = {
  /** 10fp */
  XS: 10,
  /** 12fp */
  SM: 12,
  /** 13fp */
  SMD: 13,
  /** 14fp */
  MD: 14,
  /** 15fp */
  MLG: 15,
  /** 16fp */
  LG: 16,
  /** 20fp */
  LG_PLUS: 20,
  /** 18fp */
  XL: 18,
  /** 22fp */
  XXL: 22,
  /** 28fp */
  XXXL: 28,
  /** 48fp - 装饰性 Emoji/图标 */
  EMOJI: 48
};

/**
 * 字重令牌
 */
export interface FontWeightType {
  REGULAR: number;
  MEDIUM: number;
  BOLD: number;
}

export const FontWeight: FontWeightType = {
  /** 常规 */
  REGULAR: 400,
  /** 中等 */
  MEDIUM: 500,
  /** 粗体 */
  BOLD: 700
};

/**
 * 行高令牌
 */
export interface LineHeightType {
  TIGHT: number;
  NORMAL: number;
  RELAXED: number;
}

export const LineHeight: LineHeightType = {
  /** 紧凑行高 1.2 */
  TIGHT: 1.2,
  /** 常规行高 1.5 */
  NORMAL: 1.5,
  /** 宽松行高 1.8 */
  RELAXED: 1.8
};

/**
 * 组件尺寸令牌
 */
export interface ComponentSizeType {
  BUTTON_SM: number;
  BUTTON_MD: number;
  BUTTON_LG: number;
  BUTTON_FOLLOW_WIDTH: number;
  INPUT_SM: number;
  INPUT_MD: number;
  INPUT_LG: number;
  INPUT_PUBLISH: number;
  LIST_ITEM: number;
  LIST_ITEM_LARGE: number;
  AVATAR_XS: number;
  AVATAR_SM: number;
  AVATAR_MD: number;
  AVATAR_LG: number;
  AVATAR_XL: number;
  ICON: number;
  ICON_SM: number;
  ICON_LG: number;
  LOADER: number;
  LOADER_SM: number;
  SEND_BUTTON_WIDTH: number;
  BADGE_DOT: number;
  LOGO_CIRCLE: number;
  LOGO_ICON: number;
  CONTENT_PLACEHOLDER: number;
  THUMBNAIL_HEIGHT: number;
  CHAT_BUBBLE_OFFSET: number;
  NAV_BAR: number;
  TAB_BAR: number;
}

export const ComponentSize: ComponentSizeType = {
  /** 小按钮高度 32vp */
  BUTTON_SM: 32,
  /** 中按钮高度 40vp */
  BUTTON_MD: 40,
  /** 大按钮高度 48vp */
  BUTTON_LG: 48,
  /** 关注按钮宽度 60vp */
  BUTTON_FOLLOW_WIDTH: 60,

  /** 小输入框高度 36vp */
  INPUT_SM: 36,
  /** 中输入框高度 44vp */
  INPUT_MD: 44,
  /** 大输入框高度 48vp */
  INPUT_LG: 48,
  /** 发布输入框高度 120vp */
  INPUT_PUBLISH: 120,

  /** 列表项高度 56vp */
  LIST_ITEM: 56,
  /** 大列表项高度 72vp */
  LIST_ITEM_LARGE: 72,

  /** 超小头像 36vp */
  AVATAR_XS: 36,
  /** 小头像 32vp */
  AVATAR_SM: 32,
  /** 中头像 48vp */
  AVATAR_MD: 48,
  /** 大头像 64vp */
  AVATAR_LG: 64,
  /** 超大头像 96vp */
  AVATAR_XL: 96,

  /** 图标大小 24vp */
  ICON: 24,
  /** 小图标 16vp */
  ICON_SM: 16,
  /** 大图标/Emoji 40vp */
  ICON_LG: 40,

  /** 加载指示器 40vp */
  LOADER: 40,
  /** 小加载指示器 30vp */
  LOADER_SM: 30,

  /** 发送按钮宽度 70vp */
  SEND_BUTTON_WIDTH: 70,

  /** 未读红点 8vp */
  BADGE_DOT: 8,
  /** Logo 圆圈 120vp */
  LOGO_CIRCLE: 120,
  /** Logo 图标 80vp */
  LOGO_ICON: 80,
  /** 内容占位高度 200vp */
  CONTENT_PLACEHOLDER: 200,
  /** 缩略图高度 180vp */
  THUMBNAIL_HEIGHT: 180,
  /** 聊天气泡偏移 60vp */
  CHAT_BUBBLE_OFFSET: 60,

  /** 导航栏高度 56vp */
  NAV_BAR: 56,
  /** 底部Tab栏高度 60vp */
  TAB_BAR: 60
};

/**
 * 阴影配置
 */
export interface ShadowConfig {
  radius: number;
  color: string;
  offsetX: number;
  offsetY: number;
}

export interface ShadowType {
  SM: ShadowConfig;
  MD: ShadowConfig;
  LG: ShadowConfig;
}

export const Shadow: ShadowType = {
  /** Level 1 - 卡片 */
  SM: {
    radius: 8,
    color: 'rgba(0, 0, 0, 0.08)',
    offsetX: 0,
    offsetY: 2
  },
  /** Level 2 - 浮动按钮 */
  MD: {
    radius: 16,
    color: 'rgba(0, 0, 0, 0.12)',
    offsetX: 0,
    offsetY: 4
  },
  /** Level 3 - 弹窗 */
  LG: {
    radius: 24,
    color: 'rgba(0, 0, 0, 0.16)',
    offsetX: 0,
    offsetY: 8
  }
};

/**
 * 动画时长令牌
 */
export interface AnimationDurationType {
  FAST: number;
  STANDARD: number;
  SLOW: number;
}

export const AnimationDuration: AnimationDurationType = {
  /** 快速 150ms - 按钮反馈 */
  FAST: 150,
  /** 标准 250ms - 页面切换 */
  STANDARD: 250,
  /** 缓慢 350ms - 复杂动画 */
  SLOW: 350
};

/**
 * 层级令牌
 */
export interface ElevationType {
  BASE: number;
  CARD: number;
  FLOATING: number;
  MODAL: number;
  TOAST: number;
  TOP: number;
}

export const Elevation: ElevationType = {
  /** 基础层 - 背景 */
  BASE: 0,
  /** 卡片层 */
  CARD: 1,
  /** 浮动层 */
  FLOATING: 2,
  /** 弹窗层 */
  MODAL: 3,
  /** 吐司层 */
  TOAST: 4,
  /** 最高层 */
  TOP: 5
};

/**
 * 透明度令牌
 */
export interface OpacityType {
  DISABLED: number;
  PRESSED: number;
  HOVER: number;
  MASK: number;
}

export const Opacity: OpacityType = {
  /** 禁用状态 */
  DISABLED: 0.4,
  /** 按压状态 */
  PRESSED: 0.7,
  /** 悬浮状态 */
  HOVER: 0.9,
  /** 遮罩层 */
  MASK: 0.45
};

/**
 * 断点令牌
 */
export interface BreakpointType {
  SM: number;
  MD: number;
  LG: number;
}

export const Breakpoint: BreakpointType = {
  /** 小屏 < 600vp */
  SM: 600,
  /** 中屏 600vp - 840vp */
  MD: 840,
  /** 大屏 > 840vp */
  LG: 1200
};

/**
 * 栅格系统令牌
 */
export interface GridType {
  SM_COLUMNS: number;
  MD_COLUMNS: number;
  LG_COLUMNS: number;
  GUTTER: number;
}

export const Grid: GridType = {
  /** 小屏列数 */
  SM_COLUMNS: 4,
  /** 中屏列数 */
  MD_COLUMNS: 8,
  /** 大屏列数 */
  LG_COLUMNS: 12,
  /** 间距 */
  GUTTER: 16
};
