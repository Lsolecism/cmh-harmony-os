# 测盟汇 yukino_cmh_HarmonyOS - 鸿蒙应用

## 项目报告

### 一、项目简介

yukino_cmh_HarmonyOS 是一个基于鸿蒙操作系统（HarmonyOS）开发的综合性应用，为用户提供科技学习、行业动态、会议合作等多项服务。该项目为东北大学软件学院大二下学期期末实训测盟会分属项目，将原项目训练计划书中的 uniapp 部分迁移为鸿蒙原生应用。

---

### 二、功能模块与实现

#### 1. 🏠 首页 (Home)
- **静态展示页面**，包括企业logo、企业名称、测盟汇介绍、轮播图。
- 主要用到 `Grid`、`Text`、`Swiper` 组件。
- 自定义企业`ItemData`进行渲染

**企业展示代码片段：**
```typescript
Grid() {
 ForEach(mainViewModel.getItemGridData(), (item: ItemData, index: number) => {
      GridItem() {
        Column() {
          Image(item.img)
            .width('50vp')
            .height('50vp')
          Text(item.title)
            .fontSize(12 + this.fontSizeOffset)
            .margin({ top: '4vp' })
        }
      }
    }, (item: ItemData) => JSON.stringify(item))
}
```

**轮播图代码片段：**
```typescript
Swiper(this.swiperController) {
    ForEach(mainViewModel.getSwiperImages(), (img: Resource) => {
      Image(img)
        .width('100%')
        .borderRadius($r('sys.float.account_list_corner_radius'))
        .height('200vp')
    }, (img: Resource) => JSON.stringify(img.id))
}
```

---

#### 2. 🚀 科技 (Technology)
- **课程学习功能**，支持课程搜索、分页、详情、视频播放与章节切换。
- 主要用到 `List`, `TextInput`, `Button`, `Video` 组件。

**课程搜索与分页代码片段：**
```typescript
// CoursePage.ets
@State pageNum: number = 1;
@State CourseList:Array<CourseItem> = [];
@State searchText: string = "";

async GetCourseList(pageNum:number){
    let httpRequest = http.createHttp();
    //需要直接进行中文的编码
    const encodedSearch = encodeURIComponent(this.searchText);
    httpRequest.request(
      `http://你的ip:端口/courses?		pageNum=${pageNum}&pageSize=10&isAscending=0&courseName=${encodedSearch}`,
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
}



ListItem() {
  Row() {
    Image(item.courseCoverUrl)
    Column() {
      Text(item.courseName)
      Text(item.courseDescription)
      Text(item.courseAuthorName)
    }
  }
  .onClick(()=>{
    let courseParam: CourseItem  = item;
    let pethInfo: NavPathInfo = new  NavPathInfo("CoursePage",courseParam);
    this.pathStack.pushDestination(pethInfo,true);
  })
}
```

**课程详情与视频切换代码片段：**
```typescript
// CoursePage.ets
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
      `http://courses/contents/${this.courseId}`,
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

//点击切换
Row() {
  Text('第'+item.courseContentRankNumber+'节')
  Text(item.courseContentName)
}
.onClick(() => {
  this.changeVideo(item.courseVideoUrl); // 假设item有videoUrl字段
  // 更新当前课程内容名称
  this.courseContentName = item.courseContentName;
})
```

---

#### 3. 📰 动态 (Trends)
- **行业动态查看**，支持富文本展示与详情页。
- 主要用到 `Web` 组件。

**动态详情代码片段：**
```typescript
// TrendPage.ets

