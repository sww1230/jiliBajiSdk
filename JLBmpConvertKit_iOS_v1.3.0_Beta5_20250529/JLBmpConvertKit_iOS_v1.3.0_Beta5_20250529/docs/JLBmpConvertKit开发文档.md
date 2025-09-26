[toc]



# JLBmpConvertKit 使用说明

## JLBmpConvertKit 概述

JLBmpConvertKit 是一个用于在不同芯片平台间转换图像资源的工具库，支持多种芯片类型和图像格式的转换。

## 功能特性

- 支持多种芯片类型：695N、701N、707N
- 支持 RGB 和 ARGB 格式转换
- 支持打包和不打包两种封装方式
- 提供同步和异步转换接口
- 支持 iOS 和 macOS 平台

## 集成方式

### 环境要求

- iOS 11.0+
- Xcode 12.0+
- 支持 ARC

1. 将 `JLBmpConvertKit.framework` 动态库添加到项目中
2. 添加依赖库 `JLLogHelper.framework`
3. 在需要使用的文件中导入头文件：`#import <JLBmpConvertKit/JLBmpCovert.h>`

### API 参考

#### 枚举类型

 ```objective-c
 /// 图像转换类型
 typedef NS_ENUM(NSUInteger, JLBmpConvertType) {
     JLBmpConvertType695N_RBG = 0,
     JLBmpConvertType701N_RBG = 1,
     JLBmpConvertType701N_ARBG = 2,
     JLBmpConvertType701N_RBG_NO_PACK = 3,
     JLBmpConvertType701N_ARGB_NO_PACK = 4,
     JLBmpConvertType707N_RBG = 5,
     JLBmpConvertType707N_ARGB = 6,
     JLBmpConvertType707N_ARGB_NO_PACK = 7,
     JLBmpConvertType707N_RBG_NO_PACK = 8
 };

 /// 像素格式（仅 707N 支持）
 typedef NS_ENUM(NSUInteger, JLBmpPixelformat) {
     JLBmpPixelformat_888,    // ARGB8888 / RGB888
     JLBmpPixelformat_565,    // ARGB8565 / RGB565
     JLBmpPixelformat_Auto    // 自动选择最优格式
 };

 /// 图像格式
 typedef NS_ENUM(NSUInteger, JLBmpImageType) {
     JLBmpImageTypeJpeg = 0,
     JLBmpImageTypePng = 1,
 };

 ```

 #### `JLBmpConvertOption`

 ```objective-c
 @interface JLBmpConvertOption : NSObject

 /// 图像转换类型，必填
 @property (nonatomic, assign) JLBmpConvertType convertType;

 /// 图像像素格式，仅 707N 系列有效，默认 Auto
 @property (nonatomic, assign) JLBmpPixelformat pixelformat;
 /// 是否转换成 BGRA
 /// 当使用的是 JL 的 UI 框架时需要使用
 /// 使用其他第三方框架时，需要根据固件端框架进行调整
 /// default YES
 @property (nonatomic, assign) BOOL convertToBGRA;

 /// 图像类型
 /// 默认为 jpeg
 /// 如果采取了 convertToBGRA = NO 的时候，这里需要指定读取 uiimage 成 Data 时的类型
 @property (nonatomic, assign)JLBmpImageType imageType;
 @end
 ```

 #### 类方法

 ```objective-c
 @interface JLBmpConvert : NSObject

 // 同步文件路径转换
 + (JLImageConvertResult *)convert:(JLBmpConvertOption *)option
                       inFilePath:(NSString *)inFilePath
                      outFilePath:(NSString * _Nullable)outFilePath;

 // 同步 UIImage 转换 (iOS/macCatalyst)
 + (JLImageConvertResult *)convert:(JLBmpConvertOption *)option
                              Image:(UIImage *)inImage;

 // 同步 NSImage 转换 (macOS)
 + (JLImageConvertResult *)convert:(JLBmpConvertOption *)option
                              Image:(NSImage *)inImage;

 // 提取 BGRA 字节
 + (NSData *)convertImageToBGRABytes:(UIImage *)image;

 // 提取 RGBA 字节
 + (NSData *)convertImageToRGBABytes:(UIImage *)image;

 // 图像缩放至指定尺寸，返回 PNG 数据
 + (NSData *)resizeImage:(UIImage *)image
             andResizeTo:(CGSize)newSize;

 @end
 ```


## 算法选择规则

