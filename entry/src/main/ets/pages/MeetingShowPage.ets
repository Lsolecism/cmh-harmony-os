import { http } from "@kit.NetworkKit";
import { MeetingItem, Response, TrendRichTextGet } from "../common/types/type";
import { CacheUtil } from "../common/utils/CacheUtils";
import { promptAction } from "@kit.ArkUI";
import { webview } from "@kit.ArkWeb";
import { MeetingDialog } from "../view/MeetingDialog";

@Builder
export function MeetingShowPageBuilder() {
  MeetingShowPage()
}
class MeetingItemClass{
  private meetingRichText:string;
  constructor(trendRichText: string) {
    this.meetingRichText = trendRichText;
  }
  test():string{
    return this.meetingRichText
  }
}
@Component
export struct MeetingShowPage {
  @State pathStack: NavPathStack = new NavPathStack();
  @State meetingParam: MeetingItem|undefined = undefined;
  @State richText: string =  '';
  @State testObj:MeetingItemClass|undefined =undefined;
  webviewController: webview.WebviewController = new webview.WebviewController();
  @State meetingRegistrationMeetingId: string = '';
  @State meetingTransportWays:Array<string> = [];
  MeetingDialogController:  CustomDialogController = new CustomDialogController({
    builder: MeetingDialog({
      meetingTransportWays:this.meetingTransportWays,
      meetingRegistrationMeetingId:this.meetingRegistrationMeetingId,
    }),
    alignment: DialogAlignment.Bottom,
    customStyle: true,
  });

  build() {
    NavDestination(){
      Scroll(){
        Column() {
          Text('会议通知：'+this.meetingParam?.meetingName)
            .fontSize(26)
            .fontWeight(700)
            .margin({
              top: '48vp',
              bottom: '12vp'
            })
          Text(this.meetingParam?.meetingLocation)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .margin({
              top: '4vp',
              bottom: '12vp'
            })
          Text(this.meetingParam?.meetingBeginTime+' - '+this.meetingParam?.meetingEndTime)
            .fontSize(12)
            .fontColor('#99182431')
            .margin({
              top: '4vp',
              bottom: '12vp'
            })
          Button('填写参会回执')
            .onClick(() => {
              this.MeetingDialogController.open()
            })
          Web({src:$rawfile('TrendShowView.html'),controller:this.webviewController})
            .onPageEnd(()=>{
              this.webviewController.runJavaScript('injectHtmlContent()')
            })
            .javaScriptProxy({
              object:this.testObj,
              name:"TrendShow",
              methodList:["test"],
              controller:this.webviewController
            })
        }
      }
      .backgroundColor('#F1F3F5')
      .scrollBar(BarState.Off)
    }
    .onReady(cxt=>{
      this.pathStack=cxt.pathStack;
      this.meetingParam=cxt.pathInfo.param as MeetingItem;
      this.meetingRegistrationMeetingId = this.meetingParam.meetingId;
      this.meetingTransportWays = this.meetingParam.meetingTransportWays;
      this.richText = this.meetingParam.meetingRichText;
      this.testObj = new MeetingItemClass(this.richText);
    })
  }

}