//必须定义不然TrendShowView.html接受不到数据无法进行富文本的dom注入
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
        `http://trends/${this.trendParam}`,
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
```

---

#### 4. 🤝 合作 (Cooperate)
- **会议管理功能**，包括会议列表、详情、回执填写。
- 主要用到 `List`, `Web`, `Dialog` 组件。

**会议列表与详情代码与前面几个模块相似故不再赘述**

**会议回执填写代码片段与前面几个模块相似故不再赘述**

---

#### 5. 👤 我的 (Profile)
- **用户信息管理**，头像上传、字体设置、隐私政策、缓存清理、关于。
- 主要用到 `Dialog`, `ImagePicker`, `Web`, `util` 工具类。

**头像上传代码片段：**

```typescript
// InfoSettingDialog.ets
  // 提取图片的函数
  async pickerAvatar() {
    //1.引导用户选择一张系统相册照片
    //1.1绑定用户只能从系统相册选择一张图片
    const options = new picker.PhotoSelectOptions
    options.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE //只能选择相片资源
    options.maxSelectNumber = 1 //最大选择图片数目

    //1.2 利用PhotoViewPicker对象实例中的select自动获取到用户选择的那张图片的地址
    const pickerView = new picker.PhotoViewPicker()
    let urls = await pickerView.select(options)
    if (urls.photoUris.length <= 0) {
      return
    }
    let imgUrl = urls.photoUris[0]
    return imgUrl
  }
  async copyImgToCache(photoImgPath: string) {
    //
    // 2.1 根据源地址获取文件的磁盘目录，通过openSync()来获得的内存地址
    const file = fs.openSync(photoImgPath, fs.OpenMode.READ_ONLY)
    let fileFD = file.fd
    //2.2利用fs拷贝到目标地址
    //获取目标地址文件夹目录
    let destPath = getContext().cacheDir
    //随机生成一个文件名
    let fileName = Date.now().toString()
    //固定一个文件扩展名
    const ext = 'jpg'
    //组合成一个完整的目标文件路径
    let fullPath = destPath + '/' + fileName + '.' + ext
    console.log('fullPath: ', fullPath);
    fs.copyFileSync(fileFD, fullPath)
    return [`file://${fullPath}`, fileName + '.' + ext]
  }
//上传图片到OSS
  async uploadToOSS(arr:string[]){
    console.info('arr: ', arr)
    const file =fs.openSync(arr[0], fs.OpenMode.READ_ONLY)
    const client = new Client({
      accessKeyId: this.OSSDTO.accessKeyId,
      accessKeySecret: this.OSSDTO.accessKeySecret,
      securityToken: this.OSSDTO.stsToken,
      region: 'oss-cn-beijing',
    });
    const bucket =this.OSSDTO.bucketName;
    const key = arr[1];
    console.info('oss client: ', client);
    // 超时的问题，待解决现在是可以上传但是无法回复我url
    await client.putObject({ bucket, key, data: file, });
    await fileIo.close(file);
    this.newAvatarUrl = `https://你自己的桶/${key}`
  }
```

**缓存清理代码片段：**

```typescript
//清除缓存的代码工具函数
  public static clearCache(){
    const ctx = getContext()
    //获取当前ability的缓存路径
    const ctxCacheDir = ctx.cacheDir
    //判断是否有这个文件
    const ctxExist = fileIo.accessSync(ctxCacheDir)
    if (ctxExist) {
      //清除缓存
      fileIo.rmdirSync(ctxCacheDir)
    }
    //获得应用级的上下文
    const app = ctx.getApplicationContext()
    //应用级的缓存目录
    const appCacheDir = app.cacheDir
    //判断有无文件
    const appExist = fileIo.accessSync(appCacheDir)
    if (appExist) {
      //清除缓存
      fileIo.rmdirSync(appCacheDir)
    }
    promptAction.showToast({ message: '清理完毕' })
  }
```

**关于HTML页面代码片段：**

```html
//样式需要全局定义确保统一

<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title></title>
    <style>
        .show-container {
            width: 100vw;
            min-height: 100vh;
            background-color: var(--background-color);
            overflow-x: hidden;
        }

        .content-wrapper {
            width: 100%;
            padding: 10px;
            margin: 0;
            line-height: 1.6;
            font-size: 16px;
            color: var(--text-color);
            box-sizing: border-box;
        }

        /* 标题样式 */
        .show-container h1 {
            font-size: 24px;
            margin-top: 30px;
            padding-bottom: 8px;
            border-bottom: 2px solid var(--primary-color);
            color: var(--text-color);
            word-break: break-word;
        }

        .show-container h2 {
            font-size: 20px;
            margin: 12px 0;
            padding-bottom: 6px;
            border-bottom: 1px solid var(--primary-color);
            color: var(--text-color);
            word-break: break-word;
        }

        .show-container h3 {
            font-size: 18px;
            margin: 10px 0;
            color: var(--text-color);
            word-break: break-word;
        }

        /* 图片样式 */
        .show-container img {
            width: calc(100% - 20px) !important;
            height: auto !important;
            border-radius: 6px;
            margin: 10px auto;
            display: block;
            box-shadow: 0 2px 6px rgba(0,0,0,0.1);
        }

        /* 段落样式 */
        .show-container p {
            margin: 10px 0;
            font-size: 16px;
            line-height: 1.6;
            color: var(--text-color);
            word-break: break-word;
        }

        /* 链接样式 */
        .show-container a {
            color: var(--link-color);
            text-decoration: none;
            padding: 2px 0;
            word-break: break-all;
            display: inline-block;
        }

        /* 列表样式 */
        .show-container ul {
            padding-left: 1.2em;
            margin: 10px 0;
            list-style-type: none;
        }

        .show-container li {
            margin: 6px 0;
            font-size: 16px;
            color: var(--text-color);
            line-height: 1.6;
            position: relative;
        }

        .show-container li::before {
            content: "•";
            color: var(--primary-color);
            position: absolute;
            left: -1em;
        }

        /* 代码块样式 */
        .show-container pre {
            background: var(--background-color);
            padding: 12px;
            border-radius: 6px;
            overflow-x: auto;
            margin: 10px 0;
            border: 1px solid var(--border);
            font-size: 14px;
        }

        /* 表格样式 */
        .show-container table {
            width: 100%;
            overflow-x: auto;
            display: block;
            border-collapse: collapse;
            margin: 10px 0;
            font-size: 14px;
        }

        .show-container td,
        .show-container th {
            padding: 8px;
            border: 1px solid var(--border);
        }

        /* 返回按钮区域 */
        .back-section {
            margin: 15px 0;
            text-align: center;
            padding: 0 10px;
        }

        /* 作者信息和描述 */
        .show-container .article-info {
            font-size: 16px;
            color: var(--text-color);
            margin: 10px 0;
            line-height: 1.6;
        }

        /* 触摸优化 */
        .show-container a,
        .show-container button {
            min-height: 44px;
            min-width: 44px;
            display: inline-flex;
            align-items: center;
        }
    </style>
