=================================================================
||                       开发前阅读                            ||
=================================================================

**声明**
当前版本为测试版本，未经过大量测试，可能存在问题；接口未稳定，需要以正式版本为准。


# 开发资料文件结构

apk   --- 测试APK
 |- BmpConvertDemo_V1.0.0_17-debug.apk           --- 图像转码测试工具
 |- JLHealthAide_V1.1.0_806-debug.apk            --- 宜动健康测试APK
 |- WatchTestTool_V0.9.0_500_20250429-debug.apk  --- 手表测试工具
 |- UpdateContent.txt
code  --- 参考Demo源码存放
 |- HealthAide_V1.1.0_20250429.zip         --- 宜动健康开放源码
 |- jl_imageconverttool_V1.5.0_2025042.zip --- 图像转码测试工具开放源码
 |- WatchTestTool_V0.9.0_2025042.zip       --- 手表测试工具开放源码
doc   --- 开发文档
 -  ReadMe --- 现在改为在线文档，请详细阅读
libs  --- 相关库
 |- GifConvert_V1.2.0_30-release.aar                       --- GIF转码相关
 |- jldecryption_v0.3-release.aar                          --- 加密相关
 |- jl_bluetooth_connect_V2.0.0_beta1_10600_20250429.aar   --- 蓝牙连接相关
 |- jl_bt_ota_V1.10.0_10930-release.aar                    --- 杰理OTA相关
 |- jl_health_http_V1.4.0_10311-release.aar                --- 杰理健康服务器相关
 |- jl_rcsp_V0.8.0_beta1_600_20250429.aar                  --- 基础协议相关
 |- JL_Watch_V1.14.0_beta1_11300_20250429.aar              --- 杰理健康相关
 |- BmpConvert_V1.5.0_10500-release.aar                    --- 图像转换相关
 |- jl_audio_decode_V1.2.1_10203-release.aar               --- Opus和Speex音频解码相关
 
 
## 更新内容说明

* BmpConvert_V1.5.0_10500-release.aar

更新内容：
1. 支持707N图像转码压缩算法


* GifConvert_V1.2.0_30-release.aar

更新内容：
1. 支持707N GIF格式转码低压缩比模式算法


* jl_audio_decode_V1.2.1_10203-release.aar

更新内容：
1. 修复SpeexManager的初始化问题
2. 修复OpusManager流式解码中途停止偶现闪退的问题


* jl_bluetooth_connect_V2.0.0_beta1_10600_20250429.aar

更新内容：
1. 增加FIND MY回连兼容处理


* jl_rcsp_V0.8.0_beta1_600_20250429.aar

更新内容：
1. 统一SDK的打印输出
2. 增加获取IRK命令支持

* JL_Watch_V1.14.0_beta1_11300_20250429.aar

更新内容：
1. 增加获取IRK信息接口

 
## 功能实现参考
### 宜动健康
1. 蓝牙连接实现，可以参考com.jieli.healthaide.tool.bluetooth.BluetoothHelper
2. 健康SDK实现，可以参考com.jieli.healthaide.tool.watch.WatchManager
3. OTA功能实现，可以参考com.jieli.healthaide.tool.upgrade.OTAManager
4. 4G模块OTA功能实现，合并到OTA功能实现了。具体参考 com.jieli.healthaide.ui.device.upgrade.UpgradeViewModel
测试功能可以参考test包的单元测试示例


### 手表测试工具
1. 蓝牙连接实现，可以参考com.jieli.watchtesttool.tool.bluetooth.BluetoothHelper
2. 健康SDK实现，可以参考com.jieli.watchtesttool.tool.watch.WatchManager
3. OTA功能实现，可以参考com.jieli.watchtesttool.tool.upgrade.OTAManager
4. 图像转换功能，可以参考test包的com.jieli.watchtesttool.BmpConvertDemo
5. 自定义命令功能，可以参考test包的com.jieli.watchtesttool.CustomCommandDemo


## 打印文件输出
1. 打开JL_Log的文件输出
JL_Log.setTagPrefix("health"); //设置log的标识
//log配置
//context    --- 上下文，建议是getApplicationContext()
//islog      --- 是否输出打印，建议是开发时打开，发布时关闭
//isSaveFile --- 是否保存log文件，建议是开发时打开，发布时关闭
JL_Log.configureLog(context, true, true);
2.打印文件
	2.1 打印文件格式
	格式：[tag_prefix]_log_[timestamp].txt
	例如：health_log_20220113093020.432.txt ==> 健康SDK打印文件，创建时间：2022/01/13 09:30:20 
	2.2 文件存储路径
	位置: 手机根目录/Android/data/[包名]/files/logcat/
	* 宜动健康
        举例：Android/data/com.jieli.healthaide/files/logcat/
	* 手表测试工具
		举例：Android/data/com.jieli.watchtesttool/files/logcat/
3.出现异常时的正确处理步骤
	3.1 简单描述问题现象 (必要)
	3.2 提供最接近时间戳的log文件 (必要)
	3.3 提供现象的截图或者视频
	
## 开发资料更新

方式1 : 可以咨询深圳办的同事，获取发布的开发资料
方式2 ：可以关注我司的github账号和gitee账号，顺便flow一下，开发资料更新都会有通知喔
github : https://github.com/Jieli-Tech
gitee : https://gitee.com/Jieli-Tech 

## 开源社区

1. 用户可以在 issues 提问, 我司开发者会及时提供回复
2. 用户也可以进入我司的开源群(钉钉: 搜索群号“31691148”), 找到对应负责人进行咨询

