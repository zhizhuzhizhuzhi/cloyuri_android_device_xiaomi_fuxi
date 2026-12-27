#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Exercise Android module selection and the real Kalama Kbuild without compiling a kernel."""
from pathlib import Path
import os
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[4]
DRIVER = "vendor/qcom/opensource/touch-drivers"
ANDROID = """
TOP := .
TARGET_BOARD_PLATFORM := kalama
KERNEL_MODULES_OUT := out
BOARD_COMMON_DIR := device/qcom/common
is-board-platform-in-list = true
my-dir = vendor/qcom/opensource/touch-drivers
CLEAR_VARS := /dev/null
include $(driver)/touch_driver_board.mk
include $(driver)/touch_driver_product.mk
include $(driver)/Android.mk
all:
	@echo $(sort $(notdir $(BOARD_VENDOR_KERNEL_MODULES)))
	@echo $(sort $(notdir $(BOARD_VENDOR_RAMDISK_KERNEL_MODULES)))
	@echo $(sort $(notdir $(BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD)))
	@echo $(sort $(notdir $(PRODUCT_PACKAGES)))
	@echo $(sort $(notdir $(registered)))
	@echo $(filter TARGET_KALAMA_TOUCH_MODULES=%,$(first_options))
"""
KERNEL = """
include $(TOUCH_ROOT)/Kbuild
all:
	@echo $(sort $(obj-m:.o=.ko))
	@echo $(filter $(TOUCH_ROOT)/config/%.h,$(LINUX_INC))
"""


class KalamaTouchTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.cwd = Path(tmp.name)
        self.driver = ROOT / DRIVER
        destination = self.cwd / "device/qcom/common/dlkm"
        destination.mkdir(parents=True)
        # DLKM builds the module directory once, using options from its first module.
        (destination / "Build_external_kernelmodule.mk").write_text(
            "ifeq ($(registered),)\nfirst_options := $(KBUILD_OPTIONS)\nendif\n"
            "registered := $(registered) $(LOCAL_MODULE)\nKBUILD_OPTIONS :=\n")

    def make(self, body, *args, error=False):
        result = subprocess.run(
            ["make", "--no-print-directory", "-s", "-f", "-", "all", *args],
            cwd=self.cwd, input=body, text=True, capture_output=True,
            env={"PATH": os.environ["PATH"], "LC_ALL": "C"})
        if error:
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("TARGET_KALAMA_TOUCH_MODULES", result.stderr)
        else:
            self.assertEqual(result.returncode, 0, result.stderr)
            return result.stdout.splitlines()

    def android(self, mode, product="independent", error=False):
        return self.make(ANDROID, f"driver={self.driver}", f"TARGET_PRODUCT={product}",
                         f"TARGET_KALAMA_TOUCH_MODULES={mode}", error=error)

    def kernel(self, options="", *legacy, error=False):
        return self.make(KERNEL, f"TOUCH_ROOT={self.driver}", "CONFIG_ARCH_KALAMA=y",
                         *([options] if options else []), *legacy, error=error)

    def test_profiles(self):
        for mode, module, feature in (
                ("fts_spi_xiaomi", "fts_touch_spi.ko", "ST_FTS_V521_SPI"),
                ("goodix_xiaomi", "goodix_ts.ko", "GOODIX_BRL")):
            with self.subTest(mode=mode):
                values = self.android(mode)
                self.assertEqual(len(values), 6)
                self.assertEqual(values[5], f"TARGET_KALAMA_TOUCH_MODULES={mode}")
                expected = {module, "xiaomi_touch.ko"}
                for modules in values[:4]:
                    self.assertEqual(set(modules.split()), expected)
                self.assertTrue(expected.issubset(values[4].split()))
                objects, include = self.kernel(values[5])
                self.assertEqual(set(objects.split()), expected)
                header = Path(include)
                self.assertEqual(header.parent, self.driver / "config")
                flags = {s for s in header.read_text().splitlines() if s.startswith("#define ")}
                self.assertEqual(flags, {f"#define CONFIG_TOUCHSCREEN_{feature} 1",
                                         "#define CONFIG_TOUCHSCREEN_XIAOMI_TOUCHFEATURE 1"})

    def test_generic_and_legacy_names(self):
        generic = self.android("")
        self.assertEqual(generic[5], "")
        modules, header = self.kernel()
        self.assertEqual(Path(header).name, "gki_kalamatouchconf.h")
        self.assertEqual(set(modules.split()), {"atmel_mxt_ts.ko", "dummy_ts.ko", "goodix_ts.ko",
                                               "nt36xxx-i2c.ko", "qts.ko"})
        # Neither the Android product name nor an old kernel symbol opts in.
        self.assertEqual(self.android("", "cloyuri_fuxi_gapps"), generic)
        self.assertEqual(self.kernel("", "CONFIG_TARGET_PRODUCT_FUXI=y"), [modules, header])
        self.assertEqual(self.kernel("TARGET_KALAMA_TOUCH_MODULES=goodix_xiaomi",
                                     "CONFIG_TARGET_PRODUCT_FUXI=y"),
                         self.kernel("TARGET_KALAMA_TOUCH_MODULES=goodix_xiaomi"))

    def test_invalid_configuration(self):
        for value in ("unknown", "fts_spi_xiaomi goodix_xiaomi"):
            self.android(value, error=True)
            self.kernel("TARGET_KALAMA_TOUCH_MODULES=" + value, error=True)

    def test_device_selects_hardware(self):
        product = (ROOT / "device/xiaomi/fuxi/cloyuri_fuxi.mk").read_text()
        self.assertIn("TARGET_KALAMA_TOUCH_MODULES := fts_spi_xiaomi", product.splitlines())


if __name__ == "__main__":
    unittest.main()
