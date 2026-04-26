import { CourseContentItem, CourseItem, MeetingGet, MeetingItem, Response } from "../common/types/type";
import { http } from "@kit.NetworkKit";
import { promptAction } from "@kit.ArkUI";
import { CacheUtil } from "../common/utils/CacheUtils";


@Builder
export function CoursePageBuilder() {
  CoursePage()
}
interface DurationObject {
  duration: number;
}

interface TimeObject {
  time: number;
}

interface FullscreenObject {
  fullscreen: boolean;
}

@Component
export struct CoursePage{
  //课程的方面参数
  @State courseId: string = '';
  @State courseName: string = '';
  @State courseDescription: string = '';
  @State courseParams: CourseItem|undefined =undefined;

  @State pathStack: NavPathStack = new NavPathStack();
  @State courseContentList: Array<CourseContentItem> = [];
  @State courseContentName: string = '课程详情';
  //视频的参数
  @State courseVideoUrl: string = '';
  controller: VideoController = new VideoController();
  @State curRate: PlaybackSpeed = PlaybackSpeed.Speed_Forward_1_00_X;
  @State isAutoPlay: boolean = false;
  @State showControls: boolean = true;
  @State isShortcutKeyEnabled: boolean = false;
  async GetCourseContentList(){
    let httpRequest = http.createHttp();
    httpRequest.request(
      `http://118.202.10.118:35250/courses/contents/${this.courseId}`,
      {
        method: http.RequestMethod.GET,
        header: { 'Content-Type': 'application/json',
          'Authorization': `Bearer ${AppStorage.get('token')}`},
      },
      (err, data) => {
        if (!err) {
          const rawResponse: Response<Array<CourseContentItem>> = JSON.parse(data.result as string)as Response<Array<CourseContentItem>>;
          if(rawResponse.code===200){
            if(rawResponse.data){
              this.courseContentList = [...rawResponse.data];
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

  // 在 struct 内部添加方法
  changeVideo(newUrl: string) {
    // 1. 先暂停当前播放（如果正在播放）
    this.controller.stop();

    // 2. 更新视频URL状态
    this.courseVideoUrl = newUrl;

    // 3. 重置播放器状态（可选）
    this.controller = new VideoController();

    // 4. 开始播放新视频
    setTimeout(() => {
      this.controller.start();
    }, 300); // 给视频加载留出短暂时间
  }

  build() {
    NavDestination() {
      Scroll() {
        Column() {
          Text(this.courseContentName)
            .fontSize(26)
            .fontWeight(700)
            .margin({
              top: '48vp',
              bottom: '12vp'
            })
          Video({
            src: this.courseVideoUrl,
            currentProgressRate: this.curRate, //设置播放速度
            controller: this.controller,
          })
            .borderRadius(15)
            .width('95%')
            .height(250)
            .autoPlay(this.isAutoPlay)
            .controls(this.showControls)
            .objectFit(ImageFit.Fill)//设置视频填充模式为ImageFit.Fill
            .enableShortcutKey(this.isShortcutKeyEnabled)
            .onStart(() => {
              console.info('onStart')
            })
            .onPause(() => {
              console.info('onPause')
            })
            .onFinish(() => {
              console.info('onFinish')
            })
            .onError(() => {
              console.info('onError')
            })
            .onStop(() => {
              console.info('onStop')
            })
            .onPrepared((e?: DurationObject) => {
              if (e != undefined) {
                console.info('onPrepared is ' + e.duration)
              }
            })
            .onSeeking((e?: TimeObject) => {
              if (e != undefined) {
                console.info('onSeeking is ' + e.time)
              }
            })
            .onSeeked((e?: TimeObject) => {
              if (e != undefined) {
                console.info('onSeeked is ' + e.time)
              }
            })
            .onUpdate((e?: TimeObject) => {
              if (e != undefined) {
                console.info('onUpdate is ' + e.time)
              }
            })
            .onFullscreenChange((e?: FullscreenObject) => {
              if (e != undefined) {
                console.info('onFullscreenChange is ' + e.fullscreen)
              }
            })

          Text(this.courseDescription)
            .width('100%')
            .textAlign(TextAlign.Start)
            .padding({ left: '12vp' })
            .margin({ top: '8vp' })

          Text('课程目录')
            .width('100%')
            .textAlign(TextAlign.Start)
            .padding({ left: '12vp' })
            .margin({
              top: '20vp',
              bottom: '12vp'
            })
            .fontSize(18)
            .fontWeight(FontWeight.Bold)


          List() {
            ForEach(this.courseContentList, (item: CourseContentItem) => {
              ListItem() {
                Row() {
                  Text('第'+item.courseContentRankNumber+'节')
                    .width('190vp')
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .maxLines(1)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                  Text(item.courseContentName)
                    .width('190vp')
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .maxLines(2)
                    .margin({ top: '4vp' })
                    .fontSize(12)
                    .fontColor('#99182431')
                }
                .onClick(() => {
                  this.changeVideo(item.courseVideoUrl); // 假设item有videoUrl字段
                  // 更新当前课程内容名称
                  this.courseContentName = item.courseContentName;
                })
                .width('100%')
                .padding({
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
          .margin({ bottom: '20vp',left:'12vp',right:'12vp' })
        }
      }
      .height('100%')
      .align(Alignment.TopStart)
      .scrollBar(BarState.Off)
    }
    .onReady(cxt=>{
      this.pathStack=cxt.pathStack;
      this.courseParams=cxt.pathInfo.param as CourseItem;
      this.courseId=this.courseParams.courseId;
      this.courseName=this.courseParams.courseName;
      this.courseDescription=this.courseParams.courseDescription;
      this.GetCourseContentList();
    })
    .backgroundColor('#F1F3F5')
    .hideTitleBar(true)
  }
}