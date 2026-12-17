# CarMate（车伴）— iOS 车控 App 工程骨架

一个**原创**的 iOS 车控类 App 起步工程：SwiftUI + SceneKit。
功能形态参考了市面上车控 App 的常见模块划分（首页状态 / 车辆控制 / 3D 车模 / 设置），
但**所有代码为重新编写，未复制任何第三方 APK 的代码、资源或后端**，接口地址与指令码均为占位值。
> 已按需求去掉蓝牙模块（无 BLE 依赖）。

## 没有 Mac 怎么装到 iPhone（自签流程）

思路：**云端 Mac 编译出未签名 IPA → Windows 上自签装进 iPhone**。全程不需要 Mac，也不需要上架。

### 第 1 步：云端出包（GitHub Actions，免费）

**一键脚本（推荐）**：已装好 git 并提交好本地仓库，拿到一个有 `repo` + `workflow` 权限的 GitHub Token 后，执行：

```bash
cd CarMate
python tools/push_and_build.py <你的GitHub_Token>
```

脚本会自动：建仓库 → 推送 → 触发 Actions → 等编译 → 把 `CarMate-unsigned.ipa` 下到 `CarMate/dist/`。
> Token 只在本次命令中使用，不写入任何文件。

**手动方式**：

1. 在 GitHub 新建一个仓库（Public 免费额度无限；Private 每月 2000 分钟也够用）。
2. 把 `CarMate/` 目录整个推上去（`.github/workflows/build-ipa.yml` 要在仓库根目录下）：
   ```bash
   cd CarMate
   git init
   git add .
   git commit -m "init CarMate"
   git branch -M main
   git remote add origin https://github.com/<你的账号>/<仓库名>.git
   git push -u origin main
   ```
3. 进仓库的 **Actions** 页 → 选 “Build unsigned IPA” → **Run workflow**。
4. 等 2~3 分钟，构建完成后在该次运行页面底部 **Artifacts** 下载 `CarMate-unsigned-ipa`，解压得到 `CarMate-unsigned.ipa`。

> 备选云端 Mac：Codemagic（有免费额度，界面更傻瓜）、MacinCloud（按小时租）。

### 第 2 步：Windows 上自签安装

任选其一（都免费）：

- **Sideloadly**（推荐）：装好 iTunes / Apple 设备驱动 → 连接 iPhone 并信任 → 把 IPA 拖进 Sideloadly → 输入你的 Apple ID → Start。它会用你的免费 Apple ID 签名并装到手机。
- **爱思助手**：工具箱 → IPA 签名 → 添加 IPA → 用 Apple ID 签名后安装。
- **AltStore**：Windows 装 AltServer，用 Apple ID 签名安装。

**免费 Apple ID 自签的限制**（必须知道）：
- 签名 **7 天过期**，到期要用同一工具重新签一次（数据不丢）；
- 最多同时装 **3 个**自签 App；
- 首次打开要去 iPhone「设置 → 通用 → VPN 与设备管理」里信任你的开发者证书；
- 想要不过期/长期用，才需要 $99/年的 Apple 开发者账号；或者手机系统支持 **TrollStore** 可永久签名。

## 目录结构

```
CarMate/
├── project.yml                     # XcodeGen 工程描述
├── .github/workflows/build-ipa.yml # 云端一键编译未签名 IPA
└── CarMate/
    ├── CarMateApp.swift            # App 入口
    ├── RootView.swift              # 底部 Tab 容器
    ├── Info.plist
    ├── Models/
    │   ├── Vehicle.swift           # 车辆信息
    │   ├── VehicleState.swift      # 车辆状态
    │   └── VehicleCommand.swift    # 车控指令 + 占位负载
    ├── Store/
    │   └── AppStore.swift          # 全局状态（车辆/状态/后端地址）
    ├── Services/
    │   └── API/APIClient.swift     # 你自己的后端客户端（占位）
    └── Features/
        ├── Home/HomeView.swift     # 首页：车辆卡片 + 状态 + 快捷操作
        ├── Control/ControlView.swift   # 控制：指令九宫格
        ├── Studio3D/StudioView.swift   # 3D 车模页
        ├── Studio3D/Car3DView.swift    # SceneKit 占位车模（可拖动旋转）
        └── Settings/SettingsView.swift # 设置：车辆 / 后端地址
```

## 你需要替换成自己内容的占位项

| 位置 | 占位内容 | 换成什么 |
|---|---|---|
| `VehicleCommand.swift` → `rawPayload` | `0x01 0x01` 等 | 你自己车机的真实指令协议 |
| `AppStore.swift` → `serverURL` | `https://your-backend.example.com` | 你自己的后端地址 |
| `APIClient.swift` | `v1/vehicles/.../state`、`/commands` | 你自己的接口路径与鉴权方式 |
| `Car3DView.swift` | 盒子拼的占位车 | 你自己的 USDZ/SCN 模型（用 `SCNScene(named:)` 载入） |
| `project.yml` / `Info.plist` | `com.example.carmate` | 你的 Bundle ID（Sideloadly 里也能改） |

## 已实现 vs 待办

**已实现（可跑）**
- 四个 Tab 页面骨架与状态联动
- 指令乐观更新本地状态（锁车/解锁/尾门/车窗/空调…）
- 3D 车模占位场景，支持拖动旋转、双指缩放
- 设置页：改车名、改后端地址

**待办**
- [ ] 接入自己的后端：`fetchState` 轮询或 WebSocket 推送真实车况
- [ ] 把占位盒子换成真实 3D 车模
- [ ] 用户登录 / 车辆绑定 / Token 管理
- [ ] 小组件（WidgetKit）、灵动岛（Live Activities）

## 备注

- 本工程未包含任何原 APK 的源码、素材或后端；所有标识符与协议值均为占位，需由你用自己的服务与设备替换。
- 请确保你对参考对象已取得合法授权，且不将其资源用于再分发。
