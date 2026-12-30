import { http } from "@kit.NetworkKit";
import { OSSDTO, Response, UserInfo } from "../common/types/type";
import Client, { RequestError } from '@aliyun/oss';
import { fileIo, picker } from '@kit.CoreFileKit';
import { JSON } from "@kit.ArkTS";
import { promptAction } from "@kit.ArkUI";


@CustomDialog
export struct InfoSettingDialog{
  @State newUserNickname:string  = '';
  @State newUserPhoneNumber:string  = '';
  @State newUserEmail:string  = '';
  @State newUserRemark:string  = '';
  @State newAvatarUrl:string  = '';
  InfoSettingDialogController?: CustomDialogController;
  private OSSDTO: OSSDTO = {
    accessKeyId: "",
    accessKeySecret: "",
    bucketName: "",
    http_endpoint: "",
    stsToken: ""
  }
  //获取初始化的配置
  async getOSSTokenSts(){
    let httpRequest = http.createHttp();
    httpRequest.request(
      'http://192.168.22.1:5000/drift-bottle/get-bottle-sts',
      {
        method: http.RequestMethod.GET,
        header: { 'Content-Type': 'application/json',
          'Authorization': `Bearer ${AppStorage.get('token')}`}
      },
      (err, data) => {
        if (!err) {
          let rawResponse: Response<OSSDTO> = JSON.parse(data.result as string) as Response<OSSDTO>;
          if(rawResponse.code===200){
            this.OSSDTO = rawResponse.data as OSSDTO;
          }else {
            AlertDialog.show({
              title: '提示',
              message:'暂时无法上传图片'
            })
          }
        }
      }
    )
  }
  async userInfoGet(){
    let httpRequest = http.createHttp();
    httpRequest.request(
      'http://118.202.10.118:35250/users/info',
      {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${AppStorage.get('token')}`,
        },
      },
      (err, data) => {
        if (!err) {
          const rawResponse: Response<UserInfo> = JSON.parse(data.result as string) as Response<UserInfo>;
          if (rawResponse.code===200) {
            this.newUserNickname = rawResponse.data!.userNickname as string;
            this.newAvatarUrl = rawResponse.data!.userAvatarUrl as string;
            this.newUserPhoneNumber = rawResponse.data!.userPhoneNumber as string;
            this.newUserEmail = rawResponse.data!.userEmail as string;
            this.newUserRemark = rawResponse.data!.userRemark as string;
          }
        }
        else {
          promptAction.showToast({ message: "发生错误,请稍后尝试。" });
        }
      }
    )
  }
  aboutToAppear(): void {
    this.getOSSTokenSts();
    this.userInfoGet();
  }
  //上传图片到OSS
  async uploadToOSS(arr: string[]): Promise<void> {
    console.info('arr: ', arr)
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
    const file: fileIo.File = await fileIo.open(arr[0], fileIo.OpenMode.READ_ONLY);
    try {
      await client.putObject({ bucket, key, data: file, });
    } finally {
      await fileIo.close(file);
    }
    this.newAvatarUrl = `https://sealand.oss-cn-beijing.aliyuncs.com/${key}`
  }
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
  async copyImgToCache(photoImgPath: string): Promise<string[]> {
    //获取目标地址文件夹目录
    let destPath = getContext().cacheDir
    //随机生成一个文件名
    let fileName = Date.now().toString()
    //固定一个文件扩展名
    const ext = 'jpg'
    //组合成一个完整的目标文件路径
    let fullPath = destPath + '/' + fileName + '.' + ext
    console.log('fullPath: ', fullPath);
    const file: fileIo.File = await fileIo.open(photoImgPath, fileIo.OpenMode.READ_ONLY);
    try {
      await fileIo.copyFile(file.fd, fullPath);
    } finally {
      await fileIo.close(file);
    }
    return [`file://${fullPath}`, fileName + '.' + ext]
  }
  async uploadInfo(){
    let httpRequest = http.createHttp();
    httpRequest.request(
      'http://118.202.10.118:35250/users/info',
      {
        method: http.RequestMethod.PUT,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${AppStorage.get('token')}`,
        },
        extraData: JSON.stringify({
          userNickname: this.newUserNickname,
          userPhoneNumber: this.newUserPhoneNumber,
          userEmail: this.newUserEmail,
          userRemark: this.newUserRemark,
          userAvatarUrl: this.newAvatarUrl
        })
      },
      (err, data) => {
        if (!err) {
          const rawResponse: Response = JSON.parse(data.result as string) as Response;
          if (rawResponse.code===200) {
            AppStorage.setOrCreate('userNickname',this.newUserNickname)
            AppStorage.setOrCreate('userAvatarUrl',this.newAvatarUrl)
            AppStorage.setOrCreate('userPhoneNumber',this.newUserPhoneNumber)
            AppStorage.setOrCreate('userEmail',this.newUserEmail)
            AppStorage.setOrCreate('userRemark',this.newUserRemark)
            promptAction.showToast({ message:"修改成功" });
            this.InfoSettingDialogController?.close();
          }
          else{
            promptAction.showToast({ message:"修改错误" });
          }
        }
        else {
          promptAction.showToast({ message: "发生错误,请稍后尝试。" });
        }
        httpRequest.destroy();
      })
  }


  build() {
    Column() {
      // 标题
      Text('修改个人信息')
        .fontSize(18) // 缩小字号
        .margin({ top: 20, bottom: 15 }) // 缩小间距

      // 头像上传区域
      Stack() {
        Text("请选择新的头像")
          .fontSize(14)
        Image(this.newAvatarUrl)
          .width(100)    // 缩小头像尺寸
          .height(100)
          .borderRadius(40)
          .margin({ bottom: 10 }) // 缩小间距
          .border({ width: 2, color: '#eee' })
          .onClick(async () => {
            console.info("OSSDTO", this.OSSDTO.stsToken)
            let imgUrl = await this.pickerAvatar();
            if (imgUrl) {
              let arr = await this.copyImgToCache(imgUrl);
              await this.uploadToOSS(arr);
            }
          })
      }
      .margin({ bottom: 20 }) // 缩小区域间距
      // 用户名输入框
      TextInput({ placeholder:AppStorage.get('userNickname'), text: this.newUserNickname })
        .placeholderColor('#999')
        .height(40)    // 缩小高度
        .margin({ bottom: 10 }) // 缩小间距
        .width('90%')
        .borderRadius(24)
        .backgroundColor(Color.White)
        .padding({ left: 20, right: 20 })
        .onChange((value: string) => {
          this.newUserNickname = value
        })


      // 手机号输入框
      TextInput({ placeholder: AppStorage.get('userPhoneNumber'), text: this.newUserPhoneNumber })
        .type(InputType.PhoneNumber)
        .placeholderColor('#999')
        .height(40)    // 缩小高度
        .margin({ bottom: 10 }) // 缩小间距
        .width('90%')
        .borderRadius(24)
        .backgroundColor(Color.White)
        .padding({ left: 20, right: 20 })
        .onChange((value: string) => {
          this.newUserPhoneNumber = value
        })

      // 邮箱输入框
      TextInput({ placeholder: AppStorage.get('userEmail'), text: this.newUserEmail })
        .type(InputType.Email)
        .placeholderColor('#999')
        .height(40)    // 缩小高度
        .margin({ bottom: 30 }) // 缩小间距
        .width('90%')
        .borderRadius(24)
        .backgroundColor(Color.White)
        .padding({ left: 20, right: 20 })
        .onChange((value: string) => {
          this.newUserEmail = value
        })
      //备注输入框
      TextArea({placeholder: AppStorage.get('userRemark'), text: this.newUserRemark})
        .placeholderColor('#999')
        .height(100)    // 缩小高度
        .margin({ bottom: 10 }) // 缩小间距
        .width('90%')
        .borderRadius(24)
        .backgroundColor(Color.White)
        .padding({ left: 20, right: 20 })
        .onChange((value: string) => {
          this.newUserRemark = value
        })

      Button('确认修改', { type: ButtonType.Capsule })
        .width('80%')
        .height(40)    // 缩小按钮高度
        .margin({ bottom: 15 })
        .backgroundColor($r('sys.color.brand'))
        .fontColor(Color.White)
        .fontSize(16)
        .stateEffect(true)
        .onClick(() => {
          this.uploadInfo()
        })
    }
    .width('80%')      // 缩小对话框宽度
    .height('70%')     // 缩小对话框高度
    .padding(15)       // 减少内边距
    .backgroundColor('#F5F5F5')
    .borderRadius(50)
  }
}