1. **优先根据芯片类型选择**
2. **然后根据是否打包选择**
3. **最后根据资源格式选择**

### 示例选择流程

例如：JL701N系列芯片，需要打包格式，输入是带透明通道的PNG图片：

1. JL701N系列芯片 → TYPE_701N_RGB 或 TYPE_701N_ARGB
2. 打包格式 → TYPE_701N_RGB 或 TYPE_701N_ARGB
3. PNG带alpha通道 → 选择 TYPE_701N_ARGB

如果希望资源更小，可以选择 TYPE_701N_RGB（会丢失透明信息）
SDK 默认选择的了 UIImage 转换成 BGRA 的做法，如果固件产品不需要可以在 `JLBmpConvertOption` 中选择去掉

```
JLBmpConvertOption *opt = [[JLBmpConvertOption alloc] init];
opt.convertType = JLBmpConvertType707N_RGB; // 707N 不带透明
opt.pixelformat = JLBmpPixelformat_Auto;    // 默认自动
opt.convertToBGRA = NO;                    // 不转换成 BGRA
opt.imageType = JLBmpImageTypeJpeg;        // 指定为 jpeg

```

## 使用示例

### iOS 平台示例

#### 1. 基本图片转换

```objective-c
 UIImage *inputImage = [UIImage imageNamed:@"a.png"];
 JLBmpConvertOption *opt = [[JLBmpConvertOption alloc] init];
 opt.convertType = JLBmpConvertType707N_ARGB; // 707N 带透明
 opt.pixelformat = JLBmpPixelformat_Auto;    // 默认自动

 JLImageConvertResult *result = [JLBmpConvert convert:opt Image:inputImage];
 if (result.result > 0) {
     NSLog(@"转换成功，数据长度: %lu", (unsigned long)result.outFileData.length);
 } else {
     NSLog(@"转换失败: %@", result.error.localizedDescription);
 }
```

#### 2. 带回调的文件路径转换

```objective-c
 NSString *inputPath  = [[NSBundle mainBundle] pathForResource:@"a" ofType:@"png"];
 NSString *outputPath = [NSTemporaryDirectory() stringByAppendingPathComponent:@"converted.bin"];

 JLBmpConvertOption *opt = [[JLBmpConvertOption alloc] init];
 opt.convertType = JLBmpConvertType701N_ARBG; // 701N 带透明
 // pixelformat 对 701N 不生效，可省略

 JLImageConvertResult *result = [JLBmpConvert convert:opt
                                          inFilePath:inputPath
                                         outFilePath:outputPath];
 if (result.result > 0) {
     NSLog(@"转换成功，输出文件: %@", outputPath);
 } else {
     NSLog(@"转换失败: %@", result.error.localizedDescription);
 }
```

#### 3. 图片格式转换

```objective-c
UIImage *inputImage = [UIImage imageNamed:@"a.png"];
// 转换为BGRA格式
NSData *bgraData = [JLBmpConvert convertImageToBGRABytes:inputImage];
// 转换为RGBA格式
NSData *rgbaData = [JLBmpConvert convertImageToRGBABytes:inputImage];
```

#### 4. 图片缩放

```objective-c
UIImage *inputImage = [UIImage imageNamed:@"a.png"];
CGSize newSize = CGSizeMake(100, 100);
NSData *resizedImageData = [JLBmpConvert resizeImage:inputImage andResizeTo:newSize];
```

### macOS 平台示例

#### 1. 基本图片转换

```objective-c
 NSImage *inputImage = [NSImage imageNamed:@"a.png"];
 JLBmpConvertOption *opt = [[JLBmpConvertOption alloc] init];
 opt.convertType = JLBmpConvertType695N_RBG; // 695N RGB

 JLImageConvertResult *result = [JLBmpConvert convert:opt Image:inputImage];
 if (result.result > 0) {
     NSLog(@"转换成功");
 } else {
     NSLog(@"转换失败: %@", result.error.localizedDescription);
 }
```


## 算法类型选择参考表

