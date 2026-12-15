import SwiftUI

struct DiscoverView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Discover")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Find your next favorite movie.")
                            .foregroundStyle(.secondary)
                    }
                    
                    Text("Trending Now")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.purple.opacity(0.2))
                        .frame(height: 200)
                        .overlay {
                            Image(systemName: "film")
                                .font(.system(size: 50))
                                .foregroundStyle(.purple)
                        }
                    
                    Text("Popular Movies")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(0..<5) { index in
                                NavigationLink {
                                    MovieDetailView()
                                } label: {
                                    VStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.gray.opacity(0.2))
                                            .frame(width: 120, height: 180)
                                            .overlay {
                                                Image(systemName: "film")
                                                    .foregroundStyle(.gray)
                                            }
                                        
                                        Text("Movie \(index + 1)")
                                            .font(.subheadline)
                                            .foregroundStyle(.primary)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

#Preview {
    DiscoverView()
        .preferredColorScheme(.dark)
}