</head>
<body>
<div id="article-content" class="show-container">
    <div class="content-wrapper">
    </div>
</div>
</body>
<script>
    //将富文本动态注入DOM
    function injectHtmlContent() {
        let htmlContent = TrendShow.test();
        const container = document.getElementById('article-content');
        if (htmlContent) {
            container.innerHTML = `
                <div class="content-wrapper">
                    ${htmlContent}
                </div>
            `;
        } else {
            container.innerHTML = '<div class="content-wrapper"><p>文章未找到</p></div>';
        }
    }
</script>
</html>
```

---

### 三、项目结构

```
SeaLandyukino/
├── entry/
│   ├── src/main/
│   │   ├── ets/
│   │   │   ├── pages/             # 页面组件
│   │   │   │   ├── MainPage.ets
│   │   │   │   ├── CoursePage.ets
│   │   │   │   ├── TrendPage.ets
│   │   │   │   ├── MeetingPage.ets
│   │   │   │   ├── MeetingShowPage.ets
│   │   │   │   └── LoginPage.ets
│   │   │   ├── view/              # 视图组件
│   │   │   │   ├── Home.ets
│   │   │   │   ├── Course.ets
│   │   │   │   ├── Dynamic.ets
│   │   │   │   ├── Cooperate.ets
│   │   │   │   ├── AboutDialog.ets
│   │   │   │   ├── ClearCacheDialog.ets
│   │   │   │   ├── InfoSettingDialog.ets
│   │   │   │   ├── MeetingDialog.ets
│   │   │   │   ├── PrivacyDialog.ets
│   │   │   │   ├── SliderCustomDialog.ets
│   │   │   │   └── Setting.ets
│   │   │   ├── viewmodel/
│   │   │   ├── common/            # 公共组件、工具类、用户首选项DB
│   │   │   └── entryability/
│   │   ├── resources/
│   │   └── module.json5
├── AppScope/
├── oh-package.json5
└── build-profile.json5
```

---

### 四、技术特性
- **开发框架**: HarmonyOS ArkTS
- **UI组件**: ArkUI
- **状态管理**: 响应式数据绑定
- **网络请求**: 支持HTTP/HTTPS
- **对象存储**: 阿里云OSS
- **本地存储**: 用户首选项DB

---

### 五、主要依赖
- **@aliyun/oss**: 阿里云对象存储服务
- **@ohos/hypium**: 鸿蒙测试框架
- **@ohos/hamock**: 鸿蒙模拟框架

---

### 六、权限说明
- `ohos.permission.INTERNET`: 网络访问权限
- `ohos.permission.GET_NETWORK_INFO`: 获取网络信息权限

---

### 七、开发规范
- 遵循 ArkTS 编码规范
- 使用 TypeScript 进行类型检查
- 遵循鸿蒙应用开发最佳实践
- 代码注释完整，便于维护

---

### 八、联系方式
- 项目维护者: 苡於
- 邮箱: 1738978509@qq.com
- 项目地址: https://gitee.com/yi-yu-chen/yukino_cmh_-harmony-os

---

**注意**: 这是一个鸿蒙应用项目，需要鸿蒙开发环境才能正常运行和开发。模拟器中接收阿里云的对象存储会超时，所以只能自己拼接并返回给后端新图片的URL。