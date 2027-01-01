import Foundation

// Written from `ui.panel.config.energy` of the frontend's `src/translations/en.json` (origin/dev
// b87f81a63b), its references to other keys followed.
extension DashboardsEnergyStrings {
    /// The frontend's English words, by their key under `ui.panel.config.energy`.
    static let englishWords: [String: String] = [
        "caption": "Energy",
        "description": "Monitor your energy production and consumption",
        "new_device_info":
            "After setting up a new device, it can take up to 2 hours for new data to arrive in your energy "
            + "dashboard.",
        "tabs.electricity": "Electricity",
        "tabs.gas": "Gas",
        "tabs.water": "Water",
        "tabs.heat": "Heat",
        "delete_source": "Are you sure you want to remove this source?",
        "save_config_failed": "Failed to save config: {error}",
        "unsaved_confirm_title": "Leave editor?",
        "unsaved_confirm_text": "Unsaved changes will be lost.",
        "delete_integration":
            "Are you sure you want to remove this integration? It will remove the entities it provides",
        "suggestions.sub": "Choose where each meter belongs and add it, or dismiss it.",
        "suggestions.slot": "Add as",
        "suggestions.add": "Add",
        "suggestions.dismiss": "Dismiss",
        "suggestions.dismiss_failed": "Couldn't dismiss this meter",
        "suggestions.dismiss_all": "Dismiss all",
        "suggestions.dismiss_all_failed": "Couldn't dismiss these meters",
        "suggestions.show_more": "Show {count} more",
        "suggestions.show_dismissed": "Show dismissed meters ({count})",
        "suggestions.hide_dismissed": "Hide dismissed meters",
        "suggestions.dismissed": "Dismissed",
        "suggestions.dismissed_title": "Dismissed meters",
        "suggestions.dismissed_sub": "Restore a meter to have it suggested again, or add it right away.",
        "suggestions.restore": "Restore",
        "suggestions.restore_failed": "Couldn't restore this meter",
        "suggestions.load_failed": "Couldn't check for meters that aren't in your energy dashboard yet.",
        "suggestions.slots.grid_import": "Grid consumption",
        "suggestions.slots.grid_export": "Return to grid",
        "suggestions.slots.solar": "Solar production",
        "suggestions.slots.battery_charge": "Battery charging",
        "suggestions.slots.battery_discharge": "Battery discharging",
        "suggestions.slots.home": "Home consumption",
        "suggestions.slots.device": "Individual device",
        "suggestions.slots.gas": "Gas consumption",
        "suggestions.slots.device_gas": "Individual device",
        "suggestions.slots.water": "Water consumption",
        "suggestions.slots.device_water": "Individual device",
        "customise.toolbar_action": "Customize cards",
        "customise.title": "Customize energy",
        "customise.saved": "Energy dashboard updated",
        "customise.save_failed": "Failed to save energy customization",
        "customise.unavailable":
            "This card isn't shown because the energy source or device it needs isn't configured.",
        "customise.groups.overview": "Overview",
        "customise.groups.now": "Now",
        "grid.title": "Electricity grid",
        "grid.sub":
            "Configure the amount of energy that you consume from the grid and, if you produce energy, give back "
            + "to the grid. This allows Home Assistant to track your whole home energy usage.",
        "grid.learn_more": "More information on how to get started",
        "grid.grid_connections": "Grid connections",
        "grid.add_connection": "Add grid connection",
        "grid.delete_connection": "Delete grid connection",
        "grid.grid_carbon_footprint": "Grid carbon footprint",
        "grid.remove_co2_signal": "Remove Electricity Maps integration",
        "grid.add_co2_signal": "Add Electricity Maps integration",
        "grid.dialog.header": "Configure grid connection",
        "grid.dialog.energy": "Energy",
        "grid.dialog.energy_from_grid": "Energy imported from grid",
        "grid.dialog.energy_from_helper": "Pick a sensor which measures grid import in either of {unit}.",
        "grid.dialog.energy_to_grid": "Energy exported to grid",
        "grid.dialog.energy_to_helper": "Pick a sensor which measures grid export in either of {unit}.",
        "grid.dialog.display_name": "Display name",
        "grid.dialog.import_cost": "Cost tracking",
        "grid.dialog.import_cost_para":
            "Select how Home Assistant should keep track of the costs of the imported energy.",
        "grid.dialog.no_cost_tracking": "Do not track costs",
        "grid.dialog.cost_stat": "Use an entity tracking the total costs",
        "grid.dialog.cost_stat_label": "Entity with the total costs",
        "grid.dialog.cost_entity": "Use an entity with current price",
        "grid.dialog.cost_entity_label": "Entity with the current price",
        "grid.dialog.cost_number": "Use a static price",
        "grid.dialog.cost_number_label": "Price",
        "grid.dialog.export_compensation": "Export compensation",
        "grid.dialog.export_compensation_para": "Do you get money back when you export energy to the grid?",
        "grid.dialog.no_compensation_tracking": "Do not track compensation",
        "grid.dialog.compensation_stat": "Use an entity tracking the total compensation",
        "grid.dialog.compensation_stat_label": "Entity with the total compensation",
        "grid.dialog.compensation_entity": "Use an entity with current rate",
        "grid.dialog.compensation_entity_label": "Entity with the current rate",
        "grid.dialog.compensation_number": "Use a static rate",
        "grid.dialog.compensation_number_label": "Rate",
        "grid.dialog.power": "Power measurement",
        "grid.dialog.sensor_type": "Type of power measurement",
        "grid.dialog.sensor_type_para":
            "Power sensors show the rate of energy flow (in watts), while energy sensors show total usage (in "
            + "kWh). Adding a power sensor enables real-time monitoring.",
        "grid.dialog.type_none": "No power sensor",
        "grid.dialog.type_standard": "Standard",
        "grid.dialog.type_inverted": "Inverted",
        "grid.dialog.type_inverted_description":
            "Positive values indicate exporting to the grid, negative values indicate importing from the grid.",
        "grid.dialog.type_two_sensors": "Two sensors",
        "grid.dialog.power_stat": "Power sensor",
        "grid.dialog.power_helper": "Pick a sensor which measures grid power in either of {unit}.",
        "grid.dialog.power_from": "Power imported from grid",
        "grid.dialog.power_to": "Power exported to grid",
        "grid.dialog.helper_sensor_note": "Home Assistant will create a derived sensor entity for this option.",
        "grid.dialog.helper_sensor_in_use": "Currently using entity {entity}",
        "grid.dialog.energy_sensors_needed": "To track the energy you import and export, you need energy sensors.",
        "grid.dialog.imported_energy_name": "{name} imported energy",
        "grid.dialog.exported_energy_name": "{name} exported energy",
        "grid.dialog.imported_power_name": "{name} import power",
        "grid.dialog.exported_power_name": "{name} export power",
        "grid.flow_dialog.from.no_cost": "Do not track costs",
        "grid.flow_dialog.from.cost_stat": "Use an entity tracking the total costs",
        "grid.flow_dialog.from.cost_stat_input": "Entity with the total costs",
        "grid.flow_dialog.from.cost_entity": "Use an entity with current price",
        "grid.flow_dialog.from.cost_entity_input": "Entity with the current price",
        "grid.flow_dialog.from.cost_number": "Use a static price",
        "grid.flow_dialog.from.cost_number_input": "Price",
        "solar.title": "Solar panels",
        "solar.sub": "Let Home Assistant monitor your solar panels and give you insight on their performance.",
        "solar.learn_more": "More information on how to get started",
        "solar.solar_production": "Solar production",
        "solar.delete_solar_production": "Remove solar production",
        "solar.add_solar_production": "Add solar production",
        "solar.stat_production": "Your solar energy production",
        "solar.stat_return_to_grid": "Solar energy exported to the grid",
        "solar.stat_predicted_production": "Prediction of your solar energy production",
        "solar.dialog.header": "Configure solar panels",
        "solar.dialog.entity_para": "Pick a sensor which measures solar production in either of {unit}.",
        "solar.dialog.display_name": "Display name",
        "solar.dialog.solar_production_energy": "Solar production energy",
        "solar.dialog.solar_production_power": "Solar production power",
        "solar.dialog.solar_production_forecast": "Solar production forecast",
        "solar.dialog.solar_production_forecast_description":
            "Adding solar production forecast information will allow you to quickly see your expected production "
            + "for today.",
        "solar.dialog.add_forecast": "Add forecast",
        "solar.dialog.energy_sensor_needed": "To track your solar production, you need an energy sensor.",
        "home.title": "Home consumption",
        "home.sub": "If you have a meter that measures your whole house consumption, you can configure it here.",
        "home.add_home_meter": "Add home meter",
        "home.remove_home_meter": "Remove home meter",
        "home.dialog.header": "Configure home consumption",
        "home.dialog.entity_para": "Pick a sensor which measures home consumption in either of {unit}.",
        "home.dialog.display_name": "Display name",
        "home.dialog.home_energy": "Home energy",
        "home.dialog.home_power": "Home power",
        "home.dialog.energy_sensor_needed": "To track your home consumption, you need an energy sensor.",
        "battery.title": "Home battery storage",
        "battery.sub":
            "If you have a battery system, you can configure it to monitor how much energy was stored and used "
            + "from your battery.",
        "battery.learn_more": "More information on how to get started",
        "battery.battery_systems": "Battery systems",
        "battery.delete_battery_system": "Remove battery system",
        "battery.add_battery_system": "Add battery system",
        "battery.summary.directions": "{charge} · {discharge}",
        "battery.summary.charges_from_grid": "Charges from grid",
        "battery.summary.charges_from_solar": "Charges from solar",
        "battery.summary.charges_from_grid_and_solar": "Charges from grid and solar",
        "battery.summary.discharges_to_home": "Discharges to home",
        "battery.summary.discharges_to_grid": "Discharges to grid",
        "battery.summary.discharges_to_home_and_grid": "Discharges to home and grid",
        "battery.dialog.header": "Configure battery system",
        "battery.dialog.energy_helper_into":
            "Pick a sensor that measures the electricity flowing into the battery in either of {unit}.",
        "battery.dialog.energy_helper_out":
            "Pick a sensor that measures the electricity flowing out of the battery in either of {unit}.",
        "battery.dialog.energy_into_battery": "Energy charged into the battery",
        "battery.dialog.energy_out_of_battery": "Energy discharged from the battery",
        "battery.dialog.display_name": "Display name",
        "battery.dialog.state_of_charge": "Battery state of charge sensor",
        "battery.dialog.state_of_charge_helper": "Sensor reporting battery state of charge as %.",
        "battery.dialog.capacity": "Battery capacity",
        "battery.dialog.capacity_manual": "Enter manually",
        "battery.dialog.capacity_use_sensor": "Use a sensor",
        "battery.dialog.capacity_sensor": "Battery capacity sensor",
        "battery.dialog.capacity_sensor_helper":
            "Sensor reporting usable battery capacity in Wh, kWh, or MWh. Use total capacity, not remaining energy "
            + "or lifetime charged energy. Used to weight the combined state of charge.",
        "battery.dialog.capacity_helper":
            "Usable battery capacity in kWh. Used to weight the combined state of charge when you have multiple "
            + "batteries of different sizes.",
        "battery.dialog.power": "Battery power",
        "battery.dialog.power_helper":
            "Pick a sensor which measures the electricity flowing into and out of the battery in either of {unit}. "
            + "Positive values indicate discharging the battery, negative values indicate charging the battery.",
        "battery.dialog.sensor_type": "Type of power measurement",
        "battery.dialog.sensor_type_para":
            "Power sensors show the rate of energy flow (in watts), while energy sensors show total usage (in "
            + "kWh). Adding a power sensor enables real-time monitoring.",
        "battery.dialog.type_none": "No power sensor",
        "battery.dialog.type_standard": "Standard",
        "battery.dialog.type_inverted": "Inverted",
        "battery.dialog.type_inverted_description":
            "Positive values indicate charging, negative values indicate discharging.",
        "battery.dialog.type_two_sensors": "Two sensors",
        "battery.dialog.power_from": "Discharge power",
        "battery.dialog.power_to": "Charge power",
        "battery.dialog.helper_sensor_note": "Home Assistant will create a derived sensor entity for this option.",
        "battery.dialog.helper_sensor_in_use": "Currently using entity {entity}",
        "battery.dialog.energy_sensors_needed":
            "To track your battery, you need sensors for the energy charged into and discharged from it.",
        "battery.dialog.discharged_energy_name": "{name} discharged energy",
        "battery.dialog.charged_energy_name": "{name} charged energy",
        "battery.dialog.discharged_power_name": "{name} discharge power",
        "battery.dialog.charged_power_name": "{name} charge power",
        "battery.dialog.measurement_intro":
            "Some batteries only measure the electricity that goes in and comes out. Others also measure where it "
            + "comes from (grid or solar) and where it goes (home or grid). Check your battery's sensors and pick "
            + "what they measure.",
        "battery.dialog.measurement": "What does your battery measure?",
        "battery.dialog.measurement_total": "Only total in and out",
        "battery.dialog.measurement_total_description":
            "One sensor for electricity going into the battery and one for electricity coming out.",
        "battery.dialog.measurement_directions": "Separately for grid, solar, and home",
        "battery.dialog.measurement_directions_description":
            "Separate sensors for charging from the grid and from solar, and for discharging to the home and to "
            + "the grid.",
        "battery.dialog.measurement_directions_helper":
            "Pick at least one sensor for charging and one for discharging.",
        "battery.dialog.direction_hint": "Leave empty if this never happens.",
        "battery.dialog.direction_energy_needed": "Pick an energy sensor for this power sensor.",
        "battery.dialog.energy_sensors_needed_directions":
            "To track your battery, you need an energy sensor for each direction with a power sensor.",
        "battery.dialog.directions.from_grid.title": "Charging from the grid",
        "battery.dialog.directions.from_grid.energy": "Energy charged from the grid",
        "battery.dialog.directions.from_grid.power": "Charging power from the grid",
        "battery.dialog.directions.from_grid.helper":
            "Pick a sensor that measures the electricity flowing from the grid into the battery in either of "
            + "{unit}.",
        "battery.dialog.directions.from_grid.missing_source":
            "Your grid import isn't set up. Add it under Electricity grid, so the energy dashboard can show where "
            + "this energy comes from.",
        "battery.dialog.directions.from_grid.energy_name": "{name} energy charged from grid",
        "battery.dialog.directions.from_solar.title": "Charging from solar",
        "battery.dialog.directions.from_solar.energy": "Energy charged from solar",
        "battery.dialog.directions.from_solar.power": "Charging power from solar",
        "battery.dialog.directions.from_solar.helper":
            "Pick a sensor that measures the electricity flowing from solar into the battery in either of {unit}.",
        "battery.dialog.directions.from_solar.missing_source":
            "Your solar panels aren't set up. Add them under Solar panels, so the energy dashboard can show where "
            + "this energy comes from.",
        "battery.dialog.directions.from_solar.energy_name": "{name} energy charged from solar",
        "battery.dialog.directions.to_home.title": "Discharging to the home",
        "battery.dialog.directions.to_home.energy": "Energy discharged to the home",
        "battery.dialog.directions.to_home.power": "Discharging power to the home",
        "battery.dialog.directions.to_home.helper":
            "Pick a sensor that measures the electricity flowing out of the battery to the home in either of "
            + "{unit}.",
        "battery.dialog.directions.to_home.energy_name": "{name} energy discharged to home",
        "battery.dialog.directions.to_grid.title": "Discharging to the grid",
        "battery.dialog.directions.to_grid.energy": "Energy discharged to the grid",
        "battery.dialog.directions.to_grid.power": "Discharging power to the grid",
        "battery.dialog.directions.to_grid.helper":
            "Pick a sensor that measures the electricity flowing out of the battery to the grid in either of "
            + "{unit}.",
        "battery.dialog.directions.to_grid.missing_source":
            "Your grid export isn't set up. Add it under Electricity grid, so the energy dashboard can show where "
            + "this energy goes.",
        "battery.dialog.directions.to_grid.energy_name": "{name} energy discharged to grid",
        "gas.title": "Gas consumption",
        "gas.sub": "Let Home Assistant monitor your gas usage.",
        "gas.learn_more": "More information on how to get started",
        "gas.gas_consumption": "Gas consumption",
        "gas.delete_gas_source": "Remove gas source",
        "gas.add_gas_source": "Add gas source",
        "gas.dialog.header": "Configure gas consumption",
        "gas.dialog.paragraph":
            "Gas consumption is measured either as the volume of gas that flows to your home or as the amount of "
            + "energy contained in the gas.",
        "gas.dialog.entity_para": "Pick a sensor which measures gas consumption in either of {unit}.",
        "gas.dialog.note_para":
            "Note: It is not possible to add both sensors measuring a volume of gas and sensors measuring the "
            + "amount of energy contained in the gas.",
        "gas.dialog.display_name": "Display name",
        "gas.dialog.cost_tracking": "Cost tracking",
        "gas.dialog.cost_para": "Select how Home Assistant should keep track of the costs of the consumed gas.",
        "gas.dialog.no_cost": "Do not track costs",
        "gas.dialog.cost_stat": "Use an entity tracking the total costs",
        "gas.dialog.cost_stat_input": "Entity with the total costs",
        "gas.dialog.cost_entity": "Use an entity with current price",
        "gas.dialog.cost_entity_input": "Entity with the current price",
        "gas.dialog.cost_entity_helper":
            "Any entity with a unit of `{currency}/(valid {class} unit)` (like `{currency}/{unit1}` or "
            + "`{currency}/{unit2}`) may be used and will be automatically converted.",
        "gas.dialog.cost_entity_helper_energy": "energy",
        "gas.dialog.cost_entity_helper_volume": "volume",
        "gas.dialog.cost_number": "Use a static price",
        "gas.dialog.cost_number_input": "Use a static price",
        "gas.dialog.gas_usage": "Gas consumption",
        "gas.dialog.gas_flow_rate": "Gas flow rate",
        "gas.dialog.flow_rate_para": "Optionally pick a sensor which measures the gas flow rate in either of {unit}.",
        "gas.dialog.flow_rate_no_volume":
            "Home Assistant cannot calculate the gas volume from this flow rate, so pick a gas sensor above.",
        "gas.dialog.flow_rate_energy_sources":
            "Your gas sources measure energy, which a flow rate cannot provide, so pick a gas sensor above.",
        "gas.dialog.gas_sensor_needed": "To track your gas consumption, you need a gas sensor.",
        "water.title": "Water consumption",
        "water.sub": "Let Home Assistant monitor your water usage.",
        "water.learn_more": "More information on how to get started",
        "water.water_consumption": "Water consumption",
        "water.delete_water_source": "Remove water source",
        "water.add_water_source": "Add water source",
        "water.dialog.header": "Configure water consumption",
        "water.dialog.paragraph": "Water consumption is the volume of water that flows to your home.",
        "water.dialog.entity_para": "Pick a sensor which measures water consumption in either of {unit}.",
        "water.dialog.cost_tracking": "Cost tracking",
        "water.dialog.cost_para": "Select how Home Assistant should keep track of the costs of the consumed water.",
        "water.dialog.display_name": "Display name",
        "water.dialog.no_cost": "Do not track costs",
        "water.dialog.cost_stat": "Use an entity tracking the total costs",
        "water.dialog.cost_stat_input": "Entity with the total costs",
        "water.dialog.cost_entity": "Use an entity with current price",
        "water.dialog.cost_entity_input": "Entity with the current price",
        "water.dialog.cost_entity_helper":
            "Any entity with a unit of `{currency}/(valid water unit)` (like `{currency}/gal` or `{currency}/m³`) "
            + "may be used and will be automatically converted.",
        "water.dialog.cost_number": "Use a static price",
        "water.dialog.cost_number_input": "Use a static price",
        "water.dialog.water_usage": "Water consumption",
        "water.dialog.water_flow_rate": "Water flow rate",
        "water.dialog.flow_rate_para":
            "Optionally pick a sensor which measures the water flow rate in either of {unit}.",
        "water.dialog.flow_rate_no_volume":
            "Home Assistant cannot calculate the water volume from this flow rate, so pick a water sensor above.",
        "water.dialog.water_sensor_needed": "To track your water consumption, you need a water sensor.",
        "device_consumption.title": "Individual electrical devices",
        "device_consumption.sub":
            "Tracking the energy usage of individual devices allows Home Assistant to break down your energy usage "
            + "by device.",
        "device_consumption.learn_more": "More information on how to get started",
        "device_consumption.add_stat": "Pick entity to track energy of",
        "device_consumption.selected_stat": "Tracking energy for",
        "device_consumption.devices": "Devices",
        "device_consumption.add_device": "Add device",
        "device_consumption.dialog.header": "Add a device",
        "device_consumption.dialog.display_name": "Display name",
        "device_consumption.dialog.device_consumption_energy": "Device energy consumption",
        "device_consumption.dialog.device_consumption_power": "Device power consumption",
        "device_consumption.dialog.selected_stat_intro":
            "Select the sensor that measures the device's electricity usage in either of {unit}.",
        "device_consumption.dialog.included_in_device": "Upstream device",
        "device_consumption.dialog.included_in_device_helper":
            "If this device is already counted by another device (such as a smart switch measured by a smart "
            + "breaker), selecting the upstream device prevents duplicate energy tracking.",
        "device_consumption.dialog.no_upstream_devices": "No eligible upstream devices",
        "device_consumption.dialog.energy_sensor_needed": "To track this device, you need an energy sensor.",
        "device_consumption_water.title": "Individual water devices",
        "device_consumption_water.sub":
            "Tracking the water usage of individual devices allows Home Assistant to break down your water usage "
            + "by device.",
        "device_consumption_water.learn_more": "More information on how to get started",
        "device_consumption_water.devices": "Devices",
        "device_consumption_water.add_device": "Add device",
        "device_consumption_water.dialog.header": "Add a water device",
        "device_consumption_water.dialog.display_name": "Display name",
        "device_consumption_water.dialog.device_consumption_water": "Device water consumption",
        "device_consumption_water.dialog.device_consumption_water_flow_rate": "Device water flow rate",
        "device_consumption_water.dialog.selected_stat_intro":
            "Select the water sensor that measures the device's water consumption in either of {unit}.",
        "device_consumption_water.dialog.included_in_device": "Upstream device",
        "device_consumption_water.dialog.included_in_device_helper":
            "If this device is already counted by another device (such as a water meter measured by the main water "
            + "supply), selecting the upstream device prevents duplicate water tracking.",
        "device_consumption_water.dialog.no_upstream_devices": "No eligible upstream devices",
        "device_consumption_water.dialog.water_sensor_needed": "To track this device, you need a water sensor.",
        "device_consumption_water.dialog.flow_rate_no_volume":
            "Home Assistant cannot calculate the water volume from this flow rate, so pick a water sensor above.",
        "device_consumption_gas.title": "Individual gas devices",
        "device_consumption_gas.sub":
            "Tracking the gas usage of individual devices allows Home Assistant to break down your gas usage by "
            + "device.",
        "device_consumption_gas.learn_more": "More information on how to get started",
        "device_consumption_gas.devices": "Devices",
        "device_consumption_gas.add_device": "Add device",
        "device_consumption_gas.dialog.header": "Add a gas device",
        "device_consumption_gas.dialog.display_name": "Display name",
        "device_consumption_gas.dialog.device_consumption_gas": "Device gas consumption",
        "device_consumption_gas.dialog.device_consumption_gas_flow_rate": "Device gas flow rate",
        "device_consumption_gas.dialog.selected_stat_intro":
            "Select the gas sensor that measures the device's gas consumption in either of {unit}.",
        "device_consumption_gas.dialog.included_in_device": "Upstream device",
        "device_consumption_gas.dialog.included_in_device_helper":
            "If this device is already counted by another device (such as a gas meter measured by the main gas "
            + "supply), selecting the upstream device prevents duplicate gas tracking.",
        "device_consumption_gas.dialog.no_upstream_devices": "No eligible upstream devices",
        "device_consumption_gas.dialog.gas_sensor_needed": "To track this device, you need a gas sensor.",
        "device_consumption_gas.dialog.flow_rate_no_volume":
            "Home Assistant cannot calculate the gas volume from this flow rate, so pick a gas sensor above.",
        "device_consumption_gas.dialog.flow_rate_energy_sources":
            "Your gas sources measure energy, which a flow rate cannot provide, so pick a gas sensor above.",
        "device_consumption_heat.title": "Individual heat devices",
        "device_consumption_heat.sub":
            "Tracking the heat usage of individual devices allows Home Assistant to break down your heat usage by "
            + "device.",
        "device_consumption_heat.learn_more": "More information on how to get started",
        "device_consumption_heat.add_device": "Add device",
        "device_consumption_heat.dialog.header": "Add a heat device",
        "device_consumption_heat.dialog.display_name": "Display name",
        "device_consumption_heat.dialog.device_consumption_energy": "Device heat consumption",
        "device_consumption_heat.dialog.device_consumption_power": "Device heat power",
        "device_consumption_heat.dialog.selected_stat_intro":
            "Select the sensor that measures the device's heat usage in either of {unit}.",
        "device_consumption_heat.dialog.included_in_device": "Upstream device",
        "device_consumption_heat.dialog.included_in_device_helper":
            "If this device is already counted by another device (such as a radiator measured by a heat meter), "
            + "selecting the upstream device prevents duplicate heat tracking.",
        "device_consumption_heat.dialog.no_upstream_devices": "No eligible upstream devices",
        "device_consumption_heat.dialog.energy_sensor_needed": "To track this device, you need an energy sensor.",
        "fixed_costs.title": "Fixed costs",
        "fixed_costs.sub":
            "Track costs that don't depend on how much you use, like a standing charge. Each one is added at the "
            + "start of its period.",
        "fixed_costs.add_fixed_cost": "Add fixed cost",
        "fixed_costs.delete_fixed_cost": "Delete fixed cost",
        "fixed_costs.delete_confirm_title": "Delete fixed cost?",
        "fixed_costs.delete_confirm_text": "{name} will be permanently deleted.",
        "fixed_costs.amount_per_period.day": "{amount} per day",
        "fixed_costs.amount_per_period.month": "{amount} per month",
        "fixed_costs.amount_per_period.year": "{amount} per year",
        "fixed_costs.dialog.header": "Configure fixed cost",
        "fixed_costs.dialog.name": "Name",
        "fixed_costs.dialog.amount_type": "Amount",
        "fixed_costs.dialog.amount_number": "Use a fixed amount",
        "fixed_costs.dialog.amount_entity": "Use an entity with the current amount",
        "fixed_costs.dialog.amount_number_label": "Fixed amount",
        "fixed_costs.dialog.amount_number_helper": "Use a negative amount for a rebate or credit.",
        "fixed_costs.dialog.amount_entity_label": "Entity with the current amount",
        "fixed_costs.dialog.amount_entity_helper":
            "The state of this entity is the amount for each period. Its unit must be `{currency}` or "
            + "`{currency}/{period}`.",
        "fixed_costs.dialog.period": "Period",
        "fixed_costs.dialog.period_day": "Every day",
        "fixed_costs.dialog.period_month": "Every month",
        "fixed_costs.dialog.period_year": "Every year",
        "fixed_costs.dialog.period_helper":
            "The amount is added at the start of each period, for example at midnight for a daily cost or on the "
            + "first of the month for a monthly cost.",
        "integral.energy.create_title":
            "{count, plural,\n one {Create energy sensor?}\n other {Create energy sensors?}\n}",
        "integral.energy.use_title":
            "{count, plural,\n one {Use existing energy sensor?}\n other {Use existing energy sensors?}\n}",
        "integral.energy.create_item": "Home Assistant can create {name}, which calculates the energy from {rate}.",
        "integral.energy.create_items":
            "Home Assistant can create {first} and {second}, which calculate the energy from {rate}.",
        "integral.energy.use_item": "{total} already calculates the energy from {rate}.",
        "integral.energy.sensor_name": "{name} energy",
        "integral.gas.create_title": "{count, plural,\n one {Create gas sensor?}\n other {Create gas sensors?}\n}",
        "integral.gas.use_title":
            "{count, plural,\n one {Use existing gas sensor?}\n other {Use existing gas sensors?}\n}",
        "integral.gas.create_item": "Home Assistant can create {name}, which calculates the gas volume from {rate}.",
        "integral.gas.use_item": "{total} already calculates the gas volume from {rate}.",
        "integral.gas.sensor_name": "{name} gas",
        "integral.water.create_title":
            "{count, plural,\n one {Create water sensor?}\n other {Create water sensors?}\n}",
        "integral.water.use_title":
            "{count, plural,\n one {Use existing water sensor?}\n other {Use existing water sensors?}\n}",
        "integral.water.create_item":
            "Home Assistant can create {name}, which calculates the water volume from {rate}.",
        "integral.water.use_item": "{total} already calculates the water volume from {rate}.",
        "integral.water.sensor_name": "{name} water",
        "integral.counting_note": "New sensors start counting now, so earlier values are not included.",
        "integral.use": "{count, plural,\n one {Use sensor}\n other {Use sensors}\n}",
        "integral.create_failed": "Failed to create the sensor.",
        "heat.title": "Heat consumption",
        "heat.sub":
            "Let Home Assistant monitor the heat supplied to your home, for example by a district heating network.",
        "heat.learn_more": "More information on how to get started",
        "heat.delete_heat_source": "Remove heat source",
        "heat.add_heat_source": "Add heat source",
        "heat.dialog.header": "Configure heat consumption",
        "heat.dialog.paragraph": "Track the heat supplied to your home using a sensor that measures thermal energy.",
        "heat.dialog.entity_para": "Pick a sensor which measures heat consumption in either of {unit}.",
        "heat.dialog.display_name": "Display name",
        "heat.dialog.cost_tracking": "Cost tracking",
        "heat.dialog.cost_para": "Select how Home Assistant should keep track of the costs of the consumed heat.",
        "heat.dialog.no_cost": "Do not track costs",
        "heat.dialog.cost_stat": "Use an entity tracking the total costs",
        "heat.dialog.cost_stat_input": "Entity with the total costs",
        "heat.dialog.cost_entity": "Use an entity with current price",
        "heat.dialog.cost_entity_input": "Entity with the current price",
        "heat.dialog.cost_entity_helper":
            "Any entity with a unit of {currency}/(valid energy unit) (like {currency}/kWh or {currency}/GJ) may "
            + "be used and will be automatically converted.",
        "heat.dialog.cost_number": "Use a static price",
        "heat.dialog.cost_number_input": "Use a static price",
        "heat.dialog.heat_usage": "Heat consumption",
        "heat.dialog.heat_power": "Heat power",
        "heat.dialog.power_para":
            "Pick a sensor which measures the thermal power supplied to your home. This is optional.",
    ]

