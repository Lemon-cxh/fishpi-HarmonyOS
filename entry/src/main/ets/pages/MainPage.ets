import { MainViewModel } from '../viewmodel/MainViewModel';
import { ChatRoomViewModel } from '../viewmodel/ChatRoomViewModel';
import { ArticleListViewModel } from '../viewmodel/ArticleListViewModel';
import { PrivateChatSession } from '../model/PrivateChat';
import { ChatRoomView } from '../components/chat/ChatRoomView';
import { ArticleListView } from '../components/article/ArticleListView';
import { RouterConstants } from '../constants/RouterConstants';
import { HdsTabs, HdsTabsController, hdsMaterial, HdsNavigation, ScrollEffectType } from '@kit.UIDesignKit';
import { ResponsiveContainer } from '../components/common/ResponsiveContainer';
import { Spacing, BorderRadius, FontSize, ComponentSize } from '../constants/DesignTokens';

interface TabItem {
  title: string;
  symbol: Resource;
}

@Entry
@Component
struct MainPage {
  @State viewModel: MainViewModel = new MainViewModel();
  @State chatRoomViewModel: ChatRoomViewModel = new ChatRoomViewModel();
  @State articleListViewModel: ArticleListViewModel = new ArticleListViewModel();
  @State bounceTrigger: number = 0;

  @StorageProp('topRectHeight') topRectHeight: number = 0;
  @StorageProp('bottomRectHeight') bottomRectHeight: number = 0;

  private hdsTabsController: HdsTabsController = new HdsTabsController();

  private tabItems: TabItem[] = [
    { title: '聊天室', symbol: $r('sys.symbol.ellipsis_message') },
    { title: '文章', symbol: $r('sys.symbol.doc_plaintext_and_pencil') },
    { title: '私聊', symbol: $r('sys.symbol.envelope') },
    { title: '我的', symbol: $r('sys.symbol.person') }
  ];

  async aboutToAppear(): Promise<void> {
    const isLoggedIn = await this.viewModel.checkLoginState();

    if (!isLoggedIn) {
      try {
        this.getUIContext().getRouter().replaceUrl({ url: RouterConstants.LOGIN_PAGE });
      } catch (err) {
        // 路由跳转失败
      }
      return;
    }

    await this.viewModel.loadInitialData();
    this.chatRoomViewModel.init();
    this.articleListViewModel.loadArticles(0);
  }

