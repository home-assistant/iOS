import HADashboardPanelsKit
import Shared

extension DashboardsEnergyStrings {
    /// The energy configuration's words in the user's language, from the app's translations.
    static var app: DashboardsEnergyStrings {
        var strings = DashboardsEnergyStrings()
        strings.learnMore = FrontendStrings.uiPanelConfigCommonLearnMore
        strings.unsavedConfirmTitle = FrontendStrings.uiPanelConfigAutomationEditorUnsavedConfirmTitle
        strings.unsavedConfirmText = FrontendStrings.uiPanelConfigAutomationEditorUnsavedConfirmText
        strings.leave = FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeZoneLeave
        strings.setupNext = FrontendStrings.uiPanelEnergySetupNext
        strings.setupBack = FrontendStrings.uiPanelEnergySetupBack
        strings.setupDone = FrontendStrings.uiPanelEnergySetupDone
        strings
            .setupStep = { FrontendStrings.format(FrontendStrings.uiPanelEnergySetupStep, ["step": $0, "steps": $1]) }
        strings.setupNothingSelectedTitle = FrontendStrings.uiPanelEnergySetupNoStatisticsSelectedTitle
        strings.setupNothingSelectedDescription = FrontendStrings.uiPanelEnergySetupNoStatisticsSelectedDescription
        strings.units = [
            "energy": L10n.NativeHome.Dashboards.Energy.Units.energy,
            "power": L10n.NativeHome.Dashboards.Energy.Units.power,
            "volume": L10n.NativeHome.Dashboards.Energy.Units.volume,
            "volume_flow_rate": L10n.NativeHome.Dashboards.Energy.Units.volumeFlowRate,
        ]
        strings.words.merge([
            "caption": FrontendStrings.uiPanelConfigEnergyCaption,
            "description": FrontendStrings.uiPanelConfigEnergyDescription,
            "new_device_info": FrontendStrings.uiPanelConfigEnergyNewDeviceInfo,
            "tabs.electricity": FrontendStrings.uiPanelConfigEnergyTabsElectricity,
            "tabs.gas": FrontendStrings.uiPanelConfigEnergyTabsGas,
            "tabs.water": FrontendStrings.uiPanelConfigEnergyTabsWater,
            "tabs.heat": FrontendStrings.uiPanelConfigEnergyTabsHeat,
            "delete_source": FrontendStrings.uiPanelConfigEnergyDeleteSource,
            "save_config_failed": FrontendStrings.uiPanelConfigEnergySaveConfigFailed,
            "unsaved_confirm_title": FrontendStrings.uiPanelConfigAutomationEditorUnsavedConfirmTitle,
            "unsaved_confirm_text": FrontendStrings.uiPanelConfigAutomationEditorUnsavedConfirmText,
            "delete_integration": FrontendStrings.uiPanelConfigEnergyDeleteIntegration,
            "grid.title": FrontendStrings.uiPanelConfigEnergyGridTitle,
            "grid.sub": FrontendStrings.uiPanelConfigEnergyGridSub,
            "grid.learn_more": FrontendStrings.uiPanelConfigEnergyGridLearnMore,
            "grid.grid_connections": FrontendStrings.uiPanelConfigEnergyGridGridConnections,
            "grid.add_connection": FrontendStrings.uiPanelConfigEnergyGridAddConnection,
            "grid.delete_connection": FrontendStrings.uiPanelConfigEnergyGridDeleteConnection,
            "grid.grid_carbon_footprint": FrontendStrings.uiPanelConfigEnergyGridGridCarbonFootprint,
            "grid.remove_co2_signal": FrontendStrings.uiPanelConfigEnergyGridRemoveCo2Signal,
            "grid.add_co2_signal": FrontendStrings.uiPanelConfigEnergyGridAddCo2Signal,
            "grid.dialog.header": FrontendStrings.uiPanelConfigEnergyGridDialogHeader,
            "grid.dialog.energy": FrontendStrings.uiPanelConfigEnergyGridDialogEnergy,
            "grid.dialog.energy_from_grid": FrontendStrings.uiPanelConfigEnergyGridDialogEnergyFromGrid,
            "grid.dialog.energy_from_helper": FrontendStrings.uiPanelConfigEnergyGridDialogEnergyFromHelper,
            "grid.dialog.energy_to_grid": FrontendStrings.uiPanelConfigEnergyGridDialogEnergyToGrid,
            "grid.dialog.energy_to_helper": FrontendStrings.uiPanelConfigEnergyGridDialogEnergyToHelper,
            "grid.dialog.display_name": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogDisplayName,
            "grid.dialog.import_cost": FrontendStrings.uiPanelConfigEnergyGridDialogImportCost,
            "grid.dialog.import_cost_para": FrontendStrings.uiPanelConfigEnergyGridDialogImportCostPara,
            "grid.dialog.no_cost_tracking": FrontendStrings.uiPanelConfigEnergyGridDialogNoCostTracking,
            "grid.dialog.cost_stat": FrontendStrings.uiPanelConfigEnergyGridDialogCostStat,
            "grid.dialog.cost_stat_label": FrontendStrings.uiPanelConfigEnergyGridDialogCostStatLabel,
            "grid.dialog.cost_entity": FrontendStrings.uiPanelConfigEnergyGridDialogCostEntity,
            "grid.dialog.cost_entity_label": FrontendStrings.uiPanelConfigEnergyGridDialogCostEntityLabel,
            "grid.dialog.cost_number": FrontendStrings.uiPanelConfigEnergyGridDialogCostNumber,
            "grid.dialog.cost_number_label": FrontendStrings.uiPanelConfigEnergyGridDialogCostNumberLabel,
            "grid.dialog.export_compensation": FrontendStrings.uiPanelConfigEnergyGridDialogExportCompensation,
            "grid.dialog.export_compensation_para":
                FrontendStrings.uiPanelConfigEnergyGridDialogExportCompensationPara,
            "grid.dialog.no_compensation_tracking":
                FrontendStrings.uiPanelConfigEnergyGridDialogNoCompensationTracking,
            "grid.dialog.compensation_stat": FrontendStrings.uiPanelConfigEnergyGridDialogCompensationStat,
            "grid.dialog.compensation_stat_label":
                FrontendStrings.uiPanelConfigEnergyGridDialogCompensationStatLabel,
            "grid.dialog.compensation_entity": FrontendStrings.uiPanelConfigEnergyGridDialogCompensationEntity,
            "grid.dialog.compensation_entity_label":
                FrontendStrings.uiPanelConfigEnergyGridDialogCompensationEntityLabel,
            "grid.dialog.compensation_number": FrontendStrings.uiPanelConfigEnergyGridDialogCompensationNumber,
            "grid.dialog.compensation_number_label":
                FrontendStrings.uiPanelConfigEnergyGridDialogCompensationNumberLabel,
            "grid.dialog.power": FrontendStrings.uiPanelConfigEnergyGridDialogPower,
            "grid.dialog.sensor_type": FrontendStrings.uiPanelConfigEnergyBatteryDialogSensorType,
            "grid.dialog.sensor_type_para": FrontendStrings.uiPanelConfigEnergyBatteryDialogSensorTypePara,
            "grid.dialog.type_none": FrontendStrings.uiPanelConfigEnergyBatteryDialogTypeNone,
            "grid.dialog.type_standard": FrontendStrings.uiPanelConfigEnergyBatteryDialogTypeStandard,
            "grid.dialog.type_inverted": FrontendStrings.uiPanelConfigEnergyBatteryDialogTypeInverted,
            "grid.dialog.type_inverted_description":
                FrontendStrings.uiPanelConfigEnergyGridDialogTypeInvertedDescription,
            "grid.dialog.type_two_sensors": FrontendStrings.uiPanelConfigEnergyBatteryDialogTypeTwoSensors,
            "grid.dialog.power_stat": FrontendStrings.uiPanelConfigEnergyGridDialogPowerStat,
            "grid.dialog.power_helper": FrontendStrings.uiPanelConfigEnergyGridDialogPowerHelper,
            "grid.dialog.power_from": FrontendStrings.uiPanelConfigEnergyGridDialogPowerFrom,
            "grid.dialog.power_to": FrontendStrings.uiPanelConfigEnergyGridDialogPowerTo,
            "grid.dialog.helper_sensor_note": FrontendStrings.uiPanelConfigEnergyBatteryDialogHelperSensorNote,
            "grid.dialog.helper_sensor_in_use": FrontendStrings.uiPanelConfigEnergyBatteryDialogHelperSensorInUse,
            "grid.dialog.energy_sensors_needed":
                FrontendStrings.uiPanelConfigEnergyGridDialogEnergySensorsNeeded,
            "grid.dialog.imported_energy_name": FrontendStrings.uiPanelConfigEnergyGridDialogImportedEnergyName,
            "grid.dialog.exported_energy_name": FrontendStrings.uiPanelConfigEnergyGridDialogExportedEnergyName,
            "grid.dialog.imported_power_name": FrontendStrings.uiPanelConfigEnergyGridDialogImportedPowerName,
            "grid.dialog.exported_power_name": FrontendStrings.uiPanelConfigEnergyGridDialogExportedPowerName,
            "grid.flow_dialog.from.no_cost": FrontendStrings.uiPanelConfigEnergyGridDialogNoCostTracking,
            "grid.flow_dialog.from.cost_stat": FrontendStrings.uiPanelConfigEnergyGridDialogCostStat,
            "grid.flow_dialog.from.cost_stat_input":
                FrontendStrings.uiPanelConfigEnergyGridDialogCostStatLabel,
            "grid.flow_dialog.from.cost_entity":
                FrontendStrings.uiPanelConfigEnergyGridDialogCostEntity,
            "grid.flow_dialog.from.cost_entity_input":
                FrontendStrings.uiPanelConfigEnergyGridDialogCostEntityLabel,
            "grid.flow_dialog.from.cost_number":
                FrontendStrings.uiPanelConfigEnergyGridDialogCostNumber,
            "grid.flow_dialog.from.cost_number_input":
                FrontendStrings.uiPanelConfigEnergyGridDialogCostNumberLabel,
            "solar.title": FrontendStrings.uiPanelConfigEnergySolarTitle,
            "solar.sub": FrontendStrings.uiPanelConfigEnergySolarSub,
            "solar.learn_more": FrontendStrings.uiPanelConfigEnergySolarLearnMore,
            "solar.solar_production": FrontendStrings.uiPanelConfigEnergySolarSolarProduction,
            "solar.delete_solar_production": FrontendStrings.uiPanelConfigEnergySolarDeleteSolarProduction,
            "solar.add_solar_production": FrontendStrings.uiPanelConfigEnergySolarAddSolarProduction,
            "solar.stat_production": FrontendStrings.uiPanelConfigEnergySolarStatProduction,
            "solar.stat_return_to_grid": FrontendStrings.uiPanelConfigEnergySolarStatReturnToGrid,
            "solar.stat_predicted_production": FrontendStrings.uiPanelConfigEnergySolarStatPredictedProduction,
            "solar.dialog.header": FrontendStrings.uiPanelConfigEnergySolarDialogHeader,
            "solar.dialog.entity_para": FrontendStrings.uiPanelConfigEnergySolarDialogEntityPara,
            "solar.dialog.display_name": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogDisplayName,
            "solar.dialog.solar_production_energy":
                FrontendStrings.uiPanelConfigEnergySolarDialogSolarProductionEnergy,
            "solar.dialog.solar_production_power":
                FrontendStrings.uiPanelConfigEnergySolarDialogSolarProductionPower,
            "solar.dialog.solar_production_forecast":
                FrontendStrings.uiPanelConfigEnergySolarDialogSolarProductionForecast,
            "solar.dialog.solar_production_forecast_description":
                FrontendStrings.uiPanelConfigEnergySolarDialogSolarProductionForecastDescription,
            "solar.dialog.add_forecast": FrontendStrings.uiPanelConfigEnergySolarDialogAddForecast,
            "solar.dialog.energy_sensor_needed":
                FrontendStrings.uiPanelConfigEnergySolarDialogEnergySensorNeeded,
            "home.title": FrontendStrings.uiPanelConfigEnergyHomeTitle,
            "home.sub": FrontendStrings.uiPanelConfigEnergyHomeSub,
            "home.add_home_meter": FrontendStrings.uiPanelConfigEnergyHomeAddHomeMeter,
            "home.remove_home_meter": FrontendStrings.uiPanelConfigEnergyHomeRemoveHomeMeter,
            "home.dialog.header": FrontendStrings.uiPanelConfigEnergyHomeDialogHeader,
            "home.dialog.entity_para": FrontendStrings.uiPanelConfigEnergyHomeDialogEntityPara,
            "home.dialog.display_name": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogDisplayName,
            "home.dialog.home_energy": FrontendStrings.uiPanelConfigEnergyHomeDialogHomeEnergy,
            "home.dialog.home_power": FrontendStrings.uiPanelConfigEnergyHomeDialogHomePower,
            "home.dialog.energy_sensor_needed": FrontendStrings.uiPanelConfigEnergyHomeDialogEnergySensorNeeded,
            "battery.title": FrontendStrings.uiPanelConfigEnergyBatteryTitle,
            "battery.sub": FrontendStrings.uiPanelConfigEnergyBatterySub,
            "battery.learn_more": FrontendStrings.uiPanelConfigEnergyBatteryLearnMore,
            "battery.battery_systems": FrontendStrings.uiPanelConfigEnergyBatteryBatterySystems,
            "battery.delete_battery_system": FrontendStrings.uiPanelConfigEnergyBatteryDeleteBatterySystem,
            "battery.add_battery_system": FrontendStrings.uiPanelConfigEnergyBatteryAddBatterySystem,
            "battery.summary.directions": FrontendStrings.uiPanelConfigEnergyBatterySummaryDirections,
            "battery.summary.charges_from_grid":
                FrontendStrings.uiPanelConfigEnergyBatterySummaryChargesFromGrid,
            "battery.summary.charges_from_solar":
                FrontendStrings.uiPanelConfigEnergyBatterySummaryChargesFromSolar,
            "battery.summary.charges_from_grid_and_solar":
                FrontendStrings.uiPanelConfigEnergyBatterySummaryChargesFromGridAndSolar,
            "battery.summary.discharges_to_home":
                FrontendStrings.uiPanelConfigEnergyBatterySummaryDischargesToHome,
            "battery.summary.discharges_to_grid":
                FrontendStrings.uiPanelConfigEnergyBatterySummaryDischargesToGrid,
            "battery.summary.discharges_to_home_and_grid":
                FrontendStrings.uiPanelConfigEnergyBatterySummaryDischargesToHomeAndGrid,
            "battery.dialog.header": FrontendStrings.uiPanelConfigEnergyBatteryDialogHeader,
            "battery.dialog.energy_helper_into":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogEnergyHelperInto,
            "battery.dialog.energy_helper_out": FrontendStrings.uiPanelConfigEnergyBatteryDialogEnergyHelperOut,
            "battery.dialog.energy_into_battery":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogEnergyIntoBattery,
            "battery.dialog.energy_out_of_battery":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogEnergyOutOfBattery,
            "battery.dialog.display_name": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogDisplayName,
            "battery.dialog.state_of_charge": FrontendStrings.uiPanelConfigEnergyBatteryDialogStateOfCharge,
            "battery.dialog.state_of_charge_helper":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogStateOfChargeHelper,
            "battery.dialog.capacity": FrontendStrings.uiPanelConfigEnergyBatteryDialogCapacity,
            "battery.dialog.capacity_manual": FrontendStrings.uiPanelConfigEnergyBatteryDialogCapacityManual,
            "battery.dialog.capacity_use_sensor":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogCapacityUseSensor,
            "battery.dialog.capacity_sensor": FrontendStrings.uiPanelConfigEnergyBatteryDialogCapacitySensor,
            "battery.dialog.capacity_sensor_helper":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogCapacitySensorHelper,
            "battery.dialog.capacity_helper": FrontendStrings.uiPanelConfigEnergyBatteryDialogCapacityHelper,
            "battery.dialog.power": FrontendStrings.uiPanelConfigEnergyBatteryDialogPower,
            "battery.dialog.power_helper": FrontendStrings.uiPanelConfigEnergyBatteryDialogPowerHelper,
            "battery.dialog.sensor_type": FrontendStrings.uiPanelConfigEnergyBatteryDialogSensorType,
            "battery.dialog.sensor_type_para": FrontendStrings.uiPanelConfigEnergyBatteryDialogSensorTypePara,
            "battery.dialog.type_none": FrontendStrings.uiPanelConfigEnergyBatteryDialogTypeNone,
            "battery.dialog.type_standard": FrontendStrings.uiPanelConfigEnergyBatteryDialogTypeStandard,
            "battery.dialog.type_inverted": FrontendStrings.uiPanelConfigEnergyBatteryDialogTypeInverted,
            "battery.dialog.type_inverted_description":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogTypeInvertedDescription,
            "battery.dialog.type_two_sensors": FrontendStrings.uiPanelConfigEnergyBatteryDialogTypeTwoSensors,
            "battery.dialog.power_from": FrontendStrings.uiPanelConfigEnergyBatteryDialogPowerFrom,
            "battery.dialog.power_to": FrontendStrings.uiPanelConfigEnergyBatteryDialogPowerTo,
            "battery.dialog.helper_sensor_note":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogHelperSensorNote,
            "battery.dialog.helper_sensor_in_use":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogHelperSensorInUse,
            "battery.dialog.energy_sensors_needed":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogEnergySensorsNeeded,
            "battery.dialog.discharged_energy_name":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDischargedEnergyName,
            "battery.dialog.charged_energy_name":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogChargedEnergyName,
            "battery.dialog.discharged_power_name":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDischargedPowerName,
            "battery.dialog.charged_power_name":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogChargedPowerName,
            "battery.dialog.measurement_intro": FrontendStrings.uiPanelConfigEnergyBatteryDialogMeasurementIntro,
            "battery.dialog.measurement": FrontendStrings.uiPanelConfigEnergyBatteryDialogMeasurement,
            "battery.dialog.measurement_total": FrontendStrings.uiPanelConfigEnergyBatteryDialogMeasurementTotal,
            "battery.dialog.measurement_total_description":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogMeasurementTotalDescription,
            "battery.dialog.measurement_directions":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogMeasurementDirections,
            "battery.dialog.measurement_directions_description":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogMeasurementDirectionsDescription,
            "battery.dialog.measurement_directions_helper":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogMeasurementDirectionsHelper,
            "battery.dialog.direction_hint": FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionHint,
            "battery.dialog.direction_energy_needed":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionEnergyNeeded,
            "battery.dialog.energy_sensors_needed_directions":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogEnergySensorsNeededDirections,
            "battery.dialog.directions.from_grid.title":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsFromGridTitle,
            "battery.dialog.directions.from_grid.energy":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsFromGridEnergy,
            "battery.dialog.directions.from_grid.power":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsFromGridPower,
            "battery.dialog.directions.from_grid.helper":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsFromGridHelper,
            "battery.dialog.directions.from_grid.missing_source":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsFromGridMissingSource,
            "battery.dialog.directions.from_grid.energy_name":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsFromGridEnergyName,
            "battery.dialog.directions.from_solar.title":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsFromSolarTitle,
            "battery.dialog.directions.from_solar.energy":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsFromSolarEnergy,
            "battery.dialog.directions.from_solar.power":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsFromSolarPower,
            "battery.dialog.directions.from_solar.helper":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsFromSolarHelper,
            "battery.dialog.directions.from_solar.missing_source":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsFromSolarMissingSource,
            "battery.dialog.directions.from_solar.energy_name":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsFromSolarEnergyName,
            "battery.dialog.directions.to_home.title":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsToHomeTitle,
            "battery.dialog.directions.to_home.energy":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsToHomeEnergy,
            "battery.dialog.directions.to_home.power":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsToHomePower,
            "battery.dialog.directions.to_home.helper":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsToHomeHelper,
            "battery.dialog.directions.to_home.energy_name":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsToHomeEnergyName,
            "battery.dialog.directions.to_grid.title":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsToGridTitle,
            "battery.dialog.directions.to_grid.energy":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsToGridEnergy,
            "battery.dialog.directions.to_grid.power":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsToGridPower,
            "battery.dialog.directions.to_grid.helper":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsToGridHelper,
            "battery.dialog.directions.to_grid.missing_source":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsToGridMissingSource,
            "battery.dialog.directions.to_grid.energy_name":
                FrontendStrings.uiPanelConfigEnergyBatteryDialogDirectionsToGridEnergyName,
            "gas.title": FrontendStrings.uiPanelConfigEnergyGasDialogGasUsage,
            "gas.sub": FrontendStrings.uiPanelConfigEnergyGasSub,
            "gas.learn_more": FrontendStrings.uiPanelConfigEnergyGasLearnMore,
            "gas.gas_consumption": FrontendStrings.uiPanelConfigEnergyGasDialogGasUsage,
            "gas.delete_gas_source": FrontendStrings.uiPanelConfigEnergyGasDeleteGasSource,
            "gas.add_gas_source": FrontendStrings.uiPanelConfigEnergyGasAddGasSource,
            "gas.dialog.header": FrontendStrings.uiPanelConfigEnergyGasDialogHeader,
            "gas.dialog.paragraph": FrontendStrings.uiPanelConfigEnergyGasDialogParagraph,
            "gas.dialog.entity_para": FrontendStrings.uiPanelConfigEnergyGasDialogEntityPara,
            "gas.dialog.note_para": FrontendStrings.uiPanelConfigEnergyGasDialogNotePara,
            "gas.dialog.display_name": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasDialogDisplayName,
            "gas.dialog.cost_tracking": FrontendStrings.uiPanelConfigEnergyGridDialogImportCost,
            "gas.dialog.cost_para": FrontendStrings.uiPanelConfigEnergyGasDialogCostPara,
            "gas.dialog.no_cost": FrontendStrings.uiPanelConfigEnergyGridDialogNoCostTracking,
            "gas.dialog.cost_stat": FrontendStrings.uiPanelConfigEnergyGridDialogCostStat,
            "gas.dialog.cost_stat_input": FrontendStrings.uiPanelConfigEnergyGridDialogCostStatLabel,
            "gas.dialog.cost_entity": FrontendStrings.uiPanelConfigEnergyGridDialogCostEntity,
            "gas.dialog.cost_entity_input": FrontendStrings.uiPanelConfigEnergyGridDialogCostEntityLabel,
            "gas.dialog.cost_entity_helper": FrontendStrings.uiPanelConfigEnergyGasDialogCostEntityHelper,
            "gas.dialog.cost_entity_helper_energy":
                FrontendStrings.uiPanelConfigEnergyGasDialogCostEntityHelperEnergy,
            "gas.dialog.cost_entity_helper_volume":
                FrontendStrings.uiPanelConfigEnergyGasDialogCostEntityHelperVolume,
            "gas.dialog.cost_number": FrontendStrings.uiPanelConfigEnergyGridDialogCostNumber,
            "gas.dialog.cost_number_input": FrontendStrings.uiPanelConfigEnergyGridDialogCostNumber,
            "gas.dialog.gas_usage": FrontendStrings.uiPanelConfigEnergyGasDialogGasUsage,
            "gas.dialog.gas_flow_rate": FrontendStrings.uiPanelConfigEnergyGasDialogGasFlowRate,
            "gas.dialog.flow_rate_para": FrontendStrings.uiPanelConfigEnergyGasDialogFlowRatePara,
            "gas.dialog.flow_rate_no_volume": FrontendStrings.uiPanelConfigEnergyGasDialogFlowRateNoVolume,
            "gas.dialog.flow_rate_energy_sources":
                FrontendStrings.uiPanelConfigEnergyGasDialogFlowRateEnergySources,
            "gas.dialog.gas_sensor_needed": FrontendStrings.uiPanelConfigEnergyGasDialogGasSensorNeeded,
            "water.title": FrontendStrings.uiPanelConfigEnergyWaterDialogWaterUsage,
            "water.sub": FrontendStrings.uiPanelConfigEnergyWaterSub,
            "water.learn_more": FrontendStrings.uiPanelConfigEnergyWaterLearnMore,
            "water.water_consumption": FrontendStrings.uiPanelConfigEnergyWaterDialogWaterUsage,
            "water.delete_water_source": FrontendStrings.uiPanelConfigEnergyWaterDeleteWaterSource,
            "water.add_water_source": FrontendStrings.uiPanelConfigEnergyWaterAddWaterSource,
            "water.dialog.header": FrontendStrings.uiPanelConfigEnergyWaterDialogHeader,
            "water.dialog.paragraph": FrontendStrings.uiPanelConfigEnergyWaterDialogParagraph,
            "water.dialog.entity_para": FrontendStrings.uiPanelConfigEnergyWaterDialogEntityPara,
            "water.dialog.cost_tracking": FrontendStrings.uiPanelConfigEnergyGridDialogImportCost,
            "water.dialog.cost_para": FrontendStrings.uiPanelConfigEnergyWaterDialogCostPara,
            "water.dialog.display_name": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterDialogDisplayName,
            "water.dialog.no_cost": FrontendStrings.uiPanelConfigEnergyGridDialogNoCostTracking,
            "water.dialog.cost_stat": FrontendStrings.uiPanelConfigEnergyGridDialogCostStat,
            "water.dialog.cost_stat_input": FrontendStrings.uiPanelConfigEnergyGridDialogCostStatLabel,
            "water.dialog.cost_entity": FrontendStrings.uiPanelConfigEnergyGridDialogCostEntity,
            "water.dialog.cost_entity_input": FrontendStrings.uiPanelConfigEnergyGridDialogCostEntityLabel,
            "water.dialog.cost_entity_helper": FrontendStrings.uiPanelConfigEnergyWaterDialogCostEntityHelper,
            "water.dialog.cost_number": FrontendStrings.uiPanelConfigEnergyGridDialogCostNumber,
            "water.dialog.cost_number_input": FrontendStrings.uiPanelConfigEnergyGridDialogCostNumber,
            "water.dialog.water_usage": FrontendStrings.uiPanelConfigEnergyWaterDialogWaterUsage,
            "water.dialog.water_flow_rate": FrontendStrings.uiPanelConfigEnergyWaterDialogWaterFlowRate,
            "water.dialog.flow_rate_para": FrontendStrings.uiPanelConfigEnergyWaterDialogFlowRatePara,
            "water.dialog.flow_rate_no_volume": FrontendStrings.uiPanelConfigEnergyWaterDialogFlowRateNoVolume,
            "water.dialog.water_sensor_needed": FrontendStrings.uiPanelConfigEnergyWaterDialogWaterSensorNeeded,
            "device_consumption.title": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionTitle,
            "device_consumption.sub": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionSub,
            "device_consumption.learn_more": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionLearnMore,
            "device_consumption.add_stat": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionAddStat,
            "device_consumption.selected_stat": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionSelectedStat,
            "device_consumption.devices": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDevices,
            "device_consumption.add_device": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionAddDevice,
            "device_consumption.dialog.header": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogHeader,
            "device_consumption.dialog.display_name":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogDisplayName,
            "device_consumption.dialog.device_consumption_energy":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogDeviceConsumptionEnergy,
            "device_consumption.dialog.device_consumption_power":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogDeviceConsumptionPower,
            "device_consumption.dialog.selected_stat_intro":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogSelectedStatIntro,
            "device_consumption.dialog.included_in_device":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogIncludedInDevice,
            "device_consumption.dialog.included_in_device_helper":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogIncludedInDeviceHelper,
            "device_consumption.dialog.no_upstream_devices":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogNoUpstreamDevices,
            "device_consumption.dialog.energy_sensor_needed":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogEnergySensorNeeded,
            "device_consumption_water.title": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterTitle,
            "device_consumption_water.sub": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterSub,
            "device_consumption_water.learn_more":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterLearnMore,
            "device_consumption_water.devices": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterDevices,
            "device_consumption_water.add_device":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterAddDevice,
            "device_consumption_water.dialog.header":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterDialogHeader,
            "device_consumption_water.dialog.display_name":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterDialogDisplayName,
            "device_consumption_water.dialog.device_consumption_water":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterDialogDeviceConsumptionWater,
            "device_consumption_water.dialog.device_consumption_water_flow_rate":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterDialogDeviceConsumptionWaterFlowRate,
            "device_consumption_water.dialog.selected_stat_intro":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterDialogSelectedStatIntro,
            "device_consumption_water.dialog.included_in_device":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterDialogIncludedInDevice,
            "device_consumption_water.dialog.included_in_device_helper":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterDialogIncludedInDeviceHelper,
            "device_consumption_water.dialog.no_upstream_devices":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterDialogNoUpstreamDevices,
            "device_consumption_water.dialog.water_sensor_needed":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterDialogWaterSensorNeeded,
            "device_consumption_water.dialog.flow_rate_no_volume":
                FrontendStrings.uiPanelConfigEnergyWaterDialogFlowRateNoVolume,
            "device_consumption_gas.title": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasTitle,
            "device_consumption_gas.sub": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasSub,
            "device_consumption_gas.learn_more": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasLearnMore,
            "device_consumption_gas.devices": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasDevices,
            "device_consumption_gas.add_device": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasAddDevice,
            "device_consumption_gas.dialog.header":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasDialogHeader,
            "device_consumption_gas.dialog.display_name":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasDialogDisplayName,
            "device_consumption_gas.dialog.device_consumption_gas":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasDialogDeviceConsumptionGas,
            "device_consumption_gas.dialog.device_consumption_gas_flow_rate":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasDialogDeviceConsumptionGasFlowRate,
            "device_consumption_gas.dialog.selected_stat_intro":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasDialogSelectedStatIntro,
            "device_consumption_gas.dialog.included_in_device":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasDialogIncludedInDevice,
            "device_consumption_gas.dialog.included_in_device_helper":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasDialogIncludedInDeviceHelper,
            "device_consumption_gas.dialog.no_upstream_devices":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasDialogNoUpstreamDevices,
            "device_consumption_gas.dialog.gas_sensor_needed":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasDialogGasSensorNeeded,
            "device_consumption_gas.dialog.flow_rate_no_volume":
                FrontendStrings.uiPanelConfigEnergyGasDialogFlowRateNoVolume,
            "device_consumption_gas.dialog.flow_rate_energy_sources":
                FrontendStrings.uiPanelConfigEnergyGasDialogFlowRateEnergySources,
            "device_consumption_heat.title": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionHeatTitle,
            "device_consumption_heat.sub": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionHeatSub,
            "device_consumption_heat.learn_more":
                FrontendStrings.uiPanelConfigEnergyBatteryLearnMore,
            "device_consumption_heat.add_device":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionAddDevice,
            "device_consumption_heat.dialog.header":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionHeatDialogHeader,
            "device_consumption_heat.dialog.display_name":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogDisplayName,
            "device_consumption_heat.dialog.device_consumption_energy":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionHeatDialogDeviceConsumptionEnergy,
            "device_consumption_heat.dialog.device_consumption_power":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionHeatDialogDeviceConsumptionPower,
            "device_consumption_heat.dialog.selected_stat_intro":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionHeatDialogSelectedStatIntro,
            "device_consumption_heat.dialog.included_in_device":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogIncludedInDevice,
            "device_consumption_heat.dialog.included_in_device_helper":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionHeatDialogIncludedInDeviceHelper,
            "device_consumption_heat.dialog.no_upstream_devices":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogNoUpstreamDevices,
            "device_consumption_heat.dialog.energy_sensor_needed":
                FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogEnergySensorNeeded,
            "fixed_costs.title": FrontendStrings.uiPanelConfigEnergyFixedCostsTitle,
            "fixed_costs.sub": FrontendStrings.uiPanelConfigEnergyFixedCostsSub,
            "fixed_costs.add_fixed_cost": FrontendStrings.uiPanelConfigEnergyFixedCostsAddFixedCost,
            "fixed_costs.delete_fixed_cost": FrontendStrings.uiPanelConfigEnergyFixedCostsDeleteFixedCost,
            "fixed_costs.delete_confirm_title": FrontendStrings.uiPanelConfigEnergyFixedCostsDeleteConfirmTitle,
            "fixed_costs.delete_confirm_text": FrontendStrings.uiPanelConfigEnergyFixedCostsDeleteConfirmText,
            "fixed_costs.amount_per_period.day": FrontendStrings.uiPanelConfigEnergyFixedCostsAmountPerPeriodDay,
            "fixed_costs.amount_per_period.month":
                FrontendStrings.uiPanelConfigEnergyFixedCostsAmountPerPeriodMonth,
            "fixed_costs.amount_per_period.year":
                FrontendStrings.uiPanelConfigEnergyFixedCostsAmountPerPeriodYear,
            "fixed_costs.dialog.header": FrontendStrings.uiPanelConfigEnergyFixedCostsDialogHeader,
            "fixed_costs.dialog.name": FrontendStrings.uiPanelConfigAutomationPickerHeadersName,
            "fixed_costs.dialog.amount_type": FrontendStrings.uiPanelConfigEnergyFixedCostsDialogAmountType,
            "fixed_costs.dialog.amount_number": FrontendStrings.uiPanelConfigEnergyFixedCostsDialogAmountNumber,
            "fixed_costs.dialog.amount_entity": FrontendStrings.uiPanelConfigEnergyFixedCostsDialogAmountEntity,
            "fixed_costs.dialog.amount_number_label":
                FrontendStrings.uiPanelConfigEnergyFixedCostsDialogAmountNumberLabel,
            "fixed_costs.dialog.amount_number_helper":
                FrontendStrings.uiPanelConfigEnergyFixedCostsDialogAmountNumberHelper,
            "fixed_costs.dialog.amount_entity_label":
                FrontendStrings.uiPanelConfigEnergyFixedCostsDialogAmountEntityLabel,
            "fixed_costs.dialog.amount_entity_helper":
                FrontendStrings.uiPanelConfigEnergyFixedCostsDialogAmountEntityHelper,
            "fixed_costs.dialog.period": FrontendStrings.uiPanelConfigEnergyFixedCostsDialogPeriod,
            "fixed_costs.dialog.period_day": FrontendStrings.uiPanelConfigEnergyFixedCostsDialogPeriodDay,
            "fixed_costs.dialog.period_month": FrontendStrings.uiPanelConfigEnergyFixedCostsDialogPeriodMonth,
            "fixed_costs.dialog.period_year": FrontendStrings.uiPanelConfigEnergyFixedCostsDialogPeriodYear,
            "fixed_costs.dialog.period_helper": FrontendStrings.uiPanelConfigEnergyFixedCostsDialogPeriodHelper,
            "integral.energy.create_item": FrontendStrings.uiPanelConfigEnergyIntegralEnergyCreateItem,
            "integral.energy.create_items": FrontendStrings.uiPanelConfigEnergyIntegralEnergyCreateItems,
            "integral.energy.use_item": FrontendStrings.uiPanelConfigEnergyIntegralEnergyUseItem,
            "integral.energy.sensor_name": FrontendStrings.uiPanelConfigEnergyIntegralEnergySensorName,
            "integral.gas.create_item": FrontendStrings.uiPanelConfigEnergyIntegralGasCreateItem,
            "integral.gas.use_item": FrontendStrings.uiPanelConfigEnergyIntegralGasUseItem,
            "integral.gas.sensor_name": FrontendStrings.uiPanelConfigEnergyIntegralGasSensorName,
            "integral.water.create_item": FrontendStrings.uiPanelConfigEnergyIntegralWaterCreateItem,
            "integral.water.use_item": FrontendStrings.uiPanelConfigEnergyIntegralWaterUseItem,
            "integral.water.sensor_name": FrontendStrings.uiPanelConfigEnergyIntegralWaterSensorName,
            "integral.counting_note": FrontendStrings.uiPanelConfigEnergyIntegralCountingNote,
            "integral.create_failed": FrontendStrings.uiPanelConfigEnergyIntegralCreateFailed,
            "heat.title": FrontendStrings.uiPanelConfigEnergyHeatDialogHeatUsage,
            "heat.sub": FrontendStrings.uiPanelConfigEnergyHeatSub,
            "heat.learn_more": FrontendStrings.uiPanelConfigEnergyHeatLearnMore,
            "heat.delete_heat_source": FrontendStrings.uiPanelConfigEnergyHeatDeleteHeatSource,
            "heat.add_heat_source": FrontendStrings.uiPanelConfigEnergyHeatAddHeatSource,
            "heat.dialog.header": FrontendStrings.uiPanelConfigEnergyHeatDialogHeader,
            "heat.dialog.paragraph": FrontendStrings.uiPanelConfigEnergyHeatDialogParagraph,
            "heat.dialog.entity_para": FrontendStrings.uiPanelConfigEnergyHeatDialogEntityPara,
            "heat.dialog.display_name": FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogDisplayName,
            "heat.dialog.cost_tracking": FrontendStrings.uiPanelConfigEnergyGridDialogImportCost,
            "heat.dialog.cost_para": FrontendStrings.uiPanelConfigEnergyHeatDialogCostPara,
            "heat.dialog.no_cost": FrontendStrings.uiPanelConfigEnergyGridDialogNoCostTracking,
            "heat.dialog.cost_stat": FrontendStrings.uiPanelConfigEnergyGridDialogCostStat,
            "heat.dialog.cost_stat_input": FrontendStrings.uiPanelConfigEnergyGridDialogCostStatLabel,
            "heat.dialog.cost_entity": FrontendStrings.uiPanelConfigEnergyGridDialogCostEntity,
            "heat.dialog.cost_entity_input": FrontendStrings.uiPanelConfigEnergyGridDialogCostEntityLabel,
            "heat.dialog.cost_entity_helper": FrontendStrings.uiPanelConfigEnergyHeatDialogCostEntityHelper,
            "heat.dialog.cost_number": FrontendStrings.uiPanelConfigEnergyGridDialogCostNumber,
            "heat.dialog.cost_number_input": FrontendStrings.uiPanelConfigEnergyGridDialogCostNumber,
            "heat.dialog.heat_usage": FrontendStrings.uiPanelConfigEnergyHeatDialogHeatUsage,
            "heat.dialog.heat_power": FrontendStrings.uiPanelConfigEnergyHeatDialogHeatPower,
            "heat.dialog.power_para": FrontendStrings.uiPanelConfigEnergyHeatDialogPowerPara,
            "suggestions.sub": FrontendStrings.uiPanelConfigEnergySuggestionsSub,
            "suggestions.slot": FrontendStrings.uiPanelConfigEnergySuggestionsSlot,
            "suggestions.add": FrontendStrings.uiPanelConfigEnergySuggestionsAdd,
            "suggestions.dismiss": FrontendStrings.uiPanelConfigEnergySuggestionsDismiss,
            "suggestions.dismiss_failed": FrontendStrings.uiPanelConfigEnergySuggestionsDismissFailed,
            "suggestions.dismiss_all": FrontendStrings.uiPanelConfigEnergySuggestionsDismissAll,
            "suggestions.dismiss_all_failed": FrontendStrings.uiPanelConfigEnergySuggestionsDismissAllFailed,
            "suggestions.show_more": FrontendStrings.uiPanelConfigEnergySuggestionsShowMore,
            "suggestions.show_dismissed": FrontendStrings.uiPanelConfigEnergySuggestionsShowDismissed,
            "suggestions.hide_dismissed": FrontendStrings.uiPanelConfigEnergySuggestionsHideDismissed,
            "suggestions.dismissed": FrontendStrings.uiPanelConfigEnergySuggestionsDismissed,
            "suggestions.dismissed_title": FrontendStrings.uiPanelConfigEnergySuggestionsDismissedTitle,
            "suggestions.dismissed_sub": FrontendStrings.uiPanelConfigEnergySuggestionsDismissedSub,
            "suggestions.restore": FrontendStrings.uiPanelConfigEnergySuggestionsRestore,
            "suggestions.restore_failed": FrontendStrings.uiPanelConfigEnergySuggestionsRestoreFailed,
            "suggestions.load_failed": FrontendStrings.uiPanelConfigEnergySuggestionsLoadFailed,
            "suggestions.slots.grid_import": FrontendStrings.uiPanelConfigEnergySuggestionsSlotsGridImport,
            "suggestions.slots.grid_export": FrontendStrings.uiPanelConfigEnergySuggestionsSlotsGridExport,
            "suggestions.slots.solar": FrontendStrings.uiPanelConfigEnergySuggestionsSlotsSolar,
            "suggestions.slots.battery_charge": FrontendStrings.uiPanelConfigEnergySuggestionsSlotsBatteryCharge,
            "suggestions.slots.battery_discharge": FrontendStrings.uiPanelConfigEnergySuggestionsSlotsBatteryDischarge,
            "suggestions.slots.home": FrontendStrings.uiPanelConfigEnergyHomeTitle,
            "suggestions.slots.device": FrontendStrings.uiPanelConfigEnergySuggestionsSlotsDevice,
            "suggestions.slots.gas": FrontendStrings.uiPanelConfigEnergyGasTitle,
            "suggestions.slots.device_gas": FrontendStrings.uiPanelConfigEnergySuggestionsSlotsDevice,
            "suggestions.slots.water": FrontendStrings.uiPanelConfigEnergyWaterTitle,
            "suggestions.slots.device_water": FrontendStrings.uiPanelConfigEnergySuggestionsSlotsDevice,
            "customise.toolbar_action": FrontendStrings.uiPanelConfigEnergyCustomiseToolbarAction,
            "customise.title": FrontendStrings.uiPanelConfigEnergyCustomiseTitle,
            "customise.saved": FrontendStrings.uiPanelConfigEnergyCustomiseSaved,
            "customise.save_failed": FrontendStrings.uiPanelConfigEnergyCustomiseSaveFailed,
            "customise.unavailable": FrontendStrings.uiPanelConfigEnergyCustomiseUnavailable,
            "customise.groups.overview": FrontendStrings.uiPanelConfigEnergyCustomiseGroupsOverview,
            "customise.groups.now": FrontendStrings.uiPanelConfigEnergyCustomiseGroupsNow,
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
        strings.downloadDiagnostics = FrontendStrings.uiPanelConfigDevicesDownloadDiagnostics
        strings.retry = FrontendStrings.uiPanelConfigVoiceAssistantsSatelliteWizardCheckRetry
        strings
            .suggestionsTitle = {
                $0 == 1 ? L10n.NativeHome.Dashboards.Energy.SuggestionsTitle.one($0) : L10n.NativeHome.Dashboards.Energy
                    .SuggestionsTitle.other($0)
            }
        return strings
    }
}
