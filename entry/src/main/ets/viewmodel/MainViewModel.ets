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

import CooperData from './CooperData';
import ItemData from './ItemData';

/**
 * Binds data to components and provides interfaces.
 */
export class MainViewModel {
  /**
   * Get swiper image data.
   *
   * @return {Array<Resource>} swiperImages.
   */
  // TODO这个是广告栏点击之后跳转到详情页，这个直接上网站就可以
  getSwiperImages(): Array<Resource> {
    let swiperImages: Resource[] = [
      $r('app.media.meeting1'),
      $r('app.media.meeting2'),
      $r('app.media.meeting3'),
      $r('app.media.meeting4')
    ];
    return swiperImages;
  }

  /**
   * Get data of the first grid.
   *
   * @return {Array<PageResource>} firstGridData.
   */
  // 下面的Grid里面的东西
  getFirstGridData(): Array<CooperData> {
    let firstGridData: CooperData[] = [
      new CooperData(0, $r('app.string.first'), $r('app.string.first_title')),
      new CooperData(1, $r('app.string.second'), $r('app.string.second_title')),
      new CooperData(2, $r('app.string.third'), $r('app.string.third_title')),
      new CooperData(3, $r('app.string.fourth'), $r('app.string.fourth_title')),
      new CooperData(4, $r('app.string.fifth'), $r('app.string.fifth_title')),
    ];
    return firstGridData;
  }

  getItemGridData():Array<ItemData>{
    let itemGridData: ItemData[] = [
      new ItemData(0, $r('app.string.item_grid_first'), $r('app.media.firstcompany')),
      new ItemData(1, $r('app.string.item_grid_second'), $r('app.media.secondcompany')),
      new ItemData(2, $r('app.string.item_grid_third'), $r('app.media.thirdcompany')),
      new ItemData(3, $r('app.string.item_grid_fourth'), $r('app.media.fourthcompany')),
      new ItemData(4, $r('app.string.item_grid_fifth'), $r('app.media.fifthcompany')),
      new ItemData(5, $r('app.string.item_grid_sixth'), $r('app.media.sixthcompany')),
      new ItemData(6, $r('app.string.item_grid_seventh'), $r('app.media.sevencompany')),
      new ItemData(7, $r('app.string.item_grid_eighth'), $r('app.media.eighthcompany')),
      new ItemData(8, $r('app.string.item_grid_ninth'), $r('app.media.ninthcompany')),
      new ItemData(9, $r('app.string.item_grid_tenth'), $r('app.media.tenthcompany')),
      new ItemData(10, $r('app.string.item_grid_eleventh'), $r('app.media.elevencompany')),
      new ItemData(11, $r('app.string.item_grid_twelfth'), $r('app.media.twelvecompany')),
    ];
    return itemGridData;
  }





  /**
   * Get data of the setting list.
   *
   * @return {Array<PageResource>} settingListData.
   */
  // 这个是设置的
  getSettingListData(): Array<Array<ItemData>> {
    let settingListData: ItemData[][] = [
      [
        new ItemData(0, $r('app.string.setting_list_news'), $r('app.media.news'), $r("app.string.setting_toggle"))
      ],
      [
        new ItemData(1, $r('app.string.setting_list_font'), $r('app.media.data')),
        new ItemData(2, $r('app.string.setting_list_menu'), $r('app.media.menu')),
      ],
      [
        new ItemData(3, $r('app.string.clear_cache'), $r('app.media.storage')),
        new ItemData(4, $r('app.string.setting_list_privacy'), $r('app.media.person_shield')),
      ],
      [
        new ItemData(5, $r('app.string.setting_list_about'), $r("app.media.aaaabout"))
      ]
    ];
    return settingListData;
  }
}

export default new MainViewModel();