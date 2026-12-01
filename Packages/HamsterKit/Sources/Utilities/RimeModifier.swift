//
//  RimeModifier.swift
//  HamsterKit
//
//  Modifier bitmask values matching librime's key_table.h
//  (Copyright RIME Developers, distributed under the BSD 3-Clause License).
//

import Foundation

/// Rime 按键修饰符位掩码定义（对应 librime C API 的 RimeModifier）
public enum RimeModifier {
  public static let kShiftMask: Int32 = 1 << 0
  public static let kLockMask: Int32 = 1 << 1
  public static let kControlMask: Int32 = 1 << 2
  public static let kMod1Mask: Int32 = 1 << 3
  public static let kAltMask: Int32 = kMod1Mask
  public static let kMod2Mask: Int32 = 1 << 4
  public static let kMod3Mask: Int32 = 1 << 5
  public static let kMod4Mask: Int32 = 1 << 6
  public static let kMod5Mask: Int32 = 1 << 7
  public static let kButton1Mask: Int32 = 1 << 8
  public static let kButton2Mask: Int32 = 1 << 9
  public static let kButton3Mask: Int32 = 1 << 10
  public static let kButton4Mask: Int32 = 1 << 11
  public static let kButton5Mask: Int32 = 1 << 12

  public static let kHandledMask: Int32 = 1 << 24
  public static let kForwardMask: Int32 = 1 << 25
  public static let kIgnoredMask: Int32 = kForwardMask

  public static let kSuperMask: Int32 = 1 << 26
  public static let kHyperMask: Int32 = 1 << 27
  public static let kMetaMask: Int32 = 1 << 28

  public static let kReleaseMask: Int32 = 1 << 30

  public static let kModifierMask: Int32 = 0x5f00_1fff
}
