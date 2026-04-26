import { CourseGet, CourseItem, DynamicGet, DynamicItem, Response } from "../common/types/type";
import { http } from "@kit.NetworkKit";
import { promptAction } from "@kit.ArkUI";
import { CacheUtil } from "../common/utils/CacheUtils";



@Component
export default struct Course{
  @State pageNum: number = 1;
  @State CourseList:Array<CourseItem> = [];
  @State searchText: string = "";
  @Link pathStack: NavPathStack;
  async aboutToAppear(): Promise<void> {
    await this.GetCourseList(1);
  }
  async GetCourseList(pageNum:number){
    let httpRequest = http.createHttp();
    //需要直接进行中文的编码
    const encodedSearch = encodeURIComponent(this.searchText);
    httpRequest.request(
      `http://118.202.10.118:35250/courses?pageNum=${pageNum}&pageSize=10&isAscending=0&courseName=${encodedSearch}`,
      {
        method: http.RequestMethod.GET,
        header: { 'Content-Type': 'application/json',
          'Authorization': `Bearer ${AppStorage.get('token')}`},
      },
      (err, data) => {
        if (!err) {
          const rawResponse: Response<CourseGet> = JSON.parse(data.result as string)as Response<CourseGet>;
          if(rawResponse.code===200){
            if(rawResponse.data?.records){
              if (rawResponse.data.records.length !== 0) {
                this.CourseList = [...rawResponse.data.records];
              }else {
                promptAction.showToast({ message: '没有更多课程了' });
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
      Text('课程')
        .fontSize(26)
        .fontWeight(700)
        .margin({
          top: '48vp',
          bottom: '12vp'
        })
      Row(){
        TextInput({ placeholder: '搜索课程', text: this.searchText },)
          .onChange((value: string) => {
            this.searchText = value;
            console.info('searchText',this.searchText)
          })
          .width('250vp')
        Button('搜索')
          .onClick(() => {
            this.GetCourseList(1);
          })
         .width('100vp')
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ bottom: '20vp' })
      Scroll() {
        List() {
          ForEach(this.CourseList, (item: CourseItem) => {
            ListItem() {
              Row() {
                Image(item.courseCoverUrl)
                  .width('130vp')
                  .height('80vp')
                  .objectFit(ImageFit.Cover)
                  .borderRadius(8)
                  .margin({ right: '12vp' })

                Column() {
                  Text(item.courseName)
                    .width('190vp')
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .maxLines(1)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                  Text(item.courseDescription)
                    .width('190vp')
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .maxLines(2)
                    .margin({ top: '4vp' })
                    .fontSize(12)
                    .fontColor('#99182431')
                  Text(item.courseAuthorName)
                    .fontSize(12)
                    .fontColor('#99182431')
                }
                .alignItems(HorizontalAlign.Start)
              }
              .onClick(()=>{
                let courseParam: CourseItem  = item;
                let pethInfo: NavPathInfo = new  NavPathInfo("CoursePage",courseParam);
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
            if (this.pageNum>2) {
              this.pageNum--;
            }
            this.GetCourseList(this.pageNum);
          })
        Button('下一页')
          .onClick(() => {
            this.pageNum++;
            this.GetCourseList(this.pageNum);
          })
      }.justifyContent(FlexAlign.SpaceBetween)
      .width('60%')
    }
    .width('100%')
  }
}