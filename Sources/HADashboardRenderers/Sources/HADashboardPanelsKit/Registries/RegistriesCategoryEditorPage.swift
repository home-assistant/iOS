import HADashboardUIKit
import SwiftUI

/// The category editor (`dialog-category-registry-detail`): a new category of a scope, or one that exists
/// with the button that deletes it after asking.
struct RegistriesCategoryEditorPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject var host: Host
    let scope: ConfigCategoryScope
    /// What is changed, `nil` for something new.
    let category: ConfigCategory?
    var onDone: () -> Void = {}

    var body: some View {
        RegistriesFormPage(
            host: host,
            title: category == nil ? strings.categoryCreate : strings.categoryEdit,
            fields: RegistriesCategoryEditor.fields,
            data: RegistriesCategoryEditor.data(of: category),
            labels: RegistriesCategoryEditor.labels(strings),
            saveTitle: category == nil ? strings.add : strings.save,
            isNew: category == nil,
            needsChange: category != nil,
            save: { data in
                let request = RegistriesCategoryEditor.request(data, scope: scope, categoryId: category?.categoryId)
                return await host.registriesError(request).map { $0.isEmpty ? strings.categoryUnknownError : $0 }
            },
            deletion: category.map { category in
                RegistriesDeletion(
                    button: strings.categoryDelete,
                    title: strings.categoryDeleteTitle,
                    text: strings.categoryDeleteText,
                    confirm: strings.delete,
                    run: {
                        await host.registriesError(.deleteCategory(scope: scope, categoryId: category.categoryId))
                    }
                )
            },
            onDone: onDone
        )
    }
}

#Preview {
    NavigationStack {
        RegistriesCategoryEditorPage(host: DashboardRegistriesPreviewHost(), scope: .automation, category: nil)
    }
}
