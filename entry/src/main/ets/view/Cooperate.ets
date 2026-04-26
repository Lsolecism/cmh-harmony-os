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
import CooperData from '../viewmodel/CooperData';

/**
 * Home tab content
 */
@Component
export default struct Cooperate {
  @StorageLink('fontSizeOffset') fontSizeOffset: number = 0;
  @State isSpeak:  boolean = false;
  @Link pathStack: NavPathStack;
  private swiperController: SwiperController = new SwiperController();
  context = getContext(this) as common.UIAbilityContext;
  applicationContext = this.context.getApplicationContext();
  cacheDir = this.applicationContext.filesDir;


  build() {
    Column() {
      Text('合作')
        .width('100%')
        .margin({
          top: '48vp',
          bottom: '12vp'
        })
        .fontWeight(700)
        .fontSize(26 + this.fontSizeOffset)
      Divider()
      Scroll() {
          Grid() {
            ForEach(mainViewModel.getFirstGridData(), (item: CooperData, index: number) => {
              GridItem() {
                Column() {
                  Text(item.title)
                    .fontSize(16 + this.fontSizeOffset)
                    .margin({ top: '4vp' })
                  Text(item.description)
                    .fontSize(12 + this.fontSizeOffset)
                    .margin({ top: '4vp' })
                }
              }
              .onClick(() => {
                if (index === 0){
                  this.pathStack.pushPathByName('MeetingPage', null);
                }
                if (index === 1) {

                }
                if (index === 2) {

                }
                if (index === 3) {

                }
                if (index === 4) {

                }
                if (index === 5) {
                }
                if(index===6){

                }
              })
            }, (item: ItemData) => JSON.stringify(item))
          }
          .backgroundImage($r('app.media.backgroundImage'))
          .backgroundImageSize({
            width: '100%',
            height: '156vp'
          })
          .columnsTemplate('1fr 1fr')
          .rowsTemplate('1fr 1fr 1fr')
          .columnsGap('12vp')
          .rowsGap('12vp')
          .margin({ top: '12vp' })
          .padding({
            top: '12vp',
            bottom: '12vp'
          })
          .height('300vp')
          .backgroundColor(Color.White)
          .borderRadius(20)
        }
      .align(Alignment.TopStart)
      .scrollBar(BarState.Off)
    }
    .justifyContent(FlexAlign.Start)
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .height('100%')
  }
}