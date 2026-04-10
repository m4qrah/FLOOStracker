import SwiftUI

struct ContentView: View {
    var body: some View {
        TransactionListView()
    }
}

#Preview {
    ContentView()
        .environment(
            \.managedObjectContext,
            PersistenceController.preview.container.viewContext
        )
}
