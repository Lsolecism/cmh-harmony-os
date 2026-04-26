export interface Response<T = undefined> {
  code: number;
  message: string;
  data?: T;
}

export interface UserInfo{
  userId:string;
  userNickname:string;
  userName:string;
  userPhoneNumber: string;
  userEmail:string;
  userGender:boolean;
  userAvatarUrl:string;
  userRemark:string;
  roles:Array<string>;
  departments:Array<string>;
  createdTime:string;
  updatedTime:string;
  userState:boolean;
  companyId:string;
}

export interface AuthResponseDTO{
  token:string;
  companyName:string;
  userAvatarUrl:string;
  userNickname:string;
  companyId:string;
  companyLogoUrl:string;
  roles:Array<string>;
}

export interface DynamicItem{
  trendId:string;
  trendName:string;
  trendSummary:string;
  trendCoverUrl:string;
  author:string;
  trendCompanyId:string;
  trendCompanyName:string;
  trendUserId:string;
}

export interface DynamicGet{
  records:Array<DynamicItem>;
  total:number;
  size:number;
  current:number;
  orders?:Array<undefined>;
  optimizeCountSql?:boolean;
  searchCount?:boolean;
  optimizeJoinOfCountSql?:boolean;
  maxLimit?:number;
  countId?:string
}

export interface TrendRichTextGet{
  trendRichTextId:string;
  trendId:string;
  trendRichTextContent:string;
}


export interface MeetingGet{
  records:Array<MeetingItem>;
  total:number;
  size:number;
  current:number;
  orders?:Array<undefined>;
  optimizeCountSql?:boolean;
  searchCount?:boolean;
  optimizeJoinOfCountSql?:boolean;
  maxLimit?:number;
  countId?:string
}

export interface MeetingItem{
  meetingId:string;
  meetingName:string;
  meetingUserId:string;
  meetingCoverUrl:string;
  meetingBeginTime:string;
  meetingEndTime:string;
  meetingRichTextId:string;
  meetingRichText:string;
  meetingTransportWays:Array<string>;
  meetingCompanyId:string;
  meetingLocation:string;
}

export interface CourseItem{
  courseId:string;
  courseName:string;
  courseCoverUrl:string;
  courseDescription:string;
  courseAuthorName:string;
}

export interface CourseGet{
  records:Array<CourseItem>;
  total:number;
  size:number;
  current:number;
  pages:number;
  orders?:Array<undefined>;
  optimizeCountSql?:boolean;
  searchCount?:boolean;
  optimizeJoinOfCountSql?:boolean;
  maxLimit?:number;
  countId?:string
}

export interface CourseContentItem{
  courseContentId:string;
  courseContentName:string;
  courseId:string;
  courseVideoUrl:string;
  courseContentRankNumber:number;
}

export interface OSSDTO{
  accessKeyId:string;
  accessKeySecret:string;
  bucketName:string;
  http_endpoint:string;
  stsToken:string;
}