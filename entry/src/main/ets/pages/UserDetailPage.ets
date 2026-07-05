import { UserDetailViewModel } from '../viewmodel/UserDetailViewModel';
import { Breezemoon } from '../model/Breezemoon';
import { TimeUtil } from '../util/TimeUtil';
import { RouterConstants } from '../constants/RouterConstants';
import { Spacing, BorderRadius, FontSize, ComponentSize } from '../constants/DesignTokens';
import { HdsNavigation, hdsMaterial, ScrollEffectType } from '@kit.UIDesignKit';
import { LengthMetrics } from '@kit.ArkUI';
import { ResponsiveContainer } from '../components/common/ResponsiveContainer';

class UserDetailParams {
  userName: string = '';
}

@Entry
@Component
struct UserDetailPage {
  @State viewModel: UserDetailViewModel = new UserDetailViewModel();
  private scroller: Scroller = new Scroller();
  private tabs: string[] = ['文章', '清风明月'];

  async aboutToAppear(): Promise<void> {
    try {
      const routerParams = this.getUIContext().getRouter().getParams();
      const userName = routerParams ? (routerParams as UserDetailParams).userName : '';

      if (userName) {
        await this.viewModel.init(userName);
      }
    } catch (err) {
    }
  }

  private openPrivateChat(): void {
    try {
      this.getUIContext().getRouter().pushUrl({
        url: RouterConstants.PRIVATE_CHAT_DETAIL_PAGE,
        params: {
          userName: this.viewModel.userName,
          avatar: this.viewModel.userInfo?.userAvatarURL || ''
        }
      });
    } catch (err) {
    }
  }

