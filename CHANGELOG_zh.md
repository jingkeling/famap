[English](./CHANGELOG.md)

## 0.0.2

* `Location` 和 `ReGeocodeResult` 新增完整地址字段：
  - `adcode` - 行政区编码
  - `citycode` - 城市编码
  - `township` - 乡镇/街道名称
  - `towncode` - 乡镇编码
  - `building` - 建筑物名称
  - `neighborhood` - 社区名称
  - `street` / `streetNumber` - 街道信息（Location）

## 0.0.1

* 🎉 首次发布
* 地图显示 - 基于 PlatformView 展示原生高德地图
* 单次定位 - 获取当前位置坐标和地址信息
* 逆地理编码 - 根据坐标获取详细地址和附近 POI
* 相机控制 - 移动、缩放、旋转地图视角
* POI 标记 - 在地图上显示自定义标记点
* 相机事件 - 监听相机移动开始、移动中、停止事件
