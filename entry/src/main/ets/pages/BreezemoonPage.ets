import { BreezemoonViewModel } from '../viewmodel/BreezemoonViewModel';
import { Breezemoon } from '../model/Breezemoon';
import { TimeUtil } from '../util/TimeUtil';
import { HdsNavigation, hdsMaterial, ScrollEffectType } from '@kit.UIDesignKit';
import { Spacing, BorderRadius, FontSize, ComponentSize } from '../constants/DesignTokens';
import { ResponsiveContainer } from '../components/common/ResponsiveContainer';

@Entry
@Component
struct BreezemoonPage {
  @State viewModel: BreezemoonViewModel = new BreezemoonViewModel();

  private scroller: Scroller = new Scroller();

  async aboutToAppear(): Promise<void> {
    await this.viewModel.loadBreezemoons();
  }

  build() {
    HdsNavigation() {
      ResponsiveContainer() {
        Column() {
        if (this.viewModel.isLoading && this.viewModel.breezemoons.length === 0) {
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
        } else if (this.viewModel.breezemoons.length === 0) {
          Column() {
            Text('🌙')
              .fontSize(FontSize.EMOJI)
            Text('暂无清风明月')
              .fontSize(FontSize.LG)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ top: Spacing.MD })
            Text('快去发布一条吧')
              .fontSize(FontSize.MD)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ top: Spacing.SM })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List({ scroller: this.scroller }) {
            ForEach(this.viewModel.breezemoons, (item: Breezemoon) => {
              ListItem() {
                this.BreezemoonItem(item)
              }
            }, (item: Breezemoon) => item.oId)
          }
          .layoutWeight(1)
          .width('100%')
          .clip(false)
          .backgroundColor($r('app.color.background_secondary'))
        }

        if (this.viewModel.showPublishDialog) {
          Column() {
            Column() {
              Text('发布清风明月')
                .fontSize(FontSize.XL)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.font_primary'))
                .margin({ bottom: Spacing.LG })

              TextInput({ placeholder: '写下你的想法...', text: this.viewModel.publishContent })
                .type(InputType.Normal)
                .width('100%')
                 .height(ComponentSize.INPUT_PUBLISH)
                .backgroundColor($r('app.color.background_secondary'))
                .borderRadius(BorderRadius.MD)
                .padding(Spacing.MD)
                .onChange((value: string) => {
                  this.viewModel.publishContent = value;
                })

              Row() {
                Button('取消')
                  .type(ButtonType.Capsule)
                  .layoutWeight(1)
                  .height(ComponentSize.BUTTON_MD)
                  .backgroundColor($r('app.color.background_secondary'))
                  .fontColor($r('app.color.font_secondary'))
                  .onClick(() => {
                    this.viewModel.showPublishDialog = false;
                  })

                Button(this.viewModel.isPublishing ? '发布中...' : '发布')
                  .type(ButtonType.Capsule)
                  .layoutWeight(1)
                  .height(ComponentSize.BUTTON_MD)
                  .backgroundColor($r('app.color.brand'))
                  .fontColor($r('app.color.font_on_primary'))
                  .margin({ left: Spacing.MD })
                  .enabled(!this.viewModel.isPublishing && this.viewModel.publishContent.trim().length > 0)
                  .onClick(() => {
                    this.viewModel.publish();
                  })
              }
              .width('100%')
              .margin({ top: Spacing.LG })
            }
            .width('90%')
            .padding(Spacing.XL)
            .backgroundColor($r('app.color.modal_background'))
            .borderRadius(BorderRadius.LG)
          }
          .width('100%')
          .height('100%')
          .backgroundColor($r('app.color.dialog_overlay'))
          .justifyContent(FlexAlign.Center)
          .position({ x: 0, y: 0 })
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
          mainTitle: '清风明月'
        },
        menu: {
          value: [{
            content: {
              label: '发布',
              action: () => {
                this.viewModel.showPublishDialog = true;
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
  BreezemoonItem(item: Breezemoon) {
    Column() {
      Row() {
        Image(item.breezemoonAuthorAvatarURL || '')
          .width(ComponentSize.AVATAR_XS)
          .height(ComponentSize.AVATAR_XS)
          .borderRadius(BorderRadius.FULL)
          .backgroundColor($r('app.color.background_tertiary'))

        Column() {
          Text(item.breezemoonAuthorName)
            .fontSize(FontSize.MD)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.font_primary'))

          Text(TimeUtil.formatTime(item.breezemoonCreateTime))
            .fontSize(FontSize.SM)
            .fontColor($r('app.color.font_tertiary'))
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: Spacing.SMD })
      }
      .width('100%')

      Text(item.breezemoonContent)
        .fontSize(FontSize.MLG)
        .fontColor($r('app.color.font_primary'))
        .lineHeight(24)
        .margin({ top: Spacing.MD })
    }
    .width('100%')
    .padding(Spacing.LG)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(BorderRadius.MD)
    .margin({ bottom: Spacing.SM })
  }
}
