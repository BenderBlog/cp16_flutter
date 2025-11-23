package io.github.benderblog.cp16_flutter

import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    init {
        System.loadLibrary("rust_lib_cp16_flutter")
    }
}
