import { http } from "@kit.NetworkKit";
import { Response, TrendRichTextGet } from "../common/types/type";
import { CacheUtil } from "../common/utils/CacheUtils";
import { promptAction } from "@kit.ArkUI";
import { webview } from "@kit.ArkWeb";

const TAG = 'TrendPage'


@Builder
export function TrendPageBuilder() {
  TrendPage()
}
class TrendItemClass{
  public trendRichText:string;
  constructor(trendRichText: string) {
    this.trendRichText = trendRichText;
  }
  test():string{
    return this.trendRichText
  }
}

@Component
export struct TrendPage {
  @State trendParam: string = '';
  @State richText: string ='';
  @State testObj:TrendItemClass|undefined =undefined;
  async GetRichText(): Promise<string> {
    return new Promise<string>((resolve, reject) => {
      let httpRequest = http.createHttp();
      httpRequest.request(
        `http://118.202.10.118:35250/trends/${this.trendParam}`,
        {
          method: http.RequestMethod.GET,
          header: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${AppStorage.get('token')}`
          },
        },
        (err, data) => {
          if (!err) {
            try {
              const rawResponse: Response<TrendRichTextGet> =
                JSON.parse(data.result as string) as Response<TrendRichTextGet>;

              if(rawResponse.code === 200 && rawResponse.data?.trendRichTextContent) {
                this.richText = rawResponse.data.trendRichTextContent;
                console.log(this.richText + "富文本");
                resolve(this.richText); // 成功时解析
              } else if(rawResponse.code === 401) {
                // 授权处理
                AppStorage.set("privacyAgreed", false);
                CacheUtil.clearCache();
                getContext(this).getApplicationContext().clearUpApplicationData();
                reject("未授权");
              } else {
                promptAction.showToast({ message: rawResponse.message });
                reject(rawResponse.message);
              }
            } catch (e) {
              console.error("JSON解析错误", e);
              reject("数据解析失败");
            }
          } else {
            console.error("网络错误", err);
            reject("网络请求失败");
          }
        }
      );
    });
  }
  webviewController: webview.WebviewController = new webview.WebviewController();
  build() {
    NavDestination() {
      Column() {
        // 条件渲染：只有数据准备好才显示 WebView
        if (this.testObj) {
          Web({
            src: $rawfile('TrendShowView.html'),
            controller: this.webviewController
          })
            .onPageEnd(() => {
              // 此时 TrendShow 已注入
              this.webviewController.runJavaScript('injectHtmlContent()');
            })
            .javaScriptProxy({
              object: this.testObj,
              name: "TrendShow",
              methodList: ["test"],
              controller: this.webviewController
            })
        } else {
          // 加载状态提示
          Text('加载内容中...')
            .fontSize(18)
            .margin({ top: 50 })
        }
      }
    }
    .onReady(async cxt => {
      this.trendParam = cxt.pathInfo.param as string;
      try {
        const richTextContent = await this.GetRichText();
        this.testObj = new TrendItemClass(richTextContent);
      } catch (error) {
        // 错误处理
      }
    })
  }

}