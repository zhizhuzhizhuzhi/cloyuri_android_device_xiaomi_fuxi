#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Exercise the real vendor init with an in-memory property service on a host."""
import json
from pathlib import Path
import subprocess
import tempfile
import unittest


DEVICE = Path(__file__).resolve().parents[1]
INIT = DEVICE.parent / "sm8550-common/init/init_xiaomi8550.cpp"
PRODUCTS = json.loads((DEVICE / "cloyuri-release.json").read_text())["products"]

# Provide the property operations used by vendor_load_properties. The test does
# not depend on a local Android property service or write to an attached device.
HARNESS = r"""
#include <iostream>
#include <map>
#include <string>

using prop_info = std::string;
static std::map<std::string, std::string> props;

const prop_info* __system_property_find(const char* name) {
    const auto it = props.find(name);
    return it == props.end() ? nullptr : &it->second;
}
int __system_property_update(prop_info* entry, const char* value, unsigned length) {
    entry->assign(value, length);
    return 0;
}
int __system_property_add(const char* key, unsigned n, const char* value, unsigned size) {
    return props.emplace(std::string(key, n), std::string(value, size)).second ? 0 : -1;
}
namespace android::base {
std::string GetProperty(const std::string& key, const std::string& other) {
    const auto it = props.find(key);
    return it == props.end() ? other : it->second;
}
}

#include "init_xiaomi8550.cpp"

int main(int argc, char** argv) {
    if (argc != 4) return 2;
    props["ro.boot.hardware.sku"] = argv[1];
    props["ro.boot.hwc"] = argv[2];
    // Android derives the unqualified product fields after vendor init.
    for (const auto& prefix : {"odm", "vendor", "product", "system_ext", "system"}) {
        props[std::string("ro.product.") + prefix + ".name"] = argv[3];
    }
    vendor_load_properties();
    for (const auto& [key, value] : props) std::cout << key << "=" << value << "\n";
}
"""


class ProductIdentityTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        temp = tempfile.TemporaryDirectory()
        cls.addClassCleanup(temp.cleanup)
        root = Path(temp.name)
        for header in ("sys/_system_properties.h", "android-base/properties.h",
                       "vendor_init.h", "property_service.h"):
            path = root / header
            path.parent.mkdir(exist_ok=True)
            path.touch()
        driver = root / "main.cpp"
        driver.write_text(HARNESS)
        cls.binary = root / "vendor-init-test"
        subprocess.run(["c++", "-std=c++17", "-Wall", "-Wextra", "-Werror",
                        "-I", root, "-I", DEVICE / "init/include", "-I", INIT.parent, driver, "-o", cls.binary], check=True)

    def properties(self, product, region, sku="fuxi"):
        rows = subprocess.check_output([self.binary, sku, region, product], text=True)
        props = dict(line.split("=", 1) for line in rows.splitlines())
        self.assertEqual(props.get("ro.product.name", props["ro.product.odm.name"]), product)
        for key, value in props.items():
            if key.startswith("ro.product.") and key.endswith(".name"):
                self.assertEqual(value, product, key)
        self.assertNotIn("ro.build.fingerprint", props)
        return props

    def check_model(self, region, model):
        for product in PRODUCTS.values():
            with self.subTest(product=product):
                props = self.properties(product, region)
                self.assertEqual(props["ro.product.device"], "fuxi")
                self.assertEqual(props["ro.product.system.device"], "fuxi")
                self.assertEqual(props["ro.product.model"], model)
                self.assertEqual(props["ro.product.vendor.model"], model)

    def test_china(self):
        self.check_model("CN", "2211133C")

    def test_global(self):
        self.check_model("GLOBAL", "2211133G")

    def test_unknown_region(self):
        for product in PRODUCTS.values():
            for region in ("", "OTHER"):
                with self.subTest(product=product, region=region):
                    props = self.properties(product, region)
                    self.assertNotIn("ro.product.model", props)
                    self.assertNotIn("ro.product.device", props)

    def test_unknown_sku(self):
        for product in PRODUCTS.values():
            props = self.properties(product, "CN", "unknown")
            self.assertNotIn("ro.product.model", props)
            self.assertNotIn("ro.product.device", props)


if __name__ == "__main__":
    unittest.main()
