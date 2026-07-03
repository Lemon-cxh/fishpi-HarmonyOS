import { NotificationViewModel } from '../viewmodel/NotificationViewModel';
import { Notification, NotificationType } from '../model/Notification';
import { TimeUtil } from '../util/TimeUtil';
import { HdsNavigation, hdsMaterial, ScrollEffectType } from '@kit.UIDesignKit';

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
      Column() {
        Row() {
          ForEach(this.tabs, (tab: NotificationTabConfig, index: number) => {
            Column() {
              Text(tab.title)
                .fontSize(14)
                .fontColor(this.viewModel.currentTab === index ? $r('app.color.brand') : $r('app.color.font_secondary'))
                .fontWeight(this.viewModel.currentTab === index ? FontWeight.Medium : FontWeight.Normal)

              Divider()
                .strokeWidth(2)
                .color($r('app.color.brand'))
                .width(24)
                .margin({ top: 4 })
                .opacity(this.viewModel.currentTab === index ? 1 : 0)
                .animation({ duration: 250, curve: Curve.EaseOut })
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
            .padding({ top: 12, bottom: 12 })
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
              .width(40)
              .height(40)
            Text('加载中...')
              .fontSize(14)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ top: 12 })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.viewModel.notifications.length === 0) {
          Column() {
            Text('🔔')
              .fontSize(48)
            Text('暂无通知')
              .fontSize(16)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ top: 12 })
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
        .fontSize(20)
        .width(40)
        .height(40)
        .textAlign(TextAlign.Center)
        .backgroundColor($r('app.color.background_tertiary'))
        .borderRadius(20)

      Column() {
        Text(notification.content)
          .fontSize(14)
          .fontColor($r('app.color.font_primary'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(TimeUtil.formatTime(notification.time))
          .fontSize(12)
          .fontColor($r('app.color.font_tertiary'))
          .margin({ top: 6 })
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .alignItems(HorizontalAlign.Start)

      if (!notification.read) {
        Circle()
          .width(8)
          .height(8)
          .fill($r('app.color.color_warning'))
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_background'))
    .margin({ bottom: 1 })
  }
}
