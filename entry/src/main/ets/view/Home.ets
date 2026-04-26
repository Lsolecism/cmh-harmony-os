/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import { common } from '@kit.AbilityKit';
import mainViewModel from '../viewmodel/MainViewModel';
import ItemData from '../viewmodel/ItemData';

/**
 * Home tab content
 */
@Component
export default struct Home {
  @StorageLink('fontSizeOffset') fontSizeOffset: number = 0;
  @State isSpeak:  boolean = false;
  @Link pathStack: NavPathStack;
  private swiperController: SwiperController = new SwiperController();
  context = getContext(this) as common.UIAbilityContext;
  applicationContext = this.context.getApplicationContext();
  cacheDir = this.applicationContext.filesDir;


  build() {
    Column() {
      Text('测盟会')
        .width('100%')
        .margin({
          top: '48vp',
          bottom: '12vp'
        })
        .fontWeight(700)
        .fontSize(26 + this.fontSizeOffset)


      Scroll() {
        Column() {
          Swiper(this.swiperController) {
            ForEach(mainViewModel.getSwiperImages(), (img: Resource) => {
              Image(img)
                .width('100%')
                .borderRadius($r('sys.float.account_list_corner_radius'))
                .height('200vp')
            }, (img: Resource) => JSON.stringify(img.id))
          }
          .autoPlay(true)
          Text('中国电子质量管理协会')
            .textAlign(TextAlign.Start)
            .width('100%')
            .fontSize(16 + this.fontSizeOffset)
            .fontWeight(700)
            .margin({ top: '15vp' })
          Text('计算机软硬件和信息系统质量测评分会')
            .textAlign(TextAlign.Start)
            .width('100%')
          Text('本分会汇聚了来自学术界、产业界、检测认证机构及用户方的资深专家，致力于研究、制定、推广与维护计算机硬件、软件产品及复杂信息系统全生命周期的质量测评标准、规范和方法体系。其核心工作涵盖性能、可靠性、安全性、兼容性、易用性、可维护性等多个关键质量特性。')
            .textAlign(TextAlign.Start)
            .width('100%')
            .margin({ top: '15vp' })
          Divider()
          Text('协会成员')
            .width('100%')
            .textAlign(TextAlign.Start)
            .fontSize(16 + this.fontSizeOffset)
            .fontWeight(700)
            .margin({ top: '15vp' })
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
          .backgroundImage($r('app.media.backgroundImage'))
          .backgroundImageSize({
            width: '100%',
            height: '156vp'
          })
          .columnsTemplate('1fr 1fr 1fr 1fr')
          .rowsTemplate('1fr 1fr 1fr ')
          .columnsGap('5vp')
          .margin({ top: '10vp' })
          .height('500vp')
          .backgroundColor(Color.White)
          .borderRadius(16)
        }
      }
      .height('660vp')
      .align(Alignment.TopStart)
      .scrollBar(BarState.Off)
    }
    .justifyContent(FlexAlign.Start)
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .height('100%')
  }
}