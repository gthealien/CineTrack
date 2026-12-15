import SwiftUI

struct MovieDetailView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.purple.opacity(0.2))
                    .frame(height: 320)
                    .overlay {
                        Image(systemName: "film")
                            .font(.system(size: 60))
                            .foregroundStyle(.purple)
                    }
                
                Text("Movie Title")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                    
                    Text("8.5 / 10")
                    
                    Spacer()
                    
                    Text("2026")
                        .foregroundStyle(.secondary)
                }
                
                Button {
                    // Watchlist functionality will be added later.
                } label: {
                    Label("Add to Watchlist", systemImage: "bookmark")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.purple)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                Text("Overview")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("The movie description will appear here once the TMDB API is connected.")
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        MovieDetailView()
    }
    .preferredColorScheme(.dark)
}
