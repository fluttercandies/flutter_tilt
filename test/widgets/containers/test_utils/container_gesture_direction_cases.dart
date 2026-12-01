import 'package:flutter/widgets.dart';

/// 容器手势方向测试使用的输入和预期结果。
class ContainerGestureDirectionCase {
  /// 创建一个手势方向测试用例。
  const ContainerGestureDirectionCase({
    required this.name,
    required this.inside,
    required this.outside,
    required this.progress,
  });

  /// 用于区分测试用例的方向名称
  final String name;

  /// 手势在容器区域内或边界上的位置，相对于容器中心的像素偏移
  final Offset inside;

  /// 手势在容器区域外的位置，相对于容器中心的像素偏移
  final Offset outside;

  /// 手势位于 [inside] 时预期的区域进度
  ///
  /// 测试使用此进度计算预期的倾斜数据，触摸移至 [outside] 时仍预期此进度
  final Offset progress;
}

/// Touch 测试用例
///
/// 区域外的 Touch 移动会被限制在区域边界，预期进度与区域内位置一致。
const containerTouchDirectionCases = <ContainerGestureDirectionCase>[
  ContainerGestureDirectionCase(
    name: 'top',
    inside: Offset(0, -5),
    outside: Offset(0, -6),
    progress: Offset(0, 1),
  ),
  ContainerGestureDirectionCase(
    name: 'bottom',
    inside: Offset(0, 5),
    outside: Offset(0, 6),
    progress: Offset(0, -1),
  ),
  ContainerGestureDirectionCase(
    name: 'left',
    inside: Offset(-5, 0),
    outside: Offset(-6, 0),
    progress: Offset(1, 0),
  ),
  ContainerGestureDirectionCase(
    name: 'right',
    inside: Offset(5, 0),
    outside: Offset(6, 0),
    progress: Offset(-1, 0),
  ),
  ContainerGestureDirectionCase(
    name: 'top left',
    inside: Offset(-5, -5),
    outside: Offset(-6, -6),
    progress: Offset(1, 1),
  ),
  ContainerGestureDirectionCase(
    name: 'top right',
    inside: Offset(5, -5),
    outside: Offset(6, -6),
    progress: Offset(-1, 1),
  ),
  ContainerGestureDirectionCase(
    name: 'bottom left',
    inside: Offset(-5, 5),
    outside: Offset(-6, 6),
    progress: Offset(1, -1),
  ),
  ContainerGestureDirectionCase(
    name: 'bottom right',
    inside: Offset(5, 5),
    outside: Offset(6, 6),
    progress: Offset(-1, -1),
  ),
];

/// Hover 测试用例
///
/// 区域外的位置用于验证指针离开时的回调。
const containerHoverDirectionCases = <ContainerGestureDirectionCase>[
  ContainerGestureDirectionCase(
    name: 'top',
    inside: Offset(0, -5),
    outside: Offset(0, -6),
    progress: Offset(0, 1),
  ),
  ContainerGestureDirectionCase(
    name: 'bottom',
    inside: Offset(0, 4),
    outside: Offset(0, 6),
    progress: Offset(0, -0.8),
  ),
  ContainerGestureDirectionCase(
    name: 'left',
    inside: Offset(-5, 0),
    outside: Offset(-6, 0),
    progress: Offset(1, 0),
  ),
  ContainerGestureDirectionCase(
    name: 'right',
    inside: Offset(4, 0),
    outside: Offset(6, 0),
    progress: Offset(-0.8, 0),
  ),
  ContainerGestureDirectionCase(
    name: 'top left',
    inside: Offset(-5, -5),
    outside: Offset(-6, -6),
    progress: Offset(1, 1),
  ),
  ContainerGestureDirectionCase(
    name: 'top right',
    inside: Offset(4, -5),
    outside: Offset(6, -6),
    progress: Offset(-0.8, 1),
  ),
  ContainerGestureDirectionCase(
    name: 'bottom left',
    inside: Offset(-5, 4),
    outside: Offset(-6, 6),
    progress: Offset(1, -0.8),
  ),
  ContainerGestureDirectionCase(
    name: 'bottom right',
    inside: Offset(4, 4),
    outside: Offset(6, 6),
    progress: Offset(-0.8, -0.8),
  ),
];
