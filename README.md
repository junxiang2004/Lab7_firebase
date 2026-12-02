# Service Hub — Lab 7

一个简单的 Flutter + Firebase 服务管理应用。使用 Firebase Authentication 和 Cloud Firestore。
目前提供 Chrome / Web 版本，页面支持手机宽度和电脑宽度。

## 当前状态

- Home、New Account、Login、Service 四个页面已实现。
- 注册、登录、退出和 Firestore 新增、读取、修改、删除已接入 Firebase SDK。
- 用户已完成 Firebase 项目创建、邮箱密码登录启用和规则发布，本地配置已填写；真实云端注册、登录和 CRUD 仍需逐项操作验证。
- 未填配置时显示配置提示，不会假装注册成功，也不会把临时内存资料当作数据库。
- 自动测试使用模拟服务；这些测试不能代替真实 Firebase 的最终连接验证。

## 1. 创建 Firebase 项目

1. 打开 https://console.firebase.google.com/ ，使用自己的 Google 账号登录。
2. 创建项目，名称可以填写 `Service Hub`。
3. 在项目首页点击 Web 图标 `</>`，注册 Web 应用，例如 `service-hub-web`。
4. 找到控制台显示的 `firebaseConfig`，保留里面的六个配置值。

## 2. 启用邮箱密码登录

进入 **Authentication → Get started → Sign-in method → Email/Password**，启用 Email/Password 并保存。

## 3. 创建 Firestore 数据库

1. 进入 **Firestore Database → Create database**，创建默认数据库，选择 Standard edition 和合适的地区。
2. 打开数据库的 **Rules** 页。
3. 将本项目 `firestore.rules` 的完整内容复制进去，点击 **Publish**。
4. 不需要手动建立 `users` 或 `services`，新增第一个服务时会自动创建对应记录。

## 4. 填写配置

项目中的 `firebase_config.json` 已有空白模板，把控制台的六个值填进去，保持 JSON 双引号格式。
从 GitHub 下载项目后，先把 `firebase_config.example.json` 复制成 `firebase_config.json`。

```json
{
  "apiKey": "从 Firebase 复制",
  "authDomain": "从 Firebase 复制",
  "projectId": "从 Firebase 复制",
  "storageBucket": "从 Firebase 复制",
  "messagingSenderId": "从 Firebase 复制",
  "appId": "从 Firebase 复制"
}
```

真实配置已在 `.gitignore` 中排除，仓库只保留空白 example 文件。
这是浏览器应用的 Firebase 配置，不需要服务账号私钥。

## 5. 运行

在 Windows 中，可以双击项目根目录的 `Start-ServiceHub.cmd`。它会自动进入正确文件夹并加载 Firebase 配置。重新启动前先停止当前运行的应用。

在包含 `pubspec.yaml` 的 `Lab7_firebase` 仓库根目录打开终端：

```powershell
flutter pub get
flutter run -d chrome --dart-define-from-file=firebase_config.json
```

配置值在启动时读入，修改 JSON 后需要重新启动 `flutter run`。
普通 `flutter run -d chrome` 没有加载配置，会显示配置提示。

## 6. 操作流程

1. Home → New User Account，输入邮箱、密码和确认密码。
2. 注册成功后会退出新账号的自动登录，并转到 Login。
3. 使用刚才的账号登录，进入 My services。
4. 点 Add Service，填写标题、描述并选图标，再点 Save。
5. 点击服务卡片上的 Edit，修改后 Save。
6. 点击服务卡片上的 Delete，先显示确认弹窗，确认后删除。
7. 右上角 Logout 返回 Home；返回键不能重新打开服务页面。
8. 使用真实 Firebase 验证：关闭再重新打开应用，退出后的账号仍保持退出状态。

## 代码位置

```text
lib/
├── main.dart                 # 初始化 Firebase、主题、登录状态监听
├── firebase_config.dart      # 读取本地 JSON 传入的配置
├── form_helpers.dart         # 邮箱/密码校验和错误消息
└── pages/
    ├── home_page.dart        # 注册和登录入口
    ├── signup_page.dart      # 创建 Firebase 账号
    ├── login_page.dart       # Firebase 登录
    └── service_page.dart     # 列表、共用新增/编辑弹窗、删除、退出
```

数据库结构：

```text
users
  └── 用户 UID
      └── services
          └── 自动生成的文档 ID
              ├── title
              ├── description
              └── icon
```

每个账号管理自己的服务。规则检查登录用户 UID、必填字段、长度和允许的图标名称。
图标以 `cleaning`、`repair`、`delivery` 或 `support` 保存。

## 验证与 CI

```powershell
flutter analyze
flutter test --coverage
flutter build web --dart-define-from-file=firebase_config.json
```

测试使用 `MockFirebaseAuth` 和 `FakeFirebaseFirestore`，覆盖表单校验、注册成功、登录成功/失败、退出、账号切换和完整 CRUD。
安全规则包含拥有者访问和资料格式检查；模拟测试工具不能完整执行这些规则。
连接 Firebase 后，需要在控制台 Rules Playground 验证未登录/跨账号访问被拒绝，以及正常账号的 CRUD。
`.github/workflows/flutter_ci.yml` 会在 GitHub push / pull request 后执行分析、测试和 Web 编译，并上传 coverage 文件。
尚未上传 GitHub，因此云端 CI 结果需要上传后检查。

## 提交 PDF 前需要的截图

- Home、New Account、Login、Service 四个页面。
- 新增服务、显示服务、修改服务、删除确认与结果。
- Firebase Authentication 的注册账号。
- Firestore 中实际保存的服务记录。
- PDF 中填写学生资料、应用名称/简介、数据库类型和 GitHub 链接。

最终通过 eLEAP 提交一份 PDF。真实 Firebase 连接完成后再拍提交截图。

## 常见问题

- 显示 Firebase setup required：检查六个配置值，并使用带 `--dart-define-from-file` 的命令重新运行。
- 提示 Enable Email/Password：进入 Authentication 开启邮箱密码登录。
- 提示 Access denied：检查 Firestore Rules 是否已 Publish，且路径与本项目一致。
- 新增后找不到记录：打开 `users → 当前用户 UID → services` 子集合。
- 如果出现 unauthorized-domain：在 Authentication 的 Settings / Authorized domains 中添加 `localhost`。

## 官方资料

- https://firebase.google.com/docs/flutter/setup
- https://firebase.google.com/docs/auth/flutter/password-auth
- https://firebase.google.com/docs/firestore/manage-data/add-data
- https://firebase.google.com/docs/firestore/security/get-started