  build() {
    HdsNavigation() {
      HdsTabs({ controller: this.hdsTabsController }) {
        TabContent() {
          ResponsiveContainer() {
            ChatRoomView({
              viewModel: this.chatRoomViewModel,
              bottomPadding: ComponentSize.NAV_BAR + (this.bottomRectHeight > 0 ? this.getUIContext().px2vp(this.bottomRectHeight) : 0)
            })
          }
        }
        .tabBar(this.TabBarBuilder(0))

        TabContent() {
          ResponsiveContainer() {
            ArticleListView({ viewModel: this.articleListViewModel, showTitle: false })
          }
        }
        .tabBar(this.TabBarBuilder(1))

        TabContent() {
          ResponsiveContainer() {
            Column() {
              this.PrivateChatContent()
            }
            .width('100%')
            .height('100%')
          }
        }
        .tabBar(this.TabBarBuilder(2))

        TabContent() {
          ResponsiveContainer() {
            Column() {
              this.ProfileContent()
            }
            .width('100%')
            .height('100%')
          }
        }
        .tabBar(this.TabBarBuilder(3))
      }
      .barOverlap(true)
      .vertical(false)
      .barPosition(BarPosition.End)
      .barFloatingStyle({
        barBottomMargin: this.bottomRectHeight > 0 ? this.getUIContext().px2vp(this.bottomRectHeight) : 28,
        barOpacity: 0.85,
        gradientMask: {
          maskHeight: 80,
          maskColor: $r('app.color.tab_bar_mask')
        },
        systemMaterialEffect: {
          materialType: hdsMaterial.MaterialType.IMMERSIVE,
          materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
        }
      })
      .onTabBarClick((index: number) => {
        this.viewModel.currentIndex = index;
        this.bounceTrigger++;
        if (index === 0 && this.chatRoomViewModel.onNeedScroll) {
          this.chatRoomViewModel.onNeedScroll();
        }
      })
      .scrollable(false)
      .animationDuration(300)
      .width('100%')
      .height('100%')
      .padding({ top: this.topRectHeight > 0 ? this.getUIContext().px2vp(this.topRectHeight) : 0 })
    }
    .titleBar({
      enableComponentSafeArea: true,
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
    .hideBackButton(true)
    .hideTitleBar(true)
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_secondary'))
  }

  /**
   * TabBar 构建器
   */
  @Builder
  TabBarBuilder(index: number) {
    Column() {
      SymbolGlyph(this.tabItems[index].symbol)
        .fontSize(ComponentSize.ICON)
        .fontColor([this.viewModel.currentIndex === index ? $r('app.color.brand') : $r('app.color.font_secondary')])
        .fontWeight(this.viewModel.currentIndex === index ? FontWeight.Bold : FontWeight.Regular)
        .symbolEffect(new BounceSymbolEffect(), this.viewModel.currentIndex === index ? this.bounceTrigger : 0)

      Text(this.tabItems[index].title)
        .fontSize(FontSize.SM)
        .margin({ top: Spacing.XXS })
        .fontColor(this.viewModel.currentIndex === index ? $r('app.color.brand') : $r('app.color.font_primary'))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  PrivateChatContent() {
    Column() {
      List() {
        ForEach(this.viewModel.sessions, (session: PrivateChatSession) => {
          ListItem() {
            Row() {
              Image(session.receiverAvatar || '')
                .width(ComponentSize.AVATAR_MD)
                .height(ComponentSize.AVATAR_MD)
                .borderRadius(BorderRadius.FULL)
                .backgroundColor($r('app.color.background_tertiary'))
                .margin({ right: Spacing.MD })

              Column() {
                Text(session.receiverUserName)
                  .fontSize(FontSize.LG)
                  .fontColor($r('app.color.font_primary'))
                  .fontWeight(FontWeight.Medium)

                Text(session.preview || '暂无消息')
                  .fontSize(FontSize.MD)
                  .fontColor($r('app.color.font_tertiary'))
                  .maxLines(1)
                  .margin({ top: Spacing.XS })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .padding(Spacing.LG)
            .onClick(() => {
              try {
                this.getUIContext().getRouter().pushUrl({
                  url: RouterConstants.PRIVATE_CHAT_DETAIL_PAGE,
                  params: {
                    userName: session.receiverUserName,
                    avatar: session.receiverAvatar
                  }
                });
              } catch (err) {
                // 路由跳转失败
              }
            })
          }
        }, (session: PrivateChatSession) => session.oId)
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  ProfileContent() {
    Column() {
      List() {
        ListItem() {
          Row() {
            Image(this.viewModel.userInfo?.userAvatarURL || '')
              .width(ComponentSize.AVATAR_LG)
              .height(ComponentSize.AVATAR_LG)
              .borderRadius(BorderRadius.CAPSULE)
              .backgroundColor($r('app.color.background_tertiary'))

            Column() {
              Text(this.viewModel.userInfo?.userName || '')
                .fontSize(FontSize.XL)
                .fontColor($r('app.color.font_primary'))
                .fontWeight(FontWeight.Bold)

              Text('积分: ' + String(this.viewModel.userInfo?.point || 0))
                .fontSize(FontSize.MD)
                .fontColor($r('app.color.brand'))
                .margin({ top: Spacing.XS })
            }
            .margin({ left: Spacing.LG })
            .alignItems(HorizontalAlign.Start)
          }
          .padding(Spacing.LG)
        }

        ListItem() {
          Column() {
            this.ProfileMenuItem('🔔', '通知中心', () => {
              try {
                this.getUIContext().getRouter().pushUrl({ url: RouterConstants.NOTIFICATION_PAGE });
              } catch (err) {
                // 路由跳转失败
              }
            })
            this.ProfileMenuItem('🌙', '清风明月', () => {
              try {
                this.getUIContext().getRouter().pushUrl({ url: RouterConstants.BREEZEMOON_PAGE });
              } catch (err) {
                // 路由跳转失败
              }
            })
            this.ProfileMenuItem('💰', '积分转账', () => {
              try {
                this.getUIContext().getRouter().pushUrl({ url: RouterConstants.TRANSFER_PAGE });
              } catch (err) {
                // 路由跳转失败
              }
            })
            this.ProfileMenuItem('⚙️', '设置', () => {
              try {
                this.getUIContext().getRouter().pushUrl({ url: RouterConstants.SETTINGS_PAGE });
              } catch (err) {
                // 路由跳转失败
              }
            })
          }
          .backgroundColor($r('app.color.background_primary'))
        }
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  ProfileMenuItem(icon: string, title: string, onClick: () => void) {
    Row() {
      Text(icon)
        .fontSize(20)
        .margin({ right: Spacing.MD })

      Text(title)
        .fontSize(FontSize.MLG)
        .fontColor($r('app.color.font_primary'))

      Blank()

      Text('>')
        .fontSize(FontSize.MD)
        .fontColor($r('app.color.icon_arrow'))
    }
    .height(ComponentSize.LIST_ITEM)
    .padding({ left: Spacing.LG, right: Spacing.LG })
    .border({ width: { bottom: 0.5 }, color: $r('app.color.comp_divider') })
    .onClick(onClick)
  }
}
