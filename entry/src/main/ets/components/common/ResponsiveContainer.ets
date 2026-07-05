@Component
export struct ResponsiveContainer {
  @StorageProp('currentBreakpoint') currentBreakpoint: string = 'sm';
  @BuilderParam content: () => void;

  @Builder
  defaultContent() {
  }

  build() {
    Row() {
      Column() {
        if (this.content) {
          this.content()
        }
      }
      .width('100%')
      .constraintSize({ maxWidth: this.getMaxContentWidth() })
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
  }

  private getMaxContentWidth(): number {
    switch (this.currentBreakpoint) {
      case 'sm':
        return 600;
      case 'md':
        return 600;
      case 'lg':
        return 840;
      default:
        return 600;
    }
  }
}
