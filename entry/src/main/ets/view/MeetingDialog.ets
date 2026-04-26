import { http } from "@kit.NetworkKit";
import { Response } from "../common/types/type";
import { promptAction } from "@kit.ArkUI";
import { getDateString } from "../common/utils/DateToSting";

@CustomDialog
export struct MeetingDialog {
  MeetingDialogController?: CustomDialogController;
  @Prop meetingRegistrationMeetingId: string = '';// 会议ID这个从父组件的参数中获取
  @Prop meetingTransportWays:Array<string> = [];//这个也是从父组件中获取
  @State meetingRegistrationCompanyName: string = '';
  @State meetingRegistrationUserName: string = '';
  @State meetingRegistrationUserGender: boolean = false; // 默认选中第一个选项
  @State meetingRegistrationPhoneNumber: string = '';
  @State meetingRegistrationUserEmail: string = '';
  @State meetingRegistrationRoomType: string = '';
  @State meetingRegistrationArriveWay:string = '';
  @State meetingRegistrationLeaveWay: string = '';
  @State meetingRegistrationArriveTime: Date = new Date() ;
  @State meetingRegistrationLeaveTime: Date = new Date();
  @State meetingRegistrationArriveTransportId: string = '';//车次
  @State meetingRegistrationLeaveTransportId: string = '';
  @State meetingRegistrationRemark: string = '';

  constructor(params?:{meetingRegistrationMeetingId:string,meetingTransportWays:Array<string>}) {
    super();
    if (params) {
      this.meetingRegistrationMeetingId = params.meetingRegistrationMeetingId;
      this.meetingTransportWays = params.meetingTransportWays;
    }
  }


