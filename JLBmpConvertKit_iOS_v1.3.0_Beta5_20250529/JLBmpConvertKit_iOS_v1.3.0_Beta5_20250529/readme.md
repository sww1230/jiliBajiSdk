================================【使用前必读】================================

# 开发包结构

code  ---  测试工程文件夹
 ├── test           --- 打包资源测试应用
doc ---  开发文档文件夹
 ├接口说明文档
libs --- 核心库文件夹
 └──JLBmpConvertKit.framework     --- 打包资源库

## 更新内容
1. 增加AC707N图像转换指定输出编码格式 

## 功能参考

```swif
let path = Bundle.main.path(forResource: "41", ofType: "png")
let data = try? Data(contentsOf: URL(fileURLWithPath: path ?? ""))
guard let image = UIImage(data: data ?? Data()) else { return }
let option = JLBmpConvertOption()
option.convertType = .type707N_ARGB
option.pixelformat = ._888
let result = JLBmpConvert.convert(option, image: image)
JLLogManager.logLevel(.DEBUG, content: "\(result.result),size:\(result.buf_size),compression:\(result.compress_mode),pixelformat:\(result.pixel_format)")
```