| 芯片类型 | 打包格式 | 资源格式 | 对应算法类型                      |
| :------- | :------- | :------- | :-------------------------------- |
| 695N     | 打包     | RGB      | JLBmpConvertType695N_RBG          |
| 701N     | 打包     | RGB      | JLBmpConvertType701N_RBG          |
| 701N     | 打包     | ARGB     | JLBmpConvertType701N_ARBG         |
| 701N     | 不打包   | RGB      | JLBmpConvertType701N_RBG_NO_PACK  |
| 701N     | 不打包   | ARGB     | JLBmpConvertType701N_ARGB_NO_PACK |
| 707N     | 打包     | RGB      | JLBmpConvertType707N_RBG          |
| 707N     | 打包     | ARGB     | JLBmpConvertType707N_ARGB         |
| 707N     | 不打包   | ARGB     | JLBmpConvertType707N_ARGB_NO_PACK |
| 707N     | 不打包   | RGB      | JLBmpConvertType707N_RBG_NO_PACK  |

## 注意事项

1. 对于带透明通道的图片（如PNG），建议使用ARGB相关算法类型
2. 如果对资源大小敏感且不需要透明通道，可以使用RGB相关算法类型
3. 打包格式通常用于需要完整封装的情况，不打包格式可能更适合某些特殊场景
4. 转换大图片时建议使用异步接口，避免阻塞主线程
5. 确保已正确添加所有依赖库，否则会导致运行时错误


##  JLGifBin SDK 概述

JLGifBin 是一个用于将 GIF 图片转换为特定二进制格式(BIN)的 iOS SDK，主要面向杰理科技(JieLi Technology)的蓝牙芯片开发。本 SDK 支持多种芯片型号，并提供不同压缩等级选项。

##  功能特性

- 支持多种杰理芯片型号 (701N, 707N)
- 提供三种压缩等级选择
- 异步转换处理
- 版本兼容性管理

##  API 参考

###  枚举类型

#### `JLGIFBinChipType`

```objective-c
typedef NS_ENUM(NSUInteger, JLGIFBinChipType) {
    JLGIFBinChipJL_701N,  // 701N 芯片
    JLGIFBinChipJL_707N   // 707N 芯片
};
```

###  回调 Block

```objective-c
typedef void(^JLGif2BinBlock)(int code, NSData *_Nullable binData);
```

- `code`: 处理结果代码 (0 表示成功)
- `binData`: 转换后的二进制数据

###  类方法

#### 获取 SDK 版本

```objective-c
+ (void)sdkVersion;
```

**使用示例**:

```objective-c
[JLGifBin sdkVersion];
```

#### 转换 GIF 到 BIN (已废弃)

```objective-c
+ (void)makeDataToBin:(NSData *)gifData 
               Level:(int)level 
              Result:(JLGif2BinBlock)block 
__attribute__((deprecated("Use makeDataToBin:Level:ChipType:Result: instead.")));
```

#### 转换 GIF 到 BIN (推荐)

```objective-c
+ (void)makeDataToBin:(NSData *)gifData
               Level:(int)level
           ChipType:(JLGIFBinChipType)chip
             Result:(JLGif2BinBlock)block;
```

**参数说明**:

| 参数名  | 类型             | 说明                 |
| :------ | :--------------- | :------------------- |
| gifData | NSData           | GIF 图片的二进制数据 |
| level   | int              | 压缩等级 (1-3)       |
| chip    | JLGIFBinChipType | 目标芯片类型         |
| block   | JLGif2BinBlock   | 处理完成回调         |

**压缩等级说明**:

- 1: 低码率 (所有芯片支持)
- 2: 中码率 (仅 701N 支持)
- 3: 高码率 (仅 701N 支持)

##  使用示例

###  基本用法

```objective-c
// 获取 GIF 数据
NSData *gifData = [NSData dataWithContentsOfFile:gifPath];

// 转换为 BIN 格式
[JLGifBin makeDataToBin:gifData 
                 Level:2 
             ChipType:JLGIFBinChipJL_701N 
               Result:^(int code, NSData * _Nullable binData) {
    if (code == 0 && binData) {
        // 转换成功，处理 binData
        [binData writeToFile:outputPath atomically:YES];
    } else {
        // 处理错误
        NSLog(@"转换失败，错误码: %d", code);
    }
}];
```

###  错误处理

| 错误码 | 说明     |
| :----- | :------- |
| 0      | 成功     |
| -1     | 转换失败 |


## 注意事项

1. **线程安全**: 所有方法都是线程安全的，可以在任意线程调用
2. **性能建议**: 大尺寸 GIF 建议在后台线程处理
3. **芯片兼容性**: 707N 芯片仅支持低码率(level=1)
4. **内存管理**: 大文件处理可能消耗较多内存，建议限制输入 GIF 大小

