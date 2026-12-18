# HADashboardStrategiesDemo

A small iOS app that generates the built-in dashboards for fixture homes and shows them as an
outline. It needs no server.

- **Fixture homes**: a family house (two floors, a garage on none, a printer in no area, usage
  predictions and energy), a studio flat (areas without floors), and an empty server. The two homes
  are JSON files of server replies in `HADashboardStrategiesDemo/Fixtures`, read with the package's
  own readers (`DashboardArea.list(from:)`, `DashboardEntityRegistryEntry.list(fromDisplayList:)`…).
- **Home dashboard**: the views `HomeDashboardStrategy` generates. Opening one resolves its strategy
  and lists its sections and cards, with what each summary card would say
  (`HomeSummaryCalculator`). The `JSON` button shows the generated configuration.
- **Summary panels**: the light, climate, security and maintenance views.
- **Administrator**: switch it off to see what a user who is not an administrator gets.

## Running it

The Xcode project is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen)
and references the package by its path (`../..`), so changes to the package show up straight away.

```bash
cd Examples/HADashboardStrategiesDemo
xcodegen generate   # only after changing project.yml
open HADashboardStrategiesDemo.xcodeproj
```

Run the `HADashboardStrategiesDemo` scheme on any iOS 16 or later simulator. No signing team is
needed.
