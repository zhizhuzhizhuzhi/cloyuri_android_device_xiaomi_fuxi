// SPDX-License-Identifier: Apache-2.0
#include "thermalConfig.h"

namespace aidl::android::hardware::thermal {

void configureBoardSensors(int socId, std::vector<target_therm_cfg>& sensors) {
    // Only this board's single skin thermistor has a nonstandard kernel name.
    if (socId != 519) {
        return;
    }
    for (auto& sensor : sensors) {
        if (sensor.type == TemperatureType::SKIN && sensor.sensor_list.size() == 1 &&
            sensor.sensor_list.front() == "skin-msm-therm") {
            sensor.sensor_list.front() = "quiet_therm";
        }
    }
}

}  // namespace aidl::android::hardware::thermal
