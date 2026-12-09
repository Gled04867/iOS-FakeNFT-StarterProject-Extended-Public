import SwiftUI

struct ContentView: View {
    let services: ServicesAssembly

    var body: some View {
        TabBarView()
            .environment(services)
    }
}