  build() {
    HdsNavigation() {
      ResponsiveContainer() {
        if (this.viewModel.isLoading) {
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
      } else {
        List({ scroller: this.scroller }) {
          ListItem() {
            this.UserCard()
          }

          ListItem() {
            Row() {
              ForEach(this.tabs, (tab: string, index: number) => {
                Column() {
                  Text(tab)
                    .fontSize(FontSize.MD)
                    .fontColor(this.viewModel.currentTab === index ? $r('app.color.brand') : $r('app.color.font_secondary'))
                    .fontWeight(this.viewModel.currentTab === index ? FontWeight.Medium : FontWeight.Normal)

                  if (this.viewModel.currentTab === index) {
                    Divider()
                      .strokeWidth(2)
                      .color($r('app.color.brand'))
                     .width(ComponentSize.ICON)
                     .margin({ top: Spacing.XS })
                  }
                }
                .layoutWeight(1)
                .justifyContent(FlexAlign.Center)
                .padding({ top: Spacing.MD, bottom: Spacing.MD })
                .onClick(() => {
                  this.viewModel.currentTab = index;
                })
              }, (tab: string, index: number) => tab + '_' + String(index))
            }
            .width('100%')
            .backgroundColor($r('app.color.card_background'))
            .borderRadius(BorderRadius.MD)
            .border({ width: { bottom: 0.5 }, color: $r('app.color.comp_divider') })
          }

          if (this.viewModel.currentTab === 0) {
            ListItem() {
              Column() {
                  Text('暂无文章')
                  .fontSize(FontSize.MD)
                  .fontColor($r('app.color.font_tertiary'))
                  .padding(Spacing.XXXL)
              }
              .width('100%')
              .justifyContent(FlexAlign.Center)
            }
          } else {
            ForEach(this.viewModel.breezemoons, (item: Breezemoon) => {
              ListItem() {
                this.BreezemoonItem(item)
              }
            }, (item: Breezemoon) => item.oId)

            if (this.viewModel.breezemoons.length === 0) {
              ListItem() {
                Column() {
                  Text('暂无清风明月')
                    .fontSize(FontSize.MD)
                    .fontColor($r('app.color.font_tertiary'))
                    .padding(Spacing.XXXL)
                }
                .width('100%')
                .justifyContent(FlexAlign.Center)
              }
            }
          }
        }
        .layoutWeight(1)
        .width('100%')
        .clip(false)
        .scrollBar(BarState.Off)
        .backgroundColor($r('app.color.background_secondary'))
      }
      }
    }
    .width('100%')
    .height('100%')
    .titleBar({
      enableComponentSafeArea: true,
      content: {
        title: {
          mainTitle: this.viewModel.userName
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
    .hideBackButton(false)
  }

  @Builder
  UserCard() {
    Column() {
      Row() {
        Image(this.viewModel.userInfo?.userAvatarURL || '')
          .width(ComponentSize.AVATAR_XL)
          .height(ComponentSize.AVATAR_XL)
          .borderRadius(BorderRadius.FULL)
          .backgroundColor($r('app.color.background_tertiary'))

        Column() {
          Text(this.viewModel.userInfo?.userName || '')
            .fontSize(FontSize.XL)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.font_primary'))

          if (this.viewModel.userInfo?.userNickname) {
            Text(this.viewModel.userInfo.userNickname)
              .fontSize(FontSize.MD)
              .fontColor($r('app.color.font_tertiary'))
              .margin({ top: Spacing.XS })
          }

          if (this.viewModel.userInfo?.userIntro) {
            Text(this.viewModel.userInfo.userIntro)
              .fontSize(FontSize.SM + 1)
              .fontColor($r('app.color.font_secondary'))
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: Spacing.SM })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: Spacing.LG })
        .layoutWeight(1)
      }
      .width('100%')

      Row() {
        Column() {
          Text((this.viewModel.userInfo?.followingCount || 0).toString())
            .fontSize(FontSize.LG)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.font_primary'))
          Text('关注')
            .fontSize(FontSize.SM)
            .fontColor($r('app.color.font_tertiary'))
        }
        .layoutWeight(1)

        Column() {
          Text((this.viewModel.userInfo?.followerCount || 0).toString())
            .fontSize(FontSize.LG)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.font_primary'))
          Text('粉丝')
            .fontSize(FontSize.SM)
            .fontColor($r('app.color.font_tertiary'))
        }
        .layoutWeight(1)

        Column() {
          Text((this.viewModel.userInfo?.point || 0).toString())
            .fontSize(FontSize.LG)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.font_primary'))
          Text('积分')
            .fontSize(FontSize.SM)
            .fontColor($r('app.color.font_tertiary'))
        }
        .layoutWeight(1)
      }
      .width('100%')
      .margin({ top: Spacing.XL })

      if (!this.viewModel.isSelf) {
        Row() {
          Button(this.viewModel.isFollowing ? '已关注' : '关注')
            .type(ButtonType.Capsule)
            .layoutWeight(1)
            .height(ComponentSize.INPUT_SM)
            .backgroundColor(this.viewModel.isFollowing ? $r('app.color.card_background') : $r('app.color.brand'))
            .fontColor(this.viewModel.isFollowing ? $r('app.color.font_secondary') : $r('app.color.font_on_primary'))
            .fontSize(FontSize.MD)
            .borderRadius(BorderRadius.MD)
            .onClick(() => {
              this.viewModel.toggleFollow();
            })

          Button('私聊')
            .type(ButtonType.Capsule)
            .layoutWeight(1)
            .height(ComponentSize.INPUT_SM)
            .backgroundColor($r('app.color.card_background'))
            .fontColor($r('app.color.font_secondary'))
            .fontSize(FontSize.MD)
            .borderRadius(BorderRadius.MD)
            .margin({ left: Spacing.MD })
            .onClick(() => {
              this.openPrivateChat();
            })
        }
        .width('100%')
        .margin({ top: Spacing.LG })
      }
    }
    .width('100%')
    .padding(Spacing.LG)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(BorderRadius.MD)
  }

  @Builder
  BreezemoonItem(item: Breezemoon) {
    Column() {
      Text(item.breezemoonContent)
        .fontSize(FontSize.MLG)
        .fontColor($r('app.color.font_primary'))
        .lineHeight(24)

      Text(TimeUtil.formatTime(item.breezemoonCreateTime))
        .fontSize(FontSize.SM)
        .fontColor($r('app.color.font_tertiary'))
        .margin({ top: Spacing.SM })
    }
    .width('100%')
    .padding(Spacing.LG)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(BorderRadius.MD)
    .margin({ bottom: 1 })
  }
}
