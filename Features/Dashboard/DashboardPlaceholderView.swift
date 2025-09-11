import SwiftUI

struct DashboardPlaceholderView: View {
    var body: some View {
        VStack(spacing: 32) {
            Text("Welcome to Tender Dashboard!")
                .font(.largeTitle.bold())
                .foregroundColor(brandBlue)
            Text("This is a placeholder dashboard.")
                .font(.title3)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: 720)
        .padding(.horizontal, 20)
        .dynamicTypeSize(.medium ... .accessibility2)
    }
}

#if DEBUG
struct DashboardPlaceholderView_Previews: PreviewProvider {
    static var previews: some View {
        DashboardPlaceholderView()
    }
}
#endif
