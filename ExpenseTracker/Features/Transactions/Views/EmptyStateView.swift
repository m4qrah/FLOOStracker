import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: DS.Space.md) {
            Image(systemName: "tray")
                .font(.system(size: 48, weight: .light))
                .foregroundStyle(DS.Color.inkLight)

            Text("لا توجد عمليات حتى الآن")
                .font(.system(.body, design: .rounded).weight(.medium))
                .foregroundStyle(DS.Color.inkLight)

            Text("سيتم تسجيل عمليات الشراء تلقائياً\nعند وصول رسائل البنك")
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(DS.Color.inkLight.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(DS.Space.xl)
    }
}
