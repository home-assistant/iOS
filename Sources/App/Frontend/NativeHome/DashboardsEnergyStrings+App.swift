import HADashboardPanelsKit
import Shared

extension DashboardsEnergyStrings {
    /// The energy configuration's words in the user's language, from the app's translations.
    static var app: DashboardsEnergyStrings {
        var strings = DashboardsEnergyStrings()
        strings.learnMore = L10n.NativeHome.Dashboards.Energy.learnMore
        strings.unsavedConfirmTitle = L10n.NativeHome.Dashboards.Energy.unsavedConfirmTitle
        strings.unsavedConfirmText = L10n.NativeHome.Dashboards.Energy.unsavedConfirmText
        strings.leave = L10n.NativeHome.Dashboards.Energy.leave
        strings.setupNext = L10n.NativeHome.Dashboards.Energy.setupNext
        strings.setupBack = L10n.NativeHome.Dashboards.Energy.setupBack
        strings.setupDone = L10n.NativeHome.Dashboards.Energy.setupDone
        strings.setupStep = { L10n.NativeHome.Dashboards.Energy.setupStep($0, $1) }
        strings.setupNothingSelectedTitle = L10n.NativeHome.Dashboards.Energy.setupNothingSelectedTitle
        strings.setupNothingSelectedDescription = L10n.NativeHome.Dashboards.Energy.setupNothingSelectedDescription
        strings.units = [
            "energy": L10n.NativeHome.Dashboards.Energy.Units.energy,
            "power": L10n.NativeHome.Dashboards.Energy.Units.power,
            "volume": L10n.NativeHome.Dashboards.Energy.Units.volume,
            "volume_flow_rate": L10n.NativeHome.Dashboards.Energy.Units.volumeFlowRate,
        ]
        strings.words.merge([
            "caption": L10n.NativeHome.Dashboards.Energy.Words.caption,
            "description": L10n.NativeHome.Dashboards.Energy.Words.description,
            "new_device_info": L10n.NativeHome.Dashboards.Energy.Words.newDeviceInfo,
            "tabs.electricity": L10n.NativeHome.Dashboards.Energy.Words.Tabs.electricity,
            "tabs.gas": L10n.NativeHome.Dashboards.Energy.Words.Tabs.gas,
            "tabs.water": L10n.NativeHome.Dashboards.Energy.Words.Tabs.water,
            "tabs.heat": L10n.NativeHome.Dashboards.Energy.Words.Tabs.heat,
            "delete_source": L10n.NativeHome.Dashboards.Energy.Words.deleteSource,
            "save_config_failed": L10n.NativeHome.Dashboards.Energy.Words.saveConfigFailed,
            "unsaved_confirm_title": L10n.NativeHome.Dashboards.Energy.Words.unsavedConfirmTitle,
            "unsaved_confirm_text": L10n.NativeHome.Dashboards.Energy.Words.unsavedConfirmText,
            "delete_integration": L10n.NativeHome.Dashboards.Energy.Words.deleteIntegration,
            "grid.title": L10n.NativeHome.Dashboards.Energy.Words.Grid.title,
            "grid.sub": L10n.NativeHome.Dashboards.Energy.Words.Grid.sub,
            "grid.learn_more": L10n.NativeHome.Dashboards.Energy.Words.Grid.learnMore,
            "grid.grid_connections": L10n.NativeHome.Dashboards.Energy.Words.Grid.gridConnections,
            "grid.add_connection": L10n.NativeHome.Dashboards.Energy.Words.Grid.addConnection,
            "grid.delete_connection": L10n.NativeHome.Dashboards.Energy.Words.Grid.deleteConnection,
            "grid.grid_carbon_footprint": L10n.NativeHome.Dashboards.Energy.Words.Grid.gridCarbonFootprint,
            "grid.remove_co2_signal": L10n.NativeHome.Dashboards.Energy.Words.Grid.removeCo2Signal,
            "grid.add_co2_signal": L10n.NativeHome.Dashboards.Energy.Words.Grid.addCo2Signal,
            "grid.dialog.header": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.header,
            "grid.dialog.energy": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.energy,
            "grid.dialog.energy_from_grid": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.energyFromGrid,
            "grid.dialog.energy_from_helper": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.energyFromHelper,
            "grid.dialog.energy_to_grid": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.energyToGrid,
            "grid.dialog.energy_to_helper": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.energyToHelper,
            "grid.dialog.display_name": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.displayName,
            "grid.dialog.import_cost": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.importCost,
            "grid.dialog.import_cost_para": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.importCostPara,
            "grid.dialog.no_cost_tracking": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.noCostTracking,
            "grid.dialog.cost_stat": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.costStat,
            "grid.dialog.cost_stat_label": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.costStatLabel,
            "grid.dialog.cost_entity": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.costEntity,
            "grid.dialog.cost_entity_label": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.costEntityLabel,
            "grid.dialog.cost_number": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.costNumber,
            "grid.dialog.cost_number_label": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.costNumberLabel,
            "grid.dialog.export_compensation": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.exportCompensation,
            "grid.dialog.export_compensation_para":
                L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.exportCompensationPara,
            "grid.dialog.no_compensation_tracking":
                L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.noCompensationTracking,
            "grid.dialog.compensation_stat": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.compensationStat,
            "grid.dialog.compensation_stat_label":
                L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.compensationStatLabel,
            "grid.dialog.compensation_entity": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.compensationEntity,
            "grid.dialog.compensation_entity_label":
                L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.compensationEntityLabel,
            "grid.dialog.compensation_number": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.compensationNumber,
            "grid.dialog.compensation_number_label":
                L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.compensationNumberLabel,
            "grid.dialog.power": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.power,
            "grid.dialog.sensor_type": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.sensorType,
            "grid.dialog.sensor_type_para": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.sensorTypePara,
            "grid.dialog.type_none": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.typeNone,
            "grid.dialog.type_standard": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.typeStandard,
            "grid.dialog.type_inverted": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.typeInverted,
            "grid.dialog.type_inverted_description":
                L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.typeInvertedDescription,
            "grid.dialog.type_two_sensors": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.typeTwoSensors,
            "grid.dialog.power_stat": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.powerStat,
            "grid.dialog.power_helper": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.powerHelper,
            "grid.dialog.power_from": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.powerFrom,
            "grid.dialog.power_to": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.powerTo,
            "grid.dialog.helper_sensor_note": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.helperSensorNote,
            "grid.dialog.helper_sensor_in_use": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.helperSensorInUse,
            "grid.dialog.energy_sensors_needed":
                L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.energySensorsNeeded,
            "grid.dialog.imported_energy_name": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.importedEnergyName,
            "grid.dialog.exported_energy_name": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.exportedEnergyName,
            "grid.dialog.imported_power_name": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.importedPowerName,
            "grid.dialog.exported_power_name": L10n.NativeHome.Dashboards.Energy.Words.Grid.Dialog.exportedPowerName,
            "grid.flow_dialog.from.no_cost": L10n.NativeHome.Dashboards.Energy.Words.Grid.FlowDialog.From.noCost,
            "grid.flow_dialog.from.cost_stat": L10n.NativeHome.Dashboards.Energy.Words.Grid.FlowDialog.From.costStat,
            "grid.flow_dialog.from.cost_stat_input":
                L10n.NativeHome.Dashboards.Energy.Words.Grid.FlowDialog.From.costStatInput,
            "grid.flow_dialog.from.cost_entity":
                L10n.NativeHome.Dashboards.Energy.Words.Grid.FlowDialog.From.costEntity,
            "grid.flow_dialog.from.cost_entity_input":
                L10n.NativeHome.Dashboards.Energy.Words.Grid.FlowDialog.From.costEntityInput,
            "grid.flow_dialog.from.cost_number":
                L10n.NativeHome.Dashboards.Energy.Words.Grid.FlowDialog.From.costNumber,
            "grid.flow_dialog.from.cost_number_input":
                L10n.NativeHome.Dashboards.Energy.Words.Grid.FlowDialog.From.costNumberInput,
            "solar.title": L10n.NativeHome.Dashboards.Energy.Words.Solar.title,
            "solar.sub": L10n.NativeHome.Dashboards.Energy.Words.Solar.sub,
            "solar.learn_more": L10n.NativeHome.Dashboards.Energy.Words.Solar.learnMore,
            "solar.solar_production": L10n.NativeHome.Dashboards.Energy.Words.Solar.solarProduction,
            "solar.delete_solar_production": L10n.NativeHome.Dashboards.Energy.Words.Solar.deleteSolarProduction,
            "solar.add_solar_production": L10n.NativeHome.Dashboards.Energy.Words.Solar.addSolarProduction,
            "solar.stat_production": L10n.NativeHome.Dashboards.Energy.Words.Solar.statProduction,
            "solar.stat_return_to_grid": L10n.NativeHome.Dashboards.Energy.Words.Solar.statReturnToGrid,
            "solar.stat_predicted_production": L10n.NativeHome.Dashboards.Energy.Words.Solar.statPredictedProduction,
            "solar.dialog.header": L10n.NativeHome.Dashboards.Energy.Words.Solar.Dialog.header,
            "solar.dialog.entity_para": L10n.NativeHome.Dashboards.Energy.Words.Solar.Dialog.entityPara,
            "solar.dialog.display_name": L10n.NativeHome.Dashboards.Energy.Words.Solar.Dialog.displayName,
            "solar.dialog.solar_production_energy":
                L10n.NativeHome.Dashboards.Energy.Words.Solar.Dialog.solarProductionEnergy,
            "solar.dialog.solar_production_power":
                L10n.NativeHome.Dashboards.Energy.Words.Solar.Dialog.solarProductionPower,
            "solar.dialog.solar_production_forecast":
                L10n.NativeHome.Dashboards.Energy.Words.Solar.Dialog.solarProductionForecast,
            "solar.dialog.solar_production_forecast_description":
                L10n.NativeHome.Dashboards.Energy.Words.Solar.Dialog.solarProductionForecastDescription,
            "solar.dialog.add_forecast": L10n.NativeHome.Dashboards.Energy.Words.Solar.Dialog.addForecast,
            "solar.dialog.energy_sensor_needed":
                L10n.NativeHome.Dashboards.Energy.Words.Solar.Dialog.energySensorNeeded,
            "home.title": L10n.NativeHome.Dashboards.Energy.Words.Home.title,
            "home.sub": L10n.NativeHome.Dashboards.Energy.Words.Home.sub,
            "home.add_home_meter": L10n.NativeHome.Dashboards.Energy.Words.Home.addHomeMeter,
            "home.remove_home_meter": L10n.NativeHome.Dashboards.Energy.Words.Home.removeHomeMeter,
            "home.dialog.header": L10n.NativeHome.Dashboards.Energy.Words.Home.Dialog.header,
            "home.dialog.entity_para": L10n.NativeHome.Dashboards.Energy.Words.Home.Dialog.entityPara,
            "home.dialog.display_name": L10n.NativeHome.Dashboards.Energy.Words.Home.Dialog.displayName,
            "home.dialog.home_energy": L10n.NativeHome.Dashboards.Energy.Words.Home.Dialog.homeEnergy,
            "home.dialog.home_power": L10n.NativeHome.Dashboards.Energy.Words.Home.Dialog.homePower,
            "home.dialog.energy_sensor_needed": L10n.NativeHome.Dashboards.Energy.Words.Home.Dialog.energySensorNeeded,
            "battery.title": L10n.NativeHome.Dashboards.Energy.Words.Battery.title,
            "battery.sub": L10n.NativeHome.Dashboards.Energy.Words.Battery.sub,
            "battery.learn_more": L10n.NativeHome.Dashboards.Energy.Words.Battery.learnMore,
            "battery.battery_systems": L10n.NativeHome.Dashboards.Energy.Words.Battery.batterySystems,
            "battery.delete_battery_system": L10n.NativeHome.Dashboards.Energy.Words.Battery.deleteBatterySystem,
            "battery.add_battery_system": L10n.NativeHome.Dashboards.Energy.Words.Battery.addBatterySystem,
            "battery.summary.directions": L10n.NativeHome.Dashboards.Energy.Words.Battery.Summary.directions,
            "battery.summary.charges_from_grid":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Summary.chargesFromGrid,
            "battery.summary.charges_from_solar":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Summary.chargesFromSolar,
            "battery.summary.charges_from_grid_and_solar":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Summary.chargesFromGridAndSolar,
            "battery.summary.discharges_to_home":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Summary.dischargesToHome,
            "battery.summary.discharges_to_grid":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Summary.dischargesToGrid,
            "battery.summary.discharges_to_home_and_grid":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Summary.dischargesToHomeAndGrid,
            "battery.dialog.header": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.header,
            "battery.dialog.energy_helper_into":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.energyHelperInto,
            "battery.dialog.energy_helper_out": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.energyHelperOut,
            "battery.dialog.energy_into_battery":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.energyIntoBattery,
            "battery.dialog.energy_out_of_battery":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.energyOutOfBattery,
            "battery.dialog.display_name": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.displayName,
            "battery.dialog.state_of_charge": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.stateOfCharge,
            "battery.dialog.state_of_charge_helper":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.stateOfChargeHelper,
            "battery.dialog.capacity": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.capacity,
            "battery.dialog.capacity_manual": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.capacityManual,
            "battery.dialog.capacity_use_sensor":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.capacityUseSensor,
            "battery.dialog.capacity_sensor": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.capacitySensor,
            "battery.dialog.capacity_sensor_helper":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.capacitySensorHelper,
            "battery.dialog.capacity_helper": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.capacityHelper,
            "battery.dialog.power": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.power,
            "battery.dialog.power_helper": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.powerHelper,
            "battery.dialog.sensor_type": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.sensorType,
            "battery.dialog.sensor_type_para": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.sensorTypePara,
            "battery.dialog.type_none": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.typeNone,
            "battery.dialog.type_standard": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.typeStandard,
            "battery.dialog.type_inverted": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.typeInverted,
            "battery.dialog.type_inverted_description":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.typeInvertedDescription,
            "battery.dialog.type_two_sensors": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.typeTwoSensors,
            "battery.dialog.power_from": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.powerFrom,
            "battery.dialog.power_to": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.powerTo,
            "battery.dialog.helper_sensor_note":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.helperSensorNote,
            "battery.dialog.helper_sensor_in_use":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.helperSensorInUse,
            "battery.dialog.energy_sensors_needed":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.energySensorsNeeded,
            "battery.dialog.discharged_energy_name":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.dischargedEnergyName,
            "battery.dialog.charged_energy_name":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.chargedEnergyName,
            "battery.dialog.discharged_power_name":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.dischargedPowerName,
            "battery.dialog.charged_power_name":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.chargedPowerName,
            "battery.dialog.measurement_intro": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.measurementIntro,
            "battery.dialog.measurement": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.measurement,
            "battery.dialog.measurement_total": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.measurementTotal,
            "battery.dialog.measurement_total_description":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.measurementTotalDescription,
            "battery.dialog.measurement_directions":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.measurementDirections,
            "battery.dialog.measurement_directions_description":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.measurementDirectionsDescription,
            "battery.dialog.measurement_directions_helper":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.measurementDirectionsHelper,
            "battery.dialog.direction_hint": L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.directionHint,
            "battery.dialog.direction_energy_needed":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.directionEnergyNeeded,
            "battery.dialog.energy_sensors_needed_directions":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.energySensorsNeededDirections,
            "battery.dialog.directions.from_grid.title":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.FromGrid.title,
            "battery.dialog.directions.from_grid.energy":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.FromGrid.energy,
            "battery.dialog.directions.from_grid.power":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.FromGrid.power,
            "battery.dialog.directions.from_grid.helper":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.FromGrid.helper,
            "battery.dialog.directions.from_grid.missing_source":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.FromGrid.missingSource,
            "battery.dialog.directions.from_grid.energy_name":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.FromGrid.energyName,
            "battery.dialog.directions.from_solar.title":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.FromSolar.title,
            "battery.dialog.directions.from_solar.energy":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.FromSolar.energy,
            "battery.dialog.directions.from_solar.power":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.FromSolar.power,
            "battery.dialog.directions.from_solar.helper":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.FromSolar.helper,
            "battery.dialog.directions.from_solar.missing_source":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.FromSolar.missingSource,
            "battery.dialog.directions.from_solar.energy_name":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.FromSolar.energyName,
            "battery.dialog.directions.to_home.title":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.ToHome.title,
            "battery.dialog.directions.to_home.energy":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.ToHome.energy,
            "battery.dialog.directions.to_home.power":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.ToHome.power,
            "battery.dialog.directions.to_home.helper":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.ToHome.helper,
            "battery.dialog.directions.to_home.energy_name":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.ToHome.energyName,
            "battery.dialog.directions.to_grid.title":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.ToGrid.title,
            "battery.dialog.directions.to_grid.energy":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.ToGrid.energy,
            "battery.dialog.directions.to_grid.power":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.ToGrid.power,
            "battery.dialog.directions.to_grid.helper":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.ToGrid.helper,
            "battery.dialog.directions.to_grid.missing_source":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.ToGrid.missingSource,
            "battery.dialog.directions.to_grid.energy_name":
                L10n.NativeHome.Dashboards.Energy.Words.Battery.Dialog.Directions.ToGrid.energyName,
            "gas.title": L10n.NativeHome.Dashboards.Energy.Words.Gas.title,
            "gas.sub": L10n.NativeHome.Dashboards.Energy.Words.Gas.sub,
            "gas.learn_more": L10n.NativeHome.Dashboards.Energy.Words.Gas.learnMore,
            "gas.gas_consumption": L10n.NativeHome.Dashboards.Energy.Words.Gas.gasConsumption,
            "gas.delete_gas_source": L10n.NativeHome.Dashboards.Energy.Words.Gas.deleteGasSource,
            "gas.add_gas_source": L10n.NativeHome.Dashboards.Energy.Words.Gas.addGasSource,
            "gas.dialog.header": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.header,
            "gas.dialog.paragraph": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.paragraph,
            "gas.dialog.entity_para": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.entityPara,
            "gas.dialog.note_para": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.notePara,
            "gas.dialog.display_name": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.displayName,
            "gas.dialog.cost_tracking": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.costTracking,
            "gas.dialog.cost_para": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.costPara,
            "gas.dialog.no_cost": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.noCost,
            "gas.dialog.cost_stat": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.costStat,
            "gas.dialog.cost_stat_input": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.costStatInput,
            "gas.dialog.cost_entity": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.costEntity,
            "gas.dialog.cost_entity_input": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.costEntityInput,
            "gas.dialog.cost_entity_helper": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.costEntityHelper,
            "gas.dialog.cost_entity_helper_energy":
                L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.costEntityHelperEnergy,
            "gas.dialog.cost_entity_helper_volume":
                L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.costEntityHelperVolume,
            "gas.dialog.cost_number": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.costNumber,
            "gas.dialog.cost_number_input": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.costNumberInput,
            "gas.dialog.gas_usage": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.gasUsage,
            "gas.dialog.gas_flow_rate": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.gasFlowRate,
            "gas.dialog.flow_rate_para": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.flowRatePara,
            "gas.dialog.flow_rate_no_volume": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.flowRateNoVolume,
            "gas.dialog.flow_rate_energy_sources":
                L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.flowRateEnergySources,
            "gas.dialog.gas_sensor_needed": L10n.NativeHome.Dashboards.Energy.Words.Gas.Dialog.gasSensorNeeded,
            "water.title": L10n.NativeHome.Dashboards.Energy.Words.Water.title,
            "water.sub": L10n.NativeHome.Dashboards.Energy.Words.Water.sub,
            "water.learn_more": L10n.NativeHome.Dashboards.Energy.Words.Water.learnMore,
            "water.water_consumption": L10n.NativeHome.Dashboards.Energy.Words.Water.waterConsumption,
            "water.delete_water_source": L10n.NativeHome.Dashboards.Energy.Words.Water.deleteWaterSource,
            "water.add_water_source": L10n.NativeHome.Dashboards.Energy.Words.Water.addWaterSource,
            "water.dialog.header": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.header,
            "water.dialog.paragraph": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.paragraph,
            "water.dialog.entity_para": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.entityPara,
            "water.dialog.cost_tracking": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.costTracking,
            "water.dialog.cost_para": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.costPara,
            "water.dialog.display_name": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.displayName,
            "water.dialog.no_cost": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.noCost,
            "water.dialog.cost_stat": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.costStat,
            "water.dialog.cost_stat_input": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.costStatInput,
            "water.dialog.cost_entity": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.costEntity,
            "water.dialog.cost_entity_input": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.costEntityInput,
            "water.dialog.cost_entity_helper": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.costEntityHelper,
            "water.dialog.cost_number": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.costNumber,
            "water.dialog.cost_number_input": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.costNumberInput,
            "water.dialog.water_usage": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.waterUsage,
            "water.dialog.water_flow_rate": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.waterFlowRate,
            "water.dialog.flow_rate_para": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.flowRatePara,
            "water.dialog.flow_rate_no_volume": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.flowRateNoVolume,
            "water.dialog.water_sensor_needed": L10n.NativeHome.Dashboards.Energy.Words.Water.Dialog.waterSensorNeeded,
            "device_consumption.title": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.title,
            "device_consumption.sub": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.sub,
            "device_consumption.learn_more": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.learnMore,
            "device_consumption.add_stat": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.addStat,
            "device_consumption.selected_stat": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.selectedStat,
            "device_consumption.devices": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.devices,
            "device_consumption.add_device": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.addDevice,
            "device_consumption.dialog.header": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.Dialog.header,
            "device_consumption.dialog.display_name":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.Dialog.displayName,
            "device_consumption.dialog.device_consumption_energy":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.Dialog.deviceConsumptionEnergy,
            "device_consumption.dialog.device_consumption_power":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.Dialog.deviceConsumptionPower,
            "device_consumption.dialog.selected_stat_intro":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.Dialog.selectedStatIntro,
            "device_consumption.dialog.included_in_device":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.Dialog.includedInDevice,
            "device_consumption.dialog.included_in_device_helper":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.Dialog.includedInDeviceHelper,
            "device_consumption.dialog.no_upstream_devices":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.Dialog.noUpstreamDevices,
            "device_consumption.dialog.energy_sensor_needed":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumption.Dialog.energySensorNeeded,
            "device_consumption_water.title": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.title,
            "device_consumption_water.sub": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.sub,
            "device_consumption_water.learn_more":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.learnMore,
            "device_consumption_water.devices": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.devices,
            "device_consumption_water.add_device":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.addDevice,
            "device_consumption_water.dialog.header":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.Dialog.header,
            "device_consumption_water.dialog.display_name":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.Dialog.displayName,
            "device_consumption_water.dialog.device_consumption_water":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.Dialog.deviceConsumptionWater,
            "device_consumption_water.dialog.device_consumption_water_flow_rate":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.Dialog.deviceConsumptionWaterFlowRate,
            "device_consumption_water.dialog.selected_stat_intro":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.Dialog.selectedStatIntro,
            "device_consumption_water.dialog.included_in_device":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.Dialog.includedInDevice,
            "device_consumption_water.dialog.included_in_device_helper":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.Dialog.includedInDeviceHelper,
            "device_consumption_water.dialog.no_upstream_devices":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.Dialog.noUpstreamDevices,
            "device_consumption_water.dialog.water_sensor_needed":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.Dialog.waterSensorNeeded,
            "device_consumption_water.dialog.flow_rate_no_volume":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionWater.Dialog.flowRateNoVolume,
            "device_consumption_gas.title": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.title,
            "device_consumption_gas.sub": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.sub,
            "device_consumption_gas.learn_more": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.learnMore,
            "device_consumption_gas.devices": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.devices,
            "device_consumption_gas.add_device": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.addDevice,
            "device_consumption_gas.dialog.header":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.Dialog.header,
            "device_consumption_gas.dialog.display_name":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.Dialog.displayName,
            "device_consumption_gas.dialog.device_consumption_gas":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.Dialog.deviceConsumptionGas,
            "device_consumption_gas.dialog.device_consumption_gas_flow_rate":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.Dialog.deviceConsumptionGasFlowRate,
            "device_consumption_gas.dialog.selected_stat_intro":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.Dialog.selectedStatIntro,
            "device_consumption_gas.dialog.included_in_device":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.Dialog.includedInDevice,
            "device_consumption_gas.dialog.included_in_device_helper":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.Dialog.includedInDeviceHelper,
            "device_consumption_gas.dialog.no_upstream_devices":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.Dialog.noUpstreamDevices,
            "device_consumption_gas.dialog.gas_sensor_needed":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.Dialog.gasSensorNeeded,
            "device_consumption_gas.dialog.flow_rate_no_volume":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.Dialog.flowRateNoVolume,
            "device_consumption_gas.dialog.flow_rate_energy_sources":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionGas.Dialog.flowRateEnergySources,
            "device_consumption_heat.title": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionHeat.title,
            "device_consumption_heat.sub": L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionHeat.sub,
            "device_consumption_heat.learn_more":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionHeat.learnMore,
            "device_consumption_heat.add_device":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionHeat.addDevice,
            "device_consumption_heat.dialog.header":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionHeat.Dialog.header,
            "device_consumption_heat.dialog.display_name":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionHeat.Dialog.displayName,
            "device_consumption_heat.dialog.device_consumption_energy":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionHeat.Dialog.deviceConsumptionEnergy,
            "device_consumption_heat.dialog.device_consumption_power":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionHeat.Dialog.deviceConsumptionPower,
            "device_consumption_heat.dialog.selected_stat_intro":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionHeat.Dialog.selectedStatIntro,
            "device_consumption_heat.dialog.included_in_device":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionHeat.Dialog.includedInDevice,
            "device_consumption_heat.dialog.included_in_device_helper":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionHeat.Dialog.includedInDeviceHelper,
            "device_consumption_heat.dialog.no_upstream_devices":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionHeat.Dialog.noUpstreamDevices,
            "device_consumption_heat.dialog.energy_sensor_needed":
                L10n.NativeHome.Dashboards.Energy.Words.DeviceConsumptionHeat.Dialog.energySensorNeeded,
            "fixed_costs.title": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.title,
            "fixed_costs.sub": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.sub,
            "fixed_costs.add_fixed_cost": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.addFixedCost,
            "fixed_costs.delete_fixed_cost": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.deleteFixedCost,
            "fixed_costs.delete_confirm_title": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.deleteConfirmTitle,
            "fixed_costs.delete_confirm_text": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.deleteConfirmText,
            "fixed_costs.amount_per_period.day": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.AmountPerPeriod.day,
            "fixed_costs.amount_per_period.month":
                L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.AmountPerPeriod.month,
            "fixed_costs.amount_per_period.year":
                L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.AmountPerPeriod.year,
            "fixed_costs.dialog.header": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.Dialog.header,
            "fixed_costs.dialog.name": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.Dialog.name,
            "fixed_costs.dialog.amount_type": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.Dialog.amountType,
            "fixed_costs.dialog.amount_number": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.Dialog.amountNumber,
            "fixed_costs.dialog.amount_entity": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.Dialog.amountEntity,
            "fixed_costs.dialog.amount_number_label":
                L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.Dialog.amountNumberLabel,
            "fixed_costs.dialog.amount_number_helper":
                L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.Dialog.amountNumberHelper,
            "fixed_costs.dialog.amount_entity_label":
                L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.Dialog.amountEntityLabel,
            "fixed_costs.dialog.amount_entity_helper":
                L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.Dialog.amountEntityHelper,
            "fixed_costs.dialog.period": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.Dialog.period,
            "fixed_costs.dialog.period_day": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.Dialog.periodDay,
            "fixed_costs.dialog.period_month": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.Dialog.periodMonth,
            "fixed_costs.dialog.period_year": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.Dialog.periodYear,
            "fixed_costs.dialog.period_helper": L10n.NativeHome.Dashboards.Energy.Words.FixedCosts.Dialog.periodHelper,
            "integral.energy.create_item": L10n.NativeHome.Dashboards.Energy.Words.Integral.Energy.createItem,
            "integral.energy.create_items": L10n.NativeHome.Dashboards.Energy.Words.Integral.Energy.createItems,
            "integral.energy.use_item": L10n.NativeHome.Dashboards.Energy.Words.Integral.Energy.useItem,
            "integral.energy.sensor_name": L10n.NativeHome.Dashboards.Energy.Words.Integral.Energy.sensorName,
            "integral.gas.create_item": L10n.NativeHome.Dashboards.Energy.Words.Integral.Gas.createItem,
            "integral.gas.use_item": L10n.NativeHome.Dashboards.Energy.Words.Integral.Gas.useItem,
            "integral.gas.sensor_name": L10n.NativeHome.Dashboards.Energy.Words.Integral.Gas.sensorName,
            "integral.water.create_item": L10n.NativeHome.Dashboards.Energy.Words.Integral.Water.createItem,
            "integral.water.use_item": L10n.NativeHome.Dashboards.Energy.Words.Integral.Water.useItem,
            "integral.water.sensor_name": L10n.NativeHome.Dashboards.Energy.Words.Integral.Water.sensorName,
            "integral.counting_note": L10n.NativeHome.Dashboards.Energy.Words.Integral.countingNote,
            "integral.create_failed": L10n.NativeHome.Dashboards.Energy.Words.Integral.createFailed,
            "heat.title": L10n.NativeHome.Dashboards.Energy.Words.Heat.title,
            "heat.sub": L10n.NativeHome.Dashboards.Energy.Words.Heat.sub,
            "heat.learn_more": L10n.NativeHome.Dashboards.Energy.Words.Heat.learnMore,
            "heat.delete_heat_source": L10n.NativeHome.Dashboards.Energy.Words.Heat.deleteHeatSource,
            "heat.add_heat_source": L10n.NativeHome.Dashboards.Energy.Words.Heat.addHeatSource,
            "heat.dialog.header": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.header,
            "heat.dialog.paragraph": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.paragraph,
            "heat.dialog.entity_para": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.entityPara,
            "heat.dialog.display_name": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.displayName,
            "heat.dialog.cost_tracking": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.costTracking,
            "heat.dialog.cost_para": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.costPara,
            "heat.dialog.no_cost": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.noCost,
            "heat.dialog.cost_stat": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.costStat,
            "heat.dialog.cost_stat_input": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.costStatInput,
            "heat.dialog.cost_entity": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.costEntity,
            "heat.dialog.cost_entity_input": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.costEntityInput,
            "heat.dialog.cost_entity_helper": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.costEntityHelper,
            "heat.dialog.cost_number": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.costNumber,
            "heat.dialog.cost_number_input": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.costNumberInput,
            "heat.dialog.heat_usage": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.heatUsage,
            "heat.dialog.heat_power": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.heatPower,
            "heat.dialog.power_para": L10n.NativeHome.Dashboards.Energy.Words.Heat.Dialog.powerPara,
            "suggestions.sub": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.sub,
            "suggestions.slot": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.slot,
            "suggestions.add": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.add,
            "suggestions.dismiss": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.dismiss,
            "suggestions.dismiss_failed": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.dismissFailed,
            "suggestions.dismiss_all": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.dismissAll,
            "suggestions.dismiss_all_failed": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.dismissAllFailed,
            "suggestions.show_more": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.showMore,
            "suggestions.show_dismissed": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.showDismissed,
            "suggestions.hide_dismissed": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.hideDismissed,
            "suggestions.dismissed": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.dismissed,
            "suggestions.dismissed_title": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.dismissedTitle,
            "suggestions.dismissed_sub": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.dismissedSub,
            "suggestions.restore": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.restore,
            "suggestions.restore_failed": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.restoreFailed,
            "suggestions.load_failed": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.loadFailed,
            "suggestions.slots.grid_import": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.Slots.gridImport,
            "suggestions.slots.grid_export": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.Slots.gridExport,
            "suggestions.slots.solar": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.Slots.solar,
            "suggestions.slots.battery_charge": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.Slots.batteryCharge,
            "suggestions.slots.battery_discharge": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.Slots
                .batteryDischarge,
            "suggestions.slots.home": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.Slots.home,
            "suggestions.slots.device": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.Slots.device,
            "suggestions.slots.gas": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.Slots.gas,
            "suggestions.slots.device_gas": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.Slots.deviceGas,
            "suggestions.slots.water": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.Slots.water,
            "suggestions.slots.device_water": L10n.NativeHome.Dashboards.Energy.Words.Suggestions.Slots.deviceWater,
            "customise.toolbar_action": L10n.NativeHome.Dashboards.Energy.Words.Customise.toolbarAction,
            "customise.title": L10n.NativeHome.Dashboards.Energy.Words.Customise.title,
            "customise.saved": L10n.NativeHome.Dashboards.Energy.Words.Customise.saved,
            "customise.save_failed": L10n.NativeHome.Dashboards.Energy.Words.Customise.saveFailed,
            "customise.unavailable": L10n.NativeHome.Dashboards.Energy.Words.Customise.unavailable,
            "customise.groups.overview": L10n.NativeHome.Dashboards.Energy.Words.Customise.Groups.overview,
            "customise.groups.now": L10n.NativeHome.Dashboards.Energy.Words.Customise.Groups.now,
        ]) { _, app in app }
        strings.issues = [
            "entity_gas_price_unit_mismatch": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityGasPriceUnitMismatch.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityGasPriceUnitMismatch.description
            ),
            "entity_negative_state": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityNegativeState.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityNegativeState.description
            ),
            "entity_not_defined": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityNotDefined.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityNotDefined.description
            ),
            "entity_state_class_measurement_no_last_reset": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityStateClassMeasurementNoLastReset.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityStateClassMeasurementNoLastReset.description
            ),
            "entity_state_non_numeric": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityStateNonNumeric.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityStateNonNumeric.description
            ),
            "entity_unavailable": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnavailable.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnavailable.description
            ),
            "entity_unexpected_device_class": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedDeviceClass.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedDeviceClass.description
            ),
            "entity_unexpected_state_class": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedStateClass.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedStateClass.description
            ),
            "entity_unexpected_unit_energy": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedUnitEnergy.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedUnitEnergy.description
            ),
            "entity_unexpected_unit_energy_price": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedUnitEnergyPrice.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedUnitEnergyPrice.description
            ),
            "entity_unexpected_unit_gas": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedUnitGas.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedUnitGas.description
            ),
            "entity_unexpected_unit_gas_price": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedUnitGasPrice.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedUnitGasPrice.description
            ),
            "entity_unexpected_unit_volume_flow_rate": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedUnitVolumeFlowRate.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedUnitVolumeFlowRate.description
            ),
            "entity_unexpected_unit_water": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedUnitWater.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedUnitWater.description
            ),
            "entity_unexpected_unit_water_price": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedUnitWaterPrice.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.EntityUnexpectedUnitWaterPrice.description
            ),
            "recorder_untracked": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.RecorderUntracked.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.RecorderUntracked.description
            ),
            "statistics_not_defined": (
                title: L10n.NativeHome.Dashboards.Energy.Issues.StatisticsNotDefined.title,
                description: L10n.NativeHome.Dashboards.Energy.Issues.StatisticsNotDefined.description
            ),
        ]
        strings.downloadDiagnostics = L10n.NativeHome.Dashboards.Energy.downloadDiagnostics
        strings.retry = L10n.NativeHome.Dashboards.Energy.retry
        strings
            .suggestionsTitle = {
                $0 == 1 ? L10n.NativeHome.Dashboards.Energy.SuggestionsTitle.one($0) : L10n.NativeHome.Dashboards.Energy
                    .SuggestionsTitle.other($0)
            }
        return strings
    }
}
