# cp16_flutter

CP-16 实时生成播放器，基于[cp16-rs](https://github.com/BenderBlog/cp16-rs)，使用[flutter_rust_bridge](https://pub.dev/packages/flutter_rust_bridge)。

[有更好的](https://forum.hamcq.cn/d/7418/15)可以看看。我的还差暂停功能，Rust 的 rodio 库有 Sink 可以设置为全局变量，但是 AI 给的答案都无法运行。就算提到了 FRB 的 Stream 库也没用。

最差情况 Rust 端直接生成二进制，然后 Flutter 端用插件播放并保存，但这样就缺失了我那个库最重要的实时生成优势了:P

