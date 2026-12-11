# SPDX-FileCopyrightText: none
# SPDX-License-Identifier: CC0-1.0
import info
from CraftCore import CraftCore
from Package.BinaryPackageBase import BinaryPackageBase
from Utils import CraftHash


class subinfo(info.infoclass):
    def registerOptions(self):
        self.parent.package.categoryInfo.platforms = CraftCore.compiler.Platforms.MacOS
        self.parent.package.categoryInfo.architecture = CraftCore.compiler.Architecture.arm64

    def setTargets(self):
        self.description = "Pinned native arm64 Zig compiler for libghostty-vt"
        self.targets["0.17.1"] = "https://ziglang.org/download/0.17.1/zig-aarch64-macos-0.17.1.tar.xz"
        self.targetDigests["0.17.1"] = (["75f1bc7a1e9852f17ec9a0c1895f767c4ec56d46bc8a834920eece1d0359dd8d"], CraftHash.HashAlgorithm.SHA256)
        self.targetInstSrc["0.17.1"] = "zig-aarch64-macos-0.17.1"
        self.targetInstallPath["0.17.1"] = "dev-utils/zig"
        self.defaultTarget = "0.17.1"

    def setDependencies(self):
        self.buildDependencies["virtual/base"] = None


class Package(BinaryPackageBase):
    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.subinfo.options.package.disableBinaryCache = True