    /// The server's English words for what is wrong with the energy configuration, by the issue's
    /// type (`component.energy.issues.<type>` of Home Assistant's `energy/strings.json`).
    static let englishIssues: [String: (title: String, description: String)] = [
        "entity_gas_price_unit_mismatch": (
            title: "Gas price unit does not match the gas sensor",
            description:
            "Use a price per energy unit (such as kWh) for a gas sensor that measures energy, or a price per "
                + "volume unit (such as m³) for a gas sensor that measures volume. Until then, the gas cost is not "
                + "calculated. The following price entities do not match the unit of their gas sensor:"
        ),
        "entity_negative_state": (
            title: "Entity has a negative state",
            description: "The following entities have a negative state while a positive state is expected:"
        ),
        "entity_not_defined": (
            title: "Entity not defined",
            description: "Check the integration or your configuration that provides:"
        ),
        "entity_state_class_measurement_no_last_reset": (
            title: "Last reset missing",
            description: "The following entities have state class 'measurement' but 'last_reset' is missing:"
        ),
        "entity_state_non_numeric": (
            title: "Entity has non-numeric state",
            description: "The following entities have a state that cannot be parsed as a number:"
        ),
        "entity_unavailable": (
            title: "Entity unavailable",
            description: "The state of these configured entities are currently not available:"
        ),
        "entity_unexpected_device_class": (
            title: "Unexpected device class",
            description: "The following entities do not have the expected device class:"
        ),
        "entity_unexpected_state_class": (
            title: "Unexpected state class",
            description: "The following entities do not have the expected state class:"
        ),
        "entity_unexpected_unit_energy": (
            title: "Unexpected unit of measurement",
            description:
            "The following entities do not have an expected unit of measurement (either of {energy_units}):"
        ),
        "entity_unexpected_unit_energy_price": (
            title: "Unexpected unit of measurement",
            description: "The following entities do not have an expected unit of measurement {price_units}:"
        ),
        "entity_unexpected_unit_gas": (
            title: "Unexpected unit of measurement",
            description:
            "The following entities do not have an expected unit of measurement (either of {energy_units} "
                + "for an energy sensor or either of {gas_units} for a gas sensor):"
        ),
        "entity_unexpected_unit_gas_price": (
            title: "Unexpected unit of measurement",
            description: "The following entities do not have an expected unit of measurement {price_units}:"
        ),
        "entity_unexpected_unit_volume_flow_rate": (
            title: "Unexpected unit of measurement",
            description:
            "The following entities do not have an expected unit of measurement (either of "
                + "{flow_rate_units}):"
        ),
        "entity_unexpected_unit_water": (
            title: "Unexpected unit of measurement",
            description:
            "The following entities do not have the expected unit of measurement (either of {water_units}):"
        ),
        "entity_unexpected_unit_water_price": (
            title: "Unexpected unit of measurement",
            description: "The following entities do not have an expected unit of measurement {price_units}:"
        ),
        "recorder_untracked": (
            title: "Entity not tracked",
            description: "Home Assistant Recorder has been configured to exclude these configured entities:"
        ),
        "statistics_not_defined": (
            title: "Statistics not defined",
            description:
            "Some entities currently have no statistics metadata. If these are newly created, it may take up "
                + "to 5 minutes for this to be generated for the following entities:"
        ),
    ]
}
