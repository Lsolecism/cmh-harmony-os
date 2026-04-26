import { DynamicGet, DynamicItem, MeetingGet, MeetingItem, Response } from "../common/types/type";
import { http } from "@kit.NetworkKit";
import { promptAction } from "@kit.ArkUI";
import { CacheUtil } from "../common/utils/CacheUtils";
import { MeetingDialog } from "../view/MeetingDialog";


@Builder
export function MeetingPageBuilder() {
  MeetingPage()
}


@Component
export struct MeetingPage{
  @State pageNum: number = 1;
  @State MeetingList:Array<MeetingItem> = [];
  @State searchText: string = '';
  @State pathStack: NavPathStack = new NavPathStack();
  async aboutToAppear(): Promise<void> {
    await this.GetMeetingList(1);
  }
  async GetMeetingList(pageNum:number){
    console.info('搜索会议')
    let httpRequest = http.createHttp();
    const encodedSearch = encodeURIComponent(this.searchText);
    httpRequest.request(
      `http://118.202.10.118:35250/meeting/list?pageNum=${pageNum}&pageSize=10&meetingName=${encodedSearch}`,
      {
        method: http.RequestMethod.GET,
        header: { 'Content-Type': 'application/json',
          'Authorization': `Bearer ${AppStorage.get('token')}`},
      },
      (err, data) => {
        if (!err) {
          console.info('搜索会议返回数据',data.result as string)
          const rawResponse: Response<MeetingGet> = JSON.parse(data.result as string)as Response<MeetingGet>;
          if(rawResponse.code===200){
            if(rawResponse.data?.records){
              if (rawResponse.data?.records.length !==0) {
                this.MeetingList = [...rawResponse.data.records];
              }else {
                promptAction.showToast({ message: '没有更多会议了' });
                this.pageNum = this.pageNum--;
                console.info(this.pageNum.toString())

              }
            }
          }else if(rawResponse.code===401){
            AppStorage.set("privacyAgreed",false);
            CacheUtil.clearCache();
            getContext(this).getApplicationContext().clearUpApplicationData();
          }
          else{
            promptAction.showToast({ message: rawResponse.message });
          }
        }
      }
    )
  }

  build() {
    NavDestination() {
      Column() {
        Text('会议')
          .fontSize(26)
          .fontWeight(700)
          .margin({
            top: '48vp',
            bottom: '12vp'
          })
        Row(){
          TextInput({ placeholder: '搜索会议', text: this.searchText },)
            .onChange((value: string) => {
              this.searchText = value;
              console.info('searchText',this.searchText)
            })
            .width('200vp')
          Button('搜索')
            .onClick(() => {
              this.GetMeetingList(1);
            })
            .width('100vp')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ bottom: '20vp' })

        Scroll() {
          List() {
            ForEach(this.MeetingList, (item: MeetingItem) => {
              ListItem() {
                Row() {
                  Image(item.meetingCoverUrl)
                    .width('130vp')
                    .height('80vp')
                    .objectFit(ImageFit.Cover)
                    .borderRadius(8)
                    .margin({ right: '12vp' })
                  Column() {
                    Text(item.meetingName)
                      .width('190vp')
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .maxLines(1)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                    Text(item.meetingLocation)
                      .width('190vp')
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .maxLines(2)
                      .margin({ top: '4vp' })
                      .fontSize(12)
                      .fontColor('#99182431')
                  }
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
                .padding({
                  left: '12vp',
                  right: '12vp',
                  top: '12vp',
                  bottom: '12vp'
                })
                .justifyContent(FlexAlign.SpaceBetween)
              }
              .onClick(() => {
                let meetingParam: MeetingItem = item;
                let pathInfo: NavPathInfo = new NavPathInfo("MeetingShowPage", meetingParam);
                this.pathStack.pushDestination(pathInfo, true);
                console.info('meetingParam点击了',meetingParam)
              })
              .margin({ bottom: '8vp' })
              .borderRadius('16vp')
              .backgroundColor('#ffffff')
              .borderRadius($r('app.float.home_backgroundImage_borderRadius'))
              .align(Alignment.TopStart)
              .width('100%')
            })
          }
          .margin({ bottom: '20vp' })
        }
        .height('620vp')
        .align(Alignment.TopStart)
        .scrollBar(BarState.Off)

        Row() {
          Button('上一页')
            .onClick(() => {
              this.pageNum--;
              this.GetMeetingList(this.pageNum);
            })
          Button('下一页')
            .onClick(() => {
              this.pageNum++;
              this.GetMeetingList(this.pageNum);
            })
        }.justifyContent(FlexAlign.SpaceBetween)
        .width('80%')
        .margin({bottom: '20vp'})
      }.width('90%')
      .margin({bottom: '20vp'})
    }
    .backgroundColor('#F1F3F5')
    .hideTitleBar(true)
    .margin({bottom: '20vp'})
    .onReady(cxt=>{
      this.pathStack=cxt.pathStack;
    })
  }

}