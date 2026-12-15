import SwiftUI

struct SplashView: View {

    @State private var animate = false

    var body: some View {

        ZStack {

            CineTrackTheme.background
                .ignoresSafeArea()

            VStack(spacing: 16) {

                Image("CineTrackLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 26)
                    )

                Text("CineTrack")
                    .font(.system(size: 36, weight: .heavy))
                    .foregroundStyle(CineTrackTheme.green)

                Text("Discover. Watch. Track.")
                    .font(.system(size: 16))
                    .foregroundStyle(CineTrackTheme.lightPurple)
            }
            .scaleEffect(animate ? 1.05 : 1.0)
            .onAppear {

                withAnimation(.easeInOut(duration: 1.2)) {
                    animate = true
                }
            }
        }
    }
}

#Preview {
    SplashView()
}
