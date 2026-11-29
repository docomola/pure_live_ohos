/**
 * 启动覆盖层：app 图标 + 「Pure Live」字标。
 *
 * 职责有两个，缺一不可：
 * 1. 盖住 Flutter 引擎出首帧之前的白底。XComponent 在 TEXTURE 合成下先画一块
 *    白，系统启动窗口（#101418）收起后、Flutter 首帧之前会闪白，这一层用同一
 *    个底色接住这段时间；
 * 2. 承担启动动画本身。入场只有「图标缩放淡入 + 字标上浮淡入」一段，之后保
 *    持静止，等 Dart 侧首帧回调发 dismiss 再整层淡出。
 *
 * 不再有转圈、进度条或「欢迎使用」文案：Flutter 侧那张启动页已经移除。
 */

/** 与 `start_window_background` 保持一致，避免出现第二层底色。 */
const OVERLAY_BACKGROUND: string = '#101418';
/** 字标主色：纯白，落在深底上对比度最高。 */
const WORDMARK_COLOR: string = '#FFFFFFFF';
/** 图标圆角，和系统图标的观感对齐。 */
const LOGO_RADIUS: number = 24;

@Component
export struct LaunchOverlay {
  /**
   * 由 Index 页在淡出时驱动，0 表示完全透明。
   *
   * 不能叫 `opacity`：ArkUI 的 CustomComponent 基类已经占用了这个通用属性名，
   * 用同名 @Prop 会直接报 10505001「不可赋值给基类同名属性」。
   */
  @Prop layerOpacity: number = 1;

  @State private logoScale: number = 0.88;
  @State private logoOpacity: number = 0;
  @State private wordOffset: number = 14;
  @State private wordOpacity: number = 0;

  aboutToAppear(): void {
    // 入场：图标先到位，字标随后上浮，节奏差 160ms，避免两者一起"砸"出来。
    animateTo({ duration: 520, curve: Curve.FastOutSlowIn }, (): void => {
      this.logoScale = 1;
      this.logoOpacity = 1;
    });
    animateTo({ duration: 460, delay: 160, curve: Curve.FastOutSlowIn }, (): void => {
      this.wordOffset = 0;
      this.wordOpacity = 1;
    });
  }

  build() {
    Column() {
      Image($r('app.media.icon'))
        .width(96)
        .height(96)
        .borderRadius(LOGO_RADIUS)
        .draggable(false)
        .scale({ x: this.logoScale, y: this.logoScale })
        .opacity(this.logoOpacity)

      Text('Pure Live')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor(WORDMARK_COLOR)
        .letterSpacing(1.5)
        .margin({ top: 22 })
        .translate({ y: this.wordOffset })
        .opacity(this.wordOpacity)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(OVERLAY_BACKGROUND)
    .opacity(this.layerOpacity)
    // 启动期间吃掉所有触摸，避免点到底下还没出首帧的 Flutter 画面。
    .hitTestBehavior(HitTestMode.Block)
  }
}
