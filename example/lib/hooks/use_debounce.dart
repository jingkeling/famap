import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

/// 防抖函数
///
/// [cb] 要执行的函数
/// [duration] 防抖延迟时间，默认 300ms
/// 返回一个防抖函数，调用时会取消之前的定时器并设置新的定时器
VoidCallback useDebounce(VoidCallback cb, {Duration duration = const Duration(milliseconds: 300)}) {
  final timerRef = useRef<Timer?>(null);

  useEffect(() {
    return () {
      timerRef.value?.cancel();
    };
  }, []);

  void debounce() {
    timerRef.value?.cancel();
    timerRef.value = Timer(duration, cb);
  }

  return debounce;
}
