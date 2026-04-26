import { DynamicGet, DynamicItem, Response } from "../common/types/type";
import { http } from "@kit.NetworkKit";
import { promptAction } from "@kit.ArkUI";
import { CacheUtil } from "../common/utils/CacheUtils";

@Component
export default struct Dynamic{
  @State pageNum: number = 1;
  @State DynamicList:Array<DynamicItem> = [];
  @State searchText: string = '';
  @Link pathStack: NavPathStack;
  async aboutToAppear(): Promise<void> {
    await this.GetDynamicList(1);
  }
  async GetDynamicList(pageNum:number){
    let httpRequest = http.createHttp();
    const encodedSearch = encodeURIComponent(this.searchText);
    httpRequest.request(
      `http://118.202.10.118:35250/trends?pageNum=${this.pageNum}&pageSize=10&trendName=${encodedSearch}&isAscending=0`,
      {
        method: http.RequestMethod.GET,
        header: { 'Content-Type': 'application/json',
          'Authorization': `Bearer ${AppStorage.get('token')}`},
      },
      (err, data) => {
        if (!err) {
          const rawResponse: Response<DynamicGet> = JSON.parse(data.result as string)as Response<DynamicGet>;
          if(rawResponse.code===200){
            if(rawResponse.data?.records){
              if (rawResponse.data?.records.length !==0) {
                this.DynamicList = [...rawResponse.data.records];
              }else {
                promptAction.showToast({ message: '没有更多动态了' });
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
    Column() {
      Text('动态')
        .fontSize(26)
        .fontWeight(700)
        .margin({
          top: '48vp',
          bottom: '12vp'
        })
      Row(){
        TextInput({ placeholder: '搜索动态', text: this.searchText },)
          .onChange((value: string) => {
            this.searchText = value;
          })
          .width('250vp')
        Button('搜索')
          .onClick(() => {
            this.GetDynamicList(1)
          })
        .width('100vp')
      }
      .margin({ bottom: '20vp' })
      .width('100%')
      Scroll() {
        List() {
          ForEach(this.DynamicList, (item: DynamicItem) => {
            ListItem() {
              Row() {
                Image(item.trendCoverUrl)
                  .width('130vp')
                  .height('80vp')
                  .objectFit(ImageFit.Cover)
                  .borderRadius(8)
                  .margin({ right: '12vp' })
                Column() {
                  Text(item.trendName)
                    .width('190vp')
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .maxLines(1)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                  Text(item.trendSummary)
                    .width('190vp')
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .maxLines(2)
                    .margin({ top: '4vp' })
                    .fontSize(12)
                    .fontColor('#99182431')
                  Text(item.trendCompanyName)
                    .width('190vp')
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .maxLines(2)
                    .margin({ top: '4vp' })
                    .fontSize(12)
                    .fontColor('#99182431')
                    .fontColor('#99182431')
                }
                .alignItems(HorizontalAlign.Start)
              }
              .onClick(()=>{
                let trendParam: string  = item.trendId;
                let pethInfo: NavPathInfo = new  NavPathInfo("TrendPage",trendParam);
                this.pathStack.pushDestination(pethInfo,true);
              })
              .width('100%')
              .padding({
                left: '12vp',
                right: '12vp',
                top: '12vp',
                bottom: '12vp'
              })
              .justifyContent(FlexAlign.SpaceBetween)
            }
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
      .height('550vp')
      .align(Alignment.TopStart)
      .scrollBar(BarState.Off)

      Row() {
        Button('上一页')
          .onClick(() => {
            this.pageNum--;
            this.GetDynamicList(this.pageNum);
          })
        Button('下一页')
          .onClick(() => {
            this.pageNum++;
            this.GetDynamicList(this.pageNum);
          })
      }.justifyContent(FlexAlign.SpaceBetween)
      .width('60%')
    }
  }
}