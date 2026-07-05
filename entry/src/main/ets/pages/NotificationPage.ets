import { Spacing, BorderRadius, FontSize, ComponentSize } from '../constants/DesignTokens';
import { NotificationViewModel } from '../viewmodel/NotificationViewModel';
import { Notification, NotificationType } from '../model/Notification';
import { TimeUtil } from '../util/TimeUtil';
import { HdsNavigation, hdsMaterial, ScrollEffectType } from '@kit.UIDesignKit';
import { ResponsiveContainer } from '../components/common/ResponsiveContainer';

interface NotificationTabConfig {
  title: string;
  type: NotificationType;
}

@Entry
@Component
struct NotificationPage {
  @State viewModel: NotificationViewModel = new NotificationViewModel();

  @StorageProp('topRectHeight') topRectHeight: number = 0;

  private scroller: Scroller = new Scroller();

  private tabs: NotificationTabConfig[] = [
    { title: '@我', type: 'at' },
    { title: '评论', type: 'comment' },
    { title: '系统', type: 'sys' }
  ];

  async aboutToAppear(): Promise<void> {
    await this.viewModel.loadNotifications();
  }

  build() {
    HdsNavigation() {
      ResponsiveContainer() {
        Column() {
        Row() {
          ForEach(this.tabs, (tab: NotificationTabConfig, index: number) => {
            Column() {
              Text(tab.title)
                .fontSize(FontSize.MD)
                .fontColor(this.viewModel.currentTab === index ? $r('app.color.brand') : $r('app.color.font_secondary'))
                .fontWeight(this.viewModel.currentTab === index ? FontWeight.Medium : FontWeight.Normal)

              Divider()
                .strokeWidth(2)
                .color($r('app.color.brand'))
                 .width(ComponentSize.ICON)
                 .margin({ top: Spacing.XS })
                 .opacity(this.viewModel.currentTab === index ? 1 : 0)
                .animation({ duration: 250, curve: Curve.EaseOut })
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
            .padding({ top: Spacing.MD, bottom: Spacing.MD })
            .onClick(() => {
              this.viewModel.switchTab(index);
            })
          }, (tab: NotificationTabConfig, index: number) => tab.title + '_' + String(index))
        }
        .width('100%')
        .backgroundColor($r('app.color.card_background'))

        if (this.viewModel.isLoading && this.viewModel.notifications.length === 0) {
          Column() {
            LoadingProgress()
              .width(ComponentSize.LOADER)
              .height(ComponentSize.LOADER)
            Text('加载中...')
              .fontSize(FontSize.MD)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ top: Spacing.MD })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.viewModel.notifications.length === 0) {
          Column() {
            Text('🔔')
              .fontSize(FontSize.EMOJI)
            Text('暂无通知')
              .fontSize(FontSize.LG)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ top: Spacing.MD })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List({ scroller: this.scroller }) {
            ForEach(this.viewModel.notifications, (notification: Notification) => {
              ListItem() {
                this.NotificationItem(notification)
              }
            }, (notification: Notification) => notification.oId)
          }
          .layoutWeight(1)
          .width('100%')
          .clip(false)
          .backgroundColor($r('app.color.background_secondary'))
        }
      }
      .width('100%')
      .height('100%')
      }
    }
    .titleBar({
      enableComponentSafeArea: true,
      content: {
        title: {
          mainTitle: '通知中心'
        },
        menu: {
          value: [{
            content: {
              label: '全部已读',
              action: () => {
                this.viewModel.markAsRead();
              }
            }
          }]
        }
      },
      style: {
        scrollEffectOpts: {
          enableScrollEffect: true,
          scrollEffectType: ScrollEffectType.GRADIENT_BLUR
        },
        systemMaterialEffect: {
          materialType: hdsMaterial.MaterialType.ADAPTIVE,
          materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
        }
      }
    })
    .bindToScrollable([this.scroller])
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_secondary'))
  }

  @Builder
  NotificationItem(notification: Notification) {
    Row() {
      Text(this.viewModel.getNotificationIcon(notification.type))
         .fontSize(FontSize.LG_PLUS)
         .width(ComponentSize.ICON_LG)
        .height(ComponentSize.ICON_LG)
        .textAlign(TextAlign.Center)
        .backgroundColor($r('app.color.background_tertiary'))
        .borderRadius(BorderRadius.FULL)

      Column() {
        Text(notification.content)
          .fontSize(FontSize.MD)
          .fontColor($r('app.color.font_primary'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(TimeUtil.formatTime(notification.time))
          .fontSize(FontSize.SM)
          .fontColor($r('app.color.font_tertiary'))
          .margin({ top: Spacing.SM })
      }
      .layoutWeight(1)
      .margin({ left: Spacing.MD })
      .alignItems(HorizontalAlign.Start)

      if (!notification.read) {
         Circle()
          .width(ComponentSize.BADGE_DOT)
          .height(ComponentSize.BADGE_DOT)
          .fill($r('app.color.color_warning'))
      }
    }
    .width('100%')
    .padding(Spacing.LG)
    .backgroundColor($r('app.color.card_background'))
    .margin({ bottom: 1 })
  }
}