  reset(){
    this.meetingRegistrationCompanyName = '';
    this.meetingRegistrationUserName = '';
    this.meetingRegistrationUserGender = false;
    this.meetingRegistrationPhoneNumber = '';
    this.meetingRegistrationUserEmail = '';
    this.meetingRegistrationRoomType = '';
    this.meetingRegistrationArriveWay = '';
    this.meetingRegistrationLeaveWay = '';
    this.meetingRegistrationArriveTime = new Date();
    this.meetingRegistrationLeaveTime = new Date();
    this.meetingRegistrationArriveTransportId = '';
    this.meetingRegistrationLeaveTransportId = '';
    this.meetingRegistrationRemark = '';
  }
  async addMeetingRegister() {
    console.info('addMeetingRegister', this.meetingRegistrationMeetingId);
    console.info(this.meetingRegistrationCompanyName)
    console.info(this.meetingRegistrationUserName)
    console.info(String(this.meetingRegistrationUserGender))
    console.info(this.meetingRegistrationPhoneNumber)
    console.info(this.meetingRegistrationUserEmail)
    console.info(this.meetingRegistrationRoomType)
    console.info(this.meetingRegistrationArriveWay)
    console.info(this.meetingRegistrationLeaveWay)
    console.info(getDateString(this.meetingRegistrationArriveTime))
    console.info(getDateString(this.meetingRegistrationLeaveTime))
    console.info(this.meetingRegistrationArriveTransportId)
    console.info(this.meetingRegistrationLeaveTransportId)
    console.info(this.meetingRegistrationRemark)

    let httpRequest = http.createHttp();
    httpRequest.request(
      'http://118.202.10.118:35250/meeting-registration',
      {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json',
          'Authorization': `Bearer ${AppStorage.get('token')}`},
        extraData: JSON.stringify({
          meetingRegistrationMeetingId: this.meetingRegistrationMeetingId,
          meetingRegistrationCompanyName: this.meetingRegistrationCompanyName,
          meetingRegistrationUserName: this.meetingRegistrationUserName,
          meetingRegistrationUserGender: this.meetingRegistrationUserGender,
          meetingRegistrationUserPhoneNumber: this.meetingRegistrationPhoneNumber,
          meetingRegistrationUserEmail: this.meetingRegistrationUserEmail,
          meetingRegistrationRoomType: this.meetingRegistrationRoomType,
          meetingRegistrationArriveTransportWay: this.meetingRegistrationArriveWay,
          meetingRegistrationLeaveTransportWay: this.meetingRegistrationLeaveWay,
          meetingRegistrationArriveTime: getDateString(this.meetingRegistrationArriveTime),
          meetingRegistrationLeaveTime: getDateString(this.meetingRegistrationLeaveTime),
          meetingRegistrationArriveTransportId: this.meetingRegistrationArriveTransportId,
          meetingRegistrationLeaveTransportId: this.meetingRegistrationLeaveTransportId,
          meetingRegistrationRemark: this.meetingRegistrationRemark
        })
      },
      (err, data) => {
        if (!err) {
          const rawResponse: Response = JSON.parse(data.result as string) as Response;
          if (rawResponse.code===200) {
            promptAction.showToast({ message:"填写成功" });
            this.reset();
            this.MeetingDialogController?.close();
          }
          else{
            console.info(rawResponse.message)
            promptAction.showToast({ message:"填写失败" });
            this.reset();
            this.MeetingDialogController?.close();
          }
        }
        else {
          promptAction.showToast({ message: "发生错误,请稍后尝试。" });
          this.reset();
          this.MeetingDialogController?.close();
          console.info(err.message)
        }
        httpRequest.destroy();
      }
    )
  }

  build() {
    Scroll(){
      Column(){
        Text('参会回执')
          .fontSize(16)
        Row(){
          Text('单位')
          TextInput({placeholder:'请输入单位',text:this.meetingRegistrationCompanyName})
            .onChange((value: string) => {
              this.meetingRegistrationCompanyName = value;
            })
        }
        .justifyContent(FlexAlign.Start)
        .width('100%')
        Row(){
          Text('姓名')
          TextInput({placeholder:'请输入姓名',text:this.meetingRegistrationUserName})
            .onChange((value: string) => {
              this.meetingRegistrationUserName = value;
            })
        }
        .justifyContent(FlexAlign.Start)
        .width('100%')
        Row(){
          Text('性别')
          Row(){
            Button('男')
              .fontColor(this.meetingRegistrationUserGender===false?'#007DFF':'#182431')
              .onClick(()=>{
                this.meetingRegistrationUserGender = false;
              })
            Button('女')
              .fontColor(this.meetingRegistrationUserGender===true?'#007DFF':'#182431')
              .onClick(()=>{
                this.meetingRegistrationUserGender = true;
              })
          }
        }
        .justifyContent(FlexAlign.Start)
        .width('100%')
        Row(){
          Text('手机号码')
          TextInput({placeholder:'请输入手机号码',text:this.meetingRegistrationPhoneNumber})
            .onChange((value: string) => {
              this.meetingRegistrationPhoneNumber = value;
            })
        }
        .justifyContent(FlexAlign.Start)
        .width('100%')
        Row(){
          Text('电子邮箱')
          TextInput({placeholder:'请输入电子邮箱',text:this.meetingRegistrationUserEmail})
            .onChange((value: string) => {
              this.meetingRegistrationUserEmail = value;
            })
        }
        .justifyContent(FlexAlign.Start)
        .width('100%')
        Row(){
          Text('房型')
          Row(){
            Button('单人房')
              .fontColor(this.meetingRegistrationRoomType==='单人房'?'#007DFF':'#182431')
              .onClick(()=>{
                this.meetingRegistrationRoomType = '单人房';
              })
            Button('双人房')
              .fontColor(this.meetingRegistrationRoomType==='双人房'?'#007DFF':'#182431')
              .onClick(()=>{
                this.meetingRegistrationRoomType = '双人房';
              })
          }
        }
        .justifyContent(FlexAlign.Start)
        .width('100%')
        Row(){
          Text('到达方式')
          Row(){
            ForEach(this.meetingTransportWays, (item:string, index) => {
              Button(item)
                .fontColor(this.meetingRegistrationArriveWay===item?'#007DFF':'#182431')
                .onClick(()=>{
                  this.meetingRegistrationArriveWay = item;
                })
            })
          }
        }
        .justifyContent(FlexAlign.Start)
        .width('100%')
        Row(){
          Text('到达车次/航班')
          TextInput({placeholder:'请输入车次/航班',text:this.meetingRegistrationArriveTransportId})
            .onChange((value: string) => {
              this.meetingRegistrationArriveTransportId = value;
            })
        }
        .justifyContent(FlexAlign.Start)
        .width('100%')
        Row(){
          Text('到达时间')
          DatePicker()
            .onDateChange((value: Date) => {
              this.meetingRegistrationArriveTime = value;
            })
            .width('70%')
        }
        .justifyContent(FlexAlign.Start)
        .width('100%')
        Row(){
          Text('离开方式')
          Row(){
            ForEach(this.meetingTransportWays, (item:string, index) => {
              Button(item)
                .fontColor(this.meetingRegistrationLeaveWay===item?'#007DFF':'#182431')
                .onClick(()=>{
                  this.meetingRegistrationLeaveWay = item;
                })
            })
          }
        }
        .justifyContent(FlexAlign.Start)
        .width('100%')
        Row(){
          Text('离开车次/航班')
          TextInput({placeholder:'请输入车次/航班',text:this.meetingRegistrationLeaveTransportId})
            .onChange((value: string) => {
              this.meetingRegistrationLeaveTransportId = value;
            })
        }
        .justifyContent(FlexAlign.Start)
        .width('100%')
        Row(){
          Text('离开时间')
          DatePicker()
            .onDateChange((value: Date) => {
              this.meetingRegistrationLeaveTime = value;
            })
            .width('70%')
        }
        .justifyContent(FlexAlign.Start)
        .width('100%')
        Row(){
          Text('备注')
          TextArea({placeholder:'请输入备注',text:this.meetingRegistrationRemark})
            .onChange((value: string) => {
              this.meetingRegistrationRemark = value;
            })
        }
        .justifyContent(FlexAlign.Start)
        .width('100%')
        Button('提交')
          .onClick(()=>{
              this.addMeetingRegister()
          })
      }.margin({top: '40vp'})
    }.backgroundColor('#F1F3F5')
    .padding({left: '20vp', right: '20vp'})
    .margin({bottom: '20vp'})
  }





}